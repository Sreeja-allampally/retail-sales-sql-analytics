# Retail Sales Database Design & SQL Analytics

## Project Overview
An end-to-end database management and business analytics project developed to analyze retail transactions, customer purchasing behavior, product performance, and departmental sales.

Originally developed using Oracle SQL and Microsoft Access, the project was subsequently migrated to SQLite for accessibility and reproducibility.

## Tools & Technologies
- SQLite
- Oracle SQL
- Microsoft Access
- Microsoft Excel
- DB Browser for SQLite

## Technical Skills
- Relational database design
- Database normalization (1NF, 2NF, 3NF)
- Primary and foreign keys
- Data manipulation and validation
- Multi-table joins and subqueries
- Common Table Expressions (CTEs)
- Window functions
- Revenue and performance analysis

## Database Architecture

The database consists of eight interconnected tables that manage customers, orders, products, departments, sales representatives, and commissions.

### Relational Schema
![Relational Schema](diagrams/relational_schema.png)

### Entity Relationship Diagram
![ERD](diagrams/entity_relationship_diagram.png)

The diagrams represent the original Microsoft Access design, which was adapted for SQLite.

## Business Performance Summary

| Metric | Value |
|---|---:|
| Total Revenue | $2,452.30 |
| Total Orders | 12 |
| Units Sold | 853 |
| Average Order Value | $204.36 |

## Key Findings

- Miscellaneous products generated 48.28% of total revenue.
- Corporate Sales was the highest-revenue department, generating $1,500.
- 3M Duct Tape was the highest-revenue product, generating $1,053.50.
- Customer B200 generated $1,025 across two orders.
- January 26 recorded the highest daily revenue at $1,457.50.

## Analytical Results

| Analysis | Results |
|---|---|
| Sales Summary | [View](results/sales_summary.csv) |
| Product Performance | [View](results/product_performance.csv) |
| Customer Rankings | [View](results/customer_rankings.csv) |
| Department Performance | [View](results/department_performance.csv) |
| Sales Representative Rankings | [View](results/sales_rep_rankings.csv) |
| Category Revenue | [View](results/category_revenue.csv) |
| Daily Revenue | [View](results/daily_revenue.csv) |

## Business Recommendations

- Monitor revenue concentration across products and customers.
- Evaluate inventory availability for high-demand products.
- Investigate opportunities to improve web sales performance.
- Use revenue and order metrics to support departmental performance reviews.

## How to Run

1. Download DB Browser for SQLite.
2. Create a new, empty SQLite database.
3. Execute database_setup.sql.
4. Execute sales_analysis.sql once.
5. Explore individual analytical queries and exported results.

## Dataset & Limitations

This project uses a small academic retail transaction dataset covering January 24–29, 2022. Its primary purpose is to demonstrate database design and SQL capabilities rather than establish general retail market trends.

Commission estimates are based on current assigned rates.

## Author
NagaSreeja Allampally

