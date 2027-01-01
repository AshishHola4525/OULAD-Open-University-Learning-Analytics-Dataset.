/*Q26. Data Integrity Audit
Build a data-quality report for the university database.
Identify:
•	Duplicate student-presentation records in studentinfo.
•	Duplicate registration records at the expected grain.
•	Assessment submissions that cannot be matched to a valid student in the same module presentation.
•	VLE records whose site cannot be matched to the correct module presentation.
•	Invalid or unexpected values in categorical columns such as final_result, gender, and assessment_type.
Display the issue type, affected record count, and relevant identifier.
Technical constraint: Do not delete or update records. This is a diagnostic report, not a data-cleaning operation.*/


with duplicate_studentinfo as (
select x.code_module, x.code_presentation, x.id_student, x.total_count as duplicate_info_count
from
(select code_module, code_presentation, id_student, count(*) as total_count
from studentinfo
group by code_module, code_presentation, id_student)x
where x.total_count>1)
,
duplicate_registration as (
select x.code_module, x.code_presentation, x.id_student, x.total_count as duplicate_reg_count
from
(select code_module, code_presentation, id_student, count(*) as total_count
from studentregistration
group by code_module, code_presentation, id_student)x
where x.total_count>1
)
,
unmatched_assessments as (select sta.id_assessment, sta.id_student, a.code_module, a.code_presentation, count(*) as unmatched_count
from studentassessment as sta
join assessments as a
on a.id_assessment=sta.id_assessment
left join studentregistration as str
on a.code_module=str.code_module and a.code_presentation=str.code_presentation and sta.id_student=str.id_student
where str.id_student is null
group by sta.id_assessment,sta.id_student, a.code_module, a.code_presentation
)
,
unmatched_vle as (select stv.code_module, stv.code_presentation, stv.id_site, count(*) as unmatched_vle_count
from studentvle as stv
left join vle as v
on v.code_module=stv.code_module and  v.code_presentation=stv.code_presentation and  v.id_site=stv.id_site
where v.id_site is null
group by stv.code_module, stv.code_presentation, stv.id_site)
,
eerror_report as (
    select 
        max(case when error_type = 'assessment' then error_count end) as assessment_type_errors_count,
        max(case when error_type = 'gender' then error_count end) as studentinfo_type_errors_count,
        max(case when error_type = 'result' then error_count end) as studentinfo_fianl_result_errors_count
    from (
        select 'assessment' as error_type, count(*) as error_count
        from assessments
        where lower(assessment_type) not in ('tma', 'cma', 'exam')
        
        union all
        
        select 'gender' as error_type, count(*) as error_count
        from studentinfo
        where lower(gender) not in ('m', 'f')
        
        union all
        
        select 'result' as error_type, count(*) as error_count
        from studentinfo
        where lower(final_result) not in ('pass', 'fail', 'withdrawn', 'distinction')
    ) as sub
)

select 
    (select count(*) from duplicate_studentinfo) as total_duplicate_students,
    (select count(*) from duplicate_registration) as total_duplicate_registrations,
    (select count(*) from unmatched_assessments) as total_unmatched_assessments,
    (select count(*) from unmatched_vle) as total_unmatched_vle,
    e.assessment_type_errors_count,
    e.studentinfo_type_errors_count,
    e.studentinfo_fianl_result_errors_count
from eerror_report e;


