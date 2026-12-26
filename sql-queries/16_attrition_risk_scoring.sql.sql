/*Q16. Employee Attrition Risk Segmentation (Updated)
HR wants an early-warning style report to identify active employee groups with characteristics associated with attrition.
Build a risk model using:
•	Years at company.
•	Years since last promotion.
•	Years with current manager.
•	Overtime.
•	StockOptionLevel (specifically flagging StockOptionLevel = 0).
•	Job satisfaction.
•	Work-life balance.
•	Monthly income relative to job level.
Create individual risk indicators, calculate a total risk score, and classify employees into risk categories (Low, Medium, High) using explicit thresholds.
Technical constraints:
•	Define scoring rules before assigning categories.
•	Avoid double-counting risk indicators.
•	Do not use the Attrition column as an input to predict the same outcome.
•	This is an exploratory risk segmentation, not a validated predictive model.*/


with median as (
select 
	joblevel,
	percentile_cont(0.5) within group (order by monthlyincome) as median
from employees
group by joblevel
)
,
employee_risk_indicators as (
select 
	e.employeenumber,
case 
	when  e.yearsatcompany is null then null
	when e.yearsatcompany<=2 then 1 else 0 end as short_tenure,
case
	when  e.yearssincelastpromotion is null then null
	when e.yearssincelastpromotion>=5 then 1 else 0 end as promotion_delay,
case
	when e.yearswithcurrmanager is null then null
	when e.yearswithcurrmanager>=5 then 1 else 0 end as long_manager_tenure,
case 
	when e.overtime is null then null
	when lower(e.overtime)='yes' then 1 else 0 end as overtime,
case
	when  e.stockoptionlevel is null then null
	when e.stockoptionlevel=0 then 1 else 0 end as no_stock_options,
case 
	when e.jobsatisfaction is null then null
	when e.jobsatisfaction<=2 then 1 else 0 end as low_job_satisfaction,
case
	when  e.worklifebalance is null then null
	when e.worklifebalance<=2 then 1 else 0 end as poor_work_life_balance,
case 
	when  e.monthlyincome is null then null
	when e.monthlyincome<m.median then 1 else 0 end as low_relative_income
from employees as e
join median as m
on e.joblevel=m.joblevel
)
,
calculation as(
select 
	x.employeenumber,
	x.total_score,
case 
	when x.total_score>=0 and x.total_score<=2 then 'low'
	when x.total_score>=3 and x.total_score<=5 then 'medium'
	when x.total_score>=6 and x.total_score<=8 then 'high'
end as risk_category
from
(select 
	employeenumber,
	short_tenure+promotion_delay+overtime+no_stock_options+low_job_satisfaction+poor_work_life_balance+low_relative_income+long_manager_tenure as total_score
from employee_risk_indicators
where short_tenure is not null and
	promotion_delay is not null and
	overtime is not null and
	no_stock_options is not null and
	low_job_satisfaction is not null and
	poor_work_life_balance is not null and
	low_relative_income is not null and
	long_manager_tenure is not null)x
order by x.employeenumber
)

select 
	e.employeenumber,
	c.total_score,
	c.risk_category
from calculation as c
join employees as e
on c.employeenumber=e.employeenumber
where lower(attrition)='no'
order by e.employeenumber;


















