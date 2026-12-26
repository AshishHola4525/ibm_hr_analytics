/*Q4. Salary Distribution, Stock Options & Compensation Inequality (Updated)
Management wants to understand how total compensation is distributed across the company.
Calculate:
•	Average, median, minimum, and maximum monthly income. *
•	Salary standard deviation. *
•	Salary distribution by department and job level.
•	Difference between average and median salary. *
•	Percentage of employees earning above their department's average salary.*
•	Highest and lowest salary concentration by department.*
•	Distribution of StockOptionLevel across departments and job levels, 
and how attrition compares between employees with StockOptionLevel = 0 vs. > 0.
Technical constraints:
•	Compare employees within appropriate organizational groups.
•	Avoid using average salary alone to describe the distribution.
•	Handle salary outliers and skewed distributions carefully.*/


with company_level_metrics as (
select 
	x.avg_monthly_income,
	x.median,
	x.minimum_monthly_income,
	x.maximun_monthly_income,
	x.salary_stand_dev,
	x.avg_monthly_income-x.median as difference
from
(select 
	avg(monthlyincome) as avg_monthly_income,
	percentile_cont(0.5) WITHIN GROUP (ORDER BY monthlyincome) as median,
	min(monthlyincome) as minimum_monthly_income,
	max(monthlyincome) as maximun_monthly_income,
	stddev(monthlyincome) as salary_stand_dev
from employees)x
)
,
dept_avg as (
select
	department,
	avg(monthlyincome) as dept_avg_income
from employees
group by department
)
,
department_level_metrics as (
select 
    x.department,
    x.avg_monthly_income,
    x.median,
    x.minimum_monthly_income,
    x.maximun_monthly_income,
    x.salary_stand_dev,
    x.high_salary_count*100.0/nullif(x.total_employee,0) as percent_emp_high_salary,
    x.higher_salary,
    x.lower_salary,
    x.top_salary_count,
    x.bottom_salary_count,
    x.top_salary_count*100.0/nullif(x.total_employee,0) as top_salary_percentage,
    x.bottom_salary_count*100.0/nullif(x.total_employee,0) as bottom_salary_percentage
from
(select 
    e.department,
    avg(e.monthlyincome) as avg_monthly_income,
    percentile_cont(0.5) within group (order by e.monthlyincome) as median,
    min(e.monthlyincome) as minimum_monthly_income,
    max(e.monthlyincome) as maximun_monthly_income,
    stddev(e.monthlyincome) as salary_stand_dev,
    count(*) as total_employee,
    count(*) filter (where e.monthlyincome>da.dept_avg_income) as high_salary_count,
    percentile_cont(0.75) within group (order by e.monthlyincome) as higher_salary,
    percentile_cont(0.25) within group (order by e.monthlyincome) as lower_salary,
    count(*) filter (where e.monthlyincome>=da.higher_salary) as top_salary_count,
    count(*) filter (where e.monthlyincome<=da.lower_salary) as bottom_salary_count
from employees as e
join dept_avg as da
on e.department=da.department
group by e.department)x
)
,
department_job_level_metrics as (
select 
	department,
	joblevel,
	avg(monthlyincome) as avg_monthly_income,
	percentile_cont(0.5) WITHIN GROUP (ORDER BY monthlyincome) as median,
	min(monthlyincome) as minimum_monthly_income,
	max(monthlyincome) as maximun_monthly_income,
	stddev(monthlyincome) as salary_stand_dev
from employees
group by department,joblevel
)
,
stock_option_distribution as (
select 
    department,
    joblevel,
    stockoptionlevel,
    count(*) as total_count,
    count(*)*100.0/nullif(
        sum(count(*)) over (partition by department, joblevel),0
    ) as percentage_employee
from employees
group by department,joblevel,stockoptionlevel
)
,
stock_option_attrition as (
select 
	x.stockoptionlevel,
	x.total_employee,
	x.attrition_count,
	x.attrition_count*100.0/nullif(x.total_employee,0) as attrition_rate
from
(select 
case 
when stockoptionlevel=0 then 'zero'
when stockoptionlevel>0 then 'higherthanzero'
else 'other'
end as stockoptionlevel,
	count(distinct employeenumber) as total_employee,
	count(distinct employeenumber) filter (where lower(attrition)='yes') as attrition_count
from employees
group by 
case 
when stockoptionlevel=0 then 'zero'
when stockoptionlevel>0 then 'higherthanzero'
else 'other'
end)x
)
































