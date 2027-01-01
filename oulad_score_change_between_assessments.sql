/*Q7. Student Performance Change Between Assessments
The academic team wants to identify students whose scores improve or deteriorate across assessments.
•	For each student within a module presentation, list assessment ID, assessment date, score, previous score, and score difference.
•	Identify students whose score declined in two consecutive assessment comparisons.
Technical constraint: Use LAG() after establishing a meaningful assessment ordering. Assessment IDs alone should not be treated as chronological dates.*/


with assess as (select a.id_assessment,sta.id_student, a.code_module,a.code_presentation, a.date, sta.score as current_score
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
where sta.score is not null
)


select x.id_assessment,x.id_student, x.code_module,x.code_presentation,x.date,x.current_score,x.first_previous_score,x.second_previous_score,
(x.current_score-x.first_previous_score) as first_score_difference,
(x.first_previous_score-x.second_previous_score) as second_score_difference
from
(select id_assessment, id_student,code_module,code_presentation, date,current_score, 
lag(current_score,1) over (partition by code_module, code_presentation,id_student order by date,id_assessment) as first_previous_score,
lag(current_score,2) over (partition by code_module, code_presentation,id_student order by date,id_assessment) as second_previous_score
from assess)x
where x.current_score<x.first_previous_score AND x.first_previous_score<x.second_previous_score;

























