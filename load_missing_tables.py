import pandas as pd
from sqlalchemy import create_engine

# Tera correct connection string
engine = create_engine("mysql+pymysql://root:Yabu%40123@localhost/olist_ecommerce")

print("Loading missing CSV datasets... Isme thoda time lag sakta hai.")

# CSVs read karna (Paths dhyan se check kar lena)
df_cust = pd.read_csv(r"data\raw\olist_customers_dataset.csv")
df_pay = pd.read_csv(r"data\raw\olist_order_payments_dataset.csv")
df_items = pd.read_csv(r"data\raw\olist_order_items_dataset.csv")

print("Uploading 'customers' table to MySQL...")
df_cust.to_sql("customers", con=engine, if_exists="replace", index=False)

print("Uploading 'order_payments' table to MySQL...")
df_pay.to_sql("order_payments", con=engine, if_exists="replace", index=False)

print("Uploading 'order_items' table to MySQL...")
df_items.to_sql("order_items", con=engine, if_exists="replace", index=False)

print("✅ All missing tables uploaded successfully! Ab RFM script run karne ke liye ready hai.")