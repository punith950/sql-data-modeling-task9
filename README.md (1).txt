# 📊 Task 9 – SQL Data Modeling (Star Schema)

## 📌 Objective
The objective of this task is to design and implement a **Star Schema** using SQL for analytical reporting.
A flat transactional dataset (`superstore`) was transformed into a structured data warehouse model consisting of a **fact table** and multiple **dimension tables**.

---

## 🛠 Tools & Technologies
- **Database:** PostgreSQL
- **SQL Client:** pgAdmin 4
- **Diagram Tool:** draw.io
- **Dataset:** Superstore retail sales dataset

---

## 📂 Source Dataset
The `superstore` table contains retail sales transactions with attributes such as:
- Customer name and segment
- Product details (name, category, sub-category)
- Region
- Order date (stored as text)
- Sales amount

The dataset required preprocessing due to:
- Text-based date values
- Non-unique natural keys
- Repeated descriptive attributes

---

## 🧱 Star Schema Design

### ⭐ Fact Table

**fact_sales**
Grain: **One row per sales transaction**

Columns:
- `sales_id` (PK)
- `customer_id` (FK)
- `product_key` (FK)
- `date_id` (FK)
- `region_id` (FK)
- `sales`

---

### 📐 Dimension Tables

**dim_customer**
- `customer_id` (PK)
- `customer_name`
- `segment`

**dim_product**
- `product_key` (PK)
- `product_name`
- `category`
- `sub_category`

**dim_region**
- `region_id` (PK)
- `region`

**dim_date**
- `date_id` (PK)
- `order_date`
- `year`
- `month`
- `quarter`

---

## 🔑 Key Concepts Applied

- **Star Schema Modeling**
A centralized fact table connected to denormalized dimension tables to support fast analytical queries.

- **Surrogate Keys**
Integer primary keys were used instead of natural text keys to improve performance and consistency.

- **Date Handling**
Order dates were converted from text to proper DATE format before loading into the date dimension.

- **Grain Control**
Ensured exactly **one fact row per source transaction**.

- **Join Explosion Handling**
Due to non-unique natural keys, joins initially produced duplicate fact rows.
This was resolved by enforcing correct grain using `DISTINCT ON (s.ctid)` in PostgreSQL.

- **Data Validation**
Final validation confirmed:
