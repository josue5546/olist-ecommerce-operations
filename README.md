# E-Commerce Operations & Customer Experience Analysis
[← All Portfolio Projects](https://github.com/josue5546/Josue-Portfolio) | [Portfolio Website — EN / FR](https://josue5546.github.io/)

---
### Olist Brazilian Marketplace

**Business Analytics | Operational Performance | Customer Experience | Statistical Analysis**

**Tools:** Excel Power Query · MySQL · Python · Power BI · ChatGPT (AI-assisted workflow)

---

## 1. Project Overview

This project examines operational performance and customer satisfaction using historical data from Olist, a Brazilian e-commerce marketplace.

The aim was to understand why some orders were delivered late, how delivery performance was associated with customer dissatisfaction, and which operational areas could benefit most from management attention.

The analysis brings together data cleaning, SQL queries, statistical testing and Power BI dashboards to turn operational data into practical business insights.

Rather than simply reporting performance figures, the project focuses on identifying meaningful patterns and translating them into evidence-based recommendations.

## 2. Business Challenge

Reliable delivery is an important part of the customer experience in e-commerce. Delays can affect customer satisfaction, create additional pressure on sellers and logistics partners, and potentially damage customer trust.

The central business question was:

**Which operational factors are most strongly associated with late deliveries and poor customer satisfaction, and where should management prioritise improvement efforts?**

The analysis focused on five areas:

- Overall delivery reliability and customer dissatisfaction.
- Order processing and shipping performance.
- Geographical differences and seller-to-customer delivery corridors.
- Seller performance and late-order concentration.
- Order complexity, particularly orders involving multiple sellers.

## 3. Key Performance Indicators

| KPI | Validated Result |
|---|---:|
| Total recorded orders | 99,441 |
| Orders eligible for delivery analysis | 96,470 |
| Late-delivery rate | 6.77% |
| Dissatisfaction rate among late deliveries | 62.47% |
| Dissatisfaction rate among on-time deliveries | 9.31% |
| Dissatisfaction gap | 53.16 percentage points |
| Unadjusted dissatisfaction risk ratio | 6.71× |

These results show a strong association between delivery reliability and customer experience.

The analysis uses defined eligibility rules and different analytical populations where necessary. Full definitions and methodological details are available in the consulting report and documentation.

## 4. Main Findings

### Finding 1 — Late Deliveries Are Strongly Associated with Dissatisfaction

Among reviewed orders eligible for delivery analysis, 62.47% of late deliveries received dissatisfied customer reviews, compared with 9.31% of on-time or early deliveries.

Statistical testing confirmed a strong association between delivery status and customer dissatisfaction.

**Business implication:** Improving delivery reliability should be an operational priority, although further investigation is required to establish which interventions would improve customer outcomes.

### Finding 2 — Shipping Performance Is a Major Area for Investigation

Orders delivered late had substantially longer average shipping durations:

- Late deliveries: 27.88 days.
- On-time deliveries: 8.00 days.

Additionally, 92.93% of late orders in the comparable fulfilment analysis had been handed over for shipping before the promised delivery date.

These findings point to the need for closer investigation of shipping timelines and delivery forecasting. They do not, on their own, establish carrier responsibility.

**Business implication:** Review transport performance, delivery estimates and high-risk shipping corridors.

### Finding 3 — Geographical Delivery Risks Are Uneven

Delivery reliability varied across Brazilian states and seller-to-customer corridors.

Rio de Janeiro recorded a 12.11% late-delivery rate, compared with the overall marketplace rate of 6.77%.

Certain interstate combinations also showed substantially higher late-delivery rates.

**Business implication:** Prioritise geographical investigations using both late-delivery rates and the number of affected orders.

### Finding 4 — Seller Performance Requires Targeted Monitoring

The 15 sellers with the highest late-order volumes accounted for 20.73% of late deliveries within the single-seller analysis.

However, large order volumes do not automatically mean poor seller performance. Comparing late-delivery rates alongside order volumes provides a more balanced assessment.

**Business implication:** Use risk-based seller reviews rather than relying solely on seller rankings by late-order volume.

### Finding 5 — Order Complexity May Affect Customer Experience

Orders involving multiple sellers showed higher observed dissatisfaction rates, including among comparable on-time orders containing two items.

Statistical analysis found that multi-seller orders remained associated with higher dissatisfaction odds after accounting for selected order characteristics.

**Business implication:** Investigate whether multi-seller fulfilment, delivery coordination and customer communication create additional friction.

## 5. Analytical Approach

The project followed a structured analytical workflow.

| Stage | Tools | Work Completed |
|---|---|---|
| Data preparation | Excel Power Query | Cleaning, data-type checks and consolidation of order-level reviews |
| Database management | MySQL | Creating cleaned tables and validating relationships |
| Operational analysis | SQL | Delivery KPIs, fulfilment timings, seller performance and geographical comparisons |
| Statistical analysis | Python | Hypothesis testing, confidence intervals, risk ratios, logistic regression and robustness checks |
| Data visualisation | Power BI | Four-page operational performance and customer experience dashboard |
| Management communication | PowerPoint and PDF | Executive presentation, consulting report and French executive synthesis |

The analytical results were validated before being incorporated into the final reports and dashboard.

## 6. Management Recommendations

Based on the findings, the project proposes four operational priorities:

1. **Improve delivery-risk monitoring:** Identify high-risk delivery corridors and investigate shipping delays.
2. **Introduce targeted seller reviews:** Monitor sellers using appropriate delivery-performance indicators and minimum-volume thresholds.
3. **Review multi-seller fulfilment:** Investigate coordination, delivery communication and customer-experience issues.
4. **Evaluate improvements through controlled pilots:** Introduce measurable success indicators before considering wider implementation.

A proposed 90-day roadmap is included in the executive presentation and full consulting report.

**These recommendations are proposals, not implemented initiatives.** No operational improvements or financial benefits are claimed as achieved results.

---

## 7. Repository Structure & Project Deliverables

The repository is organised into six folders so readers can move easily from the executive findings to the underlying technical work.

| Folder | Description |
|---|---|
| [01 — Executive Materials](./01_Executive_Materials/) | Executive PowerPoint presentation, PDF presentation and French executive synthesis. |
| [02 — Full Report](./02_Full_Report/) | Complete English consulting report, including methodology, analysis, recommendations and Power BI appendix. |
| [03 — Dashboard](./03_Dashboard/) | Four-page Power BI dashboard exported as a PDF for easy viewing. |
| [04 — SQL](./04_SQL/) | Database preparation, data validation, business analysis and Power BI model SQL scripts. |
| [05 — Python](./05_Python/) | Statistical analysis notebook, including hypothesis tests, confidence intervals and regression models. |
| [06 — Documentation](./06_Documentation/) | Dataset sources, selection rationale, cleaning methodology, assumptions and analytical limitations. |

**Suggested starting point:** Begin with the executive presentation for a quick overview, then explore the full report or technical analysis for more detail.

## 8. Use of ChatGPT and AI-Assisted Analysis

## 8. Use of ChatGPT and AI-Assisted Analysis

I used **ChatGPT as an analytical and technical assistant** throughout this project to support my workflow and improve the efficiency of my work.

ChatGPT helped me structure the analytical approach, develop and refine SQL and Python code, troubleshoot technical issues, interpret statistical results, plan the Power BI dashboard, and organise the final reports and presentation materials.

I carried out the practical implementation myself using Excel Power Query, MySQL, Python and Power BI. I executed the queries, performed the analyses, checked the calculations and validated the results before incorporating them into the final deliverables.

I used ChatGPT to support my work, not to replace my involvement in the analytical process. I remained responsible for executing the technical tasks and reviewing the outputs. 

**My objective was also to demonstrate how I can use generative AI effectively in a professional analytical environment**, combining AI-assisted problem-solving with hands-on technical skills, critical thinking and independent verification.

Overall, this approach allowed me to use AI as a productivity and learning tool.

## 9. Data Source and Reproducibility

This project uses the publicly available **Brazilian E-Commerce Public Dataset by Olist**, which contains historical marketplace transactions from 2016–2018.

**Original dataset:** [Olist Brazilian E-Commerce Dataset — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

Seven of the nine original CSV files were selected for the final operational analysis. The payment and detailed geolocation datasets were excluded because they were outside the defined analytical scope.

The original raw data is not duplicated in this repository. Readers can download the dataset from Kaggle and refer to the SQL scripts, Python notebook and project documentation to understand the analytical process.

Some local configurations, file paths and database connection settings may require adjustment for reproducibility.

## 10. Scope and Limitations

This is an independent portfolio project based on publicly available historical data. It was not commissioned by Olist.

The findings are observational and should not be interpreted as proof of causation.

The dataset does not provide complete visibility into operational decisions, carrier disruptions, inventory constraints or customer expectations. Consequently, the recommendations identify areas for further investigation rather than guaranteed improvements.

The historical results should not be treated as an assessment of Olist's current performance.

---

## 11. Project Outcome

The project demonstrates the ability to combine business problem-solving, data preparation, SQL analysis, statistical reasoning, dashboard development and executive communication.

Its main contribution is a structured assessment of how delivery reliability, geographical patterns, seller operations and order characteristics are associated with customer satisfaction.

The final deliverables provide both an accessible management overview and the technical evidence supporting the findings.
