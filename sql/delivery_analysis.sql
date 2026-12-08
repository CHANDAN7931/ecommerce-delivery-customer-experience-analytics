select * from deliverys;
### Q1 — Total Orders and Delivered Sales
SELECT
    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'Delivered'
                THEN
                    COALESCE(CAST(NULLIF(quantity, 'Unknown') AS DECIMAL(10,2)), 0)
                    *
                    COALESCE(CAST(NULLIF(unit_price_usd, 'Unknown') AS DECIMAL(10,2)), 0)
                    -
                    COALESCE(CAST(NULLIF(discount_usd, 'Unknown') AS DECIMAL(10,2)), 0)
                ELSE 0
            END
        ),
        2
    ) AS delivered_sales

FROM deliverys;

### Q2 — Monthly Sales Trends
SELECT
    DATE_FORMAT(
        STR_TO_DATE(order_date, '%Y-%m-%d'),
        '%Y-%m'
    ) AS sales_month,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'Delivered'
                THEN
                    COALESCE(CAST(NULLIF(quantity, 'Unknown') AS DECIMAL(10,2)), 0)
                    *
                    COALESCE(CAST(NULLIF(unit_price_usd, 'Unknown') AS DECIMAL(10,2)), 0)
                    -
                    COALESCE(CAST(NULLIF(discount_usd, 'Unknown') AS DECIMAL(10,2)), 0)
                ELSE 0
            END
        ),
        2
    ) AS monthly_sales

FROM deliverys

GROUP BY sales_month
ORDER BY sales_month;


### Q3 — Sales by Product Category
SELECT
    product_category,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'Delivered'
                THEN
                    COALESCE(CAST(NULLIF(quantity, 'Unknown') AS DECIMAL(10,2)), 0)
                    *
                    COALESCE(CAST(NULLIF(unit_price_usd, 'Unknown') AS DECIMAL(10,2)), 0)
                    -
                    COALESCE(CAST(NULLIF(discount_usd, 'Unknown') AS DECIMAL(10,2)), 0)
                ELSE 0
            END
        ),
        2
    ) AS sales

FROM deliverys

GROUP BY product_category
ORDER BY sales DESC;

### Q4 — Sales by Customer Region
SELECT
    customer_region,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'Delivered'
                THEN
                    COALESCE(CAST(NULLIF(quantity, 'Unknown') AS DECIMAL(10,2)), 0)
                    *
                    COALESCE(CAST(NULLIF(unit_price_usd, 'Unknown') AS DECIMAL(10,2)), 0)
                    -
                    COALESCE(CAST(NULLIF(discount_usd, 'Unknown') AS DECIMAL(10,2)), 0)
                ELSE 0
            END
        ),
        2
    ) AS regional_sales

FROM deliverys

GROUP BY customer_region
ORDER BY regional_sales DESC;

### Q5 — Delayed Deliveries
SELECT
    COUNT(*) AS delayed_deliveries

FROM deliverys

WHERE order_status = 'Delivered'
  AND STR_TO_DATE(actual_delivery_date, '%Y-%m-%d')
      > STR_TO_DATE(promised_delivery_date, '%Y-%m-%d');

### Q6 — Delivery Performance by Partner
SELECT
    delivery_partner,

    COUNT(DISTINCT order_id) AS delivered_orders,

    SUM(
        CASE
            WHEN STR_TO_DATE(actual_delivery_date, '%Y-%m-%d')
                 <= STR_TO_DATE(promised_delivery_date, '%Y-%m-%d')
            THEN 1
            ELSE 0
        END
    ) AS on_time_deliveries,

    SUM(
        CASE
            WHEN STR_TO_DATE(actual_delivery_date, '%Y-%m-%d')
                 > STR_TO_DATE(promised_delivery_date, '%Y-%m-%d')
            THEN 1
            ELSE 0
        END
    ) AS delayed_deliveries,

    ROUND(
        100 * SUM(
            CASE
                WHEN STR_TO_DATE(actual_delivery_date, '%Y-%m-%d')
                     <= STR_TO_DATE(promised_delivery_date, '%Y-%m-%d')
                THEN 1
                ELSE 0
            END
        ) / COUNT(DISTINCT order_id),
        2
    ) AS on_time_percentage

FROM deliverys

WHERE order_status = 'Delivered'

GROUP BY delivery_partner

ORDER BY on_time_percentage DESC;

### Q7 — Average Customer Ratings
SELECT
    ROUND(
        AVG(
            CAST(NULLIF(review_score, 'Unknown') AS DECIMAL(10,2))
        ),
        2
    ) AS average_customer_rating

FROM deliverys

WHERE review_score <> 'Unknown';

### Q8 — Delivery Delays vs Customer Reviews
SELECT
    CASE
        WHEN STR_TO_DATE(actual_delivery_date, '%Y-%m-%d')
             > STR_TO_DATE(promised_delivery_date, '%Y-%m-%d')
        THEN 'Delayed'
        ELSE 'On Time'
    END AS delivery_performance,

    COUNT(*) AS total_orders,

    ROUND(
        AVG(
            CAST(NULLIF(review_score, 'Unknown') AS DECIMAL(10,2))
        ),
        2
    ) AS average_review_score

FROM deliverys

WHERE order_status = 'Delivered'
  AND review_score <> 'Unknown'

GROUP BY delivery_performance;

