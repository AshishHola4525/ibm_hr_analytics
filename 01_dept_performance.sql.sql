/*Q1. Department Workforce Performance Dashboard
Management wants to compare workforce characteristics across departments.
Produce a department-level report containing:
•	Total employees.
•	Number of employees who left.
•	Attrition rate.
•	Average employee age.
•	Average total working experience.
•	Average years at the company.
•	Average monthly income.
•	Average job satisfaction.
Technical constraints:
•	Define the attrition-rate denominator explicitly.
•	Count each employee exactly once.
•	Handle NULL values appropriately in average calculations.
•	Do not confuse total working experience with tenure at the current company.*/


with department_workforce_metrics as (
select 
	x.department,
	x.total_employees,
	x.total_left,
	x.total_left*100.0/nullif(x.total_employees,0) as attrition_rate,
	x.avg_emp_age,
	x.avg_work_exp,
	x.avg_year_at_company,
	x.avg_monthly_income,
	x.avg_job_satisfaction
from
(select 
	department,
	count(distinct employeenumber) as total_employees,
	count(*) filter(where lower(attrition)='yes') as total_left,
	avg(age) as avg_emp_age,
	avg(totalworkingyears) as avg_work_exp,
	avg(yearsatcompany) as avg_year_at_company,
	avg(monthlyincome) as avg_monthly_income,
	avg(jobsatisfaction) as avg_job_satisfaction
from employees
group by department)x
order by department desc
)


select department,
	total_employees,
	total_left,
	attrition_rate,
	avg_emp_age,
	avg_work_exp,
	avg_year_at_company,
	avg_monthly_income,
	avg_job_satisfaction
from department_workforce_metrics;


























