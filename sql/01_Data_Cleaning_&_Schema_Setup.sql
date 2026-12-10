-- Created Database

create database if not exists fintech_credit_risk;
use fintech_credit_risk;

-- Creating Table matching Loan_default.csv

drop table if exists loans_raw;
create table loans_raw (
	LoanID varchar(20) not null,
    Age INT,
    Income INT,
    LoanAmount INT,
    CreditScore INT,
    MonthsEmployed INT,
    NumCreditLines INT,
    InterestRate Decimal(5,2),
    LoanTerm INT,
    DTIRatio decimal(4,2),
    Education varchar(30),
    EmploymentType varchar(30),
    MaritalStatus varchar(20),
    HasMortgage varchar(5),
    HasDependents varchar(5),
    LoanPurpose varchar(30),
    HasCoSigner varchar(5),
    IsDefault tinyint
 	);
    
   SHOW VARIABLES LIKE 'secure_file_priv';
   -- Data Import through Load Data Infile
   
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Loan_default.csv'
INTO TABLE loans_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

select * from loans_raw;

-- Data Quality & Profiling Checks 
select
	count(*) as total_rows,
    count(distinct loanid) as unique_loans,
    sum(case when loanamount <=0 or income <=0 then 1 else 0 end) as invalid_amount,
    sum(case when creditscore not between 300 and 850 then 1 else 0 end) as invalid_creditscores
    from loans_raw;
    
-- Creating Risk Band/Buckets for further use for SQL & Power BI 
create or replace view vw_loans_enriched as 
	select *,
    case
		when age between 18 and 25 then '18-25 (Young)'
        when age between 26 and 35 then  '26-35 (Early Career)'
        when age between 36 and 45 then '36-45 (Mid Career)'
        when age between 46 and 55 then '46-55 (Senior)'
        else'56+ (Pre-Retirement)'
        end as Age_Group,
	case
		when creditscore < 580 then 'Poor (<580)'
        when creditscore between 580 and 669 then 'Fair (580-669)'
        when creditscore between 670 and 739 then 'Good (670-739)'
        else 'Excellent (740+)'
        end as Credit_Score_Band,
	case 
		when interestrate <=8 then 'Low (<=8%)'
        when interestrate <=14 then 'Moderate (8-14%)'
        when interestrate <=20 then 'High (14-20%)'
        else 'Very High (>20%)'
        end as Interest_Rate_Band,
	case
		WHEN DTIRatio <= 0.30 THEN 'Healthy (<=0.30)'
        WHEN DTIRatio <= 0.50 THEN 'Moderate (0.31-0.50)'
        WHEN DTIRatio <= 0.70 THEN 'High (0.51-0.70)'
        ELSE 'Critical (>0.70)'
    END AS DTI_Band
	FROM loans_raw; 

select * from vw_loans_enriched;
        
