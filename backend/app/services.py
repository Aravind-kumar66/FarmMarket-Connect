from .database import db_cursor

def get_latest_sync_summary():
    with db_cursor() as cur:
        cur.execute("""
            SELECT COUNT(*) AS record_count,
                   MIN(arrival_date) AS first_date,
                   MAX(arrival_date) AS last_date,
                   COUNT(DISTINCT arrival_date) AS recorded_days
            FROM market_prices
        """)
        return dict(cur.fetchone())
