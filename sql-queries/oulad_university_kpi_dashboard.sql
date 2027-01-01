/*Q27. University KPI Dashboard
Management wants one report per module presentation containing:
•	....Registered students.
•	...Students with at least one assessment submission.
•	Assessment completion rate.
•	....Average assessment score.
•	....Final pass rate, with Pass and Distinction counted as successful outcomes.
•	....Students with VLE activity.
•	Average clicks per registered student.
Technical constraint: Build separate CTEs for student outcomes, submissions, and engagement. 
Define the denominators explicitly and retain module presentations even when a metric has no observations.*/


with registered_students as (select code_module, code_presentation,  count(*) as registered_student
from studentregistration
group by code_module, code_presentation)
,
submissions as (select a.code_module, a.code_presentation, count(distinct sta.id_student) as total_submissions
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
where sta.date_submitted<>-1
group by a.code_module, a.code_presentation)
,
final_pass_rate as (
select x.code_module, x.code_presentation, (x.total_passes*100.0)/x.total_student as rate
from
(select code_module, code_presentation, 
count(*) filter(where lower(final_result) in ('pass','distinction'))as total_passes,count(final_result) as total_student
from studentinfo
group by code_module, code_presentation)x
)
,
vle_engagement as (select code_module,code_presentation, count(distinct id_student) as students_with_vle_activity, sum(sum_click) as total_clicks
from studentvle
group by code_module,code_presentation)
,
avg_ass_score as (select a.code_module, a.code_presentation, avg(sta.score) as avg_score_per_mp
from studentassessment as sta
join assessments as a
on a.id_assessment=sta.id_assessment
where sta.date_submitted <> -1
group by a.code_module, a.code_presentation)




select x.code_module, x.code_presentation,x.registered_student,
coalesce(x.total_submissions,0),
x.rate,
coalesce(x.students_with_vle_activity,0),x.total_clicks,
x.avg_score_per_mp,
(coalesce(x.total_submissions,0)*100.0)/nullif(x.registered_student,0) as completion_rate,
coalesce(x.total_clicks,0)*1.0/nullif(x.registered_student,0) as avg_clicks
from
(select rs.code_module, rs.code_presentation,rs.registered_student,
s.total_submissions,
fpr.rate,
ve.students_with_vle_activity,ve.total_clicks,
aspmp.avg_score_per_mp
from registered_students as rs
left join submissions as s
on rs.code_module=s.code_module and rs.code_presentation=s.code_presentation
left join final_pass_rate as fpr
on rs.code_module=fpr.code_module and rs.code_presentation=fpr.code_presentation
left join vle_engagement as ve
on rs.code_module=ve.code_module and rs.code_presentation=ve.code_presentation
left join avg_ass_score as aspmp
on rs.code_module=aspmp.code_module and rs.code_presentation=aspmp.code_presentation)x;
















