/*Q3. Employee Data Quality & Zero-Variance Audit (Updated)
The HR team wants to identify potential data-quality problems and non-informative columns before using the dataset for management reporting.
Identify:
•	Duplicate employee numbers.
•	Missing values in important employee attributes.
•	Invalid or unexpected categorical values.
•	Constant / zero-variance columns (e.g., EmployeeCount, Over18, StandardHours) that carry no analytical value.
•	Impossible or inconsistent experience and tenure values.
•	Employees whose years in their current role exceed their years at the company.
•	Employees whose years at the company exceed their total working years.
Display issue category, affected employee count (or distinct value count for constant columns), and relevant identifiers where possible.
Technical constraints:
•	This is a diagnostic report; do not modify the data.
•	Distinguish missing values from invalid values.
•	Do not classify legitimate zero values as missing.*/


with duplicate_numbers as (
select 
	x.employeenumber,
	x.number_count
from
(select 
	employeenumber,
	count(*) as number_count
from employees
where employeenumber is not null
group by employeenumber) x
where x.number_count > 1
)
,
affected_employees as (
select 
	employeenumber,
	age,
	department,
	jobrole,
	gender,
	monthlyincome,
	attrition,
	totalworkingyears,
	yearsatcompany
from employees
where 
	age is null or
	department is null or
	jobrole is null or
	gender is null or
	monthlyincome is null or
	attrition is null or
	totalworkingyears is null or
	yearsatcompany is null 
)
,
missing_by_attribute as (
select 
	attribute_name, missing_count
from (
	select 'age' as attribute_name, count(*) filter (where age is null) as missing_count from employees
union all
	select 'department', count(*) filter (where department is null) from employees
union all
	select 'jobrole', count(*) filter (where jobrole is null) from employees
union all
	select 'gender', count(*) filter (where gender is null) from employees
union all
	select 'monthlyincome', count(*) filter (where monthlyincome is null) from employees
union all
	select 'attrition', count(*) filter (where attrition is null) from employees
union all
	select 'totalworkingyears', count(*) filter (where totalworkingyears is null) from employees
union all
	select 'yearsatcompany', count(*) filter (where yearsatcompany is null) from employees
) t
where missing_count > 0
)
,
employee_list as (
select
	employeenumber,
	count(*) over () as total_affected,
	row_number() over (order by employeenumber) as rn
from affected_employees
)
,
attribute_list as (
select 
	attribute_name, missing_count,
	row_number() over (order by missing_count desc) as rn
from missing_by_attribute
)
,
final_result1 as (
select 
	el.employeenumber,
	el.total_affected,
	al.attribute_name,
	al.missing_count
from employee_list as el
full outer join attribute_list as al
on el.rn = al.rn
)
,
invalid_category_audit as (
select 
	attribute_name, unexpected_value, employeenumber, affected_count
from (
	select 'attrition' as attribute_name, attrition::text as unexpected_value, employeenumber,
	count(*) over (partition by attrition) as affected_count from employees where attrition is not null and lower(btrim(attrition)) not in ('yes','no')
union all
	select 'gender' as attribute_name, gender::text as unexpected_value, employeenumber,
	count(*) over (partition by gender) as affected_count from employees where gender is not null and lower(btrim(gender)) not in ('male','female')
union all
	select 'overtime' as attribute_name, overtime::text as unexpected_value, employeenumber,
	count(*) over (partition by overtime) as affected_count from employees where overtime is not null and lower(btrim(overtime)) not in ('yes','no')
union all 
	select 'department' as attribute_name, department::text as unexpected_value, employeenumber,
	count(*) over (partition by department) as affected_count from employees where department is not null and lower(btrim(department)) not in ('sales','research & development','human resources')
union all
	select 'maritalstatus' as attribute_name, maritalstatus::text as unexpected_value, employeenumber,
	count(*) over (partition by maritalstatus) as affected_count from employees where maritalstatus is not null and lower(btrim(maritalstatus)) not in ('single','married','divorced')
) sub
)
,
constant_column_audit as (
select 
	x.attribute_name,
case
	when x.total_count = 1 and x.null_count = 0 then x.const_name
	when x.total_count = 1 and x.null_count > 0 then x.const_name || ' (plus ' || x.null_count || ' nulls)'
	when x.total_count > 1 then 'multiple values'
	else 'all null'
end as const_name,
x.total_count,
case
	when x.total_count > 1 then 'not constant'
	when x.total_count = 1 and x.null_count = 0 then 'constant'
	when x.total_count = 1 and x.null_count > 0 then 'constant_with_nulls'
	when x.total_count = 0 then 'all null'
end as variability_status
from
(
	select 'employeecount' as attribute_name, min(employeecount)::text as const_name,
	count(distinct employeecount) as total_count,
	count(*) filter (where employeecount is null) as null_count from employees
union all
	select 'over18' as attribute_name, min(over18)::text as const_name,
	count(distinct over18) as total_count,
	count(*) filter (where over18 is null) as null_count from employees
union all
	select 'standardhours' as attribute_name, min(standardhours)::text as const_name,
	count(distinct standardhours) as total_count,
	count(*) filter (where standardhours is null) as null_count from employees
) x
)
,
experience_tenure_audit as (
select
	issue_category, employeenumber, value1, value2
from (
	select 'negative_totalworkingyears' as issue_category, employeenumber,
	totalworkingyears::text as value1, null::text as value2 from employees where totalworkingyears < 0
union all
	select 'yearsatcompany_exceeds_totalworkingyears' as issue_category, employeenumber,
	yearsatcompany::text as value1, totalworkingyears::text as value2 from employees where yearsatcompany > totalworkingyears
union all
	select 'negative_yearsatcompany' as issue_category, employeenumber,
	yearsatcompany::text as value1, null::text as value2 from employees where yearsatcompany < 0
union all
	select 'yearsincurrentrole_exceeds_yearsatcompany' as issue_category, employeenumber,
	yearsincurrentrole::text as value1, yearsatcompany::text as value2 from employees where yearsincurrentrole > yearsatcompany
union all
	select 'negative_yearsincurrentrole' as issue_category, employeenumber,
	yearsincurrentrole::text as value1, null::text as value2 from employees where yearsincurrentrole < 0
union all
	select 'yearssincelastpromotion_exceeds_yearsatcompany' as issue_category, employeenumber,
	yearssincelastpromotion::text as value1, yearsatcompany::text as value2 from employees where yearssincelastpromotion > yearsatcompany
union all
	select 'negative_yearssincelastpromotion' as issue_category, employeenumber,
	yearssincelastpromotion::text as value1, null::text as value2 from employees where yearssincelastpromotion < 0
union all
	select 'yearswithcurrmanager_exceeds_yearsatcompany' as issue_category, employeenumber,
	yearswithcurrmanager::text as value1, yearsatcompany::text as value2 from employees where yearswithcurrmanager > yearsatcompany
union all
	select 'negative_yearswithcurrmanager' as issue_category, employeenumber,
	yearswithcurrmanager::text as value1, null::text as value2 from employees where yearswithcurrmanager < 0
) as audit_rows
)


select 'duplicate_employeenumber' as section, employeenumber::text as identifier, number_count::text as metric, null::text as detail
from duplicate_numbers
union all
select 'missing_values_audit', coalesce(employeenumber::text, attribute_name), coalesce(missing_count::text, total_affected::text), attribute_name
from final_result1
union all
select 'invalid_category_audit', employeenumber::text, affected_count::text, attribute_name || '=' || unexpected_value
from invalid_category_audit
union all
select 'constant_column_audit', attribute_name, total_count::text, variability_status || ' (' || const_name || ')'
from constant_column_audit
union all
select 'experience_tenure_audit', employeenumber::text, value1, issue_category || coalesce(' vs ' || value2, '')
from experience_tenure_audit
order by section, identifier;






































