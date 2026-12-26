/*Q15. Employee Satisfaction & Attrition Relationship
HR wants to identify satisfaction factors associated with employee departures.
Analyze attrition against:
•	Job satisfaction.
•	Environment satisfaction.
•	Relationship satisfaction.
•	Job involvement.
•	Work-life balance.
•	Job role and department.
Produce:
•	Attrition rate by satisfaction level.
•	Attrition rate by combined satisfaction categories.
•	Department-level comparisons.
•	Identification of groups with particularly high attrition.
Technical constraints:
•	Satisfaction scores are ordinal values, not continuous measurements of an exact psychological quantity.
•	Keep departed employees distinct from employees still employed.
•	Avoid unsupported causal conclusions.
*/

with job_satis as (
select 
	jobsatisfaction as level,
	count(*) as total_emp_count,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate
from employees
group by jobsatisfaction
)
,
env_satis as (
select 
	environmentsatisfaction as level,
	count(*) as total_emp_count,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate
from employees
group by environmentsatisfaction
)
,
rel_satis as (
select 
	relationshipsatisfaction as level,
	count(*) as total_emp_count,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate
from employees
group by relationshipsatisfaction
)
,
job_inv as (
select 
	jobinvolvement as level,
	count(*) as total_emp_count ,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate
from employees
group by jobinvolvement
)
,
work_life_bal as (
select 
	worklifebalance as level,
	count(*) as total_emp_count ,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate
from employees
group by worklifebalance
)


select satisfaction_factor,factor_level,total_emp_count,attrition_count,attrition_rate
from
(select  
	'jobsatisfaction'::text as satisfaction_factor ,
	concat(level::text) as factor_level,
	total_emp_count,
	attrition_count,
	attrition_rate from job_satis
union all
select
	'environmentsatisfaction'::text ,
	concat(level::text) as factor_level,
	total_emp_count,
	attrition_count,
	attrition_rate from env_satis
union all
select
	'relationshipsatisfaction'::text ,
	concat(level::text) as factor_level,
	total_emp_count,
	attrition_count,
	attrition_rate from rel_satis
union all
select
	'jobinvolvement'::text ,
	concat(level::text) as factor_level,
	total_emp_count,
	attrition_count,
	attrition_rate from job_inv
union all
select
	'worklifebalance'::text ,
	concat(level::text) as factor_level,
	total_emp_count,
	attrition_count,
	attrition_rate from work_life_bal)
;

