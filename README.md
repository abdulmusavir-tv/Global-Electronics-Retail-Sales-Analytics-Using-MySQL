# Global Electronics Retail Sales Analytics Using MySQL

## Project Overview

This project analyzes sales data for a fictional global electronics retailer using MySQL. It explores sales performance, product demand, customer purchasing patterns, store activity, and delivery performance.

The project demonstrates database creation, data cleaning, relational database design, SQL querying, and business analysis.

## Business Objectives

- Identify top selling products and brands.
- Analyze monthly and yearly sales trends.
- Compare online and physical store performance.
- Evaluate estimated revenue and gross profit.
- Analyze sales across countries.
- Examine delivery times and customer spending.

## Dataset

The dataset comes from [Maven Analytics – Global Electronics Retailer](https://mavenanalytics.io/data-playground/global-electronics-retailer).

The data represents a fictional electronics retailer and contains sales records from 2016 to 2021.

## Database Structure

The database contains five main tables.

| Table | Description |
|---|---|
| `customers` | Customer profiles and location details |
| `products` | Product names, brands, categories, costs and prices |
| `stores` | Store locations and store information |
| `sales` | Orders, quantities, dates and customer references |
| `exchange_rates` | Currency exchange rates by date |

## Entity Relationship Diagram

The ER diagram illustrates the relationships between the database tables.

![Entity Relationship Diagram](er_diagram.png)

## SQL Concepts Used

- Database and table creation
- Primary and foreign keys
- Data types and constraints
- Data cleaning
- INNER JOIN and LEFT JOIN
- GROUP BY and ORDER BY
- CASE statements
- Common table expressions
- Window functions
- Aggregate functions

## Business Analysis

The project includes 15 SQL queries covering

1. Total orders
2. Total units sold
3. Estimated revenue
4. Best selling categories
5. Monthly revenue trends
6. Top selling products
7. Revenue by brand
8. Online and physical store orders
9. Revenue by country
10. Delivery performance
11. Estimated gross profit by category
12. Order value classification
13. Top customers by estimated spending
14. Annual revenue growth
15. Most profitable products

## Tools Used

- MySQL
- MySQL Workbench
- CSV datasets
- GitHub

## Repository Structure

```text
Global-Electronics-Retail-Analytics/
│
├── README.md
├── schema.sql
├── queries.sql
├── er_diagram.png
│
└── data/
    ├── Customers.csv
    ├── Products.csv
    ├── Stores.csv
    ├── Sales.csv
    ├── Exchange_Rates.csv
    └── Data_Dictionary.csv
```

## How to Run the Project

1. Download or clone this repository.
2. Open MySQL Workbench.
3. Create the database using `schema.sql`.
4. Import the CSV files into the corresponding tables.
5. Run the queries in `queries.sql`.
6. Review the results and ER diagram.

## Data Quality and Limitations

- Revenue and gross profit are estimated using product catalog prices.
- Some delivery dates are missing.
- Some customer profiles may contain only customer IDs.
- The dataset represents a fictional business.
- The 2021 records cover a partial year.

## Key Learnings

Through this project, I developed practical skills in

- Designing relational databases
- Cleaning and importing CSV files
- Connecting tables through foreign keys
- Writing SQL queries for business questions
- Interpreting sales and profitability metrics
- Creating ER diagrams using MySQL Workbench

## Author

**Abdul Musavir**

Data Analytics Student

## Acknowledgment

Thanks to [Maven Analytics](https://mavenanalytics.io/) for providing the dataset for learning and analysis.
