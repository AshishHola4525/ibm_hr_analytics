/*Q14. Work-Life Strain (Overtime, Travel & Commute) & Attrition (Updated)
HR wants to understand whether work-life strain—combining overtime, business travel, and commute distance—is associated with employee attrition.
Calculate:
•	Overtime employee count and percentage.
•	Average monthly income and work-life balance for overtime vs. non-overtime employees.
•	Attrition rate for overtime vs. non-overtime employees.
•	Attrition rate across BusinessTravel frequency (Non-Travel, Travel_Rarely, Travel_Frequently) and DistanceFromHome bands.
•	Combined high-strain group analysis (e.g., OverTime = 'Yes' + Travel_Frequently or long commute).
•	Department-level and job-role-level overtime exposure.
Identify departments and roles with high work-life strain and elevated attrition.
Technical constraints:
•	Compare groups at the correct department and job-role levels.
•	Do not interpret overtime or travel as a direct cause of attrition.
•	Handle small group sizes carefully (flag low-count segments).*/


with ovetimemetrics as (
select
	overtime,
	count(*) filter (where lower(overtime)='yes') as overtime_count,
	count(*) filter (where lower(overtime)='yes')*100.0/nullif(count(distinct employeenumber),0) as total_pvertime_employees,
	avg(monthlyincome) as avg_monthly_income,
	avg(worklifebalance) as avg_worklife_balance,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate
from employees
group by overtime)
,
attrition_business as (
select 
	businesstravel,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate_business
from employees
group by businesstravel
)
,
high_strain_metrics as (
select
	employeenumber,
	attrition,
	worklifebalance,
	monthlyincome,
case	
	when lower(trim(overtime)) = 'yes' and lower(trim(businesstravel)) = 'travel_frequently' and distancefromhome >= 20 then 'high'
	when ((lower(trim(overtime)) = 'yes' and lower(trim(businesstravel)) = 'travel_frequently')
		or (lower(trim(overtime)) = 'yes' and distancefromhome >= 20)
		or (lower(trim(businesstravel)) = 'travel_frequently' and distancefromhome >= 20)) then 'moderate'
when overtime is null or businesstravel is null or distancefromhome is null then 'unknown'
else 'low'
end as strain
from employees
)
,
strain_group_analysis as (
select 
	strain,
	count(employeenumber) as employee_count,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate,
	avg(worklifebalance) as avg_worklifebalance,
	avg(monthlyincome) as avg_monthlyincome
from high_strain_metrics 
group by strain
)
,
department_role_overtime_analysis as (
select 
	department,
	jobrole,
	count(*) as total_employee,
	count(*) filter (where lower(overtime)='yes') as overtime_emp_count,
	count(*) filter (where lower(overtime)='yes')*100.0/nullif(count(*),0) as overtime_percentage,
	count(*) filter (where lower(overtime)='yes' and lower(attrition)='yes')*100.0/nullif(count(*) filter (where lower(overtime)='yes'),0) as attrition_rate_overtime
from employees
group by department,jobrole
)


select * from department_role_overtime_analysis;






















