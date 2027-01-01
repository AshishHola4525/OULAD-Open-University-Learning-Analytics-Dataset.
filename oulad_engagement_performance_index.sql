/*Q21. Student Engagement-to-Performance Index
Build a composite index combining learning activity and assessment performance.
•	Calculate each student's total clicks, average assessment score, and assessment submission rate.
•	Normalize each metric within the module presentation.
•	Calculate a weighted index using:
o	40% assessment performance
o	35% engagement
o	25% submission rate
•	Rank students within each module presentation.
Technical constraint: Define the normalization method and weighting scale consistently. 
Handle zero denominators and missing metrics without silently treating unknown values as zero.*/


with total_click as (
    select code_module, code_presentation, id_student, sum(sum_click) as total_click_of_student
    from studentvle
    group by code_module, code_presentation, id_student
),
avg_assessment as (
    select a.code_module, a.code_presentation, sta.id_student, avg(sta.score) as avg_score_of_student
    from assessments as a
    join studentassessment as sta
        on a.id_assessment = sta.id_assessment
    group by a.code_module, a.code_presentation, sta.id_student
),
rate as (
    select 
        x.code_module, 
        x.code_presentation, 
        x.id_student,
        ((x.total_assessment_per_student * 100.0) / nullif(y.total_assessment_per_module, 0)) as assessment_submission_rate
    from (
        select a.code_module, a.code_presentation, sta.id_student,  
        count(*) filter (where sta.date_submitted is not null and sta.date_submitted <> -1) as total_assessment_per_student
        from assessments as a
        join studentassessment as sta
            on a.id_assessment = sta.id_assessment
        group by a.code_module, a.code_presentation, sta.id_student
    ) as x
    join (
        select a.code_module, a.code_presentation,
        count(*) as total_assessment_per_module
        from assessments as a
        group by a.code_module, a.code_presentation
    ) as y
        on x.code_module = y.code_module 
       and x.code_presentation = y.code_presentation
),
normalized as (
    select 
        x.code_module, 
        x.code_presentation, 
        x.id_student,
        (x.total_click_of_student - min(x.total_click_of_student) over(partition by x.code_module, x.code_presentation))
        / nullif(max(x.total_click_of_student) over(partition by x.code_module, x.code_presentation) - min(x.total_click_of_student) over(partition by x.code_module, x.code_presentation), 0) * 100 as normalized_engagement,

        (x.avg_score_of_student - min(x.avg_score_of_student) over(partition by x.code_module, x.code_presentation))
        / nullif(max(x.avg_score_of_student) over(partition by x.code_module, x.code_presentation) - min(x.avg_score_of_student) over(partition by x.code_module, x.code_presentation), 0) * 100 as normalized_performance,

        (x.assessment_submission_rate - min(x.assessment_submission_rate) over(partition by x.code_module, x.code_presentation))
        / nullif(max(x.assessment_submission_rate) over(partition by x.code_module, x.code_presentation) - min(x.assessment_submission_rate) over(partition by x.code_module, x.code_presentation), 0) * 100 as normalized_rate
    from (
        select tc.code_module, tc.code_presentation, tc.id_student, tc.total_click_of_student, aa.avg_score_of_student, r.assessment_submission_rate
        from total_click as tc
        left join avg_assessment as aa
            on tc.code_module = aa.code_module 
           and tc.code_presentation = aa.code_presentation 
           and tc.id_student = aa.id_student
        left join rate as r
            on tc.code_module = r.code_module 
           and tc.code_presentation = r.code_presentation 
           and tc.id_student = r.id_student
    ) as x
)
select 
    x.code_module, 
    x.code_presentation, 
    x.id_student, 
    x.normalized_cal,
    rank() over (partition by x.code_module, x.code_presentation order by x.normalized_cal desc) as ranking
from (
    select 
        code_module, 
        code_presentation, 
        id_student, 
        normalized_performance, 
        normalized_engagement, 
        normalized_rate,
        (normalized_performance * 0.40) + (normalized_engagement * 0.35) + (normalized_rate * 0.25) as normalized_cal
    from normalized
) as x;








