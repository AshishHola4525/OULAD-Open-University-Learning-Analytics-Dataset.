/*Q30. Reproducible Semester Performance Report
Build a reusable analytical report for a selected module presentation.
Include:
•	Student registration and final outcome counts.
•	Assessment performance and submission timeliness.
•	Engagement totals and activity trends.
•	At-risk student counts.
•	Comparisons with the module's other presentations.
•	Data-quality warnings for missing or inconsistent metrics.
Technical constraint: Design the query as a sequence of readable CTEs,
with each CTE responsible for one well-defined grain. Avoid fan-out and make sure every final metric has a clearly defined denominator.*/



with selected_students as (
select code_module, code_presentation, id_student
from studentregistration
)
,
outcome_metrics as (
select code_module, code_presentation,
count(final_result) as students_with_known_outcomes,
count(*) filter (where final_result='Pass') as total_pass,
count(*) filter (where final_result='Fail') as total_fail,
count(*) filter (where final_result='Distinction') as total_distinction,
count(*) filter (where final_result='Withdrawn') as total_withdrawn,
(count(*) filter (where final_result in ('Pass','Distinction')))*100.0/nullif(count(final_result),0) as pass_rate
from studentinfo
group by code_module, code_presentation
)
,
assessment_metrics as (
select a.code_module, a.code_presentation, sta.id_student,
count(*) filter (where sta.date_submitted<>-1) as total_valid_submissions,
avg(sta.score) filter (where sta.date_submitted<>-1) as avg_assessment_score,
count(*) filter (where sta.date_submitted<>-1 and sta.score is null) as missing_score_submissions
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
group by a.code_module, a.code_presentation, sta.id_student
)
,
presentation_assessments as (
select code_module, code_presentation, count(*) as no_of_assessments
from assessments
group by code_module, code_presentation
)
,
timeliness_metrics as (
select a.code_module, a.code_presentation, sta.id_student,
count(*) filter (where a.date>sta.date_submitted) as total_early_submissions,
count(*) filter (where a.date=sta.date_submitted) as total_on_time_submissions,
count(*) filter (where a.date<sta.date_submitted) as total_late_submissions
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
where sta.date_submitted<>-1
group by a.code_module, a.code_presentation, sta.id_student
)
,
engagement_metrics as (
select code_module, code_presentation, id_student,
sum(sum_click) as total_clicks,
count(distinct date) as active_days
from studentvle
group by code_module, code_presentation, id_student
)
,
activity_trends as (
select code_module, code_presentation, date/7 as period,
sum(sum_click) as total_clicks,
count(distinct id_student) as active_students
from studentvle
group by code_module, code_presentation, date/7
)
,
risk_metrics as (
select x.code_module, x.code_presentation, x.id_student,
case
when (x.flag_assessment+x.flag_clicks+x.flag_late)>=2 then 'high_risk'
when (x.flag_assessment+x.flag_clicks+x.flag_late)=1 then 'medium_risk'
else 'low_risk'
end as risk_assessment
from (
select ss.code_module, ss.code_presentation, ss.id_student,
case when am.avg_assessment_score<40 then 1 else 0 end as flag_assessment,
case when coalesce(em.total_clicks,0)<100 then 1 else 0 end as flag_clicks,
case when coalesce(tm.total_late_submissions,0)>=1 then 1 else 0 end as flag_late
from selected_students as ss
left join assessment_metrics as am
on ss.code_module=am.code_module and ss.code_presentation=am.code_presentation and ss.id_student=am.id_student
left join engagement_metrics as em
on ss.code_module=em.code_module and ss.code_presentation=em.code_presentation and ss.id_student=em.id_student
left join timeliness_metrics as tm
on ss.code_module=tm.code_module and ss.code_presentation=tm.code_presentation and ss.id_student=tm.id_student
) as x
)
,
presentation_comparison as (
select ss.code_module, ss.code_presentation,
count(*) as total_students,
avg(am.avg_assessment_score) as avg_assessment_score,
avg(coalesce(em.total_clicks,0)) as avg_clicks_per_student,
om.pass_rate
from selected_students as ss
left join assessment_metrics as am
on ss.code_module=am.code_module and ss.code_presentation=am.code_presentation and ss.id_student=am.id_student
left join engagement_metrics as em
on ss.code_module=em.code_module and ss.code_presentation=em.code_presentation and ss.id_student=em.id_student
join outcome_metrics as om
on ss.code_module=om.code_module and ss.code_presentation=om.code_presentation
group by ss.code_module, ss.code_presentation, om.pass_rate
)
,
assessment_submission_counts as (
select a.id_assessment, a.code_module, a.code_presentation,
count(*) filter (where sta.date_submitted<>-1) as valid_submissions
from assessments as a
left join studentassessment as sta
on a.id_assessment=sta.id_assessment
group by a.id_assessment, a.code_module, a.code_presentation
)
,
timeliness_summary as (
select code_module, code_presentation,
sum(total_early_submissions) as total_early_submissions,
sum(total_on_time_submissions) as total_on_time_submissions,
sum(total_late_submissions) as total_late_submissions
from timeliness_metrics
group by code_module, code_presentation
)
,
risk_summary as (
select code_module, code_presentation,
count(*) filter (where risk_assessment='high_risk') as high_risk_students,
count(*) filter (where risk_assessment='medium_risk') as medium_risk_students,
count(*) filter (where risk_assessment='low_risk') as low_risk_students
from risk_metrics
group by code_module, code_presentation
)
,
trend_summary as (
select code_module, code_presentation,
jsonb_agg( jsonb_build_object( 'period', period,'total_clicks', total_clicks,'active_students', active_students ) order by period ) as activity_trends
from activity_trends
group by code_module, code_presentation
)
,
data_quality as (
select ss.code_module, ss.code_presentation,
count(*) filter (where coalesce(am.total_valid_submissions,0)=0) as students_without_valid_submissions,
count(*) filter (where em.id_student is null) as students_without_vle_activity,
count(*) filter (where am.missing_score_submissions>0) as students_with_missing_scores,
coalesce(max(a.no_valid_submissions),0) as assessments_without_valid_submissions
from selected_students as ss
left join assessment_metrics as am
on ss.code_module=am.code_module and ss.code_presentation=am.code_presentation and ss.id_student=am.id_student
left join engagement_metrics as em
on ss.code_module=em.code_module and ss.code_presentation=em.code_presentation and ss.id_student=em.id_student
left join (
select code_module, code_presentation, count(*) filter (where valid_submissions=0) as no_valid_submissions
from assessment_submission_counts
group by code_module, code_presentation
) as a
on ss.code_module=a.code_module and ss.code_presentation=a.code_presentation
group by ss.code_module, ss.code_presentation
)

select pc.code_module, pc.code_presentation, pc.total_students,
om.total_pass, om.total_fail, om.total_distinction, om.total_withdrawn, om.pass_rate,
pa.no_of_assessments, pc.avg_assessment_score, pc.avg_clicks_per_student,
coalesce(ts.total_early_submissions,0) as total_early_submissions,
coalesce(ts.total_on_time_submissions,0) as total_on_time_submissions,
coalesce(ts.total_late_submissions,0) as total_late_submissions,
coalesce(rs.high_risk_students,0) as high_risk_students,
coalesce(rs.medium_risk_students,0) as medium_risk_students,
coalesce(rs.low_risk_students,0) as low_risk_students,
coalesce(dq.students_without_valid_submissions,0) as students_without_valid_submissions,
coalesce(dq.students_without_vle_activity,0) as students_without_vle_activity,
coalesce(dq.students_with_missing_scores,0) as students_with_missing_scores,
coalesce(dq.assessments_without_valid_submissions,0) as assessments_without_valid_submissions,
tr.activity_trends
from presentation_comparison as pc
join outcome_metrics as om
on pc.code_module=om.code_module and pc.code_presentation=om.code_presentation
left join presentation_assessments as pa
on pc.code_module=pa.code_module and pc.code_presentation=pa.code_presentation
left join timeliness_summary as ts
on pc.code_module=ts.code_module and pc.code_presentation=ts.code_presentation
left join risk_summary as rs
on pc.code_module=rs.code_module and pc.code_presentation=rs.code_presentation
left join data_quality as dq
on pc.code_module=dq.code_module and pc.code_presentation=dq.code_presentation
left join trend_summary as tr
on pc.code_module=tr.code_module and pc.code_presentation=tr.code_presentation
order by pc.code_module, pc.code_presentation;
