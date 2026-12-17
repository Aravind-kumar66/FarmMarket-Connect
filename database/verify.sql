SELECT COUNT(*) AS total_records FROM market_prices;

SELECT c.name, COUNT(*) AS records
FROM market_prices mp
JOIN commodities c ON c.id = mp.commodity_id
GROUP BY c.name ORDER BY c.name;

SELECT m.name, COUNT(*) AS records
FROM market_prices mp
JOIN markets m ON m.id = mp.market_id
GROUP BY m.name ORDER BY m.name;

SELECT MIN(arrival_date) AS first_date,
       MAX(arrival_date) AS last_date,
       COUNT(DISTINCT arrival_date) AS recorded_days
FROM market_prices;

SELECT price_unit_status, COUNT(*)
FROM market_prices GROUP BY price_unit_status;
