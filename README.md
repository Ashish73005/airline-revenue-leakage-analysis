# Airline Revenue Leakage & Dynamic Fare Optimization Analysis

## Executive Summary
This project evaluates transactional flight booking data to identify **uncollected revenue, fare class leakage, and yield optimization opportunities** across domestic routes. Using a multi-stage analytics pipeline (**Raw CSVs $\rightarrow$ MySQL Processing $\rightarrow$ SQL Exports $\rightarrow$ Excel Financial Model $\rightarrow$ Power BI Dashboard**), this audit isolates pricing discrepancies, builds a dynamic sensitivity model, and delivers an interactive 3-page executive report.

---

## Technical Architecture & Workflow

┌──────────────────┐      ┌─────────────────┐      ┌────────────────────┐      ┌────────────────────┐      ┌─────────────────────┐
│ Raw Data (.csv)  │ ───► │ MySQL Engine    │ ───► │ SQL Exports (.csv) │ ───► │ Excel Scenario     │ ───► │ Power BI Dashboard  │
│ 4 Core Tables    │      │ Cleaning, CTEs  │      │ Cleaned & Filtered │      │ Financial Modeling │      │ Dynamic DAX Reports │
└──────────────────┘      └─────────────────┘      └────────────────────┘      └────────────────────┘      └─────────────────────┘


### Data Pipeline & Directory Overview

1. **`Data/raw_csv/`**: Contains the 4 foundational CSV files (`Fact_Bookings.csv`, `Dim_Flights.csv`, `Dim_Customers.csv`, `Dim_Pricing_Rules.csv`) used to populate the MySQL database.
2. **`SQL/`**: Contains relational schema definitions, data hygiene scripts, and analytical CTE queries.
3. **`Data/sql_exports/`**: Stores aggregated query results exported from MySQL (`SQL_Cleaned_Bookings.csv`, `SQL_Flight_Performance.csv`, `SQL_Revenue_Leakage.csv`) that feed directly into Excel and Power BI.
4. **`Excel/`**: Houses the dynamic financial model driven by SQL exports, including dynamic dynamic lookup models and 2-way sensitivity tables.
5. **`PowerBI/`**: Contains the final data model connected via `Price_Rule_Key`, interactive DAX measures, and high-resolution dashboard exports.

---

## Technical Methodology

### 1. Data Processing & SQL Analytics (MySQL)
* Ingested 4 raw CSV files from `/Data/raw_csv/` into a structured Star Schema.
* Applied window functions (`ROW_NUMBER()`) to remove ticket duplication.
* Engineered a composite surrogate key (`Price_Rule_Key = Fare_Class + Lead_Days`) to resolve Many-to-Many cardinality issues.
* Exported clean analytical datasets to `/Data/sql_exports/`.

### 2. Financial & Sensitivity Modeling (Excel)
* Imported `/Data/sql_exports/SQL_Flight_Performance.csv` and `SQL_Revenue_Leakage.csv` into dynamic Excel tables.
* Built automated flight route lookup metrics using `XLOOKUP` and `SUMIFS`.
* Constructed a **2-Way Data Table Sensitivity Matrix** evaluating net revenue recovery under varying Load Factor shifts (-5% to +10%) and Base Fare adjustments (0% to +10%).

### 3. Business Intelligence & Modeling (Power BI)
* Ingested cleaned SQL outputs and established a 1-to-Many Star Schema using `Price_Rule_Key`.
* Engineered core DAX metrics: **RASM**, **Passenger Load Factor (%)**, **Ancillary Take Rate (%)**, and **Total Revenue Leakage ($)**.
* Built a 3-page interactive report (Executive Overview, Route Yield Matrix, Revenue Leakage Tree).

---

## Key DAX Calculation (Revenue Leakage)

```dax
Total Revenue Leakage = 
SUMX(
    Fact_Bookings,
    VAR TargetFare = RELATED(Dim_Pricing_Rules[Expected_Base_Fare]) * RELATED(Dim_Pricing_Rules[Seasonality_Multiplier])
    VAR ActualFare = Fact_Bookings[Base_Fare]
    RETURN MAX(0, TargetFare - ActualFare)
)

git clone [https://github.com/your-username/airline-revenue-leakage-analysis.git](https://github.com/your-username/airline-revenue-leakage-analysis.git)


Setup SQL Database:

Open MySQL Workbench and execute SQL/01_schema_setup.sql.

Import the 4 raw datasets from raw_data/ into their corresponding MySQL tables.

Run SQL/02_data_cleaning.sql and SQL/03_revenue_analytics.sql.

Export query outputs into sql_exports/.


Run Excel Model:

Open Excel/Airline_Financial_Model.xlsx and refresh table connections to link to sql_exports/.


View Power BI Dashboard:

Open PowerBI/Airline_Revenue_Analytics.pbix in Power BI Desktop to inspect DAX measures and interactive pages.
