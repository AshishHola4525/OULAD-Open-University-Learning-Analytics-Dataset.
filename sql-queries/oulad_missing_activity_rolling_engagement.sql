/*Q15. Missing Activity Months & Rolling Engagement
Build a time series of student engagement across each module presentation.
•	Calculate monthly-equivalent click totals for each module presentation.
•	Include periods with zero clicks.
•	Calculate a rolling three-period average of total clicks.
•	Identify periods where clicks fall below the rolling average by at least 30%.
Technical constraint: Generate the full sequence of relative days or defined periods before calculating rolling windows.
A window over only observed activity periods does not represent missing periods as zero.*/


with grain as (select code_module, code_presentation, (module_presentation_length-1)/30 as last_peroid
from courses)
,
all_peroids as (select code_module, code_presentation, generate_series(0,last_peroid) as peroids
from grain)
,
total_click as (select  code_module, code_presentation, (date/30) as peroids,
sum(sum_click) as total_clicks
from studentvle
group by code_module, code_presentation, (date/30))
,
combined_peroids as (select  ap.code_module,  ap.code_presentation, ap.peroids,coalesce(tc.total_clicks,0) as total_clicks
from all_peroids as ap
left join total_click as tc
on ap.code_module=tc.code_module and  ap.code_presentation=tc.code_presentation and ap.peroids=tc.peroids)
,
avg_clicks as (
select x.code_module, x.code_presentation, x.peroids,x.total_clicks,x.rolling_avg
from
(select code_module, code_presentation, peroids,total_clicks,
avg(total_clicks) over(partition by code_module, code_presentation order by peroids rows between 2 preceding and current row) as rolling_avg
from combined_peroids)x
where (((rolling_avg-total_clicks)*100.0)/nullif(rolling_avg,0)) >=30
)


select code_module, code_presentation, peroids,total_clicks,rolling_avg
from avg_clicks;









