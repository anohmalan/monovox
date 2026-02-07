-- ENSEIGNANT TRAVAIL /pages/teachers/assignment
-- Affiche les details d'un travail, si existant, ET le pourcentage restant
--
-- Récupérer le travail @assignment_id s'il appartient à l'enseignant @teacher_id
--      Ajouter la colonne remaining_weight qui calcule 
--      le poids restant à allouer sur 100 pour ce @group, durant la session @semester, du cours @code
--
-- ATTENTION cette requete est utilisée pour afficher le poids restant lors de la CRÉATION d'un travail
-- donc il faut gérer la situation où le @assignment_id est null également
--
-- +------------+-------+----------+------------------+------+------+--------+--------+------------+
-- | code       | group | semester | remaining_weight | id   | name | weight | points | date       |
-- +------------+-------+----------+------------------+------+------+--------+--------+------------+
-- | 420-0Q4-SW |     1 | A2020    |                0 |    1 | TP 1 |     40 |     10 | 2020-10-01 |
-- +------------+-------+----------+------------------+------+------+--------+--------+------------+
--
--
-- Si en creation, le assignment_id est null, donc les données de l'assignment aussi
-- +------------+-------+----------+------------------+------+------+--------+--------+------------+
-- | code       | group | semester | remaining_weight | id   | name | weight | points | date       |
-- +------------+-------+----------+------------------+------+------+--------+--------+------------+
-- | 420-0Q4-SW |     1 | A2020    |                0 |      |      |        |        |            |
-- +------------+-------+----------+------------------+------+------+--------+--------+------------+
--
SET @group = ;
SET @code = ;
SET @semester = ;
SET @assignment_id = ;
SET @teacher_id = ;


select 
@code as code,
   @group as `group`,
   @semester as semester,
  (100 - ifnull(sum(a2.weight), 0)) as remaining_weight,
  ifnull(a.id, "") as id,
  ifnull(a.name, "") as name,
  ifnull(a.weight, "") as weight,
  ifnull(a.points, "") as points,
  ifnull(a.date, "") as date
 from groups as gr
left join assignments as a
  on gr.semester = a.group_semester 
  && gr.semester = @semester 
  && a.id = @assignment_id
left join assignments a2
  on a2.group_number  = gr.number
  && a2.group_semester = gr.semester
  && a2.group_course   = gr.course_code
  && a2.group_semester = @semester
where gr.teacher_employee_number = @teacher_id
  && a2.group_semester = @semester 
  && a2.group_number = @group
  && a2.group_course = @code;