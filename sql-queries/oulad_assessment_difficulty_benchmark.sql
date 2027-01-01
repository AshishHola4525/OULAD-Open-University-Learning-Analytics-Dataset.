/*Q10. Assessment Difficulty Benchmark
Identify assessments where students perform poorly relative to their module presentation.
•	Calculate average score and score standard deviation for every assessment.
•	Compare each assessment's average score with the average across assessments in the same module presentation.
•	Calculate the difference and rank assessments from lowest average score to highest.
Technical constraint: Aggregate submissions by assessment first. Exclude NULL scores from score calculations and handle
assessments with too few valid scores explicitly.*/

with score as (select a.id_assessment,a.code_module, a.code_presentation, avg(sta.score) as avg_ass_score, stddev(sta.score) as std_dev_score
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
where sta.score is not null
group by a.id_assessment,a.code_module, a.code_presentation
having count(sta.score)>=2)
,  
avg_all as (select id_assessment,code_module, code_presentation, avg(avg_ass_score) over(partition by code_module, code_presentation) as avg_score
from score
)
,
compare as (select s.id_assessment,s.code_module,s.code_presentation,s.avg_ass_score,s.std_dev_score,a.avg_score,
(a.avg_score-s.avg_ass_score) as difference,
rank() over (partition by s.code_module,s.code_presentation order by s.avg_ass_score) as ranking
from score as s
join avg_all as a
on s.code_module=a.code_module AND a.code_presentation=s.code_presentation and a.id_assessment=s.id_assessment)

select id_assessment,code_module,code_presentation,avg_ass_score,std_dev_score,avg_score,difference,ranking
from compare;











