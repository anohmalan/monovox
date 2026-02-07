-- ENSEIGNANT EDITION TRAVAIL
--
-- Mettre à jour le travail @assignment_id enseigné par @teacher_id 
-- avec les données @name, @weight, @points, @date 
--
-- Pour s'assurer que l'enseignant est bien responsable du cours
-- La syntaxe pour plusieurs table du UPDATE peut être utilisée plutôt qu'une sous-requête
--
SET @name = ;
SET @weight = ;
SET @points = ;
SET @date = ;
SET @assignment_id = 9;
SET @teacher_id =1 ;


update assignments as a
join groups gr
  on gr.number = a.group_number
 && gr.semester = a.group_semester
 && gr.course_code = a.group_course
set 
    a.name = @name,
    a.weight = @weight,
    a.points = @points,
    a.date = @date
where 
    a.id = @assignment_id
    && gr.teacher_employee_number = @teacher_id;