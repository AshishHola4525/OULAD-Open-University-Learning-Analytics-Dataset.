/*Q17. Assessment Submission Timeliness
Management wants to compare on-time and late submissions across assessment types.
•	Calculate the number of submissions, on-time submissions, late submissions, and average days late per assessment type.
•	Calculate the late submission percentage.
•	Rank assessment types by late submission rate.
Technical constraint: Compare studentassessment.date_submitted with assessments.date only when the deadline is available. 
Verify the dataset's meaning of the relative date fields before defining timeliness.*/


with total as ( select  a.assessment_type,count(*) as total_submission, 
count(*) filter(where a.date>=sta.date_submitted) as on_time_submisstion,
count(*) filter(where a.date<sta.date_submitted) as late_submission,
avg(sta.date_submitted - a.date) filter (where a.date < sta.date_submitted) as avg_date
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
where sta.date_submitted <> -1 and a.date is not null
group by  a.assessment_type
)
,
ranking_late_submission as (
select x.assessment_type, x.total_submission,x.on_time_submisstion,x.late_submission,x.late_submission_percentage,x.avg_date,
row_number() over (order by x.late_submission_percentage desc) as ranking
from
(select assessment_type, total_submission,on_time_submisstion,late_submission,
((late_submission*100.0)/total_submission) as late_submission_percentage,avg_date
from total)x)


select  assessment_type, total_submission,on_time_submisstion,late_submission,late_submission_percentage,avg_date,ranking
from ranking_late_submission;

















