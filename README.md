# FarmMarket Connect

An Android-first agricultural market intelligence MVP for Andhra Pradesh.

## Included
- Flutter Android client (English/Telugu-ready structure)
- FastAPI backend
- PostgreSQL integration using the existing `farmmarket_connect` schema
- Market, crop, price-history, comparison, trend, profit-calculator and sync-status APIs
- CSV import utility with duplicate protection
- Database verification and setup SQL
- Clear distinction between observed prices and future estimates

## Important data note
The current East Godavari sample contains 192 historical paddy records from 2025.
The source archive's licence/provenance and each row's price unit still need verification.
The app therefore labels units as unverified where appropriate and does not claim these
records are live prices. Forecasting is intentionally disabled until sufficient,
verified time-series data is available.

## Requirements
- Python 3.10+
- PostgreSQL (the database `farmmarket_connect` and tables already created)
- Flutter SDK (stable)
- Android Studio / Android SDK

## 1. Backend setup (Windows)

Open Command Prompt:

```cmd
cd backend
py -3.10 -m venv .venv
.venv\Scripts\activate
py -m pip install -r requirements.txt
copy .env.example .env
```

Edit `backend\.env` and enter your PostgreSQL password locally. Do not share this file.

Run the API:

```cmd
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Check:
- http://127.0.0.1:8000/health
- http://127.0.0.1:8000/docs

The backend expects the six existing tables and their reference data. If you need a fresh
database, review `database/schema.sql` first. It creates the same core tables safely.

## 2. Importing the 192-row CSV

Copy `east_godavari_paddy_2025.csv` into `data/` or provide its full path:

```cmd
py import_csv.py "D:\aaaa\east_godavari_paddy_2025.csv"
```

The importer:
- asks for the database password without putting it in the script
- maps market and commodity names to IDs
- creates stable record IDs
- skips already imported rows
- leaves price units as `Unverified`
- runs the import in one transaction

Your existing database already has 192 rows, so a repeat import should skip duplicates.

## 3. Flutter Android app

Install Flutter and confirm:

```cmd
flutter doctor
```

Then:

```cmd
cd mobile
flutter pub get
flutter run
```

The default API address is `http://10.0.2.2:8000/api/v1`, which works from the
Android emulator when the backend runs on the same Windows computer.

For a physical Android phone on the same Wi-Fi:
1. Find the computer's LAN IPv4 address using `ipconfig`.
2. Edit `mobile/lib/config.dart`.
3. Set `apiBaseUrl` to `http://YOUR_PC_IPV4:8000/api/v1`.
4. Ensure Windows Firewall allows Python on your private network.

The app uses Android cleartext HTTP for local development only. Use HTTPS before any
public deployment.

## 4. API overview

- `GET /health`
- `GET /api/v1/markets`
- `GET /api/v1/crops`
- `GET /api/v1/prices`
- `GET /api/v1/prices/compare`
- `GET /api/v1/trends`
- `POST /api/v1/profit/calculate`
- `GET /api/v1/sync/status`
- `GET /api/v1/insights`

Interactive API documentation is available at `/docs`.

## 5. Project structure

```text
FarmMarket_Connect/
  backend/
    app/
      main.py
      database.py
      schemas.py
      services.py
    requirements.txt
    .env.example
  database/
    schema.sql
    verify.sql
  data/
    README.md
  mobile/
    lib/
      main.dart
      config.dart
      api_service.dart
      models.dart
      screens/
    pubspec.yaml
    android/app/src/main/AndroidManifest.xml
  import_csv.py
  docs/
    PROJECT_OVERVIEW.md
    TEST_PLAN.md
```

## Academic integrity and presentation
Treat this as a software project you must understand, test and be able to explain.
Customize the interface, validate the data source and licence, run the test plan, and document
the actual results from your machine. Do not claim unimplemented features or unverified
data quality as completed.
