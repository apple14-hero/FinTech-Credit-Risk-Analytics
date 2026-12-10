use fintech_credit_risk;
select * from vw_loans_enriched;
-- Q1. EXECUTIVE PORTFOLIO KPI SUMMARY (Overall Health & NPA Exposure)

select
	count(*) as total_loans,
    sum(isdefault) as defaulted_loans,
    round(avg(isdefault)*100, 2) as default_rate_pct,
    round(sum(loanamount) / 1000000000, 2) as total_portfolio_bn,
    round(sum(case when isdefault = 1 then loanamount else 0 end) / 1000000000, 2) as npa_exposure_bn,
    round(avg(interestrate), 2) as avg_interest_rate,
    round(avg(creditscore), 2) as avg_credit_score
from vw_loans_enriched;
    
-- Q2. INTEREST RATE IMPACT ON DEFAULT RATE (Pricing Risk Analysis)
select 
	interest_rate_band,
	count(*) as total_loans,
	sum(isdefault) as defaulted_loans,
	round(avg(isdefault) * 100, 2) as default_rate_pct,
	round(sum(case when isdefault = 1 then loanamount else 0 end) / 1000000, 2) as npa_exposure_mn
from vw_loans_enriched
group by interest_rate_band
order by default_rate_pct desc;
    
-- Q3. AGE GROUP RISK & RANKING (Using CTE & Window Function DENSE_RANK)
with AgeMetrics as (
	select Age_Group,
		count(*) as total_loans,
		sum(isdefault) as defaulted_loans,
		round(avg(isdefault) * 100, 2) as default_rate_pct,
		round(avg(income), 0) as avg_income
	from vw_loans_enriched
	group by Age_Group
	)
select dense_rank() over(order by default_rate_pct desc) as risk_rank,
	Age_Group,
	total_loans,
	defaulted_loans,
	default_rate_pct,
	avg_income
from AgeMetrics;
        
-- Q4. CREDIT SCORE & DTI RATIO MATRIX (Combined Risk Bucketing)
select
	credit_score_band,
	dti_band,
	count(*) as total_loans,
	sum(isdefault) as defaulted_loans,
	round(avg(isdefault)  * 100, 2) as default_rate_pct
from vw_loans_enriched
group by credit_score_band,  dti_band
order by default_rate_pct desc
limit 10;
        
-- Q5. EMPLOYMENT TYPE & CO-SIGNER PROTECTION EFFECT
select 
	employmenttype,
    hascosigner,
    count(*) as total_loans,
    round(avg(isdefault) * 100, 2) as default_rate_pct,
    round(sum(case when isdefault = 1 then loanamount else 0 end) / 1000000, 2) as npa_exposure_mn
from vw_loans_enriched
group by employmenttype, hascosigner
order by employmenttype, hascosigner;
    
-- Q6. LOAN PURPOSE SHARE OF TOTAL NPA EXPOSURE (Window Function % Share)
with PurposeNPA as (
	select
		loanpurpose,
        count(*) as total_loans,
        sum(isdefault) as defaulted_loans,
        round(avg(isdefault) * 100, 2) as default_rate_pct,
        sum(case when isdefault = 1 then loanamount else 0 end) as npa_amount
	from vw_loans_enriched
    group by loanpurpose
    )
	select 
		loanpurpose,
		total_loans,
		defaulted_loans,
		default_rate_pct,
		round(npa_amount / 1000000, 2) as npa_exposure_mn,
		round(npa_amount *100.0 / sum(npa_amount) over(), 2) as pct_share_of_total_npa
	from PurposeNPA
	order by npa_amount desc;

-- Q7. HIGH-RISK BORROWER SEGMENTATION (Actionable Underwriting Rule Check)
-- Identifies borrowers with Poor Credit (<580) + High Interest (>14%) + Critical DTI (>0.50)
select
	case
		when creditscore < 580 and interestrate > 14 and dtiratio > 0.50 then 'High-Risk Segment (3 Red FLags)'
        else 'Standard / Moderate Segment'
	end as Risk_Tier,
    count(*) as total_loans,
    sum(isdefault) as default_count,
    round(avg(isdefault) * 100, 2) as default_rate_pct,
    round(sum(case when isdefault = 1 then loanamount else 0 end) / 1000000, 2) as npa_exposure_mn
from vw_loans_enriched
group by Risk_Tier;
  
-- Q8. AGGREGATED VIEW FOR FAST POWER BI IMPORT
-- Instead of loading 2.55L raw rows into Power BI, We will connect to this clean view!
create or replace view vw_powerbi_risk_summary as
	select 
		Age_Group,
		Credit_Score_Band,
		Interest_Rate_Band,
		DTI_Band,
		EmploymentType,
		LoanPurpose,
		HasCoSigner,
		HasMortgage,
		Education,
		count(*) as total_loans,
		sum(isdefault) as defaulted_loans,
		sum(loanamount) as Total_Loan_Amount,
		sum(case when isdefault = 1 then loanamount else 0 end) as NPA_exposure,
		sum(income) as Total_Borrower_Income
	from vw_loans_enriched
	group by Age_Group, Credit_Score_Band, Interest_Rate_Band, 
    DTI_Band, EmploymentType, LoanPurpose, HasCoSigner, HasMortgage, Education;
    
select * from vw_powerbi_risk_summary;

    
    
