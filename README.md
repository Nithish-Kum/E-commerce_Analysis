# E-commerce_Analysis

# 🚀 Real-Time E-commerce Data Pipeline using Snowflake

## 📌 Overview

This project demonstrates a **real-time data pipeline** built using Snowflake, simulating an e-commerce analytics system.
It covers **data ingestion, transformation, data modeling (Star Schema), and analytics**, making it a complete end-to-end data engineering project.

---

## 🧠 Architecture

```
CSV Files (Olist Dataset)
        ↓
Snowflake Stage (File Storage)
        ↓
Snowpipe (Automated Data Ingestion)
        ↓
Raw Tables (Unprocessed Data)
        ↓
SQL Transformations (Cleaning & Filtering)
        ↓
Star Schema (Fact + Dimension Tables)
        ↓
Analytics Tables (Business Insights)
        ↓
Power BI Dashboard (Visualization)
```

---

## 📂 Dataset

This project uses the **Olist Brazilian E-commerce Dataset**, which includes:

* Customers
* Orders
* Order Items
* Payments
* Products
* Sellers

---

## ⚙️ Technologies Used

* ❄️ Snowflake (Cloud Data Warehouse)
* 🧾 SQL (Data Transformation & Modeling)
* 📁 GitHub (Version Control)

---

## 🏗️ Project Workflow

### 1️⃣ Data Ingestion

* Created **Snowflake Stage** to store CSV files
* Uploaded dataset into stage
* Used **Snowpipe** for automated ingestion

---

### 2️⃣ Raw Layer

* Created raw tables:

  * `raw_orders`
  * `raw_order_items`
  * `raw_payments`
  * `raw_customers`
  * `raw_products`
  * `raw_sellers`

---

### 3️⃣ Data Transformation

* Cleaned data using SQL
* Filtered only **delivered orders**
* Created:

  * `clean_orders`

---

### 4️⃣ Data Modeling (Star Schema)

#### ⭐ Fact Table:

* `fact_orders`

  * order_id
  * customer_id
  * product_id
  * seller_id
  * payment_value
  * price
  * freight_value
  * order_date

#### 🟨 Dimension Tables:

* `customer_dim`
* `product_dim`
* `seller_dim`

---

### 5️⃣ Analytics Layer

Created aggregated table:

* `monthly_sales`

```sql
SELECT 
    DATE_TRUNC('month', order_date) AS month,
    SUM(payment_value) AS total_sales
FROM fact_orders
GROUP BY month;
```

---

## 📊 Key Insights Generated

* Monthly revenue trends
* Sales distribution by category
* Customer purchasing patterns
* Seller performance

---

## 🔥 Key Features

* ✅ End-to-end data pipeline
* ✅ Real-time ingestion using Snowpipe
* ✅ Star schema design for analytics
* ✅ Scalable cloud architecture

---

## 🧠 Learnings

* Snowflake architecture (Storage vs Compute)
* Data ingestion using Stage & Snowpipe
* SQL transformations and optimization
* Star schema data modeling
* Building analytics-ready datasets

---

## 🚀 Future Improvements

* Add **real-time streaming (S3 + events)**
* Implement **data quality checks**
* Add more analytics tables (top products, city-wise sales)
* Deploy live Power BI dashboard

---

## 📬 How to Run

1. Create Snowflake account
2. Create database, schema, warehouse
3. Upload CSV files to stage
4. Run SQL scripts

---

## 📌 Author

**Nithish Kumar Rachakonda**
Aspiring Data Engineer | Snowflake | SQL | Data Analytics

---

⭐ If you found this useful, consider giving a star!
