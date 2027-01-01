/*Q29. Engagement and Performance Relationship
The university wants to investigate whether VLE activity is associated with academic performance.
•	Calculate total clicks and average assessment score per student-presentation.
•	Divide students into engagement quartiles within each module presentation.
•	Compare average assessment scores and final outcome distributions across quartiles.
•	Report the difference between the highest and lowest engagement quartiles.
Technical constraint: Use NTILE(4) or another clearly defined quartile method. 
State that this is an association analysis; it does not prove that more clicks cause better results.*/



with student_metrics as (
    select x.code_module, x.code_presentation, x.id_student, x.total_vle_click, y.avg_ass_score, z.final_result
    from
    (select code_module, code_presentation, id_student, sum(sum_click) as total_vle_click
    from studentvle
    group by code_module, code_presentation, id_student)x
    left join
    (select a.code_module, a.code_presentation, sta.id_student, avg(sta.score) as avg_ass_score
    from assessments as a
    join studentassessment as sta
    on a.id_assessment=sta.id_assessment
    where sta.date_submitted<>-1
    group by a.code_module, a.code_presentation, sta.id_student)y
    on x.code_module=y.code_module and x.code_presentation=y.code_presentation and x.id_student=y.id_student
    left join studentinfo as z
    on z.code_module=x.code_module and z.code_presentation=x.code_presentation and z.id_student=x.id_student
),
engagement_quartile as (
    select code_module, code_presentation, id_student, total_vle_click, avg_ass_score, final_result,
    ntile(4) over (partition by code_module, code_presentation order by total_vle_click) as quartile
    from student_metrics
),
quartile_summary as (
    select code_module, code_presentation, quartile,
    count(*) as total_students,
    avg(total_vle_click) as avg_vle_clicks,
    avg(avg_ass_score) as avg_assessment_score,
    count(*) filter(where final_result='Pass') as pass_count,
    count(*) filter(where final_result='Distinction') as distinction_count,
    count(*) filter(where final_result='Fail') as fail_count,
    count(*) filter(where final_result='Withdrawn') as withdrawn_count
    from engagement_quartile
    group by code_module, code_presentation, quartile
)
select *from quartile_summary
order by code_module, code_presentation, quartile;





















