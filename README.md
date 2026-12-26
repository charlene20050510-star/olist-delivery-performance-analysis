# Olist 電商配送表現與顧客評價分析 

[開啟 Tableau 互動儀表板](https://public.tableau.com/views/OlistE-commerceDeliveryPerformanceCustomerReviewAnalysis/1) · [English summary](05_Documentation/Executive_Summary_EN.md) · [完整分析](05_Documentation/Full_Report.md)

在 96,470 筆合格訂單中，6.77% 逾期。以各組有效評價為分母，逾期訂單的低評率為 **62.42%**，準時訂單為 **9.27%**，相差 53.15 個百分點。

如果只能先調查一批包裹，我會選實際等待 31–45 天的逾期訂單。這組出現 1,752 筆低評，占全部逾期低評的 44.0%。等待 46–60 天組的低評率最高，為 84.03%（563 / 670），適合另行檢視預警與追蹤機制。

在儀表板左下圖點選「31–45 天」，右下圖會同步標出該組低評率（73.18%）。再點「46–60 天」，比較兩組的低評筆數與比例。

## Dashboard Preview

[![Olist Delivery Performance Dashboard](04_Tableau/Olist_Delivery_Dashboard.png)](https://public.tableau.com/views/OlistE-commerceDeliveryPerformanceCustomerReviewAnalysis/1)

**點擊圖片即可開啟 Tableau 互動式儀表板。**

[下載 PDF 版本](04_Tableau/Olist_Delivery_Dashboard.pdf)

## 分析問題

等候時間相近時，超過預估日期才送達的訂單，低評率高出多少？我先按下單到收貨的日曆天數分組，再比較配送狀態。四組的逾期低評率都較高，其中 22 天以上組相差 51.02 個百分點。

| 實際等待 | 準時低評／有效評價 | 準時低評率 | 逾期低評／有效評價 | 逾期低評率 |
|---|---:|---:|---:|---:|
|0–7 天|2,297 / 30,476|7.54%|11 / 74|14.86%|
|8–14 天|3,320 / 37,441|8.87%|114 / 334|34.13%|
|15–21 天|1,709 / 15,473|11.05%|249 / 581|42.86%|
|22 天以上|963 / 6,053|15.91%|3,609 / 5,392|66.93%|

0–7 天逾期組僅 74 筆有效評價。分組仍可能混入商品、地區和實際等待天數的差異。調查順序不等於預期改善效益。

## 文件導覽

- [英文主管摘要](05_Documentation/Executive_Summary_EN.md) 與 [完整中文報告](05_Documentation/Full_Report.md)
- [資料字典](05_Documentation/Data_Dictionary.md) 與 [驗證紀錄](05_Documentation/Validation.md)
- [10 筆邊界抽查](05_Documentation/spot_check.csv)、[八組指標](05_Documentation/group_check.csv)、[Tableau 的 14 列輸入](01_Data/Processed_Data/olist_delivery_review_summary.csv)

## 重現方式

1. 從 [Olist 資料集](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) 取得訂單和評價 CSV。依原欄名匯入 PostgreSQL 的 olist_orders_dataset 與 olist_order_reviews_dataset 表。欄位型別見資料字典。
2. 開新連線，執行 [01_rebuild.sql](03_SQL/01_rebuild.sql) 開頭的鍵值檢查，確認兩值為零再執行其餘段落。只建立暫存檢視。匯出最後查詢時保留欄名，不含列號。
3. 同一連線執行 [02_validate.sql](03_SQL/02_validate.sql)。以等待區間和配送狀態比對八組指標，再核對全部逾期低評 3,983 筆。查核範圍與執行環境見驗證紀錄。
4. Tableau 使用 14 列彙總檔。用彙總後的筆數重算比率。下方兩圖只保留長等待逾期為「是」，透過細分等待雙向醒目提示。

## 工具與分工

我用 Excel 與 Power Query 探索訂單及評價，透過 SQL 分組核對，再用 Tableau 呈現。AI 協助 SQL 整理、交叉查核與文件撰寫。此為公開資料練習，未實施營運措施。
