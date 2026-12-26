/*Q18. Employee Profile Clustering Using SQL
HR wants to divide employees into meaningful workforce segments for targeted analysis.
Build employee segments using combinations of:
•	Total working years.
•	Years at company.
•	Monthly income.
•	Job level.
•	Job satisfaction.
•	Performance rating.
•	Overtime status.
Create meaningful employee categories, such as:
•	Experienced and highly compensated.
•	Newer employees with high performance.
•	Long-tenured employees with low satisfaction.
•	Employees with high experience but relatively low job levels.
Compare attrition rates and department distributions across these segments.
Technical constraints:
•	Define the segmentation rules explicitly.
•	Ensure each employee belongs to one intended segment.
•	Handle overlapping conditions carefully.
•	Avoid claiming that these are statistically discovered clusters; they are rule-based SQL segments.*/

with median as (
select 
	percentile_cont(0.5) within group (order by monthlyincome) as median
from employees
)
,
employee_flags as (
select
    e.employeenumber,
    e.department,
    e.attrition,
    e.totalworkingyears,
    case
        when e.totalworkingyears is null then 'unknown'
        when e.totalworkingyears >= 10 then 'experienced'
        when e.totalworkingyears >= 4 then 'midcareer'
        else 'earlycareer'
    end as exp_band,
    e.yearsatcompany,
    case
        when e.yearsatcompany is null then 'unknown'
        when e.yearsatcompany >= 5 then 'longterm'
        when e.yearsatcompany >= 4 then 'established'
        else 'newhire'
    end as tenure_band,
    e.monthlyincome,
    case
        when e.monthlyincome is null or m.median is null then 'unknown'
        when e.monthlyincome >= m.median then 'highpay'
        else 'lowpay'
    end as income_band,
    e.joblevel,
    case
        when e.joblevel is null then 'unknown'
        when e.joblevel >= 3 then 'seniorlevel'
        else 'juniormidlevel'
    end as level_band,
    e.jobsatisfaction,
    case
        when e.jobsatisfaction is null then 'unknown'
        when e.jobsatisfaction >= 3 then 'satisfied'
        else 'unsatisfied'
    end as sat_band,
    e.performancerating,
    case
        when e.performancerating is null then 'unknown'
        when e.performancerating >= 4 then 'topperformer'
        else 'coreperformer'
    end as perf_band,
    e.overtime,
    case
        when e.overtime is null then 'unknown'
        when lower(e.overtime) = 'yes' then 'overtime'
        when lower(e.overtime) = 'no' then 'no_overtime'
        else 'unknown'
    end as overtime_band,
    case
        when e.totalworkingyears is null
          or e.yearsatcompany is null
          or e.monthlyincome is null
          or e.joblevel is null
          or e.jobsatisfaction is null
          or e.performancerating is null
          or e.overtime is null
          or m.median is null
        then 'insufficient_data'

        when e.totalworkingyears >= 10
         and e.monthlyincome >= m.median
        then 'experienced_highly_compensated'

        when e.yearsatcompany <= 2
         and e.performancerating >= 4
        then 'newer_high_performers'

        when e.yearsatcompany >= 5
         and e.jobsatisfaction <= 2
        then 'long_tenured_low_satisfaction'

        when e.totalworkingyears >= 10
         and e.joblevel <= 2
        then 'experienced_lower_joblevel'

        else 'other_profiles'
    end as profile_segment
from employees as e
cross join median as m
)
,
calculation as (
select 
	profile_segment,
	count(*) as total_employees,
	count(*) filter (where lower(attrition)='yes') as attrition_count,
	count(*) filter (where lower(attrition)='yes')*100.0/nullif(count(*),0) as attrition_rate,
	avg(monthlyincome) as avg_monthlyincome,
	avg(jobsatisfaction) as avg_jobsatisfaction,
	avg(performancerating) as avg_performancerating,
	count(*) filter (where lower(overtime)='yes') as overtime_count,
	count(*) filter (where lower(overtime)='yes')*100.0/nullif(count(*),0) as overtime_rate
from employee_flags
group by profile_segment
)
,
department_distribution as (
select
	department,
	profile_segment,
	count(*) as total_employee,
	count(*)*100.0/nullif(count(*) over (partition by department),0) as percentage
from employee_flags
group by department,profile_segment
)
select * from department_distribution;






















