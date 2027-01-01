/*Q18. VLE Activity Type Effectiveness
Determine which learning-platform activity types receive the most engagement.
•	Calculate total clicks, distinct active students, and average clicks per active student by activity type.
•	Compare engagement across module presentations.
•	Rank activity types within each module presentation.
Technical constraint: Join studentvle to vle using id_site, code_module, and code_presentation. 
The same site ID may appear in different presentations, so joining only on id_site can create incorrect matches.*/

with total as (
select x.activity_type,x.code_module,x.code_presentation,x.total_student,x.total_click,x.total_click*1.0/x.total_student as avg_click
from
(select v.activity_type,v.code_module,v.code_presentation, count(distinct stv.id_student) as total_student, sum(stv.sum_click) as total_click
from vle as v
join studentvle as stv
on v.code_module=stv.code_module and v.code_presentation=stv.code_presentation and v.id_site=stv.id_site
group by v.activity_type,v.code_module,v.code_presentation)x
)
,
ranking as ( select activity_type,code_module,code_presentation,total_student,total_click, avg_click,
rank() over (partition by code_module,code_presentation order by total_click desc) as total_click_ranking,
rank() over (partition by code_module,code_presentation order by avg_click desc) as total_avg_ranking
from total
)

select activity_type,code_module,code_presentation,total_student,total_click, avg_click,total_click_ranking,total_avg_ranking
from ranking
order by activity_type;


















