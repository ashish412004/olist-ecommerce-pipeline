# E-Commerce Customer & Revenue Analytics 🛒📊

**Author:** Ashish Shukla  
**Tools Used:** Python (Pandas, Scikit-Learn), MySQL, Power BI, Jupyter / VS Code  

## 📌 Project Overview
This end-to-end data analytics project explores the Brazilian E-Commerce Public Dataset by Olist. The goal is to analyze customer purchasing behavior, evaluate logistics performance, and segment customers using Machine Learning (RFM & K-Means) to provide actionable business insights for targeted marketing and revenue growth.

## 🚀 Key Business Questions Answered
- What are the top-performing product categories driving maximum revenue?
- How is the business growing Month-over-Month (MoM) and Year-over-Year (YoY)?
- Who are the most valuable customers, and how can we segment them for targeted campaigns?
- What are the major logistical bottlenecks causing late deliveries across different states?

## 🛠️ Tech Stack & Architecture
1. **Data Engineering (Python):** Extracted, cleaned, and loaded raw CSV data into a relational MySQL database.
2. **Data Analysis (MySQL):** Wrote 15+ advanced SQL queries using Window Functions, CTEs, and Joins to analyze revenue, cohorts, and seller performance.
3. **Customer Segmentation (Python):** Calculated RFM (Recency, Frequency, Monetary) metrics and applied **K-Means Clustering** to divide customers into actionable segments (e.g., Champions, At-Risk).
4. **Data Visualization (Power BI):** Designed an interactive dashboard showcasing executive KPIs, geographic sales, and delivery operational metrics.

## 📊 Key Insights & Findings
- **Revenue Concentration:** The top 10 product categories generate a disproportionately large share of total revenue.
- **Logistics Issues:** Certain states consistently experience higher late-delivery rates, negatively impacting customer review scores.
- **Customer Segmentation:** The K-Means clustering identified 4 distinct customer groups, revealing that a small segment of "Champion" customers contributes to a significant portion of the platform's Lifetime Value (CLV).

## 📂 Repository Structure
- `/data/raw/` - Contains the original Olist datasets (CSV).
- `olist_clean_and_load.py` - Python script for data cleaning and MySQL database ingestion.
- `analysis.sql` - Advanced SQL script containing business queries.
- `eda_segmentation.py` - Python script for RFM calculations and K-Means clustering.
- `customer_rfm_segments.csv` - The output data of segmented customers.
- <img width="1917" height="1198" alt="image" src="https://github.com/user-attachments/assets/9dd42be2-eaaa-4cf4-8e59-2515b7e935d7" />
<img width="536" height="628" alt="image" src="https://github.com/user-attachments/assets/d52012d4-fdc6-46f5-a899-d2550df210a1" />
<img width="587" height="628" alt="image" src="https://github.com/user-attachments/assets/f8da2f26-b0ce-4429-9634-1df6f477d1f7" />
<img width="442" height="350" alt="image" src="https://github.com/user-attachments/assets/26f2f3f7-ef92-4d71-b512-397c6f87ae13" />
<img width="377" height="320" alt="image" src="https://github.com/user-attachments/assets/d3079d39-e52a-4591-a011-5500cc67459a" />



