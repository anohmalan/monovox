--
-- VOTRE NOM: Rodrigue Brim
--

use monovox;

drop table if exists grades,assignments;

create table assignments(
  id int unsigned auto_increment primary key,
  name varchar(100) not null,
  weight tinyint unsigned not null,
  points tinyint unsigned not null,
  date date not null,
  group_semester char(5) not null,
  group_course char(10) not null,
  group_number tinyint unsigned not null,

  foreign key (group_number, group_semester, group_course) references groups(number, semester, course_code)
); 


create table grades(
  student_id int unsigned not null,
  assignment_id int unsigned not null,

  primary key (student_id,assignment_id),
  unique (student_id,assignment_id),

  points tinyint unsigned,

  foreign key (student_id) references students(id) ,
  foreign key (assignment_id) references assignments(id) on delete cascade
);

-- https://mariadb.com/docs/server/clients-and-utilities/mariadb-client/mariadb-command-line-client#delimiters

delimiter $$

create trigger assignments_insert_create_grades after insert on assignments for each row
begin
    -- la 'variable' new contient les données du assignment
    -- cet item peut être utilisé en tant qu'EXPRESSION dans une requête
    -- EX: new.name
  insert into grades
  select c.student_id,new.id , null
  from classes as c 
  where c.group_semester = new.group_semester && c.group_course = new.group_course && c.group_number = new.group_number;
  end$$

delimiter ;

insert into assignments 
values
(default, 'Labo01', 10, 20, '2025-11-26', 'A2020', '420-0Q4-SW', 1),
(default, 'TP01', 10, 25, '2025-11-30', 'A2020', '420-0Q4-SW', 1),
(default, 'Quiz01', 5, 10, '2025-12-05', 'A2020', '420-0Q4-SW', 1),
(default, 'Formatif', 0, 0, '2025-12-05', 'A2020', '420-0Q4-SW', 1),

(default, 'Labo02', 10, 20, '2025-11-20', 'A2021', '420-0Q4-SW', 1),
(default, 'TP02', 10, 20, '2025-11-28', 'A2021', '420-0Q4-SW', 1),
(default, 'ExamenMiSession', 25, 100, '2025-12-10', 'A2021', '420-0Q4-SW', 1),
(default, 'Formatif', 0, 0, '2025-11-28', 'A2021', '420-0Q4-SW', 1),

(default, 'Projet01', 15, 30, '2025-11-22', 'A2021', '420-0SU-SW', 2),
(default, 'Quiz02', 5, 10, '2025-12-02', 'A2021', '420-0SU-SW', 2),
(default, 'Formatif', 0, 0, '2025-12-02', 'A2021', '420-0SU-SW', 2),

(default, 'TP03', 10, 25, '2025-01-14', 'H2021', '420-1SU-SW', 1),
(default, 'Examen01', 20, 50, '2025-01-20', 'H2021', '420-1SU-SW', 1),

(default, 'Labo03', 10, 20, '2025-01-18', 'H2021', '420-1SU-SW', 2),
(default, 'TP04', 10, 25, '2025-01-25', 'H2021', '420-1SU-SW', 2),

(default, 'ProjetFinal', 30, 100, '2025-12-15', 'A2020', '420-0SU-SW', 1),
(default, 'Quiz03', 5, 10, '2025-11-27', 'A2020', '420-0SU-SW', 1),

(default, 'Labo04', 10, 20, '2025-01-30', 'H2021', '420-1SU-SW', 3),
(default, 'TP05', 10, 25, '2025-02-05', 'H2021', '420-1SU-SW', 3);

--select * from grades;

update grades g
inner join assignments a on g.assignment_id = a.id
set g.points = floor(rand() * (a.points + 1))
where a.points > 0 && rand() < rand()+0.5;



--
-- VIEW
-- 

create or replace view student_semester_grades as
with Average as (
select
  gd.assignment_id as average_id,
  ifnull(
    round(((avg(ifnull(gd.points,0)))*100)/a2.points,2),
    0
    ) as average
from grades as gd
join assignments as a2
on gd.assignment_id = a2.id
group by gd.assignment_id
)
select 
  gd.student_id as student_id,
  a.group_semester as semester,
  ifnull(gd.points, 0) as grade,
  a.name as name,
  a.points as points,
  a.weight as weight,
  a.date as date,
  ifnull(round((ifnull(gd.points, 0) * 100)/a.points , 2), 0) as percent,
  a.group_course as code,
  c.name as course_name,
  t.name as teacher_name,
  Average.average as 'average'
from assignments as a 
left join grades as gd 
  on gd.assignment_id = a.id
left join Average
  on Average.average_id = a.id
left join courses as c 
  on c.code = a.group_course
left join groups as gr 
  on gr.semester = a.group_semester
left join teachers as t 
  on t.employee_number = gr.teacher_employee_number
order by a.group_course && a.date;