/*Q20. Academic Performance Consistency
Identify students with consistently strong or inconsistent assessment results.
•	Calculate each student's average score, standard deviation, highest score, and lowest score.
•	Calculate the gap between the highest and lowest scores.
•	Rank students by average score while separately identifying those with high score variability.
Technical constraint: Require a minimum number of valid scores. A high average alone does not imply consistent performance.*/


with score as (
select x.id_student,x.code_module,x.code_presentation, x.indiv_avg_score, x.S_D,  x.highest_score, x.lowest_score, (x.highest_score- x.lowest_score) as gap
from
(select sta.id_student,a.code_module, a.code_presentation, avg(sta.score) as indiv_avg_score,
stddev(sta.score) as S_D, max(sta.score) as highest_score, min(sta.score) as lowest_score
from studentassessment as sta
join assessments as a
on sta.id_assessment=a.id_assessment
group by sta.id_student,a.code_module, a.code_presentation
having count(sta.score) >=3)x
)
,
ranking as (select id_student,code_module,code_presentation, indiv_avg_score, S_D,  highest_score, lowest_score,  gap,
rank() over(partition by code_module,code_presentation order by indiv_avg_score desc) as ranking,
case when S_D<=20 then 'more_consistent'
 when S_D>20 then 'less_consistent'
end as consistency
from score)


select id_student, indiv_avg_score, S_D,  highest_score, lowest_score,  gap,ranking,consistency
from ranking;















