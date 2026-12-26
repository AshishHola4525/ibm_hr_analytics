/*Q2. Employee Distribution & Workforce Composition
Management wants to understand how employees are distributed throughout the organization.
Produce a report by department and job role containing:
•	Employee count.*
•	Percentage of total company workforce.
•	Male and female employee counts.*
•	Attrition count* and rate.
•	Average job level.*
•	Average monthly income.*
•	Percentage of employees working overtime.
Technical constraints:
•	Preserve department and job-role combinations.
•	Percentages must use the correct company-wide or group-level denominator.
•	Do not allow NULL categories to silently disappear from the report.*/


with workforce_composition as (
select 
	x.department,
	x.jobrole,
	x.employee_count,
	x.employee_count*100.0/x.total_employees as percentage_company_workforce,
	x.male_count,
	x.female_count,
	x.attrition_count,
	x.attrition_count*100.0/x.employee_count as attrition_rate,
	x.avg_job_level,
	x.avg_monthly_income,
	x.overtime_count*100.0/x.employee_count as overtime_rate
from
(select 
	department,
	jobrole,
	count(*) as employee_count,
	count(*) filter (where lower(gender)='male') as male_count,
	count(*) filter (where lower(gender)='female') as female_count,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	avg(joblevel) as avg_job_level,
	avg(monthlyincome) as avg_monthly_income,
	count(*) filter (where lower(overtime)='yes') as overtime_count,
	sum(count(*)) over() as total_employees
from employees
group by department,jobrole)x
)

select
    department,
    jobrole,
    employee_count,
    round(percentage_company_workforce, 2) as percentage_company_workforce,
    male_count,
    female_count,
    attrition_count,
    round(attrition_rate, 2) as attrition_rate,
    round(avg_job_level, 2) as avg_job_level,
    round(avg_monthly_income, 2) as avg_monthly_income,
    round(overtime_rate, 2) as overtime_rate
from workforce_composition
order by department, jobrole;





























