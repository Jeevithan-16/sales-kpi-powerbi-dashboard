-- Reporting views used by the Power BI dashboard
USE sales_tracking;

CREATE OR REPLACE VIEW vw_fact_sales AS
SELECT od.order_detail_id, o.order_id, o.order_date, o.customer_id, o.employee_id, od.product_id,
       od.quantity, od.unit_price, od.quantity * od.unit_price AS revenue
FROM orders o JOIN order_details od ON od.order_id = o.order_id;

CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(order_total) AS revenue,
       COUNT(*) AS orders, ROUND(SUM(order_total) / COUNT(*), 2) AS avg_order_value
FROM orders GROUP BY DATE_FORMAT(order_date, '%Y-%m');

CREATE OR REPLACE VIEW vw_product_sales AS
SELECT p.product_id, p.product_name, c.category_name, SUM(od.quantity) AS units,
       SUM(od.quantity * od.unit_price) AS revenue,
       RANK() OVER (ORDER BY SUM(od.quantity * od.unit_price) DESC) AS revenue_rank
FROM order_details od JOIN products p ON p.product_id = od.product_id
JOIN categories c ON c.category_id = p.category_id
GROUP BY p.product_id, p.product_name, c.category_name;

CREATE OR REPLACE VIEW vw_employee_sales AS
WITH monthly AS (
  SELECT employee_id, DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(order_total) AS revenue
  FROM orders GROUP BY employee_id, DATE_FORMAT(order_date, '%Y-%m'))
SELECT e.employee_name, d.department_name, m.month, m.revenue, e.monthly_target,
       ROUND(m.revenue / e.monthly_target, 3) AS achievement
FROM monthly m JOIN employees e ON e.employee_id = m.employee_id
JOIN departments d ON d.department_id = e.department_id;

CREATE OR REPLACE VIEW vw_customer_summary AS
SELECT c.customer_id, c.customer_name, c.city, c.segment, COUNT(o.order_id) AS orders,
       SUM(o.order_total) AS total_spend, MIN(o.order_date) AS first_order, MAX(o.order_date) AS last_order
FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.city, c.segment;

CREATE OR REPLACE VIEW vw_shipments AS
SELECT s.order_id, s.ship_date, s.delivery_date, s.status,
       DATEDIFF(s.delivery_date, s.ship_date) AS delivery_days,
       CASE WHEN DATEDIFF(s.delivery_date, s.ship_date) > 7 THEN 1 ELSE 0 END AS is_late
FROM shipments s;

CREATE OR REPLACE VIEW vw_payments AS
SELECT p.order_id, p.payment_mode, p.payment_date, o.order_date,
       DATEDIFF(p.payment_date, o.order_date) AS days_to_pay
FROM payments p JOIN orders o ON o.order_id = p.order_id;
