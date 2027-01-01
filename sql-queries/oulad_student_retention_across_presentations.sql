/*Q24. Student Retention Across Presentations
Analyze whether students return for another presentation of the same module.
•	Identify students who appear in multiple presentations of the same module.
•	Calculate the number of students who continue from one presentation to the next.
•	Report continuation rate and the number of new versus returning students for each module presentation.
Technical constraint: Use student ID and module identity to track repeat participation. Order presentations 
using their actual academic period codes rather than assuming alphabetical order always represents chronology.*/


WITH ordered_courses AS (
    SELECT code_module, code_presentation
    FROM courses
    ORDER BY 
        substring(code_presentation from '\d+')::int,
        CASE 
            WHEN right(code_presentation, 1) = 'B' THEN 1
            WHEN right(code_presentation, 1) = 'J' THEN 2
            ELSE 3
        END
),
ranked_presentations AS (
    SELECT 
        x.code_presentation,
        ROW_NUMBER() OVER (
            ORDER BY 
                substring(x.code_presentation from '\d+')::int,
                CASE 
                    WHEN right(x.code_presentation, 1) = 'B' THEN 1
                    WHEN right(x.code_presentation, 1) = 'J' THEN 2
                    ELSE 3
                END
        ) AS ranking 
    FROM (
        SELECT DISTINCT code_presentation
        FROM ordered_courses
    ) x
),
presentation_sequence AS (
    SELECT 
        code_presentation, 
        LAG(code_presentation, 1) OVER (ORDER BY ranking) AS previous_presentation
    FROM ranked_presentations
),
student_timeline AS (
    SELECT 
        str.code_module, 
        str.code_presentation, 
        ps.previous_presentation, 
        str.id_student 
    FROM presentation_sequence AS ps
    JOIN studentregistration AS str
      ON ps.code_presentation = str.code_presentation
),
returning_students AS (
    SELECT 
        curr.code_module,
        curr.code_presentation,
        prev_student.code_presentation AS previous_presentation_taken,
        curr.id_student
    FROM student_timeline AS curr
    JOIN student_timeline AS prev_student
      ON curr.code_module = prev_student.code_module 
     AND curr.id_student = prev_student.id_student 
     AND prev_student.code_presentation = curr.previous_presentation
),
retained_counts AS (
    SELECT 
        code_module, 
        code_presentation, 
        COUNT(*) AS returning_student_count
    FROM returning_students
    GROUP BY code_module, code_presentation
),
total_counts AS (
    SELECT 
        code_module, 
        code_presentation, 
        COUNT(*) AS total_student_count
    FROM studentregistration
    GROUP BY code_module, code_presentation
), 
baseline_totals AS (
    SELECT 
        rs.code_module, 
        rs.code_presentation, 
        tc.total_student_count AS prev_total_student_count
    FROM returning_students AS rs
    JOIN total_counts AS tc
      ON rs.code_module = tc.code_module 
     AND rs.previous_presentation_taken = tc.code_presentation
    GROUP BY rs.code_module, rs.code_presentation, tc.total_student_count
)
SELECT 
    bt.code_module,
    bt.code_presentation,
    tc.total_student_count,
    rc.returning_student_count,
    bt.prev_total_student_count,
    ((rc.returning_student_count * 100.0) / bt.prev_total_student_count) AS retention_rate_percentage
FROM baseline_totals AS bt
JOIN total_counts AS tc
  ON bt.code_module = tc.code_module 
 AND bt.code_presentation = tc.code_presentation
JOIN retained_counts AS rc
  ON bt.code_module = rc.code_module 
 AND bt.code_presentation = rc.code_presentation;
