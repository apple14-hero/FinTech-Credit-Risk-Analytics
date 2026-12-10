# 🏦 FinTech Credit Risk & Loan Default Analytics (MySQL + Power BI)

An end-to-end **Credit Risk & Loan Default Analytics** solution analyzing **255,000+ consumer loans ($32.58B portfolio)** to identify high-default borrower segments, quantify Non-Performing Asset (NPA) exposure ($4.29B), and formulate actionable lending policy rules.

---

## 📊 Executive Summary & Portfolio KPIs

| Metric | Value | Business Context |
| :--- | :--- | :--- |
| **Total Loans Analyzed** | **255K** | Full consumer lending portfolio across 5 loan purposes |
| **Total Portfolio Exposure** | **$32.58B** | Total sanctioned principal amount |
| **Overall Default Rate** | **11.61%** | Portfolio-wide historical loan default baseline |
| **Total NPA Exposure** | **$4.29B** | Principal capital at risk from defaulted accounts |
| **Co-Signer Risk Reduction** | **-2.51%** | Overall drop in default rate when a verified co-signer is present |

---

## 🖥️ Dashboard Architecture (2-Page Interactive Report)

### Page 1: Portfolio Overview
![Portfolio Overview](screenshots/portfolio_overview.png)
* **Executive KPI Cards:** Tracks Total Loans (`255K`), Total Portfolio (`$32.58B`), Default Rate (`11.61%`), and NPA Exposure (`$4.29B`) with dynamic filtering by `EmploymentType`, `LoanPurpose`, and `HasCoSigner`.
* **Default Rate by Interest Rate Band:** Highlights a sharp risk jump from **6.61%** (`Low <=8%`) to **17.82%** (`Very High >20%`).
* **Default Rate by Borrower Age Group:** Identifies **18–25 (Young)** borrowers as the highest-risk demographic (**20.76%** default rate vs. **5.50%** for `56+`).
* **Employment Status & Co-Signer Impact:** Compares default rates with and without a co-signer across employment tiers (`Unemployed`: **15.06%** without co-signer vs. **12.05%** with co-signer).
* **Credit Score vs. DTI Risk Matrix (Heatmap):** Compares credit scores against Debt-to-Income (DTI) ratios, pinpointing peak risk (**13.17%**) in the `Poor (<580) × Critical DTI (>0.70)` segment.

### Page 2: Loan Loss Breakdown & Risk Control Actions
![Loan Loss Breakdown & Risk Control Actions](screenshots/risk_control_actions.png)
* **Risk Impact Cards:** Isolates key loss drivers (`20.76%` for `18–25` age group, `17.82%` for `>20%` interest loans, and `-2.51%` portfolio default reduction via co-signers).
* **NPA Exposure ($) by Loan Purpose:** Highlights **Business ($907.68M)** and **Auto ($880.25M)** loans as the top contributors to capital loss (~$1.79B combined).
* **Loan Volume vs. Default Rate % by Credit Score:** Combines volume bars with a default-rate trendline to evaluate risk-adjusted exposure across credit tiers.
* **Actionable Underwriting Recommendations:** Translates analytical findings into three concrete credit-policy rules.

---

## 🛠️ Tech Stack & Workflow

* **Data Preparation & SQL Analysis (MySQL):** Cleaned raw loan records, created risk bands (`Age_Group`, `Credit_Score_Band`, `DTI_Band`, `Interest_Rate_Band`), and built pre-aggregated views (`vw_powerbi_risk_summary`) for fast BI performance.
* **Data Modeling & DAX (Power BI):** Created a dedicated `all_measures` table with dynamic DAX measures (`Default Rate %`, `NPA Exposure`, `Total Portfolio $`, `Co-Signer Risk Drop`).
* **AI-Assisted Workflow:** Leveraged AI tooling to validate business hypotheses, verify DAX formulas, and refine underwriting policy framing.

---

## 📐 Core DAX Measures

```dax
Total Loans = SUM('fintech_credit_risk vw_powerbi_risk_summary'[total_loans])

Total Portfolio $ = SUM('fintech_credit_risk vw_powerbi_risk_summary'[Total_Loan_Amount])

Total Defaulted Loans = SUM('fintech_credit_risk vw_powerbi_risk_summary'[defaulted_loans])

Default Rate % = DIVIDE([Total Defaulted Loans], [Total Loans], 0)

NPA Exposure = SUM('fintech_credit_risk vw_powerbi_risk_summary'[NPA_exposure])

Co-Signer Risk Drop = 
CALCULATE([Default Rate %], 'fintech_credit_risk vw_powerbi_risk_summary'[HasCoSigner] = "Yes") - 
CALCULATE([Default Rate %], 'fintech_credit_risk vw_powerbi_risk_summary'[HasCoSigner] = "No")
