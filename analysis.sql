-- =========================================================================
-- PROJECT 1: E-Commerce Customer & Revenue Analytics
-- Sprint 1B: Advanced SQL Analysis
-- Database: olist_ecommerce
-- =========================================================================

USE olist_ecommerce;

-- =========================================================================
-- SECTION 1: REVENUE ANALYSIS
-- =========================================================================

-- Q1: Monthly revenue trend with Month-over-Month (MoM) growth rate
-- Concept: Using LAG() window function to access data from the previous row.
SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    ROUND(SUM(p.payment_value), 2) AS total_revenue,
    ROUND(LAG(SUM(p.payment_value), 1) OVER (ORDER BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')), 2) AS prev_month_revenue,
    ROUND(
        (SUM(p.payment_value) - LAG(SUM(p.payment_value), 1) OVER (ORDER BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'))) 
        / LAG(SUM(p.payment_value), 1) OVER (ORDER BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')) * 100, 2
    ) AS mom_growth_percentage
FROM orders o
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month;
-- Interpretation: Tracks top-line revenue growth month-over-month to identify seasonal business spikes.


-- Q2: Top 10 product categories by revenue with cumulative percentage
-- Concept: Using running total (SUM OVER) to calculate cumulative market share.
WITH category_revenue AS (
    SELECT 
        COALESCE(pr.product_category_name, 'Unknown') AS category,
        SUM(pay.payment_value) AS revenue
    FROM orders o
    JOIN order_items i ON o.order_id = i.order_id
    JOIN products pr ON i.product_id = pr.product_id
    JOIN order_payments pay ON o.order_id = pay.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY category
),
ranked_categories AS (
    SELECT 
        category,
        revenue,
        SUM(revenue) OVER (ORDER BY revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,
        SUM(revenue) OVER () AS total_store_revenue
    FROM category_revenue
)
SELECT 
    category,
    ROUND(revenue, 2) AS category_revenue,
    ROUND((revenue / total_store_revenue) * 100, 2) AS revenue_share_pct,
    ROUND((running_total / total_store_revenue) * 100, 2) AS cumulative_share_pct
FROM ranked_categories
ORDER BY revenue DESC
LIMIT 10;
-- Interpretation: Identifies the top categories driving the majority of store revenue (Pareto principle check).


-- Q3: Average Order Value (AOV) trend over time
SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_revenue,
    ROUND(SUM(p.payment_value) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders o
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month;
-- Interpretation: Measures customer spending power per transaction over time.


-- Q4: Revenue ranking by customer state
-- Concept: Using DENSE_RANK() to assign a ranking order without gaps.
WITH state_revenue AS (
    SELECT 
        c.customer_state,
        SUM(p.payment_value) as state_revenue
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_payments p ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state
)
SELECT 
    customer_state,
    ROUND(state_revenue, 2) AS total_revenue,
    DENSE_RANK() OVER (ORDER BY state_revenue DESC) as revenue_rank
FROM state_revenue;
-- Interpretation: Highlights key geographic markets driving maximum platform revenue.


-- =========================================================================
-- SECTION 2: CUSTOMER & ORDER ANALYSIS
-- =========================================================================

-- Q5: Customer cohort tracking by first purchase month
-- Concept: Using CTEs to find each customer's acquisition month.
WITH customer_first_purchase AS (
    SELECT 
        c.customer_unique_id,
        MIN(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')) AS cohort_month
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT 
    cohort_month,
    COUNT(customer_unique_id) AS new_customers_acquired
FROM customer_first_purchase
GROUP BY cohort_month
ORDER BY cohort_month;
-- Interpretation: Tracks customer acquisition volume over time to measure platform expansion.


-- Q6: Repeat vs. One-time buyer breakdown
WITH customer_order_counts AS (
    SELECT 
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT 
    CASE 
        WHEN total_orders = 1 THEN 'One-Time Buyer'
        ELSE 'Repeat Buyer'
    END AS buyer_type,
    COUNT(customer_unique_id) AS customer_count,
    ROUND(COUNT(customer_unique_id) * 100.0 / SUM(COUNT(customer_unique_id)) OVER (), 2) AS percentage
FROM customer_order_counts
GROUP BY buyer_type;
-- Interpretation: Measures customer loyalty and retention capacity (e-commerce apps usually face high one-time buyer rates).


-- Q7: Customer Lifetime Value (CLV) approximation
SELECT 
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS frequency,
    ROUND(SUM(p.payment_value), 2) AS monetary_value,
    ROUND(AVG(p.payment_value), 2) AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY monetary_value DESC
LIMIT 10;
-- Interpretation: Identifies high-value VIP customers contributing maximum lifetime revenue.


-- Q8: SQL-based RFM Scoring (Recency, Frequency, Monetary)
-- Concept: Using NTILE(5) to break customers into 5 equal buckets (scores 1 to 5).
WITH customer_rfm_raw AS (
    SELECT 
        c.customer_unique_id,
        DATEDIFF((SELECT MAX(order_purchase_timestamp) FROM orders), MAX(o.order_purchase_timestamp)) AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(p.payment_value) AS monetary
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_payments p ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
customer_rfm_scored AS (
    SELECT 
        customer_unique_id,
        NTILE(5) OVER (ORDER BY recency DESC) AS r_score, -- Lower recency is better, handled via DESC or ASC logic based on business preference
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_rfm_raw
)
SELECT 
    customer_unique_id,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) AS total_rfm_score
FROM customer_rfm_scored
ORDER BY total_rfm_score DESC
LIMIT 10;
-- Interpretation: Segments customers quantitatively for targeted marketing and retention campaigns.


-- Q9: Average delivery time vs. estimated delivery time by state
SELECT 
    c.customer_state,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 1) AS avg_actual_delivery_days,
    ROUND(AVG(DATEDIFF(o.order_estimated_delivery_date, o.order_purchase_timestamp)), 1) AS avg_estimated_delivery_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_actual_delivery_days DESC;
-- Interpretation: Evaluates logistical fulfillment efficiency across various states.


-- Q10: Late delivery rate percentage by state
SELECT 
    c.customer_state,
    COUNT(o.order_id) AS total_delivered_orders,
    SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
    ROUND(
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(o.order_id), 
        2
    ) AS late_delivery_percentage
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_delivery_percentage DESC;
-- Interpretation: Measures logistical bottlenecks causing delayed customer shipments.


-- Q11: Order status conversion funnel
SELECT 
    order_status,
    COUNT(order_id) AS order_count,
    ROUND(COUNT(order_id) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS percentage_of_total
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;
-- Interpretation: Summarizes end-to-end pipeline health from creation to final delivery.


-- =========================================================================
-- SECTION 3: SELLER & ADVANCED INTERVIEW QUERIES
-- =========================================================================

-- Q12: Top sellers by revenue with total item volume
SELECT 
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(i.order_id) AS total_items_sold,
    ROUND(SUM(pay.payment_value), 2) AS total_revenue
FROM sellers s
JOIN order_items i ON s.seller_id = i.seller_id
JOIN order_payments pay ON i.order_id = pay.order_id
JOIN orders o ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;
-- Interpretation: Identifies key high-performing merchant partners on the marketplace.


-- Q13: Rolling 3-month average revenue trend
-- Concept: Using window frames (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        SUM(p.payment_value) AS revenue
    FROM orders o
    JOIN order_payments p ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY order_month
)
SELECT 
    order_month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(
        AVG(revenue) OVER (ORDER BY order_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 
        2
    ) AS rolling_3m_avg_revenue
FROM monthly_revenue
ORDER BY order_month;
-- Interpretation: Smooths out short-term fluctuations to show baseline structural business growth.


-- Q14: Year-over-Year (YoY) revenue comparison
SELECT 
    MONTH(o.order_purchase_timestamp) AS order_month_num,
    SUM(CASE WHEN YEAR(o.order_purchase_timestamp) = 2017 THEN p.payment_value ELSE 0 END) AS revenue_2017,
    SUM(CASE WHEN YEAR(o.order_purchase_timestamp) = 2018 THEN p.payment_value ELSE 0 END) AS revenue_2018
FROM orders o
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY order_month_num
ORDER BY order_month_num;
-- Interpretation: Compares matching calendar periods across different years to isolate true business scaling.


-- Q15: Market Basket Analysis — Most commonly co-purchased category pairs in orders
SELECT 
    p1.product_category_name AS category_a,
    p2.product_category_name AS category_b,
    COUNT(DISTINCT i1.order_id) AS co_purchase_count
FROM order_items i1
JOIN products prod1 ON i1.product_id = prod1.product_id
JOIN product_category_name_translation p1 ON prod1.product_category_name = p1.product_category_name
JOIN order_items i2 ON i1.order_id = i2.order_id AND i1.product_id < i2.product_id
JOIN products prod2 ON i2.product_id = prod2.product_id
JOIN product_category_name_translation p2 ON prod2.product_category_name = p2.product_category_name
GROUP BY category_a, category_b
ORDER BY co_purchase_count DESC
LIMIT 10;
-- Interpretation: Uncovers product bundling opportunities and cross-selling synergies.