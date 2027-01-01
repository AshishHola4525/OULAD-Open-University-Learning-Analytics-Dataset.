/*Q25. Multi-Factor Student Risk Ranking
Create a ranked student risk report for academic support staff.
Combine:
- Final result, where available.
- Assessment average and number of submissions.
- Early VLE clicks and inactive days.
- Missed assessment deadlines.
- Registration and withdrawal      status.
Return a risk score, risk category, and the strongest contributing factors.
Technical constraint: Use separate CTEs to calculate metrics at the student-presentation grain.
Avoid double-counting students or mixing data from different module presentations. Define the scoring rules explicitly.*/


with base_students as (
select distinct code_module, code_presentation, id_student
from studentregistration
)
,
assessment_metrics as (
select a.code_module, a.code_presentation, sta.id_student,
avg(sta.score) filter (where sta.date_submitted <> -1) as assessment_avg,
count(*) filter (where sta.date_submitted <> -1) as valid_submissions
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
group by a.code_module, a.code_presentation, sta.id_student
)
,
early_activity as (
select code_module, code_presentation, id_student,
sum(sum_click) as early_clicks
from studentvle
where date >= 0 and date <= 13
group by code_module, code_presentation, id_student
)
,
early_activity_by_student as (
select bs.code_module, bs.code_presentation, bs.id_student,
coalesce(ea.early_clicks,0) as early_clicks
from base_students as bs
left join early_activity as ea
on bs.code_module=ea.code_module
and bs.code_presentation=ea.code_presentation
and bs.id_student=ea.id_student
)
,
early_activity_percentile as (
select code_module, code_presentation,
percentile_cont(0.25) within group (order by early_clicks) as p25_early_clicks
from early_activity_by_student
group by code_module, code_presentation
)
,
early_activity_scored as (
select ea.code_module, ea.code_presentation, ea.id_student,
ea.early_clicks, ep.p25_early_clicks
from early_activity_by_student as ea
join early_activity_percentile as ep
on ea.code_module=ep.code_module
and ea.code_presentation=ep.code_presentation
)
,
active_metrics as (
select bs.code_module, bs.code_presentation, bs.id_student,
count(distinct sv.date) as total_active_days
from base_students as bs
left join studentvle as sv
on bs.code_module=sv.code_module
and bs.code_presentation=sv.code_presentation
and bs.id_student=sv.id_student
group by bs.code_module, bs.code_presentation, bs.id_student
)
,
inactive_metrics as (
select am.code_module, am.code_presentation, am.id_student,
c.module_presentation_length-am.total_active_days as total_inactive_days
from active_metrics as am
join courses as c
on am.code_module=c.code_module
and am.code_presentation=c.code_presentation
)
,
deadline_metrics as (
select a.code_module, a.code_presentation, sta.id_student,
count(*) filter (where sta.date_submitted=-1) as not_submitted_total,
count(*) filter (where sta.date_submitted>a.date) as late_submission
from studentassessment as sta
join assessments as a
on sta.id_assessment=a.id_assessment
group by a.code_module, a.code_presentation, sta.id_student
)
,
registration_metrics as (
select code_module, code_presentation, id_student,
case
when date_unregistration is not null then 'withdraw'
else 'not_withdraw'
end as status
from studentregistration
)
,
student_result as (
select code_module, code_presentation, id_student, final_result
from studentinfo
)
,
joining as (
select bs.code_module, bs.code_presentation, bs.id_student,
sr.final_result,
am.assessment_avg, am.valid_submissions,
eap.early_clicks, eap.p25_early_clicks,
im.total_inactive_days,
dm.not_submitted_total, dm.late_submission,
rm.status
from base_students as bs
left join assessment_metrics as am
on bs.code_module=am.code_module
and bs.code_presentation=am.code_presentation
and bs.id_student=am.id_student
left join early_activity_scored as eap
on bs.code_module=eap.code_module
and bs.code_presentation=eap.code_presentation
and bs.id_student=eap.id_student
left join inactive_metrics as im
on bs.code_module=im.code_module
and bs.code_presentation=im.code_presentation
and bs.id_student=im.id_student
left join deadline_metrics as dm
on bs.code_module=dm.code_module
and bs.code_presentation=dm.code_presentation
and bs.id_student=dm.id_student
left join registration_metrics as rm
on bs.code_module=rm.code_module
and bs.code_presentation=rm.code_presentation
and bs.id_student=rm.id_student
left join student_result as sr
on bs.code_module=sr.code_module
and bs.code_presentation=sr.code_presentation
and bs.id_student=sr.id_student
)
,
risk_points as (
select code_module, code_presentation, id_student,
case
when assessment_avg is null then null
when assessment_avg<40 then 3
when assessment_avg>=40 and assessment_avg<50 then 2
else 0
end as assessment_avg_points,
case
when valid_submissions is null then null
when valid_submissions=0 then 3
else 0
end as valid_submissions_points,
case
when early_clicks<p25_early_clicks then 2
else 0
end as early_click_points,
case
when total_inactive_days>=14 then 2
else 0
end as total_inactive_days_points,
case
when not_submitted_total is null then null
when not_submitted_total>=2 then 3
when not_submitted_total=1 then 1
else 0
end as not_submitted_total_points,
case
when status is null then null
when status='withdraw' then 3
else 0
end as status_points,
case
when final_result is null then null
when lower(final_result)='fail' then 3
when lower(final_result)='withdrawn' then 4
else 0
end as final_result_points
from joining
)
,
risk_summary as (
select rp.*,
coalesce(assessment_avg_points,0)
+ coalesce(valid_submissions_points,0)
+ coalesce(early_click_points,0)
+ coalesce(total_inactive_days_points,0)
+ coalesce(not_submitted_total_points,0)
+ coalesce(status_points,0)
+ coalesce(final_result_points,0) as risk_score,
num_nonnulls(
assessment_avg_points,
valid_submissions_points,
early_click_points,
total_inactive_days_points,
not_submitted_total_points,
status_points,
final_result_points
) as scored_factors,
concat_ws(', ',
case when assessment_avg_points>0 then 'Low assessment average' end,
case when valid_submissions_points>0 then 'No valid submissions' end,
case when early_click_points>0 then 'Low early VLE activity' end,
case when total_inactive_days_points>0 then 'High inactive days' end,
case when not_submitted_total_points>0 then 'Missed assessment deadlines' end,
case when status_points>0 then 'Registration withdrawal' end,
case when final_result_points>0 then 'Poor final result' end
) as strongest_risk_factors
from risk_points as rp
)
,
risk_categories as (
select *,
case
when scored_factors<7 then 'Incomplete'
when risk_score<=3 then 'Low'
when risk_score<=7 then 'Medium'
when risk_score<=11 then 'High'
else 'Critical'
end as risk_category
from risk_summary
)
,
risk_ranked as (
select *,
case
when scored_factors=7 then
rank() over (
partition by code_module, code_presentation
order by risk_score desc
)
end as risk_rank
from risk_categories
)

select j.code_module, j.code_presentation, j.id_student,
j.final_result,
j.assessment_avg, j.valid_submissions,
j.early_clicks, j.total_inactive_days,
j.not_submitted_total, j.late_submission,
j.status as registration_status,
rr.risk_score, rr.scored_factors,
rr.risk_category, rr.risk_rank,
rr.strongest_risk_factors
from joining as j
join risk_ranked as rr
on j.code_module=rr.code_module
and j.code_presentation=rr.code_presentation
and j.id_student=rr.id_student
order by j.code_module, j.code_presentation, rr.risk_rank nulls last;
