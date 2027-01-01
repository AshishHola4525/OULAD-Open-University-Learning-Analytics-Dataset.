/*Q1. Student Assessment Performance per Course
Management wants to compare academic performance across modules and presentations.
•	Display code_module, code_presentation, number of assessed students, average assessment score, highest score, and lowest score.
•	Include only valid, non-NULL scores in the score calculations.
•	Report the number of distinct students who submitted at least one assessment.
Technical constraint: Join studentassessment to assessments and associate students with the correct module and presentation.
Do not count assessment submissions as unique students.*/


with ass as (select a.code_module, a.code_presentation, count(distinct(s.id_student)) as total_ass_stud, avg(score)  as avg_score,
max(score) as highest_score, min(score) as lowest_score
from studentassessment as s
join assessments as a
on a.id_assessment=s.id_assessment
group by  a.code_module, a.code_presentation)

select code_module,code_presentation, total_ass_stud, round(avg_score,2), highest_score, lowest_score
from ass
order by code_module, code_presentation;











