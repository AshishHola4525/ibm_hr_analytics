/*Q9. Employee Tenure Cohort Analysis
HR wants to understand how employee characteristics differ according to company tenure.
Create tenure cohorts:
•	Less than 1 year.
•	1–2 years.
•	3–5 years.
•	6–10 years.
•	More than 10 years.
For each cohort, calculate:
•	Employee count.
•	Attrition count and rate.
•	Average monthly income.
•	Average job satisfaction.
•	Average performance rating.
•	Average years since last promotion.
Technical constraints:
•	Every employee must belong to exactly one cohort.
•	Define boundaries so that no employee is excluded or counted twice.
•	Include zero-attrition cohorts.*/


with need_to_be_cohorts as (
select 
distinct case
	when yearsatcompany is null then 'unknown'
	when yearsatcompany<1 then 'less than 1 year'
	when yearsatcompany>=1 and yearsatcompany<3 then '1-2 years'
	when yearsatcompany>=3 and yearsatcompany<6 then '3-5 years'
	when yearsatcompany>=6 and yearsatcompany<=10 then '6-10 years'
else 'more than 10 years'
end as tenure_cohorts
from employees
)

,
employee_tenure_cohorts as (
select 
	attrition,
	monthlyincome,
	jobsatisfaction,
	performancerating,
	yearssincelastpromotion,
case
 	when yearsatcompany is null then 'unknown'
	when yearsatcompany<1 then 'less than 1 year'
	when yearsatcompany>=1 and yearsatcompany<3 then '1-2 years'
	when yearsatcompany>=3 and yearsatcompany<6 then '3-5 years'
	when yearsatcompany>=6 and yearsatcompany<=10 then '6-10 years'
else 'more than 10 years'
end as tenure_cohorts
from employees
)
,
calculations as (
select 
	tenure_cohorts,
	count(*) as total_employees,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate,
	avg(monthlyincome) as avg_monthly_income,
	avg(jobsatisfaction) as avg_job_satisfaction,
	avg(performancerating) as avg_performance_rating,
	avg(yearssincelastpromotion) as avg_years_since_promotion
from employee_tenure_cohorts
group by tenure_cohorts
)

select 
	n.tenure_cohorts,
	coalesce(c.total_employees, 0) as total_employees,
	coalesce(c.attrition_count, 0) as attrition_count,
	round(coalesce(c.attrition_rate, 0)::numeric, 2) as attrition_rate,
	round(coalesce(c.avg_monthly_income, 0)::numeric, 2) as avg_monthly_income,
	round(coalesce(c.avg_job_satisfaction, 0)::numeric, 2) as avg_job_satisfaction,
	round(coalesce(c.avg_performance_rating, 0)::numeric, 2) as avg_performance_rating,
	round(coalesce(c.avg_years_since_promotion, 0)::numeric, 2) as avg_years_since_promotion
from need_to_be_cohorts as n
left join calculations as c
on n.tenure_cohorts=c.tenure_cohorts
order by n.tenure_cohorts;


















