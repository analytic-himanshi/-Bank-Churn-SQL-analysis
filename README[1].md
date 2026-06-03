# 🏦 Bank Customer Churn Analysis | MySQL

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)
![Domain](https://img.shields.io/badge/Domain-Banking%20%7C%20Finance-orange)

---

## 📌 Project Overview

This project performs **end-to-end data cleaning and exploratory analysis** on a real-world bank customer dataset using MySQL. The goal is to identify **which customer segments are most likely to churn**, enabling the bank to design targeted retention strategies.

---

## 🗂️ Dataset Description

| Field | Details |
|-------|---------|
| Source | Bank Churn Dataset (Kaggle) |
| Records | 10,000 customers |
| Tables | `bank1` (clean), `customer_info` (cleaned from messy) |

**Columns:**
`CustomerID` · `Surname` · `CreditScore` · `Geography` · `Gender` · `Age` · `Tenure` · `Balance` · `NumOfProducts` · `HasCrCard` · `IsActiveMember` · `EstimatedSalary` · `Exited`

---

## 🛠️ Tools & Concepts Used

- **MySQL 8.0**
- `ALTER TABLE` · `UPDATE` · `DELETE` · `REGEXP_REPLACE`
- `CASE WHEN` · `GROUP BY` · `HAVING` · `ORDER BY`
- `FOREIGN KEY` · `PRIMARY KEY` · `ON DELETE CASCADE`
- Aggregate functions: `COUNT()` · `SUM()` · `ROUND()`

---

## 🧹 Data Cleaning Steps

| Step | Action |
|------|--------|
| 1 | Renamed messy table `copy of bank_churn_messy` → `customer_info` |
| 2 | Fixed corrupted `CustomerID` column name (encoding issue) |
| 3 | Dropped irrelevant columns (`MyUnknownColumn`, `MyUnknownColumn_[0]`) |
| 4 | Cleaned `Balance` column using `REGEXP_REPLACE` to remove non-numeric characters |
| 5 | Fixed data types: `DECIMAL(15,2)`, `TINYINT(1)`, `BIGINT` |
| 6 | Standardized `IsActiveMember` values (YES/NO → 1/0) |
| 7 | Detected and removed duplicate rows using `HAVING COUNT(*) > 1` |
| 8 | Set up **Foreign Key** relationship between `bank1` and `customer_info` |

---

## 📊 Key Findings & Insights

### 🔢 Overall
| Metric | Value |
|--------|-------|
| Total Customers | 10,000 |
| Churned Customers | 2,037 |
| **Overall Churn Rate** | **20.37%** |

---

### 🌍 Churn by Geography
| Country | Churn Rate |
|---------|-----------|
| 🔴 Germany | **32.44%** |
| Spain | 16.67% |
| France | 16.15% |

> 💡 **Germany has 2x higher churn rate than France and Spain**

---

### 👥 Churn by Gender
| Gender | Churn Rate |
|--------|-----------|
| 🔴 Female | **25.07%** |
| Male | 16.46% |

---

### 🎂 Churn by Age Group
| Age Group | Churn Rate |
|-----------|-----------|
| 🔴 46–60 | **51.12%** |
| 60+ | 24.78% |
| 31–45 | 15.74% |
| 18–30 | 7.52% |

> 💡 **Age 46–60 is the most at-risk group — more than half of them churned!**

---

### 📦 Churn by Number of Products
| Products | Churn Rate |
|----------|-----------|
| 1 | 27.71% |
| 2 | 7.58% |
| 🔴 3 | **82.71%** |
| 🔴 4 | **100.00%** |

> 💡 **Customers with 3–4 products churn at extremely high rates — needs immediate investigation**

---

### ⚡ Churn by Active Membership
| Status | Churn Rate |
|--------|-----------|
| 🔴 Inactive | **26.85%** |
| Active | 14.27% |

---

### 💰 Churn by Balance Segment
| Balance | Churn Rate |
|---------|-----------|
| 🔴 Low (< 50K) | **34.67%** |
| High (100K+) | 25.23% |
| Medium (50K–100K) | 19.88% |
| Zero Balance | 13.82% |

---

### 📈 Churn by Credit Score
| Category | Churn Rate |
|----------|-----------|
| 🔴 Poor (< 580) | **22.02%** |
| Fair (580–669) | 20.56% |
| Excellent (740+) | 20.22% |
| Good (670–739) | 18.62% |

---

### 🚨 Highest Risk Segment (Combined Analysis)
| Geography | Gender | Age Group | Churn Rate |
|-----------|--------|-----------|-----------|
| 🔴 Germany | Female | 46–60 | **69.17%** |
| 🔴 Germany | Male | 46–60 | **65.25%** |
| Germany | Female | Other | 28.48% |

> 💡 **German customers aged 46–60 are the single most critical retention target**

---

## 💼 Business Recommendations

1. **Launch targeted retention campaigns in Germany** — churn is 2x higher than other countries
2. **Design loyalty programs for 46–60 age group** — over half of them are leaving
3. **Investigate 3–4 product customers** — 82–100% churn signals a serious product/service issue
4. **Re-engage inactive members** — inactive customers churn at nearly double the rate of active ones
5. **Monitor low-balance customers** — they show the highest churn propensity

---

## 📁 Project Structure

```
bank-churn-sql-analysis/
│
├── README.md                    ← Project documentation (this file)
└── bank_churn_analysis.sql      ← All SQL queries (cleaning + analysis)
```

---

## 👩‍💻 Author

**Himanshi Dhawan**  
Aspiring Data Analyst | SQL · Tableau · Python  
[LinkedIn](#) · [GitHub](#)

---
