/*Q12. Department Workforce Experience Profile
Management wants to compare the experience composition of different departments.
For each department, calculate:
•	Percentage of employees in each experience cohort.
•	Percentage of employees in each tenure cohort.
•	Average job level.
•	Average years since last promotion.
•	Average monthly income.
•	Attrition rate.
Identify departments with relatively inexperienced workforces and departments with long-tenured workforces.
Technical constraints:
•	Ensure cohort percentages sum appropriately within each department.
•	Use consistent cohort definitions.
•	Keep the employee count denominator explicit.*/



with cohort as (
select 
    department,
    joblevel,
    yearssincelastpromotion,
    monthlyincome,
    attrition,
case 
    when totalworkingyears is null then 'no-data'
    when totalworkingyears<=2 then 'beginner'
    when totalworkingyears<=5 then 'early career'
    when totalworkingyears<=10 then 'mid career'
    when totalworkingyears<=20 then 'experienced'
    else 'highly experienced'
end as experience_cohort,
case 
    when yearsatcompany is null then 'no-data'
    when yearsatcompany<1 then 'less than 1 year'
    when yearsatcompany<=2 then '1-2 years'
    when yearsatcompany<=5 then '3-5 years'
    when yearsatcompany<=10 then '6-10 years'
    else 'more than 10 years'
end as tenure_cohort
from employees
),
department_totals as (
select 
    department,
    count(*) as total_emp_dept
from cohort
group by department
),
experience_profile as (
select 
    department,
    count(*) filter (where experience_cohort='beginner')*100.0/nullif(count(*),0) as beginner_percentage,
    count(*) filter (where experience_cohort='early career')*100.0/nullif(count(*),0) as early_career_percentage,
    count(*) filter (where experience_cohort='mid career')*100.0/nullif(count(*),0) as mid_career_percentage,
    count(*) filter (where experience_cohort='experienced')*100.0/nullif(count(*),0) as experienced_percentage,
    count(*) filter (where experience_cohort='highly experienced')*100.0/nullif(count(*),0) as highly_experienced_percentage,
    count(*) filter (where experience_cohort='no-data')*100.0/nullif(count(*),0) as unknown_experience_percentage
from cohort
group by department
),
tenure_profile as (
select 
    department,
    count(*) filter (where tenure_cohort='less than 1 year')*100.0/nullif(count(*),0) as less_than_1_year_percentage,
    count(*) filter (where tenure_cohort='1-2 years')*100.0/nullif(count(*),0) as tenure_1_2_percentage,
    count(*) filter (where tenure_cohort='3-5 years')*100.0/nullif(count(*),0) as tenure_3_5_percentage,
    count(*) filter (where tenure_cohort='6-10 years')*100.0/nullif(count(*),0) as tenure_6_10_percentage,
    count(*) filter (where tenure_cohort='more than 10 years')*100.0/nullif(count(*),0) as tenure_above_10_percentage,
    count(*) filter (where tenure_cohort='no-data')*100.0/nullif(count(*),0) as unknown_tenure_percentage
from cohort
group by department
),
department_metrics as (
select 
    department,
    avg(joblevel) as avg_job_level,
    avg(yearssincelastpromotion) as avg_years_since_last_promotion,
    avg(monthlyincome) as avg_monthly_income,
    count(*) filter (where lower(attrition)='yes') as attrition_count,
    count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate
from cohort
group by department
)
select 
    dt.department,
    dt.total_emp_dept,
    ep.beginner_percentage,
    ep.early_career_percentage,
    ep.mid_career_percentage,
    ep.experienced_percentage,
    ep.highly_experienced_percentage,
    ep.unknown_experience_percentage,
    tp.less_than_1_year_percentage,
    tp.tenure_1_2_percentage,
    tp.tenure_3_5_percentage,
    tp.tenure_6_10_percentage,
    tp.tenure_above_10_percentage,
    tp.unknown_tenure_percentage,
    dm.avg_job_level,
    dm.avg_years_since_last_promotion,
    dm.avg_monthly_income,
    dm.attrition_count,
    dm.attrition_rate
from department_totals as dt
join experience_profile as ep
on dt.department=ep.department
join tenure_profile as tp
on dt.department=tp.department
join department_metrics as dm
on dt.department=dm.department;





























