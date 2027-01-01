/*Q9. Student Learning Activity Ranking
The learning analytics team wants to identify highly engaged students.
•	Calculate each student's total clicks, active days, distinct VLE sites visited, and average daily clicks.
•	Rank students within each module presentation by total clicks.
•	Calculate each student's percentage of total clicks in that presentation.
Technical constraint: Aggregate activity at student-presentation level before applying window functions.
Define an active day as a distinct recorded VLE activity date.*/


with total as(
select x.code_module, x.code_presentation, x.id_student,x.total_clicks_student,x.active_days,x.distinct_site_visited,
(total_clicks_student*1.0/active_days) as avg_daily_clicks
from
(select code_module, code_presentation, id_student, 
sum(sum_click) as total_clicks_student, 
count(distinct date) as active_days, 
count(distinct id_site) as distinct_site_visited
from studentvle 
group by code_module, code_presentation, id_student
)x)
,
percentage as (select code_module, code_presentation, sum(sum_click) as total_clicks
from studentvle
group by code_module, code_presentation)
,
ranking_percentage as (
select t.code_module, t.code_presentation, t.id_student, t.total_clicks_student,t.active_days,t.distinct_site_visited,t.avg_daily_clicks,p.total_clicks,
rank() over (partition by t.code_module, t.code_presentation order by t.total_clicks_student desc) as ranking,
((t.total_clicks_student*100.0)/p.total_clicks)as each_stud_tc
from total as t
join percentage as p
on t.code_module=p.code_module AND t.code_presentation=p.code_presentation
)


select code_module,code_presentation,id_student,total_clicks_student,active_days,distinct_site_visited,avg_daily_clicks,total_clicks,
ranking,each_stud_tc
from ranking_percentage;












