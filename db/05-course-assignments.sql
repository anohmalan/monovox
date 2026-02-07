-- ENSEIGNANT TRAVAUX /pages/teachers/assignments
-- Liste des travaux et statistiques
--
-- Récupérer les travaux du groupe @group pour le cours @code durant la session @semester
-- de l'enseignant @teacher_id
-- Ajouter les colonnes pour chaque travail
--      average calcule les moyenne des notes en % 
--      failed indique le nombre de notes en échec(< 60%)
--      filled indique le nombre de notes saisies(pas NULL) 
--      total indique le nombre total de notes saisies ou non
--
-- Trier par date croissante
--
-- +----+-----------+--------+--------+------------+---------+--------+--------+-------+
-- | id | name      | weight | points | date       | average | failed | filled | total |
-- +----+-----------+--------+--------+------------+---------+--------+--------+-------+
-- |  1 | TP 1      |     40 |     10 | 2020-10-01 | 57.78   |      4 |      9 |    10 |
-- |  3 | Formatif  |      0 |      0 | 2020-11-03 | NULL    |      0 |      0 |     0 |
-- |  2 | Final     |     60 |    100 | 2020-12-11 | 70.40   |      3 |     10 |    10 |
-- +----+-----------+--------+--------+------------+---------+--------+--------+-------+
--
SET @semester = ;
SET @group = ;
SET @code = ;
SET @teacher_id = ;


select
    a.id,
    a.name,
    a.weight,
    a.points,
    a.date,
    round(avg(gd.points) / a.points * 100, 2) as `average`,
    count(case when (gd.points / a.points * 100) < 60 then 1 end) as `failed`,
    count(case when gd.points is not null then 1 end) as `filled`,
    case 
    when count(gd.student_id) = 0 then 0
    else 
        case 
        when a.weight is null then 0
        when a.weight = 0 then 0
        else count(a.points)
        end
    end as `total`
from groups as g 
left join assignments as a 
on g.semester = @semester 
&& g.course_code = a.group_course
&& a.group_semester = @semester 
left join grades as gd
on a.id = gd.assignment_id
where  group_number = @group 
    && course_code = @code 
    && teacher_employee_number = @teacher_id
group by a.name
order by a.date;