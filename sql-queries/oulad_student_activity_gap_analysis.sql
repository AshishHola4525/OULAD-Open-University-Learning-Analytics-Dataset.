/*Q12. Student Activity Gap Analysis
Find students whose learning-platform activity is irregular.
•	List each student's activity date, previous activity date, and number of days since the previous active day.
•	Calculate each student's maximum inactivity gap between consecutive active days.
•	Return the students with the five largest gaps within each module presentation.
Technical constraint: Deduplicate activity dates per student before using LAG(). Multiple VLE clicks on the same day must not create artificial zero-day gaps.*/

with infor as (select code_module, code_presentation,id_student, date as current_activity_date 
			from studentvle
			group by code_module, code_presentation,id_student,date
			order by code_module, code_presentation,id_student,date )
,
inactivity as(select code_module, code_presentation,id_student, current_activity_date,
lag(current_activity_date) over (partition by code_module, code_presentation,id_student order by current_activity_date) as previous_activity_date
from infor)
,

largestgaps as (
select x.code_module,x.code_presentation,x.id_student, x.current_activity_date,x.previous_activity_date, x.difference
from
(select code_module, code_presentation,id_student, current_activity_date,previous_activity_date, 
(current_activity_date-previous_activity_date) as difference
from inactivity)x
)
,
maxgap as (
select  x.code_module, x.code_presentation, x.id_student, x.largest,
row_number() over (partition by x.code_module, x.code_presentation order by x.largest desc) as ranking
from
(select code_module,code_presentation,id_student, max(difference) as largest
from largestgaps
group by code_module,code_presentation,id_student
)x)


select code_module, code_presentation,id_student, largest,ranking
from maxgap
where ranking<=5;
















