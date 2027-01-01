/*Q13. Registration Period Engagement
Group students by their registration period relative to the start of each module presentation.
•	Divide registration dates into 30-day periods (using the relative date_registration values).
•	Calculate the total registered students in each cohort.
•	Calculate how many students recorded VLE activity within 7, 30, and 60 days of registration.
•	Report engagement counts and percentages for each window.
Technical constraints:
•	Registration and VLE activity dates are relative to the same presentation start, so their integer day values can be compared within the same module presentation.
•	Handle NULL registration dates.
•	Include students who withdrew in the registered-student denominator.
•	Count each student only once per engagement window.
•	Preserve module and presentation boundaries.
*/


with registration as (
select code_module,code_presentation,id_student,date_registration as registration_date
from studentregistration
where date_registration is not null
),
cohort as (
select code_module,code_presentation,id_student,registration_date,
floor(registration_date/30.0) as registration_period
from registration
),
activity as (
select r.code_module,r.code_presentation,r.id_student,r.registration_period,
max(case when stv.date>=r.registration_date and stv.date-r.registration_date<=7 then 1 else 0 end) as seven_days,
max(case when stv.date>=r.registration_date and stv.date-r.registration_date<=30 then 1 else 0 end) as thirty_days,
max(case when stv.date>=r.registration_date and stv.date-r.registration_date<=60 then 1 else 0 end) as sixty_days
from cohort as r
left join studentvle as stv
on r.code_module=stv.code_module
and r.code_presentation=stv.code_presentation
and r.id_student=stv.id_student
group by r.code_module,r.code_presentation,r.id_student,r.registration_period
),
cohort_summary as (
select code_module,code_presentation,registration_period,
count(*) as total_registered,
sum(seven_days) as engaged_7_days,
sum(thirty_days) as engaged_30_days,
sum(sixty_days) as engaged_60_days
from activity
group by code_module,code_presentation,registration_period
)
select code_module,code_presentation,registration_period,total_registered,
engaged_7_days,
round(engaged_7_days*100.0/total_registered,2) as percentage_7_days,
engaged_30_days,
round(engaged_30_days*100.0/total_registered,2) as percentage_30_days,
engaged_60_days,
round(engaged_60_days*100.0/total_registered,2) as percentage_60_days
from cohort_summary
order by code_module,code_presentation,registration_period;










