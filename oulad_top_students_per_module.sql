/*Q8. Top Performing Students per Module
Find the strongest students in every module presentation.
•	Calculate each student's average assessment score and number of assessments submitted.
•	Rank students within each module presentation.
•	Return the top three students per presentation.
Technical constraint: Use DENSE_RANK() or RANK() according to the tie policy you choose. Require at least three submitted 
assessments to avoid ranking students on a single score.*/

with calculation as (
select x.code_module, x.code_presentation,x.id_student,x.student_avg,x.no_of_ass_submitted
from
(select a.code_module, a.code_presentation,sta.id_student,avg(sta.score) as student_avg, count(distinct(a.id_assessment)) as no_of_ass_submitted
from studentassessment as sta
join assessments as a
on sta.id_assessment=a.id_assessment
group by a.code_module, a.code_presentation,sta.id_student)x                              
where x.no_of_ass_submitted>=3)
,
ranking as ( select  code_module, code_presentation,id_student, student_avg, 
row_number() over (partition by code_module,code_presentation order by student_avg desc,id_student) as ranking_stu
from calculation)

select code_module, code_presentation, id_student, student_avg, ranking_stu
from ranking
where ranking_stu<=3;














