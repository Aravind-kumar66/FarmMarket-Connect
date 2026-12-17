# Test Plan

1. Start PostgreSQL and confirm database `farmmarket_connect` is accessible.
2. Start FastAPI and open `/health`; expect database connected.
3. Open `/docs`; verify all API routes are listed.
4. Call `/api/v1/markets`; expect the nine registered East Godavari markets.
5. Call `/api/v1/crops`; expect the three registered Paddy commodity labels.
6. Call `/api/v1/prices?limit=20`; expect up to 20 historical observations.
7. Call `/api/v1/sync/status`; confirm record count and latest recorded date.
8. Call `/api/v1/trends?commodity_id=1`; confirm date-grouped observations.
9. Submit a profit calculation with test values and confirm arithmetic.
10. Start Flutter Android app; confirm dashboard loads from the API.
11. Disable backend and confirm app displays an understandable connection error.
12. Run `database/verify.sql` and record the actual output in the final report.

Do not report a test as passed until it has been run on the target machine.
