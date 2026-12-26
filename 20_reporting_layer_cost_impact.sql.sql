/*Q20. Modular Reporting Layer & Attrition Replacement Cost Analysis (Updated — Final Challenge)
You have been assigned to build a production-style SQL reporting layer for senior management that quantifies the financial impact of attrition and high-risk talent.
Build 3 modular SQL Views (one per grain) and 1 final executive query:
1.	vw_department_summary (Department grain): Headcount, attrition rate, average/median monthly income, overtime exposure, and benchmark variance vs. company average.
2.	vw_employee_risk_segmentation (Employee grain): Active employees with their risk score, risk tier (Low / Medium / High), and key drivers (overtime, zero stock options, low satisfaction, promotion delay).
3.	vw_data_quality_flags (Audit grain): Summary of missing values, inconsistent tenures, and zero-variance columns so leadership knows which metrics are reliable.
4.	Final Executive Query (attrition_cost_impact_report): Combines the views at the department grain to estimate:
o	Historical annualized replacement cost of departed employees (e.g., MonthlyIncome * 12 * 0.50 replacement cost assumption).
o	Projected at-risk replacement cost for active High-risk employees.
o	Total financial exposure ranked by department.
Technical constraints:
•	Each view must have a single, clearly defined grain.
•	Prevent fan-out when joining aggregated views.
•	State all financial assumptions (such as the 50% replacement cost multiplier) explicitly.
•	Do not present associations as causal conclusions.*/


create or replace view vw_department_summary as 
with dep_agg as(
select 
	department,
	count(*) as dep_head_count,
	count(*) filter(where lower(attrition)='yes') as dep_attrition_count,
	count(*) filter(where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate_dep,
	avg(monthlyincome) as avg_monthlyincome,
	percentile_cont(0.5) within group (order by monthlyincome) as median_monthly_income,
	count(*) filter(where lower(overtime)='yes') as overtime_count,
	count(*) filter(where lower(overtime)='yes')*100.0/nullif(count(*),0) as overtime_rate_dep
from employees
group by department
)
,
comp_agg as (
select 
	avg(monthlyincome) as avg_income,
	count(*) filter(where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate
from employees
)
,
final_calculation as (
select 
	d.department,
	d.dep_head_count,
	d.dep_attrition_count,
	d.attrition_rate_dep,
	d.avg_monthlyincome,
	d.median_monthly_income,
	d.overtime_count,
	d.overtime_rate_dep,
	d.avg_monthlyincome-c.avg_income as difference_income,
	d.attrition_rate_dep-c.attrition_rate as difference_att_rate
from dep_agg as d
cross join comp_agg as c
)
select * from final_calculation;



create or replace view vw_employee_risk_segmentation as 
with median as (
select 
	joblevel,
	percentile_cont(0.5) within group (order by monthlyincome) as median
from employees
group by joblevel
)
,
attrition_agg as (
select
	e.employeenumber,
	e.department,
	case 
		when e.yearsatcompany is null then null
		when e.yearsatcompany<=2 then 1 else 0 
	end as short_tenure,
	case
		when e.yearssincelastpromotion is null then null
		when e.yearssincelastpromotion>=5 then 1 else 0 
	end as promotion_delay,
	case
		when e.yearswithcurrmanager is null then null
		when e.yearswithcurrmanager>=5 then 1 else 0 
	end as long_manager_tenure,
	case 
		when e.overtime is null then null
		when lower(e.overtime)='yes' then 1 else 0 
	end as overtime,
	case
		when e.stockoptionlevel is null then null
		when e.stockoptionlevel=0 then 1 else 0 
	end as no_stock_options,
	case 
		when e.jobsatisfaction is null then null
		when e.jobsatisfaction<=2 then 1 else 0 
	end as low_job_satisfaction,
	case
		when e.worklifebalance is null then null
		when e.worklifebalance<=2 then 1 else 0 
	end as poor_work_life_balance,
	case 
		when e.monthlyincome is null or m.median is null then null
		when e.monthlyincome<m.median then 1 else 0 
	end as low_relative_income,
	case
		when e.overtime is null then null
		when lower(e.overtime)='yes' then 1 else 0 
	end as overtime_flag,
	case 
		when e.stockoptionlevel is null then null
		when e.stockoptionlevel=0 then 1 else 0 
	end as zero_stock_options,
	case 
		when e.jobsatisfaction is null then null
		when e.jobsatisfaction<=2 then 1 else 0 
	end as low_jobsatisfaction,
	case 
		when e.yearssincelastpromotion is null then null
		when e.yearssincelastpromotion>=5 then 1 else 0 
	end as promotion_delay_flag
from employees as e
left join median as m
on e.joblevel=m.joblevel
where lower(e.attrition)='no'
)
,
calculation as(
select 
	x.employeenumber,
	x.department,
	x.overtime_flag,
	x.zero_stock_options,
	x.low_jobsatisfaction,
	x.promotion_delay_flag,
	x.total_score,
case 
	when x.total_score between 0 and 2 then 'low'
	when x.total_score between 3 and 5 then 'medium'
	when x.total_score between 6 and 8 then 'high'
end as risk_category
from
(select 
	employeenumber,
	department,
	overtime_flag,
	zero_stock_options,
	low_jobsatisfaction,
	promotion_delay_flag,
	short_tenure+promotion_delay+long_manager_tenure+overtime+
	no_stock_options+low_job_satisfaction+poor_work_life_balance+
	low_relative_income as total_score
from attrition_agg
where short_tenure is not null and
	promotion_delay is not null and
	long_manager_tenure is not null and
	overtime is not null and
	no_stock_options is not null and
	low_job_satisfaction is not null and
	poor_work_life_balance is not null and
	low_relative_income is not null
)x
)
select * from calculation;


create or replace view vw_data_quality_flags as
with missing_values as (
select 
	check_name,issue_category,affected_count
from
(
select 
	'missing_age'::text as check_name,
	'missing_value'::text as issue_category,
	count(*) filter(where age is null) as affected_count
from employees
union all
select 
	'missing_department'::text,
	'missing_value'::text,
	count(*) filter (where department is null or trim(department)='')
from employees
union all
select 
	'missing_jobrole'::text,
	'missing_value'::text,
	count(*) filter (where jobrole is null or trim(jobrole)='')
from employees
union all
select
	'missing_monthlyincome'::text,
	'missing_value'::text,
	count(*) filter (where monthlyincome is null)
from employees
union all
select
	'missing_attrition'::text,
	'missing_value'::text,
	count(*) filter (where attrition is null or trim(attrition)='')
from employees
union all
select
	'missing_totalworkingyears'::text,
	'missing_value'::text,
	count(*) filter (where totalworkingyears is null)
from employees
union all
select
	'missing_yearsatcompany'::text,
	'missing_value'::text,
	count(*) filter (where yearsatcompany is null)
from employees
union all
select 
	'tenure_exceeds_experience'::text,
	'inconsistent_tenure'::text,
	count(*) filter (where totalworkingyears is not null and yearsatcompany is not null and totalworkingyears<yearsatcompany)
from employees
union all
select 
	'role_years_exceeds_company_tenure'::text,
	'inconsistent_tenure'::text,
	count(*) filter (where yearsincurrentrole is not null and yearsatcompany is not null and yearsincurrentrole>yearsatcompany)
from employees
union all
select 
	'manager_years_exceeds_company_tenure'::text,
	'inconsistent_tenure'::text,
	count(*) filter (where yearswithcurrmanager is not null and yearsatcompany is not null and yearswithcurrmanager>yearsatcompany)
from employees
union all
select 
	'employeecount'::text,
	'zerovariance'::text,
	case when count(distinct employeecount)<1 then 1 else 0 end 
from employees
union all
select 
	'over18'::text,
	'zero_variance'::text,
	case when count(distinct over18)<1 then 1 else 0 end
from employees
union all
select 
	'standardhours'::text,
	'zero_variance'::text,
	case when count(distinct standardhours)<1 then 1 else 0 end
from employees
order by issue_category,check_name
)
)
select * from missing_values;



create or replace view attrition_cost_impact_report as
with historical_cost as (
select 
	x.department,
	sum(x.replacement_cost) as dep_his_cost
from
(select 
	employeenumber,
	department,
	monthlyincome*12*0.50 as replacement_cost
from employees
where lower(attrition)='yes')x
group by x.department
)
,
high_risk_cost as (
select
	v.department,
	count(*) high_risk_count,
	sum(e.monthlyincome*12*0.50) as risk_replacement_cost
from vw_employee_risk_segmentation as v
join employees as e
on v.employeenumber=e.employeenumber
where v.risk_category='high'
group by v.department
)
,
final_report as (
select 
	v.department,
	v.avg_monthlyincome,
	v.median_monthly_income,
	v.overtime_rate_dep as overtime_exposure,
	v.difference_income as benchmark_differences,
	coalesce(h.dep_his_cost,0) as historical_replacement_cost,
	coalesce(hr.high_risk_count,0) as high_risk_count,
	coalesce(hr.risk_replacement_cost,0) as projected_replacement_cost,
	coalesce(h.dep_his_cost,0)+coalesce(hr.risk_replacement_cost,0) as total_financial_exposure,
	rank() over (order by coalesce(h.dep_his_cost,0)+coalesce(hr.risk_replacement_cost,0) desc) as department_ranking
from vw_department_summary as v
left join historical_cost as h
on v.department=h.department
left join high_risk_cost as hr
on v.department=hr.department
)

select * from final_report order by department_ranking;














