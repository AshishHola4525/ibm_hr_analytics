/*Q11. Employee Career Stability Analysis
Management wants to identify employees who have remained stable in their current positions versus employees who have changed roles frequently.
Analyze:
•	Years at company.
•	Years in current role.
•	Years since last promotion.
•	Years with current manager.
•	Total working years.
•	Number of companies previously worked.
Create career-stability categories and compare their attrition rates, salary levels, and satisfaction scores.
Technical constraints:
•	Define stability thresholds explicitly.
•	A long tenure does not automatically mean career stagnation.
•	Do not treat NumCompaniesWorked as an exact count of job changes within the current company.*/


with career_stability_metrics as (
select
    employeenumber,
    monthlyincome,
    attrition,
    relationshipsatisfaction,
    jobsatisfaction,
    environmentsatisfaction,
    yearsatcompany as company_tenure,
    yearsincurrentrole as role_stability,
    yearssincelastpromotion as promotion_gap,
    yearswithcurrmanager as manager_stability,
    totalworkingyears as career_experience,
    numcompaniesworked-1 as previous_companies,
case
    when yearsatcompany is null
      or yearsincurrentrole is null
      or yearssincelastpromotion is null
      or yearswithcurrmanager is null
    then 'insufficient_data'

    when yearsincurrentrole>=7
      and yearssincelastpromotion>=7
    then 'highrisk'

    when yearsincurrentrole between 4 and 6
      or yearssincelastpromotion between 3 and 6
      or yearswithcurrmanager between 4 and 6
    then 'watchlist'

    else 'stable'
end as career_stability_category
from employees
)
,
calculation as (
select 
	career_stability_category,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(distinct employeenumber),0) as attrition_rate,
	avg(monthlyincome) as salary_levels,
	avg(relationshipsatisfaction) as satisfaction_scores
from career_stability_metrics
group by career_stability_category
)

select * from calculation;


















