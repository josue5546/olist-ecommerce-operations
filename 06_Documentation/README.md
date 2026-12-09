# Project Documentation & Data Sources

This folder contains supporting information about the dataset, data definitions, analytical methodology, assumptions and limitations. It provides additional context for understanding and reproducing the project's analysis.

# Project Documentation & Dataset Selection

## 1. Dataset Overview

This project uses the **Brazilian E-Commerce Public Dataset by Olist**, a publicly available dataset containing approximately 100,000 orders placed through Brazilian marketplaces between 2016 and 2018.

The dataset provides information about orders, customers, sellers, products, deliveries, payments and customer reviews.

It was selected because it offers a realistic opportunity to analyse how different parts of an e-commerce operation are connected, particularly the relationship between fulfilment performance, delivery reliability and customer satisfaction.

Rather than analysing sales alone, this project focuses on identifying operational risks and developing practical, evidence-based management recommendations.

**Original dataset:** [Brazilian E-Commerce Public Dataset by Olist — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Data provider:** Olist  
**Historical coverage:** 2016–2018  
**Original format:** Nine related CSV files  
**Primary tools:** Excel Power Query, MySQL, Python and Power BI

---

## 2. Dataset Selection

The original Olist dataset includes nine CSV files. For this project, seven were selected and two were excluded.

The selection was based on the project's central analytical question:

**Which operational factors are most strongly associated with late deliveries and poor customer satisfaction, and where should management prioritise improvement efforts?**

### Datasets included

| Dataset | Purpose and reason for selection |
|---|---|
| `olist_orders_dataset.csv` | Provides order status, purchase dates, processing milestones, delivery dates and promised delivery dates. Essential for measuring delivery reliability and fulfilment performance. |
| `olist_order_items_dataset.csv` | Links orders to products and sellers. Used to examine seller-level performance, order complexity and operational patterns. |
| `olist_customers_dataset.csv` | Provides customer location information, including Brazilian states. Used to identify geographical patterns in delivery performance. |
| `olist_sellers_dataset.csv` | Identifies sellers and their locations. Enables seller-performance comparisons and analysis of seller-to-customer state combinations. |
| `olist_products_dataset.csv` | Provides product information and category identifiers. Supports product-category analysis and investigation of order complexity. |
| `olist_order_reviews_dataset.csv` | Provides customer review scores and related information. Used to measure dissatisfaction and investigate its association with delivery performance. |
| `product_category_name_translation.csv` | Translates Portuguese product-category names into English, making category-based findings easier to interpret and communicate. |

### Why these seven datasets were selected

The seven datasets provide the information needed to follow an order from purchase through fulfilment and delivery, while connecting its operational characteristics to customer feedback.

Together, they support five main analytical areas:

1. **Delivery reliability:** Understanding how frequently orders arrive later than promised.
2. **Fulfilment performance:** Comparing processing and shipping durations.
3. **Geographical risk:** Identifying states and seller-to-customer corridors associated with higher late-delivery rates.
4. **Seller and order characteristics:** Examining seller performance, order composition and multi-seller orders.
5. **Customer satisfaction:** Assessing how delivery outcomes and order characteristics are associated with negative reviews.

This approach keeps the analysis focused on operational performance while providing enough information to investigate patterns across different parts of the marketplace.

---

## 3. Datasets Excluded

Two original CSV files were not included in the final analytical model.

### `olist_order_payments_dataset.csv`

This file contains payment-related information, including payment methods, instalments and transaction values.

It was excluded because the project focuses on operational delivery performance and customer satisfaction rather than payment behaviour, revenue or financial performance.

Payment information could support a separate commercial or financial analysis, but it was not necessary to answer the selected management question.

### `olist_geolocation_dataset.csv`

This file contains geographical coordinates associated with Brazilian postal-code prefixes.

It was excluded because the geographical analysis was conducted at state and seller-to-customer state-combination levels, using location information already available in the customer and seller datasets.

A detailed geospatial analysis of distances, postal-code areas or delivery networks would require additional modelling and validation.

Excluding this file allowed the project to maintain a simpler relational structure without losing the state-level information required for its objectives.

**These exclusions define the project's scope; they do not mean the omitted datasets lack analytical value.**

---

## 4. Data Preparation and Cleaning

Data preparation was carried out using Excel Power Query and MySQL.

The objective was to create reliable, consistently structured tables before calculating operational KPIs or building visualisations.

The preparation process included:

- Reviewing field types, missing values and record counts.
- Standardising the analytical tables and checking identifiers.
- Preparing customer-review data at the order level to avoid unintended duplication when joining reviews with orders.
- Checking relationships between orders, customers, products, sellers and reviews.
- Reviewing product-category translation coverage.
- Applying explicit eligibility conditions to delivery and customer-satisfaction calculations.

### Final cleaned tables

| MySQL table | Records |
|---|---:|
| `clean_orders` | 99,441 |
| `clean_order_items` | 112,650 |
| `clean_customers` | 99,441 |
| `clean_sellers` | 3,095 |
| `clean_products` | 32,951 |
| `clean_category_translation` | 71 |
| `clean_reviews_order_level` | 98,673 |

The order-level reviews table contains one consolidated record per reviewed order. The preparation identified 547 orders with multiple review records.

Relationship validation returned no unmatched records for the core joins examined, including orders to customers, order items to orders, items to sellers and products, and consolidated reviews to orders.

This validation helped reduce the risk of incorrect counts and misleading results in the subsequent analysis.

---

## 5. Analytical Methodology

The analytical work was organised around three complementary tools.

### MySQL — Operational analysis

SQL was used to calculate delivery KPIs, fulfilment durations, late-delivery patterns, seller performance, geographical differences and order-level operational characteristics.

It also supported relationship validation and the preparation of analytical tables for Power BI.

### Python — Statistical analysis

Python was used to assess relationships between delivery performance, order characteristics and customer dissatisfaction.

The analysis included chi-square testing, confidence intervals, relative-risk calculations, logistic regression and robustness checks.

These methods provided additional statistical evidence beyond descriptive dashboard comparisons.

### Power BI — Management reporting

Power BI was used to present the validated findings through a four-page management dashboard covering delivery performance, fulfilment and geographical risks, seller and product performance, and customer experience.

The dashboard was designed to make the findings accessible to non-technical decision-makers.

---

## 6. Key Methodological Considerations

Several distinctions are important when interpreting this project:

**Delivery eligibility:** Not every order contains the information needed for every delivery calculation. The main late-delivery KPI uses 96,470 eligible orders, rather than all 99,441 recorded orders.

**Customer satisfaction:** Dissatisfaction is measured using available customer review scores. A review score is a useful customer-experience indicator, but it does not capture every aspect of customer satisfaction.

**Different analytical populations:** Some analyses require additional timestamps, review records or order characteristics. Sample sizes therefore vary depending on the calculation.

**Geographical interpretation:** Seller and customer states are used to examine geographical patterns. These records do not reveal the actual physical routes taken by individual shipments.

**Observational evidence:** Statistical associations do not demonstrate that one operational factor directly caused another. The recommendations identify areas for investigation and potential improvement, not proven causal interventions.

**Historical context:** The dataset covers 2016–2018 and should not be interpreted as evidence of Olist's current operational performance.

---

## 7. Data Source and Reproducibility

The original dataset is not duplicated in this repository.

To access the data:

1. Visit [Olist Brazilian E-Commerce Dataset on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. Download the original dataset and extract the CSV files.
3. Review the SQL scripts in `04_SQL`, beginning with database creation and data preparation.
4. Follow the documented cleaning, validation and analysis procedures.
5. Consult the Python notebook in `05_Python` for the statistical analysis.

The SQL scripts and notebook provide the technical implementation and analytical evidence. Local paths, database connections and environment-specific settings may need adjustment to reproduce the workflow.

Users should follow the source dataset's applicable licensing and usage conditions.

---

## 8. Project Scope and Limitations

This is an independent portfolio study based on publicly available historical data, not a commissioned project undertaken for Olist.

The work aims to demonstrate structured business problem-solving, data preparation, SQL analysis, statistical reasoning, Power BI development and management communication.

The findings provide an evidence-based assessment of operational patterns. However, the available data does not fully explain the underlying causes of delivery delays, such as inventory constraints, carrier disruptions or internal staffing decisions.

Recommendations are therefore presented as proposals for further investigation, testing and performance monitoring. No operational interventions were implemented or measured as part of this project.

---

## 9. Related Project Materials

The remaining repository folders contain the supporting deliverables:

- `01_Executive_Materials` — Executive PowerPoint, presentation PDF and French executive synthesis.
- `02_Full_Report` — Complete consulting report and Power BI appendix.
- `03_Dashboard` — Standalone four-page Power BI dashboard PDF.
- `04_SQL` — Database preparation, validation, operational analysis and Power BI model scripts.
- `05_Python` — Statistical analysis notebook.

These materials allow readers to explore the project at different levels, from a brief executive overview to the detailed technical implementation.
