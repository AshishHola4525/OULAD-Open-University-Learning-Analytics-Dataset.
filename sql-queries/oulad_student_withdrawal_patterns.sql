/*Q19. Student Withdrawal Pattern Analysis
The university wants to compare withdrawal patterns across module presentations.
•	Calculate registration counts, withdrawal counts, and withdrawal rate.
•	Calculate the average number of days between registration and unregistration for withdrawn students.
•	Compare each presentation's withdrawal rate with the overall rate for its module.
Technical constraint: Use the registration and unregistration fields carefully. Do not interpret NULL 
date_unregistration as a withdrawal, and account for negative relative registration dates.*/

with total_registration as (
select x.code_module, x.code_presentation, x.total_registered,x.total_withdrawl,
((x.total_withdrawl*100.0)/x.total_registered) as withdrawl_rate
from
(select code_module, code_presentation, count(*) as total_registered,
count(*) filter (where date_unregistration is not null) as total_withdrawl
from studentregistration
group by code_module, code_presentation)x
)
,
avg_days as (
select code_module, code_presentation,  avg(date_unregistration-date_registration) as avg_days_betn
from studentregistration
where date_unregistration is not null
group by code_module, code_presentation
)

select x.code_presentation,x.code_module,x.total_registered,x.total_withdrawl,x.withdrawl_rate,x.avg_days_betn,x.overall_rate,
(x.withdrawl_rate-x.overall_rate) as difference
from
(select tr.code_presentation,tr.code_module,tr.total_registered,tr.total_withdrawl,tr.withdrawl_rate,ad.avg_days_betn, 
(sum(tr.total_withdrawl) over(partition by tr.code_module) *100.0)/sum(tr.total_registered)  over(partition by tr.code_module) as overall_rate
from total_registration as tr
join avg_days as ad
on tr.code_module=ad.code_module and tr.code_presentation=ad.code_presentation
)x;












