# FarmMarket Connect — Project Overview

## Problem
Farmers and other agricultural stakeholders need accessible ways to review available
market-price observations and compare historical information across markets.

## Objective
Build an Android-first application that organizes market-price data and presents
transparent historical comparisons and basic decision-support calculations.

## Scope of this MVP
- Andhra Pradesh reference data, initially East Godavari markets
- Paddy observations from the supplied 2025 extract
- Historical market-price search and comparison
- Daily trend aggregation from observed records
- User-entered gross revenue and cost calculation
- Dataset coverage and verification status

## Out of scope until validated
- Guaranteed live market prices
- Automatic daily synchronization from a government API
- Forecasts trained on insufficient or unverified data
- Farmer identity, payments or trading transactions

## Data integrity principles
- Preserve source price values and dates.
- Preserve source/record identifiers.
- Mark price units as unverified until confirmed.
- Show actual observations separately from any future estimates.
- Keep the source licence/provenance status visible in project documentation.

## Architecture
Flutter Android client -> FastAPI -> PostgreSQL.
The backend is the only application layer that accesses PostgreSQL.
