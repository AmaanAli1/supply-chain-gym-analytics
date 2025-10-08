24x7 Fitness Supply Chain & Inventory Analytics

Personal Project by Amaan Ali

Overview

This project simulates a supply chain and inventory management system for a fictional gym franchise — 24x7 Fitness.
It was built to showcase full-stack data analytics skills using SQL, Python, and Power BI, covering the entire data workflow:
from database design → analysis → dashboard visualization.

Tech Stack

Database: SQLite (lightweight local relational DB)

Backend Analytics: Python (sqlite3, pandas)

Visualization: Power BI & Excel

Formatting / Output: tabulate, colorama

File Output: openpyxl (for Excel export)

Project Structure
supply-chain-gym-analytics/
│
├── db/
│   └── gym.db                # SQLite database (fully populated)
│
├── outputs/
│   └── supply_chain_kpis.xlsx # Excel export of KPI results
│
├── sql/
│   └── 24x7_Fitness_Session.sql # All DDL/DML + KPI queries
│
├── main.py                   # Python analytics pipeline
├── notes.txt                 # Project planning notes / KPI definitions
├── README.md                 # (this file)
└── requirements.txt          # Python dependencies

Key Features
Category	Description
SQL Data Model	Designed normalized schema with tables for products, suppliers, purchase_orders, inventory, and sales_orders.
KPI Analytics	Built SQL and Python queries to calculate:
• Low-stock & reorder alerts
• Supplier on-time delivery %
• Order fulfillment rate per branch
Python Automation	Fetches KPIs from SQLite → formats terminal output beautifully (using tabulate + colorama).
Excel Export	Automatically exports KPI results to outputs/supply_chain_kpis.xlsx for use in Excel or Power BI.
Power BI Dashboard	Interactive visuals for stock health, supplier reliability, and order fulfillment.

Example Output (Python Terminal)
============================================================
📦 LOW STOCK ALERTS
============================================================
+----------+------------------------+---------------+----------------+---------------+------------------+
| sku      | product_name           | on_hand_qty   | reorder_point  | safety_stock  | stock_status     |
|----------+------------------------+---------------+----------------+---------------+------------------|
| SKU-3001 | Protein Powder 5lb     | 8             | 5              | 10            | REORDER NEEDED   |
| SKU-2002 | Yoga Mat               | 10            | 10             | 15            | REORDER NEEDED   |
+----------+------------------------+---------------+----------------+---------------+------------------+

Power BI Dashboard Pages

Inventory Health Overview

Low stock table & on-hand vs safety stock bar chart

Supplier Performance

On-time delivery % by supplier

Average supplier reliability KPI card

Order Fulfillment Dashboard

Fulfillment % gauge per gym branch

How to Run the Project

1. Clone this repository
git clone https://github.com/yourusername/supply-chain-gym-analytics.git
cd supply-chain-gym-analytics

2. Install dependencies
pip install -r requirements.txt

3. Run analytics in Python
python main.py

4. Open KPI results in Excel or Power BI

Excel: outputs/supply_chain_kpis.xlsx

Power BI: Get Data → Excel → Load all sheets

About

Author: Amaan Ali
Focus: SQL · Python · Data Analytics · Power BI
Goal: Demonstrate end-to-end analytics pipeline and KPI dashboard design for supply chain optimization.