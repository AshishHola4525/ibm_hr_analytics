/*Q8. Department Performance vs. Engagement Matrix (Updated)
Management wants to separate high-performing, engaged employees from high-performing flight risks, while accounting for the dataset's narrow PerformanceRating scale (values 3 and 4 only).
Build a 2x2 Performance vs. Engagement Matrix using:
•	Performance tier: PerformanceRating (3 = Meets Expectations, 4 = Exceeds Expectations).
•	Engagement score: Composite of JobInvolvement, JobSatisfaction, EnvironmentSatisfaction, RelationshipSatisfaction, and WorkLifeBalance.
Produce:
•	Engagement rankings within each department.
•	Employee classification into 4 quadrants: Star Performers (High Perf / High Eng), Flight Risks (High Perf / Low Eng), Engaged Core (Std Perf / High Eng), and At-Risk / Disengaged (Std Perf / Low Eng).
•	Headcount and attrition rate per quadrant by department.
Technical constraints:
•	Define your engagement scoring and High/Low threshold explicitly.
•	Keep performance and satisfaction/engagement as separate dimensions rather than blending them into one score.*/



with employee_performance_engagement_matrix as (
select 
	x.employeenumber,
	x.department,
	x.performancerating,
	x.engagement_score,
case 
when x.engagement_score is null then 'no_engagement_data'
when x.engagement_score>=3 then 'high'
else 'low'
end as engagment,
	x.performance
from
(select 
	employeenumber,
	department,
	performancerating,
	(jobinvolvement+jobsatisfaction+environmentsatisfaction+relationshipsatisfaction+worklifebalance)::numeric/5 as engagement_score,
case
	when performancerating=3 then 'standard'
	when performancerating=4 then 'high'
end as performance
from employees)x
)
,
engagement_ranking as (
select 
	ranking,
	employeenumber,
	department,
	performancerating,
	engagement_score,
	engagment,
	performance,
case 
	when performance is null or engagment is null then 'insufficient_data'
	when performance='high' and engagment='high' then 'star perofrmers'
	when performance='high' and engagment='low' then 'flight risks'
	when performance='standard' and engagment='high' then 'engaged core'
	when performance='standard' and engagment='low' then 'at risk'
end as quadrant
from
(select 
	rank() over (partition by department order by engagement_score desc nulls last) as ranking,
	employeenumber,
	department,
	performancerating,
	engagement_score,
	engagment,
	performance	
from employee_performance_engagement_matrix)x
)
,
department_quadrant_summary as (
select 
	x.department,
	x.quadrant,
	x.total_employee_headcount,
	x.left_count,
	x.left_count*100.0/nullif(x.total_employee_headcount,0) as attrition_rate
from
(select 
	er.department,
	er.quadrant,
	count(*) as total_employee_headcount,
	count(*) filter (where lower(e.attrition)='yes') as left_count
from engagement_ranking as er
join employees as e
on er.department=e.department and er.employeenumber=e.employeenumber
group by er.department,er.quadrant)x
)

select *from department_quadrant_summary
order by department, quadrant;



























