/*Q22. Student Activity Growth or Decline Streak
Identify students whose learning-platform activity grows across three consecutive active periods.
•	Aggregate clicks by student and period.
•	Identify three consecutive periods where clicks strictly increase.
•	Return student ID, module, presentation, first period, last period, and the three click totals.
Technical constraint: Use LAG() to compare consecutive periods. Distinguish consecutive calendar-relative periods 
from merely consecutive periods in which activity happened.*/



with total_click as (select code_module, code_presentation, id_student,sum(sum_click) as total_current_clicks,  (date/30) as current_period
from studentvle
group by code_module, code_presentation, id_student,date/30)
,
previous as (
select x.code_module, x.code_presentation, x.id_student,x.total_current_clicks,x.current_period,x.first_previous_clicks,x.second_previous_clicks,
x.first_previous_period,x.second_previous_period,
(x.total_current_clicks+x.first_previous_clicks+x.second_previous_clicks) as total_3_clicks,
x.second_previous_period as first_period,
x.current_period as last_period
from
(select code_module, code_presentation, id_student,total_current_clicks,current_period,
lag(total_current_clicks,1) over (partition by code_module, code_presentation, id_student order by current_period) as first_previous_clicks,
lag(total_current_clicks,2) over (partition by code_module, code_presentation, id_student order by current_period) as second_previous_clicks,
lag(current_period,1)  over (partition by code_module, code_presentation, id_student order by current_period) as first_previous_period,
lag(current_period,2)  over (partition by code_module, code_presentation, id_student order by current_period) as second_previous_period
from total_click)x
where x.total_current_clicks>x.first_previous_clicks and x.first_previous_clicks>x.second_previous_clicks
and x.current_period=x.first_previous_period+1 and x.first_previous_period=x.second_previous_period+1)

select code_module, code_presentation, id_student,current_period,total_current_clicks,total_3_clicks,first_period,last_period
from previous;













