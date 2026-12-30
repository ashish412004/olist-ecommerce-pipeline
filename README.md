<h1 align="center">🛒 Olist E-Commerce Pipeline</h1>

<p align="center">
  <b>End-to-end data engineering & analytics on the Brazilian Olist e-commerce dataset — ETL into MySQL, 15 advanced SQL queries, and RFM + K-Means customer segmentation.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white" />
  <img src="https://img.shields.io/badge/Pandas-150458?style=for-the-badge&logo=pandas&logoColor=white" />
  <img src="https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white" />
  <img src="https://img.shields.io/badge/SQLAlchemy-D71F00?style=for-the-badge&logo=sqlalchemy&logoColor=white" />
  <img src="https://img.shields.io/badge/scikit--learn-F7931E?style=for-the-badge&logo=scikitlearn&logoColor=white" />
</p>

---

## 📌 Overview

This project explores the **Brazilian E-Commerce Public Dataset by Olist** to analyze customer purchasing behavior, evaluate logistics performance, and segment customers using Machine Learning (RFM & K-Means) — providing actionable business insights for targeted marketing and revenue growth.

## ❓ Key Business Questions

- What are the top-performing product categories driving maximum revenue?
- How is the business growing month-over-month (MoM) and year-over-year (YoY)?
- Who are the most valuable customers, and how can we segment them for targeted campaigns?
- What are the major logistical bottlenecks causing late deliveries across different states?

## 🚀 Key Features

- **ETL pipeline (Python)** — Extracts raw Olist CSVs, cleans them with Pandas, and loads them into a relational MySQL database via SQLAlchemy/PyMySQL.
- **15 advanced SQL queries** (`analysis.sql`) using window functions, CTEs, and joins — covering revenue trends, Pareto category analysis, AOV, state rankings, cohorts, repeat vs one-time buyers, CLV, RFM scoring, delivery performance, seller rankings, rolling revenue, YoY growth, and market basket analysis.
- **Customer segmentation (Python)** — RFM (Recency, Frequency, Monetary) metrics with log transformation and scaling, clustered into **4 segments** with K-Means (Champions, Loyal, At Risk, Lost), exported to `customer_rfm_segments.csv` for visualization.

## 🛠️ Tech Stack

| Area | Tools |
|---|---|
| Language | Python, SQL |
| Data processing | Pandas, NumPy |
| Database | MySQL (SQLAlchemy, PyMySQL) |
| Machine learning | scikit-learn (K-Means, StandardScaler) |
| Visualization | Matplotlib, Seaborn, Power BI |

## 📂 Project Structure

```
olist-ecommerce-pipeline/
├── data/raw/                   # Original Olist CSV datasets
│   ├── olist_orders_dataset.csv
│   ├── olist_products_dataset.csv
│   └── olist_sellers_dataset.csv
├── olist_clean_and_load.py     # Clean + load orders/products/sellers into MySQL
├── load_missing_tables.py      # Load customers/order_payments/order_items tables
├── analysis.sql                # 15 advanced SQL business queries
├── eda_segmentation.py         # RFM analysis + K-Means customer segmentation
└── requirements.txt            # Python dependencies
```

## 🗃️ Dataset

Brazilian E-Commerce Public Dataset by Olist. CSVs included in `data/raw/`:

- `olist_orders_dataset.csv` — 99,441 orders
- `olist_products_dataset.csv` — 32,951 products
- `olist_sellers_dataset.csv` — 3,095 sellers

The customers, order payments, and order items CSVs are loaded by `load_missing_tables.py` and should be placed in `data/raw/` before running it.

## 📈 Key Insights

- **Revenue concentration:** The top 10 product categories generate a disproportionately large share of total revenue.
- **Logistics issues:** Certain states consistently experience higher late-delivery rates, negatively impacting customer review scores.
- **Customer segmentation:** K-Means identified 4 distinct customer groups, revealing that a small segment of "Champion" customers contributes a significant portion of the platform's Lifetime Value (CLV).

## ▶️ How to Run

**Prerequisites:** Python 3.x and a local MySQL server with a database named `olist_ecommerce`. Update the MySQL connection settings (host, user, password, and the raw-data path) at the top of the scripts for your machine.

```bash
git clone https://github.com/ashish412004/olist-ecommerce-pipeline.git
cd olist-ecommerce-pipeline
pip install -r requirements.txt

# 1. Load orders, products, and sellers into MySQL
python olist_clean_and_load.py

# 2. Load customers, order payments, and order items
python load_missing_tables.py

# 3. Run the SQL analysis in your MySQL client
#    (open analysis.sql against the olist_ecommerce database)

# 4. RFM + K-Means customer segmentation
python eda_segmentation.py
```

The segmentation script saves the segmented customers to `customer_rfm_segments.csv`.

## 👨‍💻 Author

**Ashish Shukla** — Final-year B.Tech CSE (Specialization in Big Data Analytics) @ SRM Institute of Science and Technology, Chennai

- GitHub: [@ashish412004](https://github.com/ashish412004)
- Email: hhshukla241099@gmail.com
