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