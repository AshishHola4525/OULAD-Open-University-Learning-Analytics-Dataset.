/*Q6. Student Assessment Ranking
For every assessment, rank students according to their scores.
•	Display assessment ID, student ID, score, rank, and percentile rank.
•	Rank students from highest to lowest score.
•	Identify the top 10% of students for each assessment.
Technical constraint: Use window functions partitioned by id_assessment. Handle NULL scores separately so they do not appear among the highest performers.*/


with ranking as (select id_assessment, id_student, score, rank() over (partition by id_assessment order by score desc nulls last) as student_ranking,
percent_rank() over (partition by id_assessment order by score desc nulls last) as percentile_rank
from studentassessment)

select id_assessment, id_student, score, student_ranking, percentile_rank
from ranking
where percentile_rank<=0.10;


























