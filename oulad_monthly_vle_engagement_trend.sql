/*Q11. Monthly VLE Engagement Trend
The university wants to monitor student engagement over the duration of each module presentation.
•	Calculate total clicks, distinct active students, and distinct active sites per calendar-relative activity period.
•	Compare each period's clicks with the preceding period.
•	Calculate the percentage change in clicks.
Technical constraint: OULAD's studentvle.date is an integer representing days relative to the start of the module presentation,
not a calendar date. Analyze it accordingly.*/


with total as (
select xx.code_module,xx.code_presentation,xx.current_total_clicks,xx.distinct_active_site,xx.distinct_id_student,xx.active_peroid,nullif(xx.previous_clicks,0) as previous_clicks,
(xx.current_total_clicks-xx.previous_clicks) as difference, (((xx.current_total_clicks-xx.previous_clicks)*100.0)/nullif(xx.previous_clicks,0)) as percentage_change
from
(select x.code_module,x.code_presentation,x.current_total_clicks,x.distinct_active_site,x.distinct_id_student,x.active_peroid,
lag(x.current_total_clicks) over(partition by  x.code_module,x.code_presentation order by x.active_peroid) as previous_clicks
from
(select code_module, code_presentation, sum(sum_click) as current_total_clicks, count(distinct id_site) as distinct_active_site, 
count(distinct id_student) as distinct_id_student, (date/30) as active_peroid
from studentvle
group by code_module, code_presentation,date/30 )x)xx
)


select code_module,code_presentation,current_total_clicks,distinct_active_site,distinct_id_student,active_peroid,previous_clicks,difference,percentage_change
from total;


















