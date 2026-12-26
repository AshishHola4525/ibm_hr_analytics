/*Q17. Department Benchmarking & Relative Performance
Management wants to compare departments against company-wide workforce benchmarks.
For each department, compare:
•	Average monthly income against the company average.
•	Average job satisfaction against the company average.
•	Attrition rate against the company attrition rate.
•	Average performance rating against the company average.
•	Overtime exposure against the company average.
•	Average employee tenure against the company average.
Rank departments across these metrics and identify departments that perform relatively well or poorly.
Technical constraints:	
•	Calculate company-level benchmarks separately from department-level metrics.
•	Use consistent metric definitions.
•	Do not combine metrics with different scales without normalization.*/


with department_metrics as (
select 
	department,
	avg(monthlyincome) as dep_avg_monthlyincome,
	avg(jobsatisfaction) as dep_avg_jobsatisfaction,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as dep_attrition_rate,
	avg(performancerating) as dep_avg_performancerating,
	count(*) filter (where lower(overtime)='yes')*100.0/nullif(count(*),0) as dep_overtime_rate,
	avg(yearsatcompany) as dep_avg_yearsatcompany
from employees
group by department
)
,
company_metrics as (
select 
	avg(monthlyincome) as avg_monthlyincome,
	avg(jobsatisfaction) as avg_jobsatisfaction,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate,
	avg(performancerating) as avg_performancerating,
	count(*) filter (where lower(overtime)='yes')*100.0/nullif(count(*),0) as overtime_rate,
	avg(yearsatcompany) as avg_yearsatcompany
from employees
)
,
comparision as (
select 
	dm.department,
	dm.dep_avg_monthlyincome-cm.avg_monthlyincome as monthlyincome,
	dm.dep_avg_jobsatisfaction-cm.avg_jobsatisfaction as jobsatisfaction,
	dm.dep_attrition_rate-cm.attrition_rate as attrition_rate,
	dm.dep_avg_performancerating-cm.avg_performancerating as performancerating,
	dm.dep_overtime_rate-cm.overtime_rate as overtime_rate,
	dm.dep_avg_yearsatcompany-cm.avg_yearsatcompany as yearsatcompany
from department_metrics as dm
cross join company_metrics as cm	
)
,
casing_it as (
select
	department,
	monthlyincome,
case 
	when monthlyincome>0 then 'higher' 
	when abs(monthlyincome)<0.01 then 'equal'	
	else 'lower'
end as bechmark_for_monthlyincome,
	jobsatisfaction,
case 
	when jobsatisfaction>0 then 'higher' 
	when abs(jobsatisfaction)<0.01 then 'equal'	
	else 'lower'
end as bechmark_for_jobsatisfaction,
	attrition_rate,
case 
	when attrition_rate>0 then 'worse' 
	when abs(attrition_rate)<0.01 then 'equal'
	else 'lower'
end as bechmark_for_attrition_rate,
	performancerating,
case 
	when performancerating>0 then 'higher' 
	when abs(performancerating)<0.01 then 'equal'
	else 'lower'
end as bechmark_for_performancerating,
	overtime_rate,
case 
	when overtime_rate>0 then 'worse' 
	when abs(overtime_rate)<0.01 then 'equal'
	else 'lower'
end as bechmark_for_overtime_rate,
	yearsatcompany,
case 
	when yearsatcompany>0 then 'higher' 
	when abs(yearsatcompany)<0.01 then 'equal'
	else 'lower'
end as bechmark_for_yearsatcompany
from comparision)
,
ranking_it as (
select 
	department,
	rank() over (order by monthlyincome desc) as income_ranking,
	monthlyincome,
	bechmark_for_monthlyincome,
	rank() over (order by jobsatisfaction desc) as jobsatis_ranking,
	jobsatisfaction,
	bechmark_for_jobsatisfaction,
	rank() over (order by attrition_rate asc) as attrate_ranking,
	attrition_rate,
	bechmark_for_attrition_rate,
	rank() over (order by performancerating desc) as perforrat_ranking,
	performancerating,
	bechmark_for_performancerating,
	rank() over (order by overtime_rate asc) as overtime_ranking,
	overtime_rate,
	bechmark_for_overtime_rate,
	rank() over (order by yearsatcompany desc) as yrscomp_ranking,
	yearsatcompany,
	bechmark_for_yearsatcompany
from casing_it
)

select * from ranking_it;















