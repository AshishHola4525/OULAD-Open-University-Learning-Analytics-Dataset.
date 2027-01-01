/*Q14. Early Engagement vs. Final Outcome
The university wants to determine whether early learning activity can help identify students at risk.
•	For each student, calculate total VLE clicks during the first 14 days of the presentation.
•	Group students into engagement bands based on early clicks.
•	Calculate the final outcome distribution for each band.
Technical constraint: Define engagement bands explicitly and keep withdrawn students distinct from failed students.
Use the student's matching module presentation when joining final outcomes.*/


with total_count as (select sti.code_module,  sti.code_presentation,  sti.id_student, coalesce(sum(stv.sum_click),0) as total_click_fourten_days
from studentinfo as sti
left join studentvle as stv
on stv.code_module=sti.code_module and  stv.code_presentation= sti.code_presentation and  stv.id_student= sti.id_student and stv.date>=0 and stv.date<=13
group by  sti.code_module,  sti.code_presentation,  sti.id_student)
,
grouping as (
select code_module,code_presentation,id_student,total_click_fourten_days,
case 
when total_click_fourten_days=0 then 'no_engaging'
when total_click_fourten_days>0 and total_click_fourten_days<=20 then 'low_engaging'
when total_click_fourten_days>20 and total_click_fourten_days<=100 then 'moderate_engaging'
when total_click_fourten_days>100 then 'high_engaging'
end as engagement_band
from total_count
)
,
final_outcome as ( select g.code_module,g.code_presentation,g.id_student,g.engagement_band, si.final_result
from grouping as g
join studentinfo as si
on g.code_module=si.code_module and g.code_presentation=si.code_presentation and g.id_student=si.id_student
)
,
total_student_count as (select code_module, code_presentation, engagement_band, final_result,
count(*) as total_count
from final_outcome
group by code_module, code_presentation, engagement_band, final_result)
,
total_band as (select code_module, code_presentation, engagement_band, final_result,total_count,
sum(total_count) over (partition by engagement_band,code_module, code_presentation ) as per_band_count
from total_student_count
)

select code_module, code_presentation, engagement_band, final_result,total_count,per_band_count,
((total_count*100.0)/per_band_count) as final_outcome
from total_band;



















