--9
create table MDA_t(x number(3), s varchar2(50));

ALTER TABLE MDA_t ADD CONSTRAINT pk_mda_t PRIMARY KEY (x);

--11
insert ALL
into MDA_t (x, s) VALUES(1, 'test1')
into MDA_t (x, s) VALUES(2, 'test2')
into MDA_t (x, s) VALUES(3, 'test3')
select * from dual;
COMMIT;

--12
update MDA_T
set s = 'test4'
where x = 1;

update MDA_T
set s = 'test5'
where x = 2;

--13
select * from MDA_T where s = 'test3';

select count(*) from MDA_T;

--14
delete from MDA_T where s = 'test3';
commit;

--15
create table MDA_t1(y number(3), z varchar2(50));

alter table MDA_t1
add CONSTRAINT fk_y
FOREIGN KEY (y)
REFERENCES MDA_t(x);

insert ALL
into MDA_t1 (y, z) VALUES (1, 'denis1')
into MDA_t1 (y, z) VALUES (2, 'denis2')
select * from dual;

--16
select * from MDA_T inner join MDA_T1 on MDA_T.X = MDA_T1.Y;
select * from MDA_T left outer join MDA_T1 on MDA_T.X = MDA_T1.Y;
select * from MDA_T right outer join MDA_T1 on MDA_T.X = MDA_T1.Y;

--18
drop table MDA_t;
drop table MDA_t1;