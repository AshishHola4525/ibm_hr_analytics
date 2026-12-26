/*Q5. Salary Ranking Within Departments
HR wants to identify employees with relatively high and low compensation.
For every employee, display:
•	Employee number.
•	Department.
•	Job role.
•	Job level.
•	Monthly income.
•	Salary rank within department.
•	Salary percentile within department.
•	Salary difference from the department average.
•	Salary difference from the department median.
Technical constraints:
•	Rank employees separately within departments.
•	Handle ties consistently.
•	Do not interpret salary rank as employee performance rank.*/


with median as (
select 
	department,
	percentile_cont(0.5) within group (order by monthlyincome) as med
from employees
group by department
)
,	
employee_salary_ranking as (
select 
	x.employeenumber,
	x.department,
	x.jobrole,
	x.joblevel,
	x.monthlyincome,
	x.salary_rank,
	x.dep_percentile,
	x.monthlyincome-x.avg_salary_dept as salary_diff_avg,
	x.monthlyincome-x.med as salary_diff_median
from
(select 
	e.employeenumber,
	e.department,
	e.jobrole,
	e.joblevel,
	e.monthlyincome,
	m.med,
	rank() over (partition by e.department order by e.monthlyincome desc ) as salary_rank,
	percent_rank() over (partition by e.department order by e.monthlyincome ) as dep_percentile,
	avg(e.monthlyincome) over (partition by e.department) as avg_salary_dept
from employees as e
join median as m
on e.department=m.department)x
)


select 
	employeenumber,
	department,
	jobrole,
	joblevel,
	round(monthlyincome::numeric,4) as monthlyincome,
	round(salary_rank::numeric,4) as salary_rank, 
	round(dep_percentile::numeric,4) as dep_percentile,
	round(salary_diff_avg::numeric,4) as salary_diff_avg,
	round(salary_diff_median::numeric,4) as salary_diff_median
from employee_salary_ranking;































