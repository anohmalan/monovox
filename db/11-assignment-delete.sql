-- ENSEIGNANT SUPPRESSION TRAVAIL
--
-- Supprimer le travail identifié par @assignment_id et appartenant à l'enseignant @teacher_id
--
SET @assignment_id = ;
SET @teacher_id = ;

delete a from assignments as a 
join groups as gr
  on gr.number = a.group_number
  && gr.semester = a.group_semester
  && gr.course_code = a.group_course
where a.id = @assignment_id && gr.teacher_employee_number = @teacher_id