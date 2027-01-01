/*Q23. Assessment Weight vs. Student Results
The academic team wants to understand assessment weighting and performance.
•	Compare assessment weight with average student score by assessment type and module presentation.
•	Calculate each assessment's contribution to the module's total assessment weight.
•	Flag module presentations where the sum of recorded assessment weights differs from 100%.
Technical constraint: Aggregate at the correct assessment grain. Handle assessments with NULL weights
and avoid assuming every module presentation must have identical assessment structures.*/


with avg_thing as (select a.id_assessment,a.code_module, a.code_presentation, a.assessment_type,a.weight, avg(sta.score) as avg_stu_score
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
group by a.code_module,a.code_presentation, a.assessment_type,a.id_assessment)
,
x as (select code_module, code_presentation, sum(weight) as total_weight
from assessments
group by code_module, code_presentation) 
,
contribution as (
select a.id_assessment,a.code_module,a.code_presentation, (coalesce(a.weight,0)*100.0)/nullif(x.total_weight,0) as each_contribution
from assessments as a
join x
on a.code_module=x.code_module and a.code_presentation=x.code_presentation)
,
total_contribution as (select code_module, code_presentation, sum(each_contribution) as total_count
from contribution
group by code_module, code_presentation)


select ag.code_module, ag.code_presentation, ag.assessment_type,ag.weight,ag.avg_stu_score,c.each_contribution,tc.total_count,
case 
when tc.total_count>100 then 'error'
when tc.total_count=100 then 'valid'
when tc.total_count<100 then 'mistmatch'
end as flag
from avg_thing as ag
join contribution as c
on ag.code_module=c.code_module and ag.code_presentation=c.code_presentation and ag.id_assessment=c.id_assessment
join total_contribution as tc
on tc.code_module=c.code_module and tc.code_presentation=c.code_presentation 










