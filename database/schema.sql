-- Core schema for a fresh FarmMarket Connect database.
-- The current project database already contains these tables.
CREATE TABLE IF NOT EXISTS states (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS districts (
    id SERIAL PRIMARY KEY,
    state_id INTEGER NOT NULL REFERENCES states(id),
    name VARCHAR(150) NOT NULL,
    UNIQUE (state_id, name)
);
CREATE TABLE IF NOT EXISTS markets (
    id SERIAL PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES districts(id),
    name VARCHAR(150) NOT NULL,
    UNIQUE (district_id, name)
);
CREATE TABLE IF NOT EXISTS commodities (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    commodity_code INTEGER
);
CREATE TABLE IF NOT EXISTS data_sources (
    id SERIAL PRIMARY KEY,
    source_name VARCHAR(200) NOT NULL,
    source_url TEXT,
    license_status VARCHAR(100),
    verification_status VARCHAR(150),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS market_prices (
    id BIGSERIAL PRIMARY KEY,
    dataset_record_id VARCHAR(50) NOT NULL,
    market_id INTEGER NOT NULL REFERENCES markets(id),
    commodity_id INTEGER NOT NULL REFERENCES commodities(id),
    variety VARCHAR(150),
    grade VARCHAR(100),
    arrival_date DATE NOT NULL,
    min_price NUMERIC(12,2),
    max_price NUMERIC(12,2),
    modal_price NUMERIC(12,2),
    price_unit VARCHAR(50),
    price_unit_status VARCHAR(50) DEFAULT 'Unverified',
    source_id INTEGER NOT NULL REFERENCES data_sources(id),
    source_verification_status VARCHAR(150),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (source_id, dataset_record_id),
    CHECK (min_price IS NULL OR min_price >= 0),
    CHECK (max_price IS NULL OR max_price >= 0),
    CHECK (modal_price IS NULL OR modal_price >= 0),
    CHECK (min_price IS NULL OR max_price IS NULL OR min_price <= max_price),
    CHECK (modal_price IS NULL OR min_price IS NULL OR modal_price >= min_price),
    CHECK (modal_price IS NULL OR max_price IS NULL OR modal_price <= max_price)
);
CREATE INDEX IF NOT EXISTS idx_prices_date ON market_prices(arrival_date);
CREATE INDEX IF NOT EXISTS idx_prices_market ON market_prices(market_id);
CREATE INDEX IF NOT EXISTS idx_prices_commodity ON market_prices(commodity_id);
