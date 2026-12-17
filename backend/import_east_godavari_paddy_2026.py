"""
Safely import East Godavari Paddy (Common) observations from the 2026
Hugging Face Parquet file into FarmMarket Connect.

- Keeps all existing rows.
- Uses deterministic record IDs, so rerunning the script is safe.
- Does not claim the data is live or government-verified.
- Leaves price_unit NULL and price_unit_status Unverified.
"""
import hashlib
import os
import sys

import pandas as pd
import psycopg2
from dotenv import load_dotenv

PARQUET_FILE = "mandi_daily_2026.parquet"
SOURCE_ID = 1
MARKET_ID = 9          # Jaggampet APMC
COMMODITY_ID = 3       # Paddy (Common)
EXPECTED_STATE = "Andhra Pradesh"
EXPECTED_DISTRICT = "East Godavari"
EXPECTED_MARKET = "Jaggampet APMC"
EXPECTED_COMMODITY = "Paddy (Common)"

def norm(value):
    return str(value).strip().casefold()

def make_record_id(row):
    # Stable identity across repeated runs; includes the relevant source fields.
    identity = "|".join([
        norm(row["State"]),
        norm(row["District"]),
        norm(row["Market"]),
        norm(row["Commodity"]),
        norm(row["Variety"]),
        norm(row["Grade"]),
        pd.to_datetime(row["Arrival_Date"]).date().isoformat(),
        str(row["Min_Price"]),
        str(row["Max_Price"]),
        str(row["Modal_Price"]),
    ])
    digest = hashlib.sha256(identity.encode("utf-8")).hexdigest()[:20].upper()
    return f"HFD2026-{digest}"

def main():
    if not os.path.isfile(PARQUET_FILE):
        raise FileNotFoundError(
            f"Missing {PARQUET_FILE}. Place this script and the Parquet file "
            "in the backend folder."
        )

    df = pd.read_parquet(PARQUET_FILE)
    required = {
        "State", "District", "Market", "Commodity", "Variety", "Grade",
        "Arrival_Date", "Min_Price", "Max_Price", "Modal_Price",
    }
    missing = required - set(df.columns)
    if missing:
        raise ValueError(f"Parquet file is missing columns: {sorted(missing)}")

    selected = df[
        df["State"].map(norm).eq(norm(EXPECTED_STATE))
        & df["District"].map(norm).eq(norm(EXPECTED_DISTRICT))
        & df["Market"].map(norm).eq(norm(EXPECTED_MARKET))
        & df["Commodity"].map(norm).eq(norm(EXPECTED_COMMODITY))
    ].copy()

    if selected.empty:
        print("No matching East Godavari / Jaggampet APMC / Paddy (Common) rows.")
        return

    selected["Arrival_Date"] = pd.to_datetime(
        selected["Arrival_Date"], errors="raise"
    ).dt.date

    if selected.duplicated().any():
        selected = selected.drop_duplicates()

    for column in ["Min_Price", "Max_Price", "Modal_Price"]:
        selected[column] = pd.to_numeric(selected[column], errors="coerce")

    # Refuse unexpected values instead of silently importing questionable rows.
    for _, row in selected.iterrows():
        low, high, modal = row["Min_Price"], row["Max_Price"], row["Modal_Price"]
        if pd.isna(low) or pd.isna(high) or pd.isna(modal):
            raise ValueError("A matching row has a missing price; import stopped.")
        if low < 0 or high < 0 or modal < 0 or low > high or not (low <= modal <= high):
            raise ValueError(
                f"Invalid price range on {row['Arrival_Date']}: "
                f"min={low}, modal={modal}, max={high}"
            )

    load_dotenv()
    conn = psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=int(os.getenv("DB_PORT", "5432")),
        dbname=os.getenv("DB_NAME", "farmmarket_connect"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD", ""),
        connect_timeout=5,
    )

    inserted = 0
    skipped = 0
    try:
        with conn:
            with conn.cursor() as cur:
                # Confirm the target IDs still refer to the intended records.
                cur.execute(
                    "SELECT name FROM markets WHERE id = %s", (MARKET_ID,)
                )
                market = cur.fetchone()
                cur.execute(
                    "SELECT name FROM commodities WHERE id = %s", (COMMODITY_ID,)
                )
                crop = cur.fetchone()
                cur.execute(
                    "SELECT source_name FROM data_sources WHERE id = %s",
                    (SOURCE_ID,),
                )
                source = cur.fetchone()

                if not market or market[0] != EXPECTED_MARKET:
                    raise RuntimeError("Market ID 9 no longer matches Jaggampet APMC.")
                if not crop or crop[0] != EXPECTED_COMMODITY:
                    raise RuntimeError("Commodity ID 3 no longer matches Paddy (Common).")
                if not source:
                    raise RuntimeError("Source ID 1 was not found.")

                for _, row in selected.iterrows():
                    record_id = make_record_id(row)
                    cur.execute(
                        """
                        INSERT INTO market_prices (
                            dataset_record_id, market_id, commodity_id,
                            variety, grade, arrival_date,
                            min_price, max_price, modal_price,
                            price_unit, price_unit_status,
                            source_id, source_verification_status
                        )
                        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s,
                                NULL, 'Unverified', %s,
                                'Provisional; third-party dataset; row-level verification pending')
                        ON CONFLICT (source_id, dataset_record_id) DO NOTHING
                        """,
                        (
                            record_id,
                            MARKET_ID,
                            COMMODITY_ID,
                            str(row["Variety"]) if pd.notna(row["Variety"]) else None,
                            str(row["Grade"]) if pd.notna(row["Grade"]) else None,
                            row["Arrival_Date"],
                            float(row["Min_Price"]),
                            float(row["Max_Price"]),
                            float(row["Modal_Price"]),
                            SOURCE_ID,
                        ),
                    )
                    if cur.rowcount == 1:
                        inserted += 1
                    else:
                        skipped += 1

        print("IMPORT COMPLETED")
        print(f"Matching source rows: {len(selected)}")
        print(f"Inserted: {inserted}")
        print(f"Skipped as already imported: {skipped}")
        print("Existing records were not updated or deleted.")
        print("Imported observations remain provisional; price unit remains unverified.")
    finally:
        conn.close()

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"IMPORT STOPPED: {exc}", file=sys.stderr)
        sys.exit(1)
