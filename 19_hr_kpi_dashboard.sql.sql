/*Q19. Comprehensive HR KPI Dashboard
Management wants one comprehensive company-level report.
Include:
•	Total employees.
•	Attrition count and rate.
•	Average monthly income.
•	Average employee age.
•	Average company tenure.
•	Average total working experience.
•	Average performance rating.
•	Average job satisfaction.
•	Overtime percentage.
•	Promotion-delay metrics.
•	Highest-attrition department.
•	Highest-average-income department.
•	Department with the highest overtime exposure.
Technical constraints:
•	Build separate CTEs for metrics with different grains.
•	Avoid fan-out when combining department and employee-level metrics.
•	Ensure all percentages use clearly defined denominators.
•	The final report must contain one company-level result.*/


with company_metrics as (
select 
	count(*) as total_employees,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate,
	avg(monthlyincome) as avg_monthlyincome,
	avg(age) as avg_age,
	avg(yearsatcompany) as avg_tenure,
	avg(totalworkingyears) as avg_experience,
	avg(performancerating) as avg_performancerating,
	avg(jobsatisfaction) as avg_jobsatisfaction,
	count(*) filter (where lower(overtime)='yes') as overtime_count,
	count(*) filter (where lower(overtime)='yes')*100.0/nullif(count(*),0) as overtime_rate,
	count(*) filter (where yearssincelastpromotion>=5)*100.0/nullif(count(yearssincelastpromotion),0) as promotion_delay
from employees
)
,
department_metrics as (
select
	department,
	count(*) filter (where lower(trim(attrition)) = 'yes') * 100.0/ nullif(count(*), 0) as attrition_dep_rate,
	avg(monthlyincome) as avg_dep_income,
	count(*) filter (where lower(trim(overtime)) = 'yes') * 100.0/ nullif(count(*), 0) as overtime_dep_rate
from employees
group by department
),
ranked_departments as (
select
	department,
	attrition_dep_rate,
	avg_dep_income,
	overtime_dep_rate,
	row_number() over (order by attrition_dep_rate desc nulls last) as rnk_attrition,
	row_number() over (order by avg_dep_income desc nulls last) as rnk_income,
	row_number() over (order by overtime_dep_rate desc nulls last) as rnk_overtime
from department_metrics
)
,
highest as (
select metric,department,value
from
( select 'highest_attrition_rate' as metric, department, round(attrition_dep_rate::numeric, 2) as value
from ranked_departments
where rnk_attrition = 1
union all
select 'highest_avg_monthly_income' as metric, department, round(avg_dep_income::numeric, 2) as value
from ranked_departments
where rnk_income = 1
union all
select 'highest_overtime_rate' as metric, department, round(overtime_dep_rate::numeric, 2) as value
from ranked_departments
where rnk_overtime = 1)x
)

select
    c.*,
    max(case when h.metric = 'highest_attrition_rate' then h.department end) as highest_attrition_dept,
    max(case when h.metric = 'highest_attrition_rate' then h.value end) as highest_attrition_rate,
    max(case when h.metric = 'highest_avg_monthly_income' then h.department end) as highest_income_dept,
    max(case when h.metric = 'highest_avg_monthly_income' then h.value end) as highest_avg_monthly_income,
    max(case when h.metric = 'highest_overtime_rate' then h.department end) as highest_overtime_dept,
    max(case when h.metric = 'highest_overtime_rate' then h.value end) as highest_overtime_rate
from company_metrics c
cross join highest h
group by
    c.total_employees,
    c.attrition_count,
    c.attrition_rate,
    c.avg_monthlyincome,
    c.avg_age,
    c.avg_tenure,
    c.avg_experience,
    c.avg_performancerating,
    c.avg_jobsatisfaction,
    c.overtime_count,
    c.overtime_rate,
    c.promotion_delay;

















