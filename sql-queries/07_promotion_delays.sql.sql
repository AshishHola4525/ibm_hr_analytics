/*Q7. Promotion Delay & Career Progression
HR wants to identify employees who may have experienced slow career progression.
Analyze:
•	Years at the company.
•	Years since last promotion.
•	Years in current role.
•	Job level.
•	Promotion-delay percentage relative to company tenure.
•	Employees with long promotion gaps compared with others at similar job levels.
Identify employees whose promotion gap is unusually high within their department and job level.
Technical constraints:
•	Handle employees with zero years at the company.
•	Do not automatically classify employees with no promotion history as underperformers.
•	Use relative comparisons rather than one universal threshold.*/


with threshold_req as (
select
	employeenumber,
	department,
	joblevel,
	yearssincelastpromotion,
	avg(yearssincelastpromotion) over (partition by department,joblevel) as avg_years,
case 
when yearssincelastpromotion is null then 'no_promotion_data'
when yearssincelastpromotion>avg(yearssincelastpromotion) over (partition by department,joblevel) then 'suspicious'
else 'normal'
end as comparision
from employees)
,
promotion_progression_analysis as (
select
	e.employeenumber,
	e.department,
	e.joblevel,
	e.yearsatcompany,
	e.yearssincelastpromotion,
	e.yearsincurrentrole,
	ROUND(e.yearssincelastpromotion*100.0/nullif(e.yearsatcompany,0),2) as delay_percentage,
	t.avg_years as cohort_avg_years_since_promotion,
	t.comparision
from employees as e
left join threshold_req as t
on t.employeenumber = e.employeenumber
)


select * from promotion_progression_analysis;































