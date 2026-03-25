---------------------1-topshiriq----------------------

-- 1-masala
create table students(
  id serial primary key,
  name varchar(100) not null,
  birth_year date not null
);

insert into students(name, birth_year)values('Farhod', '2006-05-05'),('Mashhur', '2003-03-24'),('Eldor', '2004-03-21');

create or replace function age_calculator(birth_year date)
returns int as $$
begin 
  return extract(year from age(birth_year));
end;
$$ language plpgsql;

select name, age_calculator(birth_year) as age
from students;


-- 2-masala
create table enrollments(
  id serial primary key,
  student_id int references students(id),
  course_id int
);

create or replace procedure add_students(p_course_id int, p_students int[])
language plpgsql
as $$
declare
  s_id int;
begin
  foreach s_id in array p_students
  loop
    insert into enrollments(student_id, course_id)
    values(s_id, p_course_id);
  end loop;
end;
$$;

call add_students(1, array[1,2,3]);

select * from enrollments;


-- 3-masala
create table grades(
  id serial primary key,
  student_id int,
  grade int
);

create table notifications(
  id serial primary key,
  message text
);

create or replace function grade_notify()
returns trigger as $$
begin
  if new.grade < old.grade then
    insert into notifications(message)
    values('Sizning baho paslashdi');
  end if;
  return new;
end;
$$ language plpgsql;

create trigger trg_grade
after update on grades
for each row
execute function grade_notify();

insert into grades(student_id, grade) values(1, 5),(2, 4),(3, 3);

update grades
set grade = 2
where student_id = 1;

select * from notifications;


-- 4-masala
create or replace function avg_grade(p_student_id int)
returns numeric as $$
declare
  res numeric;
begin
  select avg(grade)
  into res
  from grades
  where student_id = p_student_id;

  return res;
end;
$$ language plpgsql;

select avg_grade(1) as average_grade;


-- 5-masala
create or replace function check_enrollment()
returns trigger as $$
begin
  if exists (
    select 1
    from enrollments
    where student_id = new.student_id
      and course_id = new.course_id
  ) then
    raise exception 'Allaqachon yozilgan!';
  end if;

  return new;
end;
$$ language plpgsql;

create trigger trg_check
before insert on enrollments
for each row
execute function check_enrollment();

insert into enrollments(student_id, course_id)
values(1, 2);

insert into enrollments(student_id, course_id)
values(1, 2);


-----------------------------2-topshiriq---------------------------

-- 1-masala
create or replace function best_student(p_course_id int)
returns table(name varchar, grade int) as $$
begin
  return query
  select s.name, g.grade
  from students s
  join grades g on s.id = g.student_id
  join enrollments e on s.id = e.student_id
  where e.course_id = p_course_id
  order by g.grade desc
  limit 1;
end;
$$ language plpgsql;

select * from best_student(1);


-- 2-masala
create or replace function count_students(p_course_id int)
returns int as $$
declare
  total int;
begin
  select count(*)
  into total
  from enrollments
  where course_id = p_course_id;

  return total;
end;
$$ language plpgsql;

select count_students(1) as total_students;


-- 3-masala
create or replace function new_enrollment_notify()
returns trigger as $$
begin
  insert into notifications(message)
  values('Royxatdan otish muvaffaqiyatli');
  return new;
end;
$$ language plpgsql;

create trigger trg_new_student
after insert on enrollments
for each row
execute function new_enrollment_notify();

insert into enrollments(student_id, course_id)
values(2, 5);

select * from notifications;