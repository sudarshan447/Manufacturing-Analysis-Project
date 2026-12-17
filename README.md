## 1. Project Overview

The plant produces for four global fashion buyers (H&M, Nike, Uniqlo, Zara) across four departments and ten operations. This project gives management one view of **how much is produced, how much is rejected, whether orders ship on time, and what machines and operations cost**.

| Layer | Deliverable |
|---|---|
| **Excel** | Cleaned fact table with calculated KPI columns, 17+ pivot tables, 3 dashboards (Machine, Production, Sales) |
| **MySQL** | Star schema, combined analysis table, cleaning scripts, 5 KPI views |
| **Power BI** | 3-page report: *Production & Efficiency Overview*, *Quality & Rejection*, *Production Metrics* |

**Headline result:** 60.05 M units produced with only **0.82% rejected**, but **just 32.9% of orders are delivered on time**. Delivery, not quality, is the main problem.

---

## 2. Business Problem

Management needs answers to:
1. How much are we producing, and how much is **rejected or wasted**?
2. Where do rejections come from: which **machines, departments or operations**?
3. Are orders delivered **on time**?
4. How **efficiently** are machines used, and what does each unit cost?
5. Which **buyers, regions and customers** drive production value?
6. How does production vary over **time** (month, season, weekday vs weekend)?

---

## 3. Dataset Description

Source: one Excel workbook with a fact table and 8 dimension tables (star schema). Period: **1 Jan – 31 Dec 2015**.

```mermaid
erDiagram
    dim_buyer      ||--o{ fact_productions : Buyer_ID
    dim_customers  ||--o{ fact_productions : Customer_Code
    dim_employee   ||--o{ fact_productions : Employee_Code
    dim_machine    ||--o{ fact_productions : Machine_Code
    dim_operation  ||--o{ fact_productions : Operation_Code
    dim_department ||--o{ fact_productions : Dept_ID
    dim_item       ||--o{ fact_productions : Item_Code
    dim_date       ||--o{ fact_productions : Date_FK
```

| Table | Rows | Description |
|---|---:|---|
| `fact_productions` | 10,000 (after cleaning) | One row per production document (`Doc_Num`): quantities, delivery status, value, machine cost |
| `dim_buyer` | 4 | Buyer name, region, segment (H&M, Nike, Uniqlo, Zara) |
| `dim_customers` | 9,944 | Customer name, type, city, active flag |
| `dim_employee` | 899 | Employee name, department, level |
| `dim_machine` | 86 | Machine type, status, average daily cost |
| `dim_operation` | 10 | Operation name, standard cost per hour, automated flag |
| `dim_department` | 4 | Footwear, Knitwear, Printed Fabric, Woven Labels |
| `dim_item` | 10,000 | Item name, category |
| `dim_date` | 365 | Day, week, month, quarter, season, weekend flag |

**Key fact columns:** `WO_Qty`, `Press_Qty`, `Processed_Qty`, `Produced_Qty`, `Rejected_Qty`, `Today_Manufactured_Qty`, `Total_Qty`, `Total_Value`, `Per_Day_Machine_Cost`, `Delivery_Status` (Early / On Time / Late), `Is_Repeat_Order`.

---

## 4. Tools Used

| Tool | Purpose |
|---|---|
| **Microsoft Excel** | Data cleaning, calculated columns, pivot tables, dashboards |
| **MySQL** | Star-schema modelling, cleaning, KPI views |
| **Power BI** | Interactive 3-page dashboard connected to the MySQL tables and views |
| **Python (pandas)** | Independent re-check of the headline numbers in this README |

---

## 5. Data Cleaning Process

1. **Removed blank rows.** The raw fact table had 10,679 rows, of which **679 were blank**. Excel's *Remove Duplicates* removed 678 of them, and in MySQL `DELETE … WHERE Doc_Num IS NULL` removed the rest. Result: **10,000 valid records**, with no genuine duplicate `Doc_Num` values.
2. **Detected blank rows in SQL** by comparing `COUNT(*)` with `COUNT(Doc_Num)`.
3. **Standardised inconsistent codes.** `MC0010` → `MC010` (machines) and `OP0010` → `OP010` (operations), using Find & Replace in Excel and `UPDATE` statements in MySQL, after counting the affected rows first.
4. **Built one combined analysis table** (`comined_data`) by joining the fact table to all 8 dimensions.
5. **Added calculated columns in Excel**, checked against the source data:
   - `Rejection_Rate_Pct` = Rejected ÷ Produced
   - `Efficiency_Rate_Pct` = Produced ÷ Processed
   - `Machine_Utilization_Pct` = Processed ÷ Work-order qty
   - `Cost_per_Unit` = Total value ÷ Produced

---

## 6. SQL Techniques Used

| Technique | Where |
|---|---|
| **Multi-table JOINs** (8 dimensions) | `CREATE TABLE comined_data AS SELECT … JOIN …` |
| **CREATE TABLE AS SELECT** | Combined analysis table |
| **DELETE / UPDATE** (with `sql_safe_updates` toggled) | Blank-row removal, code standardisation |
| **Data profiling** (`COUNT(*)` vs `COUNT(col)`) | Finding blank rows |
| **Views** (`CREATE VIEW`) | 5 reusable KPI views, used directly by Power BI |
| **Aggregation** (`SUM`, `ROUND`) | Production, rejection, wastage |
| **Conditional aggregation** (`SUM(CASE WHEN …)`) | On-time delivery % |
| **`NULLIF` for safe division** | Every percentage KPI |
| **`GROUP BY` + `ORDER BY` + `LIMIT`** | Top 5 machines, department rejection rate |

**KPI views:** `productionandrejection_kpi`, `wastage`, `On_time_delivery`, `Top5_machines_by_rejectedquantity`, `Departmentrejection_rate`.

---

## 7. KPI Definitions

| KPI | Definition | Value |
|---|---|---:|
| **Total Produced** | `SUM(Produced_Qty)` | 60,050,621 |
| **Total Rejected** | `SUM(Rejected_Qty)` | 491,023 |
| **Rejection Rate %** | Rejected ÷ Produced | 0.82% |
| **Wastage %** | Rejected ÷ Processed | 0.82% |
| **Total Wastage %** | Rejected ÷ (Produced − Rejected) | 0.82% |
| **On-Time Delivery %** | Orders with status "On Time" ÷ all orders | 32.94% |
| **Early / Late Delivery %** | Share of orders delivered early / late | 33.85% / 33.21% |
| **Efficiency Rate %** | Produced ÷ Processed | 100.05% |
| **Machine Utilisation %** | Processed ÷ Work-order qty | 80.10% |
| **Cost per Unit** | Total value ÷ Produced | 16.70 |
| **Avg Daily Machine Cost** | `AVG(Per_Day_Machine_Cost)` | 1,498 |
| **Total Production Value** | `SUM(Total_Value)` | 1,002.9 M |

> Values are calculated as a ratio of totals, not an average of row-level percentages.

---

## 8. Dashboard Screenshots

> 📸 **Add your screenshots to an `images/` folder using the file names below.**

### Power BI
**Page 1: Production & Efficiency Overview** (produced qty, utilisation, on-time %, delivery status, buyer output)
![Power BI - Overview](images/powerbi_overview.png)

**Page 2: Quality & Rejection** (rejections by department, top 5 machines by rejected qty)
![Power BI - Quality](images/powerbi_quality.png)

**Page 3: Production Metrics** (monthly trend, department output vs rejections, efficiency, cost gauges)
![Power BI - Production Metrics](images/powerbi_production_metrics.png)

### Excel
![Excel - Production Dashboard](images/excel_dashboard_production.png)
![Excel - Machine Dashboard](images/excel_dashboard_machine.png)
![Excel - Sales Dashboard](images/excel_dashboard_sales.png)

---

## 9. Key Findings

### Headline
| Metric | Value |
|---|---:|
| Production records | 10,000 |
| Units produced / rejected | 60.05 M / 0.49 M |
| Rejection rate | 0.82% |
| On-time delivery | 32.9% |
| Total production value | 1,002.9 M |

### 1. Delivery is the real problem, not quality
- Orders are split almost evenly: **Early 33.9% · On Time 32.9% · Late 33.2%**. Only 1 in 3 orders ships on time, and 1 in 3 ships late.
- The pattern holds across buyers (on-time 31.7%–34.6%), so the cause is chain-wide scheduling, not one buyer.
- Weaving (34.5% late) and Cut & Fold (34.1% late) have the highest late shares among the large operations.

### 2. Rejection is low and uniform
- The rejection rate stays between **0.81% and 0.83%** across buyers, operations, customer types, cities and quarters.
- **Woven Labels** has the highest department rate at 0.84%. The other three departments are at 0.81%.
- The top 5 machines by rejected quantity are **MC027 (80,049), MC026 (68,459), MC094 (48,897), MC058 (45,918) and MC062 (36,687)**. Their own rates are 0.80%–0.83%, so they top the list because of volume, not poor quality. MC027 and MC026 alone account for **30% of all rejections**.

### 3. Value is spread across buyers; Europe is half the total
| Buyer | Region | Value (M) | Share |
|---|---|---:|---:|
| Uniqlo | Asia | 260.1 | 25.9% |
| Zara | Europe | 251.6 | 25.1% |
| H&M | Europe | 250.1 | 24.9% |
| Nike | North America | 241.1 | 24.0% |

Europe is 50% of value because it has two buyers. No single buyer exceeds 26%, so there is no single-buyer dependency.

### 4. Operations and time
- **Cut & Fold** is the largest operation (23.9% of value), followed by Printing (17.9%), Weaving (16.2%), Cross Checking (16.1%) and Packing (14.1%).
- Monthly value ranges from 77.5 M (Feb) to 89.9 M (Mar). Production is steady with no strong seasonality.
- Weekends contribute **28% of value**, so the plant runs 7 days a week. Weekend rejection is slightly higher (0.83% vs. 0.81% on weekdays).

### 5. Repeat business and automation
- **90% of orders are repeat orders** (8,998 of 10,000).
- Automated operations (11.7% of value) show **no quality or cost advantage**: rejection 0.81% vs. 0.82%, cost per unit 17.05 vs. 16.84 for manual operations.

---

## 10. Business Recommendations

| # | Finding | Recommendation |
|---|---|---|
| 1 | Only 32.9% of orders are on time; 33.2% are late | **Make delivery the top priority.** Review production scheduling and capacity planning, starting with Weaving and Cut & Fold. Track days late, not just a status label |
| 2 | Two machines (MC027, MC026) produce 30% of all rejections | **Root-cause these two machines first** (maintenance, calibration, operator training). Rank machines by rejection *rate* as well as quantity, so volume does not hide the outliers |
| 3 | Woven Labels has the highest department rejection rate (0.84%) | Add a quality check or review the process for this department |
| 4 | 90% of orders are repeat orders | Protect key buyer relationships with reliable delivery, and build a plan to win new buyers |
| 5 | Weekend work is 28% of value with slightly higher rejection | Review weekend staffing and supervision |
| 6 | Automation shows no measurable benefit in this data | Review the return on automated lines, and track downtime and throughput to judge them fairly |
| 7 | Efficiency and utilisation exceed 100% in many rows | Fix the KPI definitions and source data (see Limitations) before using them for performance targets |

---

## 11. Limitations

- **One year, one plant:** no multi-year trend or benchmarking.
- **No promised-vs-actual dates:** delivery is only a label (Early / On Time / Late), so the size of delays cannot be measured.
- **Currency and units not specified:** `Total_Value` and costs are shown without a currency.
- **Efficiency and utilisation are not capped at 100%.** `Produced > Processed` in 50% of rows and `Processed > Work-order qty` in 20%, so both measures need a clear definition from the business.
- **Evenly spread values** (delivery ~⅓ each, rejection ~0.8% everywhere, buyers ~25% each) suggest the data is simulated, so segment-level differences are small and should not be over-interpreted.
- **Standardised codes must also be updated in the dimension tables.** Fact rows now use `MC010` / `OP010`, but `dim_machine` / `dim_operation` still hold `MC0010` / `OP0010`. As a result, 49 machine rows and 47 operation rows (Embroidery) don't match their dimension lookups in the Excel data.
- **Employee and customer names are not unique:** 899 employee codes map to only 4 names, so analyse by `Employee_Code`, not name.
- **Excel pivot and Power BI gauges that *sum* percentage columns** (e.g. `Sum of Rejection_Rate_Pct`) are not meaningful. Use ratio-of-totals measures, as in the SQL views.
- **1 record has a missing `Machine_Code`**, so it is excluded from machine-level results.
- **Imported CSV headers carry a BOM prefix** (`ï»¿Doc_Num`), which is why queries reference those names. Renaming the columns would clean this up.

---
