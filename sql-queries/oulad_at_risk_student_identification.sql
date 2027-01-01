/*Q16. At-Risk Student Identification
Create an early-warning report for students who may be struggling academically.
Flag students who meet at least two of these conditions:
•	Early VLE activity is below the 25th percentile for their module presentation.
•	Their average assessment score is below the module-presentation average.
•	They have at least one missed assessment deadline, based on date_submitted compared with the assessment deadline.
Display student ID, module, presentation, final result, each individual risk flag, and total risk flags.
Technical constraint: Build each risk metric separately at student-presentation level before combining flags. 
Treat missing data as unknown rather than automatically labeling a student as low-performing.*/


with activity as(
select str.code_module,str.code_presentation,str.id_student, coalesce(sum(stv.sum_click),0) as total_click_ftd
from studentregistration as str
left join studentvle as stv
on str.code_module=stv.code_module and str.code_presentation=stv.code_presentation and str.id_student=stv.id_student and stv.date>=0 and stv.date<=13
group by str.code_module, str.code_presentation, str.id_student
) 
,
percentile as (
select code_module,code_presentation, 
percentile_cont(0.25) within group (order by total_click_ftd) as precentile_rank
from activity
group by code_module, code_presentation)
,
comapre1 as (select  a.code_module,a.code_presentation,a.id_student,
case when a.total_click_ftd<p.precentile_rank then 1 else 0
end as flag1
from activity as a
join percentile as p
on a.code_module=p.code_module and a.code_presentation=p.code_presentation)
,
avg1 as (select a.code_module, a.code_presentation, avg(sta.score) as avg_score
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
group by a.code_module, a.code_presentation)
,
avg2 as (select a.code_module, a.code_presentation,sta.id_student,avg(sta.score) as stu_avg_score
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
group by a.code_module, a.code_presentation,sta.id_student)
,
compare2 as (select o.code_module, o.code_presentation,t.id_student,
case when t.stu_avg_score<o.avg_score then 1 else 0
end as flag2
from avg1 as o
join avg2 as t
on o.code_module=t.code_module and  o.code_presentation=t.code_presentation)
,
deadline as (select a.code_module, a.code_presentation, sta.id_student, 
count(*) filter (where sta.date_submitted > a.date) as total_count
from assessments as a
join studentassessment as sta
on a.id_assessment=sta.id_assessment
where sta.date_submitted <> -1
group by a.code_module, a.code_presentation, sta.id_student)
,
comapre3 as (select code_module, code_presentation, id_student,
case when total_count>=1 then 1 else 0
end as flag3
from deadline)


select o.code_module, o.code_presentation, o.id_student,o.flag1, t.flag2, th.flag3,
o.flag1+ t.flag2+th.flag3 as total_flag
from comapre1 as o
left join compare2 as t
on o.code_module=t.code_module and  o.code_presentation=t.code_presentation and o.id_student=t.id_student
left join comapre3 as th
on o.code_module=th.code_module and  o.code_presentation=th.code_presentation and o.id_student=th.id_student
where o.flag1+ t.flag2+th.flag3 >=2; 



















