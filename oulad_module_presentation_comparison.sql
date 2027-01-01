/*Q5. Module Presentation Performance Comparison
Management wants to identify module presentations with relatively weak academic results.
•	Calculate the student count, average assessment score, assessment failure rate, and final Fail outcome rate per module presentation.
•	Rank presentations by average score within each module.
•	Display the difference between each presentation's average score and the previous presentation's average score, ordered by presentation period.
Technical constraint: Build separate aggregates for assessment performance and final outcomes. Do not assume that an assessment score of zero means a
final result of Fail.*/

with total_failure as (
select x.code_module,x.code_presentation,x.total_submission ,x.avg_assessment_score,x.total_failure, ((x.total_failure*100.0)/x.total_submission ) as failure_rate
from
(select a.code_module, a.code_presentation, avg(sta.score) as avg_assessment_score, count(*) filter (where sta.score<40) as total_failure,
count( sta.id_assessment) as total_submission 
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
group by a.code_module, a.code_presentation)x
)
,

fail_result as (
select x.code_module, x.code_presentation,x.total_student,x.total_failed, ((x.total_failed*100.0)/x.total_student) as fail_rate
from
(select code_module, code_presentation, count(id_student) as total_student, count(*) filter (where lower(final_result)='fail') as total_failed
from studentinfo
group by code_module, code_presentation)x
)


select xxx.code_module,xxx.code_presentation,xxx.total_student,round((xxx.avg_assessment_score-xxx.lag_avg_assessment_score),2) as difference_avg_score,
xxx.failure_rate,xxx.fail_rate,xxx.rank
from
(select xx.code_module,xx.code_presentation,xx.total_student,xx.avg_assessment_score,xx.failure_rate,xx.fail_rate,xx.rank,
lag(xx.avg_assessment_score) over (partition by code_module order by xx.code_presentation) as lag_avg_assessment_score
from
(select  rank() over (partition by x.code_module order by x.avg_assessment_score desc) as rank,
x.code_module,x.code_presentation,x.total_student,x.avg_assessment_score,x.failure_rate,x.fail_rate
from
(select tf.code_module,tf.code_presentation,fr.total_student ,tf.avg_assessment_score,tf.failure_rate
,fr.fail_rate
from total_failure as tf
join fail_result as fr
on tf.code_module=fr.code_module AND tf.code_presentation=fr.code_presentation
)x)xx)xxx;


















