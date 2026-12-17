
import os
import json
import time
import hashlib
import urllib.parse
import urllib.request
import urllib.error

from datetime import datetime, timedelta
from decimal import Decimal, InvalidOperation

import psycopg2


# --------------------------------------------------
# CONFIGURATION
# --------------------------------------------------

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
ENV_FILE = os.path.join(BASE_DIR, ".env")

API_URL = (
    "https://api.data.gov.in/resource/"
    "35985678-0d79-46b4-9ed6-6f13308a1d24"
)

SOURCE_NAME = "data.gov.in Official Mandi Daily Prices"
SOURCE_URL = API_URL

STATE_NAME = "Andhra Pradesh"
DISTRICT_NAME = "East Godavari"
DISTRICT_ID = 1

# Existing exact crop record in your database
COMMODITY_ID = 3
COMMODITY_CODE = "2"

DAYS_TO_CHECK = 7
API_LIMIT = 1000


# --------------------------------------------------
# READ .ENV WITHOUT PRINTING SECRETS
# --------------------------------------------------

def load_env():
    if not os.path.exists(ENV_FILE):
        raise FileNotFoundError(".env file not found in backend folder")

    with open(ENV_FILE, "r", encoding="utf-8") as file:
        for line in file:
            line = line.strip()

            if not line or line.startswith("#") or "=" not in line:
                continue

            key, value = line.split("=", 1)
            value = value.strip().strip('"').strip("'")
            os.environ.setdefault(key.strip(), value)


def required_env(name):
    value = os.getenv(name)
    if not value:
        raise RuntimeError(f"Missing {name} in .env")
    return value


# --------------------------------------------------
# DATABASE CONNECTION
# --------------------------------------------------

def connect_database():
    return psycopg2.connect(
        host=required_env("DB_HOST"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=required_env("DB_NAME"),
        user=required_env("DB_USER"),
        password=required_env("DB_PASSWORD"),
    )


# --------------------------------------------------
# API REQUEST WITH RETRIES
# --------------------------------------------------

def fetch_api_records(date_value, api_key):
    params = {
        "api-key": api_key,
        "format": "json",
        "limit": str(API_LIMIT),
        "offset": "0",
        "filters[State]": STATE_NAME,
        "filters[District]": DISTRICT_NAME,
        "filters[Arrival_Date]": date_value,
    }

    url = API_URL + "?" + urllib.parse.urlencode(params)

    request = urllib.request.Request(
        url,
        headers={"User-Agent": "FarmMarketConnect/1.0"},
    )

    for attempt in range(3):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                payload = json.loads(response.read().decode("utf-8"))

            if "records" not in payload:
                raise RuntimeError(
                    "API response did not contain a records field"
                )

            return payload["records"]

        except Exception as error:
            if attempt == 2:
                raise RuntimeError(
                    f"API failed for {date_value}: {error}"
                ) from error

            time.sleep(2 ** (attempt + 1))


# --------------------------------------------------
# DATA CONVERSION
# --------------------------------------------------

def parse_date(value):
    for fmt in ("%d/%m/%Y", "%d-%m-%Y", "%Y-%m-%d"):
        try:
            return datetime.strptime(value.strip(), fmt).date()
        except (ValueError, AttributeError):
            continue

    raise ValueError(f"Unrecognized arrival date: {value}")


def parse_price(value):
    if value is None or str(value).strip() == "":
        return None

    try:
        result = Decimal(str(value).replace(",", "").strip())
        if not result.is_finite() or result < 0:
            raise ValueError("Invalid negative or non-finite price")
        return result
    except InvalidOperation as error:
        raise ValueError(f"Invalid price: {value}") from error


def normalize_market_name(name):
    name = name.strip()

    if name.lower().endswith(" apmc"):
        name = name[:-5].strip()

    return name


def make_record_id(record, arrival_date, market_name):
    identity = "|".join([
        str(arrival_date),
        market_name.strip().lower(),
        str(record.get("Commodity_Code", "")).strip(),
        str(record.get("Commodity", "")).strip().lower(),
        str(record.get("Variety", "")).strip().lower(),
        str(record.get("Grade", "")).strip().lower(),
        str(record.get("Min_Price", "")).strip(),
        str(record.get("Max_Price", "")).strip(),
        str(record.get("Modal_Price", "")).strip(),
    ])

    return hashlib.sha256(identity.encode("utf-8")).hexdigest()[:40]


# --------------------------------------------------
# SOURCE AND MARKET MAPPING
# --------------------------------------------------

def get_source_id(cursor):
    cursor.execute(
        "SELECT id FROM data_sources WHERE source_name = %s",
        (SOURCE_NAME,),
    )
    row = cursor.fetchone()

    if row:
        return row[0]

    cursor.execute(
        """
        INSERT INTO data_sources
        (source_name, source_url, license_status, verification_status)
        VALUES (%s, %s, %s, %s)
        RETURNING id
        """,
        (
            SOURCE_NAME,
            SOURCE_URL,
            "Government dataset terms require verification",
            "Official API; price unit unverified",
        ),
    )

    return cursor.fetchone()[0]


def get_market_id(cursor, api_market_name):
    market_name = normalize_market_name(api_market_name)

    # Reuse an existing market, including an APMC-name variation.
    cursor.execute(
        """
        SELECT id, name
        FROM markets
        WHERE district_id = %s
        """,
        (DISTRICT_ID,),
    )

    existing = cursor.fetchall()

    for market_id, existing_name in existing:
        if normalize_market_name(existing_name).casefold() == market_name.casefold():
            return market_id

    # Insert a genuinely new market.
    cursor.execute(
        """
        INSERT INTO markets (district_id, name)
        VALUES (%s, %s)
        ON CONFLICT (district_id, name)
        DO UPDATE SET name = EXCLUDED.name
        RETURNING id
        """,
        (DISTRICT_ID, api_market_name.strip()),
    )

    return cursor.fetchone()[0]


# --------------------------------------------------
# IMPORT ONE API RECORD
# --------------------------------------------------

def import_record(cursor, source_id, record):
    commodity = str(record.get("Commodity", "")).strip().lower()
    commodity_code = str(record.get("Commodity_Code", "")).strip()

    # First version imports only common paddy.
    if commodity_code != COMMODITY_CODE or "paddy" not in commodity:
        return False

    api_market = str(record.get("Market", "")).strip()
    if not api_market:
        return False

    arrival_date = parse_date(record.get("Arrival_Date", ""))

    minimum = parse_price(record.get("Min_Price"))
    maximum = parse_price(record.get("Max_Price"))
    modal = parse_price(record.get("Modal_Price"))

    if minimum is not None and maximum is not None:
        if minimum > maximum:
            print(f"Skipped invalid price range: {api_market}")
            return False

    market_id = get_market_id(cursor, api_market)

    record_id = make_record_id(
        record,
        arrival_date,
        api_market,
    )

    cursor.execute(
        """
        INSERT INTO market_prices (
            dataset_record_id,
            market_id,
            commodity_id,
            variety,
            grade,
            arrival_date,
            min_price,
            max_price,
            modal_price,
            price_unit,
            price_unit_status,
            source_id,
            source_verification_status
        )
        VALUES (
            %s, %s, %s, %s, %s, %s, %s, %s, %s,
            NULL, 'Unverified', %s,
            'Official government API; price unit unverified'
        )
        ON CONFLICT (source_id, dataset_record_id)
        DO NOTHING
        RETURNING id
        """,
        (
            record_id,
            market_id,
            COMMODITY_ID,
            record.get("Variety"),
            record.get("Grade"),
            arrival_date,
            minimum,
            maximum,
            modal,
            source_id,
        ),
    )

    return cursor.fetchone() is not None


# --------------------------------------------------
# MAIN DAILY SYNC
# --------------------------------------------------

def main():
    load_env()

    api_key = required_env("DATA_GOV_IN_API_KEY")

    connection = connect_database()

    total_api_records = 0
    inserted = 0
    failed_dates = []
    successful_requests = 0

    try:
        with connection.cursor() as cursor:
            # Confirm that the configured district and crop exist.
            cursor.execute(
                "SELECT id FROM districts WHERE id = %s AND name = %s",
                (DISTRICT_ID, DISTRICT_NAME),
            )
            if not cursor.fetchone():
                raise RuntimeError("Configured district was not found")

            cursor.execute(
                """
                SELECT id FROM commodities
                WHERE id = %s AND commodity_code = %s
                """,
                (COMMODITY_ID, COMMODITY_CODE),
            )
            if not cursor.fetchone():
                raise RuntimeError("Configured paddy commodity was not found")

            source_id = get_source_id(cursor)

            today = datetime.now().date()

            print("FarmMarket Connect - Government API Sync")
            print(f"District: {DISTRICT_NAME}")
            print(f"Checking the latest {DAYS_TO_CHECK} days")
            print("----------------------------------------")

            for days_ago in range(DAYS_TO_CHECK):
                check_date = today - timedelta(days=days_ago)
                api_date = check_date.strftime("%d-%m-%Y")

                try:
                    records = fetch_api_records(api_date, api_key)
                    successful_requests += 1
                    total_api_records += len(records)

                    date_inserted = 0

                    for record in records:
                        try:
                            if import_record(cursor, source_id, record):
                                date_inserted += 1
                        except Exception as error:
                            print(f"Skipped one invalid record: {error}")

                    inserted += date_inserted

                    print(
                        f"{api_date}: {len(records)} API records, "
                        f"{date_inserted} new paddy records"
                    )

                except Exception as error:
                    failed_dates.append(api_date)
                    print(f"{api_date}: {error}")

            if successful_requests == 0:
                raise RuntimeError(
                    "Every API request failed. No database changes committed."
                )

        connection.commit()

        print("----------------------------------------")
        print("SYNC COMPLETED")
        print(f"API records received: {total_api_records}")
        print(f"New paddy records inserted: {inserted}")
        print(f"Failed dates: {len(failed_dates)}")

        if inserted == 0:
            print("No new paddy records were available to insert.")

        if failed_dates:
            print("Retry these dates during the next sync:")
            for failed_date in failed_dates:
                print(f"  {failed_date}")

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(f"\nSYNC FAILED: {error}")
        raise
