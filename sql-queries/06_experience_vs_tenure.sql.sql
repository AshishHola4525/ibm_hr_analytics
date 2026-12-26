/*Q6. Employee Experience vs. Company Tenure
Management wants to understand how employees' overall work experience compares with their time at the current company.
Calculate:
•	Total working years.
•	Years at the current company.
•	Experience before joining the current company.
•	Years in current role.
•	Years since last promotion.
•	Years with current manager.
•	Rank employees by company tenure within each department.
Identify employees with unusually large differences between total experience and company tenure.
Technical constraints:
•	Avoid negative derived experience values.
•	Distinguish previous work experience from current-company tenure.
•	Explain what the derived metrics actually represent.*/


with employee_experience_metrics as (
select 
	employeenumber,
	department,
	totalworkingyears,
	yearsatcompany,
	totalworkingyears-yearsatcompany as experience_before_joining,
	yearsincurrentrole,
	yearssincelastpromotion,
	yearswithcurrmanager,
	rank() over (partition by department order by yearsatcompany desc) as ranking
from employees
)

select *,
case 
when experience_before_joining>10 then 'high_previous_experience'
else 'normal'
end as unusually_large_difference
from employee_experience_metrics;

































