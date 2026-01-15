--2
create SEQUENCE S1
START with 1000
INCREMENT by 10
NOMINVALUE
NOMAXVALUE
NOCYCLE
NOCACHE
NOORDER;

select S1.NEXTVAL from DUAL;
select S1.NEXTVAL from DUAL;
select S1.NEXTVAL from DUAL;

select S1.CURRVAL from DUAL;

--3
create SEQUENCE S2
start with 10
INCREMENT by 10
MAXVALUE 100
NOCYCLE;

select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;
select S2.NEXTVAL from DUAL;

--4
create SEQUENCE S3
START with 10
INCREMENT by -10
MAXVALUE 10
MINVALUE -100
NOCYCLE
order;

select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;
select S3.NEXTVAL from DUAL;

--5
CREATE SEQUENCE S4
start with 1
INCREMENT by 1
MINVALUE 1
MAXVALUE 6
CYCLE
cache 5;

select S4.NEXTVAL from DUAL;
select S4.NEXTVAL from DUAL;
select S4.NEXTVAL from DUAL;
select S4.NEXTVAL from DUAL;
select S4.NEXTVAL from DUAL;
select S4.NEXTVAL from DUAL;
select S4.NEXTVAL from DUAL;

--6
select sequence_name, min_value, max_value, increment_by, last_number from USER_SEQUENCES;

--7
create table T1 (
    N1 NUMBER(20),
    N2 NUMBER(20),
    N3 NUMBER(20),
    N4 NUMBER(20)
)
CACHE
STORAGE (BUFFER_POOL KEEP);

INSERT INTO T1 (N1, N2, N3, N4) VALUES (S1.NEXTVAL, S2.NEXTVAL, S3.NEXTVAL, S4.NEXTVAL);
INSERT INTO T1 (N1, N2, N3, N4) VALUES (S1.NEXTVAL, S2.NEXTVAL, S3.NEXTVAL, S4.NEXTVAL);
INSERT INTO T1 (N1, N2, N3, N4) VALUES (S1.NEXTVAL, S2.NEXTVAL, S3.NEXTVAL, S4.NEXTVAL);
INSERT INTO T1 (N1, N2, N3, N4) VALUES (S1.NEXTVAL, S2.NEXTVAL, S3.NEXTVAL, S4.NEXTVAL);
INSERT INTO T1 (N1, N2, N3, N4) VALUES (S1.NEXTVAL, S2.NEXTVAL, S3.NEXTVAL, S4.NEXTVAL);
INSERT INTO T1 (N1, N2, N3, N4) VALUES (S1.NEXTVAL, S2.NEXTVAL, S3.NEXTVAL, S4.NEXTVAL);
INSERT INTO T1 (N1, N2, N3, N4) VALUES (S1.NEXTVAL, S2.NEXTVAL, S3.NEXTVAL, S4.NEXTVAL);

drop TABLE T1;
drop SEQUENCE S1;
drop SEQUENCE S2;
drop SEQUENCE S3;
drop SEQUENCE S4;

--8
create cluster ABC (
    X NUMBER(10),
    V VARCHAR2(12)
)
HASHKEYS 200;

--9
create table A (
    XA NUMBER(10),
    VA VARCHAR2(12),
    str VARCHAR2(50)
)
cluster ABC(XA, VA);

--10
create table B (
    XB NUMBER(10),
    VB VARCHAR2(12),
    str1 VARCHAR2(50)
)
cluster ABC(XB, VB);

--11
create table C (
    XC NUMBER(10),
    VC VARCHAR2(12),
    str2 VARCHAR2(50)
)
cluster ABC(XC, VC);

--12
select cluster_name from user_clusters where cluster_name = 'ABC';
select table_name, cluster_name from user_tables where table_name in ('A', 'B', 'C');

--13
create SYNONYM SYN_C for MDA.C;
select * from SYN_C;

--14
create PUBLIC SYNONYM SYN_B for MDA.B;
select * from SYN_B;

drop PUBLIC SYNONYM SYN_B;
drop SYNONYM SYN_C;
drop cluster ABC INCLUDING TABLES;

--15
create table COMPANY (
    COMPANY_ID number primary KEY,
    COMPANY_NAME varchar2(50)
);

create table EMPLOYEES (
    EMPLOYEE_ID number PRIMARY KEY,
    EMPLOYEE_NAME VARCHAR2(100),
    COMPANY_ID number,
    CONSTRAINT fk_company FOREIGN KEY (COMPANY_ID) REFERENCES COMPANY (COMPANY_ID)
);

insert into COMPANY VALUES(1, 'Betera');
insert into COMPANY VALUES(2, 'Fonbet');

insert into EMPLOYEES VALUES(1, 'Иван Александрович', 1);
insert into EMPLOYEES VALUES(2, 'Арсений Рауба', 2);

create view V1 AS
select e.EMPLOYEE_NAME, c.COMPANY_NAME from EMPLOYEES e 
inner join COMPANY c on e.COMPANY_ID = c.COMPANY_ID;

select * from V1;

--16
CREATE MATERIALIZED VIEW MV
REFRESH COMPLETE
START with sysdate
next sysdate + (1 / (24*60))
as select e.EMPLOYEE_NAME, c.COMPANY_NAME from EMPLOYEES e 
inner join COMPANY c on e.COMPANY_ID = c.COMPANY_ID;

select * from MV;

insert into EMPLOYEES values(3, 'Владислав Лужецкий', 2);
commit;

drop MATERIALIZED VIEW MV;
drop view V1;
DROP TABLE EMPLOYEES;
DROP TABLE COMPANY CASCADE CONSTRAINTS;
