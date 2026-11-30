# SailGP Finishing Position Prediction Model

## Project Overview
**Objective:** Predict SailGP finishing positions using historical performance, venue characteristics, and environmental factors. 

**Tech Stack:** Power Query, SQL Server, Python, LightGBM

## Architecture
```text
Source CSVs ──▶ Power Query ──▶ SQL Server Staging ──▶ Dimensions/Fact Table ──▶ Feature View ──▶ LightGBM Model
```

## Data Preparation
* Replaced blank values with `NULL`.
* Filled team names down across rows.
* Expanded event date/race ranges.
* Unpivoted race results into a normalized format.

## Data Warehouse Design
* **Dimensions:** `Teams`, `Drivers`, `Venues`, `Events`
* **Fact:** `Race Results`

## Feature Engineering
* `Rolling_Avg_Finish_Last5`
* `Historical_Venue_Avg_Finish`
* `Recent_Podiums_Last5`
* `AvgWindSpeedKnots`
* `WaterType_Encoded`

## Model & Performance
* **Model:** LightGBM classifier/regressor trained in VS Code using a SQL Server view as the training dataset.
* **Performance:** Baseline accuracy achieved: **42%**.

## Future Enhancements
* [ ] Add `Previous_Finish` feature
* [ ] Add `Rolling_Avg_Last3` feature
* [ ] Incorporate current `Season_Ranking`
* [ ] Add `Venue_Experience` metrics
* [ ] Expand environmental features (e.g., tide, wave height, wind gusts)
