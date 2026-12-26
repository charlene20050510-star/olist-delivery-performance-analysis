-- 同一連線接續 01。每組先加總分子分母，再算比率。
SELECT "等待區間", "配送狀態", SUM("合格訂單數") AS eligible,
       SUM("有效評價數") AS reviewed, SUM("低評筆數") AS low_reviews,
       ROUND(100.0 * SUM("有效評價數") / NULLIF(SUM("合格訂單數"),0),2) AS coverage_pct,
       ROUND(100.0 * SUM("低評筆數") / NULLIF(SUM("有效評價數"),0),2) AS low_pct
FROM dashboard_export GROUP BY 1,2 ORDER BY 1,2;

-- 分母包含所有逾期低評，包括 22 天以前的區間。
SELECT SUM("合格訂單數") AS eligible, SUM("有效評價數") AS reviewed,
       SUM("低評筆數") AS low_reviews, SUM("逾期訂單數") AS late,
       ROUND(100.0 * SUM(CASE WHEN "細分等待"='31–45 天' THEN "低評筆數" ELSE 0 END)
             / NULLIF(SUM("低評筆數"),0),1) AS share_pct
FROM dashboard_export WHERE "配送狀態"='逾期';
