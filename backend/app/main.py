from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from typing import Optional
from .database import db_cursor, get_connection
from .schemas import ProfitRequest, ProfitResponse

app = FastAPI(
    title="FarmMarket Connect API",
    description="Agricultural market price history and decision-support APIs.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Local development only; restrict before deployment.
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/health")
def health():
    try:
        conn = get_connection()
        conn.close()
        return {"status": "ok", "database": "connected"}
    except Exception as exc:
        raise HTTPException(status_code=503, detail=f"Database unavailable: {exc}")

@app.get("/api/v1/markets")
def markets(district: Optional[str] = None):
    with db_cursor() as cur:
        sql = """
            SELECT m.id, m.name AS market, d.name AS district, s.name AS state
            FROM markets m
            JOIN districts d ON d.id = m.district_id
            JOIN states s ON s.id = d.state_id
        """
        params = []
        if district:
            sql += " WHERE d.name ILIKE %s"
            params.append(district)
        sql += " ORDER BY d.name, m.name"
        cur.execute(sql, params)
        return [dict(x) for x in cur.fetchall()]

@app.get("/api/v1/crops")
def crops():
    with db_cursor() as cur:
        cur.execute("""
            SELECT c.id, c.name, c.commodity_code,
                   COUNT(mp.id) AS record_count
            FROM commodities c
            LEFT JOIN market_prices mp ON mp.commodity_id = c.id
            GROUP BY c.id
            ORDER BY c.name
        """)
        return [dict(x) for x in cur.fetchall()]

@app.get("/api/v1/prices")
def prices(
    market_id: Optional[int] = None,
    commodity_id: Optional[int] = None,
    district: Optional[str] = None,
    limit: int = Query(default=100, ge=1, le=1000),
):
    clauses, params = [], []
    if market_id is not None:
        clauses.append("m.id = %s"); params.append(market_id)
    if commodity_id is not None:
        clauses.append("c.id = %s"); params.append(commodity_id)
    if district:
        clauses.append("d.name ILIKE %s"); params.append(district)
    where = ("WHERE " + " AND ".join(clauses)) if clauses else ""
    params.append(limit)
    with db_cursor() as cur:
        cur.execute(f"""
            SELECT mp.id, mp.dataset_record_id, s.name AS state,
                   d.name AS district, m.name AS market, c.name AS commodity,
                   mp.variety, mp.grade, mp.arrival_date,
                   mp.min_price, mp.max_price, mp.modal_price,
                   mp.price_unit, mp.price_unit_status,
                   mp.source_verification_status
            FROM market_prices mp
            JOIN markets m ON m.id = mp.market_id
            JOIN districts d ON d.id = m.district_id
            JOIN states s ON s.id = d.state_id
            JOIN commodities c ON c.id = mp.commodity_id
            {where}
            ORDER BY mp.arrival_date DESC, m.name
            LIMIT %s
        """, params)
        return [dict(x) for x in cur.fetchall()]

@app.get("/api/v1/prices/compare")
def compare(commodity_id: int, date: Optional[str] = None):
    with db_cursor() as cur:
        params = [commodity_id]
        date_clause = ""
        if date:
            date_clause = " AND mp.arrival_date = %s"
            params.append(date)
        cur.execute(f"""
            SELECT m.name AS market, d.name AS district,
                   mp.arrival_date, mp.min_price, mp.max_price,
                   mp.modal_price, mp.price_unit, mp.price_unit_status
            FROM market_prices mp
            JOIN markets m ON m.id = mp.market_id
            JOIN districts d ON d.id = m.district_id
            WHERE mp.commodity_id = %s {date_clause}
            ORDER BY mp.arrival_date DESC, m.name
        """, params)
        return [dict(x) for x in cur.fetchall()]

@app.get("/api/v1/trends")
def trends(commodity_id: int, market_id: Optional[int] = None):
    clauses = ["commodity_id = %s"]
    params = [commodity_id]
    if market_id is not None:
        clauses.append("market_id = %s"); params.append(market_id)
    with db_cursor() as cur:
        cur.execute(f"""
            SELECT arrival_date, AVG(modal_price) AS average_modal_price,
                   MIN(min_price) AS minimum_price,
                   MAX(max_price) AS maximum_price,
                   COUNT(*) AS observations
            FROM market_prices
            WHERE {' AND '.join(clauses)}
            GROUP BY arrival_date
            ORDER BY arrival_date
        """, params)
        return [dict(x) for x in cur.fetchall()]

@app.post("/api/v1/profit/calculate")
def calculate_profit(payload: ProfitRequest) -> ProfitResponse:
    gross = payload.quantity_quintals * payload.expected_price_per_quintal
    cost = payload.transport_cost + payload.labour_cost + payload.other_cost
    return ProfitResponse(
        gross_revenue=round(gross, 2),
        total_cost=round(cost, 2),
        estimated_net_amount=round(gross - cost, 2),
        note="Illustrative calculation based only on the values entered. Not a guaranteed sale price or profit.",
    )

@app.get("/api/v1/sync/status")
def sync_status():
    with db_cursor() as cur:
        cur.execute("""
            SELECT COUNT(*) AS total_records,
                   MIN(arrival_date) AS earliest_record,
                   MAX(arrival_date) AS latest_record,
                   COUNT(DISTINCT arrival_date) AS distinct_recorded_days,
                   COUNT(*) FILTER (WHERE price_unit_status = 'Unverified') AS unverified_units
            FROM market_prices
        """)
        row = dict(cur.fetchone())
        row["status"] = "historical_dataset_loaded" if row["total_records"] else "no_data"
        row["message"] = "This reports the latest date present in the database; it does not mean the data is live."
        return row

@app.get("/api/v1/insights")
def insights():
    with db_cursor() as cur:
        cur.execute("""
            SELECT c.name AS commodity, m.name AS market,
                   mp.arrival_date, mp.modal_price, mp.price_unit_status
            FROM market_prices mp
            JOIN commodities c ON c.id = mp.commodity_id
            JOIN markets m ON m.id = mp.market_id
            ORDER BY mp.arrival_date DESC
            LIMIT 1
        """)
        latest = cur.fetchone()
        cur.execute("""
            SELECT COUNT(*) AS total_records,
                   COUNT(DISTINCT market_id) AS markets_covered,
                   COUNT(DISTINCT commodity_id) AS commodities_covered
            FROM market_prices
        """)
        coverage = dict(cur.fetchone())
        return {
            "latest_observation": dict(latest) if latest else None,
            "coverage": coverage,
            "forecasting": {
                "available": False,
                "reason": "Forecasting is disabled until adequate, verified time-series data is available."
            }
        }
