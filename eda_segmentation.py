# =========================================================================
# PROJECT 1: E-Commerce Customer & Revenue Analytics
# Sprint 1C: Python EDA + Customer Segmentation (RFM & K-Means)
# =========================================================================

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sqlalchemy import create_engine
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans

# Set visualization style
sns.set_theme(style="whitegrid")
plt.rcParams['figure.figsize'] = (12, 6)

print("Libraries imported successfully!")

# =========================================================================
# SECTION 1: DATA LOADING & OVERVIEW FROM MYSQL
# =========================================================================
# Connecting to MySQL database (Update your password if needed)
engine = create_engine("mysql+pymysql://root:your_password@localhost/olist_ecommerce")

print("Loading data from MySQL database...")
orders_df = pd.read_sql("SELECT * FROM orders WHERE order_status = 'delivered'", engine)
customers_df = pd.read_sql("SELECT * FROM customers", engine)
payments_df = pd.read_sql("SELECT * FROM order_payments", engine)
items_df = pd.read_sql("SELECT * FROM order_items", engine)

print(f"Loaded {len(orders_df)} delivered orders.")

# =========================================================================
# SECTION 2: CUSTOMER SEGMENTATION — RFM ANALYSIS
# =========================================================================
print("\nPerforming RFM (Recency, Frequency, Monetary) Analysis...")

# Merge orders, customers, and payments to get customer-level monetary and order data
df_merged = orders_df.merge(customers_df, on='customer_id') \
                     .merge(payments_df, on='order_id')

# Find the latest order date in the dataset to calculate Recency
latest_date = pd.to_datetime(df_merged['order_purchase_timestamp']).max() + pd.Timedelta(days=1)

# Calculate RFM metrics per unique customer
rfm_df = df_merged.groupby('customer_unique_id').agg({
    'order_purchase_timestamp': lambda x: (latest_date - pd.to_datetime(x).max()).days, # Recency
    'order_id': 'nunique', # Frequency
    'payment_value': 'sum' # Monetary
}).reset_index()

rfm_df.columns = ['customer_unique_id', 'Recency', 'Frequency', 'Monetary']

# Display first few rows of RFM table
print("Sample RFM Table:")
print(rfm_df.head())

# =========================================================================
# SECTION 3: K-MEANS CLUSTERING FOR CUSTOMER SEGMENTATION
# =========================================================================
print("\nRunning K-Means Clustering on RFM features...")

# Handling skewness using log transformation
rfm_log = rfm_df[['Recency', 'Frequency', 'Monetary']].apply(np.log1p)

# Feature Scaling
scaler = StandardScaler()
rfm_scaled = scaler.fit_transform(rfm_log)

# Fit K-Means with Optimal K (e.g., K=4 clusters: Champions, Loyal, At Risk, Lost)
kmeans = KMeans(n_clusters=4, random_state=42, n_init=10)
rfm_df['Cluster'] = kmeans.fit_predict(rfm_scaled)

# Cluster summary profiles
cluster_summary = rfm_df.groupby('Cluster').agg({
    'Recency': 'mean',
    'Frequency': 'mean',
    'Monetary': ['mean', 'count']
}).round(2)

print("\nCluster Profiling Summary:")
print(cluster_summary)

# =========================================================================
# SECTION 4: SAVING PROCESSED DATA FOR POWER BI / VISUALIZATION
# =========================================================================
rfm_df.to_csv('customer_rfm_segments.csv', index=False)
print("\nCustomer RFM segments successfully saved to 'customer_rfm_segments.csv'!")
