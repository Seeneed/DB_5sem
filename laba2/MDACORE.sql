--10 
create table MDA_T(id NUMBER(3), discription varchar2(50));
create view MDA_V as 
select id, discription from MDA_T;

--11
create table MDA_T1(
    id number(3) primary key,
    str varchar2(50)
) TABLESPACE MDA_QDATA;

INSERT ALL
into MDA_T1 (id, str) VALUES (1, 'test1')
into MDA_T1 (id, str) VALUES (2, 'test2')
into MDA_T1 (id, str) VALUES (3, 'test3')
select * from dual;

select * from MDA_T1;
