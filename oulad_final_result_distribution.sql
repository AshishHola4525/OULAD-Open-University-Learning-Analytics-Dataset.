/*Q2. Final Result Distribution Dashboard
The university wants to understand student outcomes for every module presentation.
•	Display code_module, code_presentation, and the counts of students receiving Pass, Fail, Distinction, and Withdrawn.
•	Calculate the percentage of students in each outcome category.
•	Include the total number of registered students in each presentation.
Technical constraint: Start from studentinfo. Ensure each student is counted exactly once per presentation.*/


with studentinfoo as (select code_module, code_presentation,count(*) as total, 
count(*) filter (where lower(final_result)='pass') as passed,
count(*) filter (where lower(final_result)='fail') as failed,
count(*) filter (where lower(final_result)='withdrawn') as withdrawned,
count(*) filter (where lower(final_result)='distinction') as distinction
from studentinfo
group by code_module,code_presentation)
,
percentage as(
select x.code_module,x.code_presentation,
x.passed,round((x.passed*100.0)/total::numeric,2) as pass_percentage,
x.failed,round((x.failed*100.0)/total::numeric,2) as failed_percentage,
x.withdrawned,round((x.withdrawned*100.0)/total::numeric,2) as withdraw_percentage,
x.distinction,round((x.distinction*100.0)/total::numeric,2) as distinction_percentage
from
(select code_module,code_presentation,passed,failed,withdrawned,distinction, total
from studentinfoo)x
)

select code_module,code_presentation,passed,pass_percentage,failed,failed_percentage,withdrawned,withdraw_percentage,distinction,
distinction_percentage
from percentage;

















