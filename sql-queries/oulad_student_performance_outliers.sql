/*Q28. Student Performance Outlier Detection
Identify students whose assessment results are unusually low or high relative to their module presentation.
•	Calculate each student's average assessment score.
•	Calculate the module-presentation average and standard deviation.
•	Calculate a standardized score (z-score) for each student.
•	Flag students whose z-score is below -2 or above +2.
Technical constraint: Aggregate student scores before calculating the presentation-level benchmark. 
Handle presentations with zero standard deviation and students with insufficient valid scores.*/

with student_scores as(select a.code_module, a.code_presentation, sta.id_student, avg(sta.score) as student_avg_score, count(*) as total_submission
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
where sta.date_submitted <> -1
group by a.code_module, a.code_presentation, sta.id_student)
,
avg_stddev as (select  code_module, code_presentation, avg(student_avg_score) as avg_score, stddev(student_avg_score) as deviation_score
from student_scores
where total_submission>=3
group by code_module, code_presentation)
,
z_score as (select  sts.code_module, sts.code_presentation,sts.id_student,sts.student_avg_score,sts.total_submission, asd.avg_score,asd.deviation_score,
(sts.student_avg_score-asd.avg_score)/nullif(asd.deviation_score,0) as z_value
from student_scores as sts
join avg_stddev as asd
on sts.code_module=asd.code_module and  sts.code_presentation=asd.code_presentation
where sts.total_submission>=3
)

select code_module,code_presentation,id_student,round(student_avg_score,2) as student_avg_score,round(avg_score,2) as presentation_avg_score, 
round(deviation_score,2) as presentation_standard_deviation,round(z_value,2) as z_value,
case 
when z_value>=2 then 'positive'
when z_value<=-2 then 'negative'
when z_value>-2 and z_value<2 then 'normal'
end as outlier_status
from z_score;














