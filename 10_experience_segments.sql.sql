/*Q10. Experience-Based Employee Segmentation
HR wants to understand how employees with different career backgrounds behave within the organization.
Create employee segments based on total working experience. Compare:
•	Employee count.
•	Average company tenure.
•	Average monthly income.
•	Average job level.
•	Average performance rating.
•	Attrition rate.
•	Average number of previous companies worked.
Identify which experience segments have the highest attrition and which have the strongest compensation profiles.
Technical constraints:
•	Distinguish total experience from current-company tenure.
•	Define experience bands explicitly.
•	Avoid interpreting correlation as causation.*/


with total_segments as (
select 
distinct case
	when totalworkingyears is null then 'unknown'
	when totalworkingyears<=2 then 'beginner'
	when totalworkingyears>2 and totalworkingyears<=5 then 'early career'
	when totalworkingyears>5 and totalworkingyears<=10 then 'mid career'
	when totalworkingyears>10 and totalworkingyears<=20 then 'experienced'
	else 'highly experienced'
end as experience_segment
from employees
) 
,
experience_segment_analysis as (
select 
	employeenumber,
	yearsatcompany,
	monthlyincome,
	joblevel,
	performancerating,
	attrition,
	numcompaniesworked,
case
	when e.totalworkingyears is null then 'unknown'
	when e.totalworkingyears<=2 then 'beginner'
	when e.totalworkingyears>2 and e.totalworkingyears<=5 then 'early career'
	when e.totalworkingyears>5 and e.totalworkingyears<=10 then 'mid career'
	when e.totalworkingyears>10 and e.totalworkingyears<=20 then 'experienced'
	else 'highly experienced'
end as experience_segment
from employees as e
)
,
calculation as (
select 
	ts.experience_segment,
	count(esa.employeenumber) as total_employees,
	avg(esa.yearsatcompany) as avg_comp_tenure,
	avg(esa.monthlyincome) as avg_monthly_income,
	avg(esa.joblevel) as avg_job_level,
	avg(esa.performancerating) as avg_performance_rating,
	count(esa.employeenumber) filter (where lower(esa.attrition)='yes')*100.0/nullif(count(esa.yearsatcompany),0) as attrition_rate,
	avg(esa.numcompaniesworked) as avg_previous_companies_worked
from total_segments as ts
left join experience_segment_analysis as esa
on ts.experience_segment=esa.experience_segment
group by ts.experience_segment
)

select * from calculation;


















