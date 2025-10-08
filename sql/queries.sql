-- 24x7 Fitness Supply Chain Project
-- Amaan Ali

-- Drop if exists (safe re-run)
DROP TABLE IF EXISTS products;

-- Create table for products (equipment and consumables)
CREATE TABLE IF NOT EXISTS products (
    product_id INTEGER PRIMARY KEY AUTOINCREMENT, 
    sku TEXT NOT NULL UNIQUE, 
    product_name TEXT NOT NULL, 
    category TEXT, 
    safety_stock INTEGER DEFAULT 0, 
    unit_of_measure TEXT
);

INSERT INTO products (sku, product_name, category, safety_stock, unit_of_measure)
VALUES 
('SKU-1001', 'Sanitizer Bottle 1L', 'Consumable', 50, 'bottle'), 
('SKU-1002', 'Paper Towel Roll', 'Consumable', 30, 'roll'), 
('SKU-2001', 'Resistance Band', 'Equipment', 20, 'unit'), 
('SKU-2002', 'Yoga Mat', 'Equipment', 15, 'unit'), 
('SKU-3001', 'Protein Powder 5lb', 'Retail', 10, 'container');

-- View result
SELECT * FROM products;

-- Drop if exists (safe re-run)
DROP TABLE IF EXISTS suppliers;

-- Table for suppliers (who we buy from)
CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id INTEGER PRIMARY KEY AUTOINCREMENT, 
    supplier_name TEXT NOT NULL, 
    contact_email TEXT, 
    lead_time_days INTEGER DEFAULT 7, 
    reliability_pct REAL DEFAULT 95.0
);

INSERT INTO suppliers (supplier_name, contact_email, lead_time_days, reliability_pct)
VALUES 
('IronEdge Equipment Co.', 'sales@ironedge.com', 10, 96.5), 
('PureClean Supplies Ltd.', 'orders@pureclean.ca', 7, 92.0), 
('FitEssentials Distribution', 'info@fitnessessentials.ca', 14, 89.5);

-- View result
SELECT * FROM suppliers

-- Drop if exists (safe re-run)
DROP TABLE IF EXISTS purchase_orders;

-- Create purchase orders
CREATE TABLE IF NOT EXISTS purchase_orders (
    po_id INTEGER PRIMARY KEY AUTOINCREMENT, 
    supplier_id INTEGER NOT NULL, 
    order_date TEXT NOT NULL, 
    expected_date TEXT, 
    received_date TEXT, 
    status TEXT DEFAULT 'PLACED', 
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- Insert a few sample purchase orders
INSERT INTO purchase_orders (supplier_id, order_date, expected_date, received_date, status)
VALUES 
(1, '2025-09-20', '2025-09-28', '2025-09-27', 'RECEIVED'), 
(2, '2025-09-25', '2025-10-05', NULL, 'PLACED'), 
(3, '2025-09-15', '2025-09-25', '2025-09-24', 'RECEIVED');

-- View result
SELECT * FROM purchase_orders;

-- Drop old version if exists (safe re-run)
DROP TABLE IF EXISTS purchase_order_items;

-- Create table for purchase order line items
CREATE TABLE IF NOT EXISTS purchase_order_items (
    poi_id INTEGER PRIMARY KEY AUTOINCREMENT, 
    po_id INTEGER NOT NULL, 
    product_id INTEGER NOT NULL, 
    qty_ordered INTEGER NOT NULL, 
    qty_received INTEGER DEFAULT 0, 
    unit_cost REAL NOT NULL, 
    FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id), 
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Add sample data
INSERT INTO purchase_order_items (po_id, product_id, qty_ordered, qty_received, unit_cost)
VALUES 
(1, 1, 100, 100, 5.00),   -- Sanitizer Bottle order
(1, 2, 50, 50, 3.00),     -- Paper Towel Roll order
(2, 3, 40, 0, 8.00),      -- Resistance Band order, not yet received
(3, 4, 20, 20, 10.00);    -- Yoga Mat order

-- View result
SELECT * FROM purchase_order_items;

-- Drop old version if exists (safe re-run)
DROP TABLE IF EXISTS inventory;

-- Create inventory table
CREATE TABLE IF NOT EXISTS inventory (
    product_id INTEGER PRIMARY KEY, 
    on_hand_qty INTEGER DEFAULT 0, 
    reorder_point INTEGER DEFAULT 0, 
    last_updated TEXT DEFAULT CURRENT_TIMESTAMP, 
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Seed with starting quantities
INSERT INTO inventory (product_id, on_hand_qty, reorder_point)
VALUES 
(1, 120, 60),  -- Sanitzer Bottles
(2, 40, 30),   -- Paper Towels
(3, 25, 15),   -- Resistance Bands
(4, 10, 10),   -- Yoga Mats
(5, 8, 5);     -- Protein Powder

-- View result
SELECT * FROM inventory;

-- Drop old version if exists (safe re-run)
DROP TABLE IF EXISTS sales_orders;

-- Create sales order table
CREATE TABLE IF NOT EXISTS sales_orders (
    so_id INTEGER PRIMARY KEY AUTOINCREMENT, 
    customer_name TEXT NOT NULL, 
    location TEXT, 
    order_date TEXT NOT NULL, 
    ship_date TEXT, 
    status TEXT DEFAULT 'OPEN'
);

-- Insert sample sales order from different gym branches
INSERT INTO sales_orders (customer_name, location, order_date, ship_date, status)
VALUES 
('24X7 Fitness - Downtown', 'Toronto', '2025-09-25', '2025-09-26', 'SHIPPED'), 
('24x7 Fitness - North York', 'Toronto', '2025-09-28', NULL, 'OPEN'), 
('24x7 Fitness - Ottawa', 'Ottawa', '2025-09-20', '2025-09-22', 'SHIPPED');

-- View result
SELECT * FROM sales_orders;

-- Drop old version if exists (safe re-run)
DROP TABLE IF EXISTS sales_order_items;

-- Create table for line items in each sales order
CREATE TABLE IF NOT EXISTS sales_order_items (
    soi_id INTEGER PRIMARY KEY AUTOINCREMENT, 
    so_id INTEGER NOT NULL, 
    product_id INTEGER NOT NULL, 
    qty_ordered INTEGER NOT NULL, 
    qty_shipped INTEGER DEFAULT 0, 
    unit_price REAL NOT NULL, 
    FOREIGN KEY (so_id) REFERENCES sales_orders(so_id), 
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Insert sample line items
INSERT INTO sales_order_items (so_id, product_id, qty_ordered, qty_shipped, unit_price)
VALUES 
(1, 1, 20, 20, 9.99), 
(1, 2, 10, 10, 14.50), 
(2, 4, 15, 0, 22.00), 
(3, 3, 10, 10, 19.99);

-- View result
SELECT * FROM sales_order_items;

-- Products below reorder point or safety stock
SELECT 
    p.sku, 
    p.product_name, 
    i.on_hand_qty, 
    i.reorder_point, 
    p.safety_stock, 
    CASE 
        WHEN i.on_hand_qty <= i.reorder_point OR i.on_hand_qty <= p.safety_stock
        THEN 'REORDER NEEDED'
        ELSE 'OK'
    END AS stock_status
FROM inventory i 
JOIN products p ON p.product_id = i.product_id
ORDER BY i.on_hand_qty ASC;

-- On-time delivery rate by supplier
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
ORDER BY on_time_pct DESC;

-- % of items sucessfully shipped per customer  order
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
ORDER BY fulfillment_pct ASC;

-- Inventory value (financial metric)
SELECT 
    p.product_name, 
    i.on_hand_qty, 
    poi.unit_cost, 
    (i.on_hand_qty * poi.unit_cost) AS total_value
FROM inventory i 
JOIN products p ON p.product_id = i.product_id
LEFT JOIN purchase_order_items poi ON poi.product_id = p.product_id
GROUP BY p.product_id;

-- Add some shipped items to sales_order_items
INSERT INTO sales_order_items (so_id, product_id, qty_ordered, qty_shipped, unit_price)
VALUES 
(1, 1, 20, 20, 9.99), 
(1, 2, 10, 10, 14.50), 
(2, 4, 15, 5, 22.00), 
(3, 3, 10, 0, 19.99);

-- View result
SELECT * FROM sales_order_items;