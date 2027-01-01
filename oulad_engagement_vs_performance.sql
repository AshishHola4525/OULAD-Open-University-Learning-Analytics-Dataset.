/*Q4. Student Engagement vs. Academic Performance
The university wants to compare learning-platform activity with assessment performance.
•	For each student in each module presentation, calculate total VLE clicks, number of distinct VLE sites visited, number of assessment
submissions, and average assessment score.
•	Include students who have VLE activity but no assessment submissions, as well as students with submissions but no VLE activity.
Technical constraint: Aggregate studentvle and studentassessment separately at the student-module-presentation grain before joining.
Prevent click records from multiplying assessment submissions.*/

with countvle as (
select s.code_module,s.code_presentation,s.id_student, count(distinct(s.id_site)) as unique_visited, sum(sum_click)as sum_click
from studentvle as s
group by s.code_module,s.code_presentation,s.id_student
)
,
total as ( select a.code_module,a.code_presentation,sta.id_student, count(a.id_assessment)  as total_count, avg(sta.score) as avg_score
from studentassessment as sta
join assessments as a
on sta.id_assessment=a.id_assessment
group by a.code_module,a.code_presentation,sta.id_student)

select COALESCE(c.code_module,t.code_module) as code_module ,COALESCE(c.code_presentation,t.code_presentation) as code_presentation,
COALESCE(c.id_student,t.id_student) as id_student,c.unique_visited,c.sum_click,t.total_count,t.avg_score
from countvle as c
full outer join total as t
on c.code_module=t.code_module AND c.code_presentation=t.code_presentation AND c.id_student=t.id_student;


















