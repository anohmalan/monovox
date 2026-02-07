-- ENSEIGNANT GROUPES /pages/teachers/groups
-- Liste des groupes pour une session de l'enseignant
--
-- Récupérer les groupes de l'enseignant @teacher_id pour la session @semester
--      Ajouter la colonne students qui indique le nombre d'étudiants du groupe
--
-- Trier par code et number croissant
--
-- +--------+------------+-----------------------------+----------+
-- | number | code       | name                        | students |
-- +--------+------------+-----------------------------+----------+
-- |      1 | 420-0Q4-SW | Initiation à la profession  |       11 |
-- |      2 | 420-0SU-SW | Web Client 1                |        0 |
-- +--------+------------+-----------------------------+----------+
--
SET @teacher_id =;
SET @semester =;

select 
    g.number,
    c.code,
    c.name,
    (
        select count(*)
        from classes cl
        where cl.group_semester = g.semester
          && cl.group_course   = g.course_code
          && cl.group_number   = g.number
    ) as students
from groups g
inner join courses c on g.course_code = c.code
where g.teacher_employee_number = @teacher_id
  and g.semester = @semester
order by c.code, g.number;