-- PostgreSQL。在新的連線依序執行，下列暫存檢視只在本次連線有效。
-- 前提：日期為 timestamp 或 ISO 日期文字，分數為整數。
-- 首先檢查訂單鍵。下列兩個數字必須為 0 才繼續。
SELECT COUNT(*) - COUNT(order_id) AS null_ids,
       COUNT(order_id) - COUNT(DISTINCT order_id) AS duplicate_ids
FROM olist_orders_dataset;

-- 先去除無效評價，再保留每單一筆，避免多對一連接造成重複。
CREATE TEMP VIEW order_audit AS
WITH ranked AS (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (
               PARTITION BY order_id
               ORDER BY review_answer_timestamp DESC NULLS LAST,
                        review_id ASC NULLS LAST, review_score ASC
           ) AS rn
    FROM olist_order_reviews_dataset
    WHERE review_score IN (1,2,3,4,5)
), days AS (
    SELECT order_id, order_status,
           CAST(order_delivered_customer_date AS date) - CAST(order_purchase_timestamp AS date) AS wait_days,
           CAST(order_estimated_delivery_date AS date) - CAST(order_purchase_timestamp AS date) AS promised_days
    FROM olist_orders_dataset
)
SELECT d.*, wait_days - promised_days AS delay_days, r.review_score,
       CASE WHEN r.review_score IN (1,2) THEN 1
            WHEN r.review_score IS NOT NULL THEN 0 END AS low_flag,
       CASE WHEN order_status = 'canceled' THEN 'canceled'
            WHEN order_status IS NULL OR order_status <> 'delivered' THEN 'other_status'
            WHEN wait_days IS NULL OR promised_days IS NULL THEN 'missing_date'
            WHEN wait_days < 0 OR promised_days < 0 THEN 'invalid_date'
            WHEN wait_days > promised_days THEN '逾期' ELSE '準時' END AS status_group
FROM days d
LEFT JOIN ranked r ON r.order_id = d.order_id AND r.rn = 1;

-- 對帳。排除原因互斥，分類加總須等於原始訂單數。
SELECT status_group, COUNT(*) AS rows_in_group, COUNT(DISTINCT order_id) AS orders
FROM order_audit GROUP BY status_group;
SELECT COUNT(*) AS row_count, COUNT(DISTINCT order_id) AS unique_orders FROM order_audit;

-- 一列代表一個細分等待區間和一種配送狀態。不要先平均各組百分比。
CREATE TEMP VIEW dashboard_export AS
WITH bins AS (
    SELECT *,
           CASE WHEN wait_days <= 7 THEN '00–07 天'
                WHEN wait_days <= 14 THEN '08–14 天'
                WHEN wait_days <= 21 THEN '15–21 天'
                WHEN wait_days <= 30 THEN '22–30 天'
                WHEN wait_days <= 45 THEN '31–45 天'
                WHEN wait_days <= 60 THEN '46–60 天'
                ELSE '61 天以上' END AS band
    FROM order_audit WHERE status_group IN ('準時','逾期')
)
SELECT CASE WHEN wait_days >= 22 THEN '22 天以上' ELSE band END AS "等待區間",
       band AS "細分等待", status_group AS "配送狀態",
       CASE WHEN wait_days >= 22 AND status_group = '逾期' THEN '是' ELSE '否' END AS "長等待逾期",
       COUNT(*) AS "合格訂單數", COUNT(review_score) AS "有效評價數",
       COALESCE(SUM(low_flag),0) AS "低評筆數",
       SUM(CASE WHEN status_group = '逾期' THEN 1 ELSE 0 END) AS "逾期訂單數"
FROM bins GROUP BY 1,2,3,4;

-- 下列結果可匯出為 UTF-8 CSV。
SELECT * FROM dashboard_export ORDER BY "細分等待", "長等待逾期", "逾期訂單數";
