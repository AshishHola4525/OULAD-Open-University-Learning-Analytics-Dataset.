/*Q3. Assessment Completion & Missing Scores
Identify assessment completion patterns across all module presentations.
•	Display each assessment's ID, module, presentation, assessment type, and deadline.
•	Calculate the number of submitted assessments, the number of distinct students submitting, and average score.
•	Include assessments with no recorded submissions.
Technical constraint: Preserve assessments without matching submission records. Distinguish between no submission record and a submission whose score is NULL.*/


select a.id_assessment,a.code_module,a.code_presentation,a.assessment_type,a.date, 
count(*) filter (where s.id_student is not null)as total_submitted, count(distinct(s.id_student)) as distinct_count, avg(s.score) as avg_score
from assessments as a
left join studentassessment as s
on a.id_assessment=s.id_assessment
group by  a.id_assessment,a.code_module,a.code_presentation,a.assessment_type,a.date

order by  a.id_assessment;





















