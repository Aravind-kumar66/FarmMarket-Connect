import csv
import sys
import getpass
from pathlib import Path
from datetime import datetime
from decimal import Decimal
import psycopg2

DB = dict(host="localhost", port=5432, dbname="farmmarket_connect", user="postgres")
SOURCE_NAME = "Mandi India Daily Prices 2001-2026"
SOURCE_URL = "https://huggingface.co/datasets/DHIVAKARNAIDUSUNKARI/mandi-india-daily-prices-2001-2026"

def main():
    if len(sys.argv) < 2:
        print('Usage: py import_csv.py "D:\\path\\east_godavari_paddy_2025.csv"')
        raise SystemExit(2)
    csv_path = Path(sys.argv[1])
    if not csv_path.is_file():
        raise FileNotFoundError(csv_path)

    password = getpass.getpass("PostgreSQL password: ")
    conn = psycopg2.connect(**DB, password=password)
    inserted = skipped = 0

    try:
        with conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT id FROM data_sources
                    WHERE source_name = %s
                    ORDER BY id LIMIT 1
                """, (SOURCE_NAME,))
                found = cur.fetchone()
                if found:
                    source_id = found[0]
                else:
                    cur.execute("""
                        INSERT INTO data_sources
                        (source_name, source_url, license_status, verification_status)
                        VALUES (%s, %s, %s, %s) RETURNING id
                    """, (SOURCE_NAME, SOURCE_URL, "Requires verification", "Provisional"))
                    source_id = cur.fetchone()[0]

                with csv_path.open("r", encoding="utf-8-sig", newline="") as f:
                    reader = csv.DictReader(f)
                    required = {"Market","District","Commodity","Variety","Grade",
                                "Arrival_Date","Min_Price","Max_Price","Modal_Price"}
                    missing = required - set(reader.fieldnames or [])
                    if missing:
                        raise ValueError(f"CSV missing columns: {sorted(missing)}")

                    for row_number, row in enumerate(reader, start=1):
                        cur.execute("""
                            SELECT m.id FROM markets m
                            JOIN districts d ON d.id=m.district_id
                            WHERE m.name=%s AND d.name=%s
                        """, (row["Market"].strip(), row["District"].strip()))
                        market = cur.fetchone()
                        if not market:
                            raise ValueError(f"Row {row_number}: market not found: {row['Market']}")

                        cur.execute("SELECT id FROM commodities WHERE name=%s",
                                    (row["Commodity"].strip(),))
                        commodity = cur.fetchone()
                        if not commodity:
                            raise ValueError(f"Row {row_number}: commodity not found: {row['Commodity']}")

                        raw_date = row["Arrival_Date"].strip()
                        arrival_date = datetime.strptime(raw_date, "%Y-%m-%d").date()
                        record_id = f"EGP2025-{row_number:04d}"

                        cur.execute("""
                            INSERT INTO market_prices (
                                dataset_record_id, market_id, commodity_id, variety, grade,
                                arrival_date, min_price, max_price, modal_price,
                                price_unit, price_unit_status, source_id,
                                source_verification_status
                            ) VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,NULL,'Unverified',%s,%s)
                            ON CONFLICT (source_id, dataset_record_id) DO NOTHING
                        """, (
                            record_id, market[0], commodity[0],
                            row.get("Variety", "").strip() or None,
                            row.get("Grade", "").strip() or None,
                            arrival_date, Decimal(row["Min_Price"]),
                            Decimal(row["Max_Price"]), Decimal(row["Modal_Price"]),
                            source_id, "Provisional; row-level verification pending"
                        ))
                        if cur.rowcount:
                            inserted += 1
                        else:
                            skipped += 1

        print("\nIMPORT FINISHED")
        print(f"Inserted: {inserted}")
        print(f"Skipped as duplicates: {skipped}")
    finally:
        conn.close()

if __name__ == "__main__":
    main()
