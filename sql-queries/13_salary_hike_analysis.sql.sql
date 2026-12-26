/*Q13. Salary Hike Banding & Performance Analysis (Updated)
Management wants to audit how salary increases are structured relative to performance ratings and whether larger hikes are associated 
with lower attrition.
Analyze:
•	Min, max, and average PercentSalaryHike by PerformanceRating to verify whether salary hikes are strictly tiered by performance rating.
•	Salary hike distribution by department and job level.
•	Average monthly income by performance rating.
•	Attrition rate across salary-hike bands within each performance rating to test whether higher hikes correlate with better retention.
Technical constraints:
•	Distinguish current monthly income from percentage salary hike.
•	Compare employees within relevant job levels and performance ratings.
•	Do not assume a salary hike caused a performance improvement or directly prevented attrition.*/


with perofrmance_rating as (
select 
	performancerating,
	min(percentsalaryhike) as min_per_sal_hike,
	max(percentsalaryhike) as max_per_sal_hike,
	avg(percentsalaryhike) as avg_per_sal_hike
from employees
group by performancerating
)
,
salary_hike_distribution as (
select 
	department,
	joblevel,
	count(*) as number_of_employees,
	min(percentsalaryhike) as minimum_hike,
	max(percentsalaryhike) as max_hike,
	avg(percentsalaryhike) as avg_hike
from employees
group by department,joblevel
)
,
performance_income_analysis as (
select 
	performancerating,
	avg(monthlyincome) as avg_income
from employees
group by performancerating
)
,
salary_hike_attrition_analysis as (
select 
	performancerating,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate,
case 
	 when percentsalaryhike>=11 and percentsalaryhike<=14 then 'low'
	 when percentsalaryhike>=15 and percentsalaryhike<=19 then 'medium'
	 when percentsalaryhike>=20 and percentsalaryhike<=25 then 'high'
end as hike_bands
from employees
group by performancerating,
case 
	 when percentsalaryhike>=11 and percentsalaryhike<=14 then 'low'
	 when percentsalaryhike>=15 and percentsalaryhike<=19 then 'medium'
	 when percentsalaryhike>=20 and percentsalaryhike<=25 then 'high'
end
)

select * from salary_hike_attrition_analysis;























