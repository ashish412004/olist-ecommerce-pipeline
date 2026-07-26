import urllib.parse
import pandas as pd
from sqlalchemy import create_engine

# --- 1. SET UP DATABASE CONNECTION ---
db_config = {
    "host": "localhost",
    "user": "root",
    "database": "olist_ecommerce",
    "password": "Yabu@123",
}

def clean_and_load():
    print("Starting Olist ETL Pipeline...")
    
    # Safely URL-encode the password to handle special characters like '@'
    encoded_password = urllib.parse.quote_plus(db_config['password'])
    
    # Create the connection engine safely
    db_url = f"mysql+pymysql://{db_config['user']}:{encoded_password}@{db_config['host']}/{db_config['database']}"
    engine = create_engine(db_url)
    
    # --- 2. LOAD DATA USING ABSOLUTE PATHS ---
    print("Reading CSV files...")
    base_path = r"C:\Users\hhshu\OneDrive\Desktop\olist_pipeline\data\raw"
    
    df_orders = pd.read_csv(f"{base_path}\\olist_orders_dataset.csv")
    df_products = pd.read_csv(f"{base_path}\\olist_products_dataset.csv")
    df_sellers = pd.read_csv(f"{base_path}\\olist_sellers_dataset.csv")
    
    # --- 3. CLEAN DATA ---
    print("Cleaning data...")
    df_orders = df_orders.dropna(subset=['order_id'])
    
    # --- 4. LOAD INTO MYSQL ---
    print("Loading data into MySQL. This might take a minute...")
    
    df_orders.to_sql("orders", con=engine, if_exists="replace", index=False)
    print("✅ Orders table created!")
    
    df_products.to_sql("products", con=engine, if_exists="replace", index=False)
    print("✅ Products table created!")
    
    df_sellers.to_sql("sellers", con=engine, if_exists="replace", index=False)
    print("✅ Sellers table created!")
    
    print("🎉 Pipeline finished successfully! Your database is ready.")

if __name__ == "__main__":
    clean_and_load()