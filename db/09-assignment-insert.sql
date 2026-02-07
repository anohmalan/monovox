-- ENSEIGNANT NOUVEAU TRAVAIL
--
-- Insérer un travail avec les données @name, @weight, @points, @date 
-- pour le groupe @group, @semester, @code et enseigné par @teacher_id
--
SET @name = "Travail1";
SET @weight = 10;
SET @points = 10;
SET @date = "2025-12-21";
SET @group = 1;
SET @semester = "H2021";
SET @code = "420-1SU-SW";
SET @teacher_id = 1;


insert into assignments (
    name,
    weight,
    points,
    date,
    group_semester,
    group_course,
    group_number
)
select
    @name,
    @weight,
    @points,
    @date,
    gr.semester,
    gr.course_code,
    gr.number
from groups gr
where 
    gr.number = @group
    and gr.semester = @semester
    and gr.course_code = @code
    and gr.teacher_employee_number = @teacher_id;