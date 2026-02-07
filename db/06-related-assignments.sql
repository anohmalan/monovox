-- ENSEIGNANT NOTES /pages/teachers/grades
-- Liste deroulante des autres travaux du groupe-cours
--
-- Récupérer les travaux de l'enseignant @teacher_id 
-- dans le même groupe-cours-session que le travail @assignment_id
-- Ajouter les colonnes
--      average qui calcule la moyenne des resultats pour ce travail en %
--      course est le nom du cours(sera toujours le même car on ne récupère que les travaux d'un seul cours)
--
-- Trier par date croissante
--
-- +----+-----------+--------+--------+---------+-----------------------------+
-- | id | name      | points | weight | average | course                      |
-- +----+-----------+--------+--------+---------+-----------------------------+
-- |  1 | TP 1      |     10 |     40 | 57.78   | Initiation à la profession  |
-- |  2 | Final     |    100 |     60 | 70.40   | Initiation à la profession  |
-- +----+-----------+--------+--------+---------+-----------------------------+
--
SET @assignment_id = ;
SET @teacher_id = ;


select  
    a2.id,
    a2.name,
    a2.points,
    a2.weight,
    round(avg(gd.points) / a2.points * 100, 2) as average,
    c.name as course
from assignments a
inner join assignments a2
       on a.group_number  = a2.group_number
      and a.group_course  = a2.group_course
      and a.group_semester = a2.group_semester
inner join groups gr
       on gr.number      = a2.group_number
      and gr.course_code = a2.group_course
      and gr.semester    = a2.group_semester
inner join courses c
       on c.code = gr.course_code
inner join grades gd
       on gd.assignment_id = a2.id
where gr.teacher_employee_number = @teacher_id && a.id = @assignment_id
group by a2.id, a2.name, a2.points, a2.weight, c.name
order by a2.date;