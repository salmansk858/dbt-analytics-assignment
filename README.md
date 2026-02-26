dbt Mini Project - Analytics Engineering Assignment

Role: Associate Data Engineer  
Organization: Simple Education Foundation  
Submitted by: Mohammad Salman Aziz Siddiqui


Project Overview

This project transforms raw transactional data (users, orders, payments) into clean, analytics-ready tables using dbt (data build tool) with a local DuckDB database setup.

Final Analytics Output
The project produces a user revenue analysis table (`fct_user_revenue`) that shows:
	- Total revenue per user
	- Total orders per user
	- Average order value
	- User city and signup date
	- Order date range (first and last order)

Quick Start Guide
	Prerequisites
	- Python 3.8+ installed
	- Git installed
	- Basic SQL knowledge

	Step 1: Clone the Repository
```bash
git clone <your-repo-url>
cd dbt_mini_project
```

	Step 2: Set Up Python Environment
```bash
Create virtual environment
python -m venv venv

 Activate virtual environment
 On macOS/Linux:
source venv/bin/activate
 On Windows:
venv\Scripts\activate
```

	Step 3: Install Dependencies
```bash
pip install -r requirements.txt
```

	Step 4: Download Data Files
Download the CSV files from the provided Google Drive links and place them in the `data/` folder:
	- `users.csv`
	- `orders.csv`
	- `payments.csv`

	Step 5: Load Data into DuckDB
```bash
python scripts/load_data.py
```

	Step 6: Run dbt Models
```bash
cd dbt_project

Test connection
dbt debug

Run all models
dbt run

Run tests
dbt test

Generate documentation
dbt docs generate
dbt docs serve
```

Data Transformations

 	1. Staging Layer (`models/staging/`)

Purpose: Clean and standardize raw data

 `stg_users.sql`
	- Renames columns to snake_case for consistency
	- Casts data types (user_id as integer, created_at as timestamp)
	- Adds row count validation

 `stg_orders.sql`
	- Standardizes column naming
	- Converts order_date to proper date type
	- Ensures order_id uniqueness
	- Validates foreign key relationship to users

 `stg_payments.sql`
	- Cleans payment data structure
	- Casts payment_id and order_id to integers
	- Converts amount to decimal(10,2)
	- Normalizes payment_status to lowercase

 	2. Intermediate Layer (`models/intermediate/`)

 `int_orders_with_payments.sql`
	- Joins orders with payments
	- Aggregates total payment amount per order
	- Counts number of payments per order
	- Filters for completed payments only
	- Provides order-level revenue metrics

Why this model?
	- Business logic: Only successful payments contribute to revenue
	- Reusability: Can be used by multiple downstream models
	- Single source of truth for order revenue calculations

	3. Marts Layer (`models/marts/`)

 `fct_user_revenue.sql` (Final Analytics Table)
	- Joins users with order payment data
	- Aggregates metrics per user:
  		- `total_revenue`: Sum of all completed payments
  		- `total_orders`: Count of orders
  		- `avg_order_value`: Revenue divided by orders
  		- `first_order_date`: Customer's first purchase
  		- `last_order_date`: Customer's most recent purchase
	- Includes user metadata (city, signup date)

Business Value:
	- Customer lifetime value analysis
	- Identify high-value customers
	- Customer segmentation by revenue
	- Track customer order frequency
	- Support marketing campaigns targeting by city

Data Quality Tests

 Staging Models
	- not_null tests: user_id, order_id, payment_id
	- unique tests: user_id, order_id, payment_id
	- relationships test: orders.user_id references users.user_id

 Final Model
	- not_null tests: user_id, total_revenue
	- unique test: user_id
	- custom test: total_revenue >= 0

Assumptions Made

	1. Payment Status Logic: Only payments with status = 'success' are included in revenue calculations
	2. Data Completeness: All three CSV files contain complete data without significant missing values
	3. Currency: All payment amounts are in the same currency (assumed INR based on organization location)
	4. Time Zone: All timestamps are in IST (Indian Standard Time)
	5. Business Rules:
   - One payment can be associated with one order
   - An order can have multiple payment attempts
   - Only successful payments count toward revenue
	6. Data Freshness: This is a one-time load; incremental processing not implemented


Challenges and Learnings

 What Confused/Challenged Me

	1. dbt Profile Configuration: Initially struggled with understanding the difference between `dbt_project.yml` and `profiles.yml`. Learned that `profiles.yml` contains database connection details and should be in `~/.dbt/` or project root.

	2. DuckDB Specifics: Had to learn DuckDB's SQL dialect differences from PostgreSQL, especially around:
   - `read_csv_auto()` function for loading CSVs
   - Type casting syntax
   - Aggregation function availability

	3. Ref Function: Understanding when to use `{{ ref('model_name') }}` vs direct table references took some trial and error.

	4. Test Configuration: Initially placed tests in wrong YAML files. Learned the convention of having `schema.yml` in each model folder.

	5. Data Loading: Deciding between dbt seeds vs custom Python script. Chose Python script for better control over DuckDB-specific loading.

What Worked Well

	1. Documentation: The dbt docs site is excellent and well-structured
	2. Error Messages: dbt provides clear, actionable error messages
	3. Modularity: The staging → intermediate → marts pattern made logical sense
	4. Testing: Built-in tests are straightforward to implement

Future Improvements

Given more time, I would:

	1. Incremental Models: Implement incremental processing for large-scale data
   ```sql
   {{ config(materialized='incremental', unique_key='user_id') }}
   ```

	2. Advanced Tests:
   - Custom data quality tests (e.g., payment amount ranges)
   - Freshness checks
   - Referential integrity across all tables

	3. Additional Analytics Models:
   - Daily revenue trends (`fct_daily_revenue`)
   - City-level performance (`fct_city_metrics`)
   - Cohort analysis by signup month
   - Customer churn prediction features

	4. Macros: Create reusable SQL macros for common transformations
   - Date formatting
   - Revenue calculations
   - Null handling patterns

	5. Data Lineage: Add more detailed documentation in schema.yml files
   - Column descriptions for all fields
   - Business logic explanations
   - Data source details

	6. CI/CD Pipeline:
   - GitHub Actions for automated testing
   - Pre-commit hooks for SQL linting
   - Automated documentation deployment

	7. Performance Optimization:
   - Add indexes on frequently joined columns
   - Partition large tables by date
   - Benchmark query performance

	8. Error Handling:
   - Add data validation macros
   - Implement graceful failure handling
   - Create data quality dashboards

Time Spent

Total Time: ~7 hours

Breakdown:
	- Environment setup and research: 1.5 hours
	- Understanding dbt concepts: 1 hour
	- Data exploration and modeling: 2 hours
	- Writing SQL models: 1.5 hours
	- Testing and debugging: 0.5 hours
	- Documentation: 0.5 hours

Project Structure

```
dbt_mini_project/
├── README.md                           This file
├── requirements.txt                    Python dependencies
├── setup.sh                           Automated setup script
├── .gitignore                         Git ignore patterns
├── data/                              CSV data files (user-provided)
│   ├── users.csv
│   ├── orders.csv
│   └── payments.csv
├── scripts/
│   └── load_data.py                   Script to load CSVs into DuckDB
└── dbt_project/
    ├── dbt_project.yml                dbt project configuration
    ├── profiles.yml                   Database connection config
    ├── analytics.duckdb               DuckDB database (generated)
    └── models/
        ├── staging/                   Staging layer
        │   ├── stg_users.sql
        │   ├── stg_orders.sql
        │   ├── stg_payments.sql
        │   └── schema.yml
        ├── intermediate/              Intermediate layer
        │   ├── int_orders_with_payments.sql
        │   └── schema.yml
        └── marts/                     Analytics layer
            ├── fct_user_revenue.sql
            └── schema.yml
```

Technology Stack

	- Python 3.8+: Environment and scripting
	- dbt-core 1.7+: Data transformation framework
	- dbt-duckdb: DuckDB adapter for dbt
	- DuckDB: Embedded analytical database
	- SQL: Data modeling language

Resources Used

	1. [dbt Documentation](https://docs.getdbt.com/)
	2. [DuckDB Documentation](https://duckdb.org/docs/)
	3. [dbt Best Practices](https://docs.getdbt.com/guides/best-practices)
	4. [Analytics Engineering Guide](https://www.getdbt.com/analytics-engineering/)

Submission Details

	- Repository: https://github.com/salmansk858/dbt-analytics-assignment
	- Documentation: Available via `dbt docs serve`
	- Tests: All tests passing (`dbt test`)
	- Models: 7 total (3 staging, 1 intermediate, 1 marts, 2 documentation)

Contact

For any questions about this implementation:
	- Name: Mohammad Salman Aziz
	- Email: salman.sk858@gmail.com

<img width="1418" height="679" alt="Screenshot 2026-02-26 at 12 52 38 AM" src="https://github.com/user-attachments/assets/3f35ffce-4bf0-4f87-9a01-907f165f9be2" />
<img width="1425" height="676" alt="Screenshot 2026-02-26 at 12 52 20 AM" src="https://github.com/user-attachments/assets/6180ec3c-9ef2-4d69-af33-039aa6756cba" />
<img width="1416" height="676" alt="Screenshot 2026-02-26 at 12 52 07 AM" src="https://github.com/user-attachments/assets/0b78c98b-84e9-4e6f-9f5e-f9887eb8a8e4" />
<img width="1419" height="675" alt="Screenshot 2026-02-26 at 12 51 53 AM" src="https://github.com/user-attachments/assets/e45dfe58-6e6e-4b07-ab53-a1d5075061e5" />
<img width="1418" height="674" alt="Screenshot 2026-02-26 at 12 51 30 AM" src="https://github.com/user-attachments/assets/2d59b4c6-1ff0-4756-ae91-230432dcee88" /><img width="639" height="287" alt="Screenshot 2026-02-27 at 1 33 23 AM" src="https://github.com/user-attachments/assets/aafa9b06-983e-48ea-8929-79eef77c953a" />
<img width="745" height="564" alt="Screenshot 2026-02-27 at 1 32 55 AM" src="https://github.com/user-attachments/assets/ed4f427e-339a-4c39-a29c-8d51330fe712" />

