-- ENSEIGNANT NOTES /pages/teachers/grades
-- Listes des notes des etudiants pour un travail
--
-- Récupérer les notes du travail @assignment_id de l'enseignant @teacher_id
--
-- Trier par nom d'étudiant croissant
-- 
-- +------------+--------------+----------------+
-- | student_id | student_name | student_points |
-- +------------+--------------+----------------+
-- |      20201 | AAA          |           NULL |
-- |      20202 | BBB          |              3 |
-- |      20203 | CCC          |              5 |
-- |      20204 | DDD          |              2 |
-- |      20205 | EEE          |              9 |
-- |      20206 | FFF          |             10 |
-- |      20207 | GGG          |              7 |
-- |      20208 | HHH          |              8 |
-- |      20209 | III          |              2 |
-- |      20200 | JJJ          |              6 |
-- +------------+--------------+----------------+
--
SET @assignment_id = ;
SET @teacher_id = ;


select 
  gd.student_id,
  st.name as student_name,
  gd.points as student_points
from grades as gd
inner join assignments as a
      on gd.assignment_id = a.id
inner join groups as gr
      on a.group_course = gr.course_code
inner join students as st 
      on gd.student_id = st.id
where gr.teacher_employee_number = @teacher_id && a.id = @assignment_id
group by student_id
order by st.name;