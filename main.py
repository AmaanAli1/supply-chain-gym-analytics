import sqlite3
import pandas as pd
from tabulate import tabulate
from colorama import Fore, Style
from pathlib import Path

# Connect to local SQLite database
conn = sqlite3.connect("db/gym.db")

# Function to run SQL and return DataFrame
def run_query(sql):
    return pd.read_sql_query(sql, conn)

# Styles print function for KPIs
def display_kpi(title, df):
    print(f"\n{Fore.CYAN}{'=' * 60}")
    print(f"{Fore.YELLOW}{title.upper()}")
    print(f"{Fore.CYAN}{'=' * 60}{Style.RESET_ALL}")

    if df.empty:
        print(f"{Fore.RED}No data available.{Style.RESET_ALL}")
    else:
        print(tabulate(df, headers='keys', tablefmt='psql', showindex=False))
    print("\n")

# --- KPI 1: Low stock / reorder alerts ---
low_stock_query = """
SELECT 
    p.sku, 
    p.product_name, 
    i.on_hand_qty, 
    i.reorder_point, 
    p.safety_stock, 
    CASE 
        WHEN i.on_hand_qty <= i.reorder_point 
             OR i.on_hand_qty <= p.safety_stock
        THEN 'REORDER NEEDED'
        ELSE 'OK'
    END AS stock_status
FROM inventory i
JOIN products p ON p.product_id = i.product_id
ORDER BY i.on_hand_qty ASC
"""

# --- KPI 2: Supplier On-Time Delivery % ---
on_time_query = """
SELECT
    s.supplier_name, 
    COUNT(po.po_id) AS total_orders, 
    SUM(
        CASE 
            WHEN po.received_date IS NOT NULL
            AND po.expected_date IS NOT NULL
            AND po.received_date <= po.expected_date
            THEN 1 ELSE 0
        END
    ) AS on_time_orders,
    ROUND(
        100.0 * SUM(
            CASE 
                WHEN po.received_date IS NOT NULL
                AND po.expected_date IS NOT NULL
                AND po.received_date <= po.expected_date
                THEN 1 ELSE 0
            END
        ) / COUNT(po.po_id), 2
    ) AS on_time_pct
FROM suppliers s
LEFT JOIN purchase_orders po ON s.supplier_id = po.supplier_id
GROUP BY s.supplier_id
ORDER BY on_time_pct DESC
"""

# --- KPI 3: Fulfillment Rate per Gym Order ---
fulfillment_query = """
SELECT 
    so.so_id, 
    so.customer_name, 
    ROUND(
        100.0 * SUM(soi.qty_shipped) / SUM(soi.qty_ordered), 
        2
    ) AS fulfillment_pct, 
    so.status
FROM sales_orders so
JOIN sales_order_items soi ON so.so_id = soi.so_id
GROUP BY so.so_id, so.customer_name
ORDER BY fulfillment_pct ASC
"""

# Run and display results
display_kpi("\n 📦 LOW STOCK ALERTS:", run_query(low_stock_query))

display_kpi("\n 🚚 SUPPLIER ON-TIME PERFORMANCE:", run_query(on_time_query))

display_kpi("\n 🏋️‍♂️ ORDER FULFILLMENT RATES:", run_query(fulfillment_query))

# --- Export all KPI results to Excel ---
output_dir = Path("outputs")
output_dir.mkdir(exist_ok=True)

excel_path = output_dir / "supply_chain_kpis.xlsx"

low_df = run_query(low_stock_query)
ontime_df = run_query(on_time_query)
fulfill_df = run_query(fulfillment_query)

with pd.ExcelWriter(excel_path, engine="openpyxl", mode="w") as writer:
    low_df.to_excel(writer, sheet_name="Low_Stock_Alerts", index=False)
    ontime_df.to_excel(writer, sheet_name="Supplier_OnTime", index=False)
    fulfill_df.to_excel(writer, sheet_name="Order_Fulfillment", index=False)

print(f"{Fore.GREEN}✅ Excel export complete: {excel_path}{Style.RESET_ALL}")

# Close the connection
conn.close()