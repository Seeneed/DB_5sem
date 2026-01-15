--1
--echo $ORACLE_HOME
--cd /opt/oracle/homes/OraDBHome21cXE/network/admin
--cat tnsnames.ora
--cat sqlnet.ora

--2
--sqlplus system/welcome123
--show parameter

--3
--sqlplus system/welcome123@XEPDB1;
--select tablespace_name, status from dba_tablespaces;
--select tablespace_name, file_name from dba_data_files;
--select roles from dba_roles;
--select username from dba_users;

--4
--docker inspect oracle-test

--5
--т.к. выполняется все на Docker, то утилитой воспользоваться не получится, в файле tnsnames.ora нужно вручную создать строку подключения
-- echo "
-- test =
--   (DESCRIPTION =
--     (ADDRESS = (PROTOCOL = TCP)(HOST = localhost)(PORT = 1521))
--     (CONNECT_DATA =
--       (SERVER = DEDICATED)
--       (SERVICE_NAME = XEPDB1)
--     )
--   )
-- " >> /opt/oracle/homes/OraDBHome21cXE/network/admin/tnsnames.ora
-- cat /opt/oracle/homes/OraDBHome21cXE/network/admin/tnsnames.ora


--6
--перед тем как подключиться, нужно создать пользователя
--sqlplus system/welcome123@XEPDB1;
--create user MDA identified by mda12345;
--grant dba to MDA;

--7
create table MDA_TABLE (
    id number,
    str1 varchar2(50)
);

insert into MDA_TABLE (id, str1) values (1, 'test1');

select * from MDA_TABLE;

drop table MDA_TABLE;

--8
--sqlplus system/welcome123@XEPDB1;
--help index;
--timig start
--select * from DUAL;
--timing stop;

--9
--describe dba_users

--10
select segment_name, segment_type, tablespace_name, bytes/1024 as size_kb from USER_SEGMENTS;

--11
create or replace view MDA_SEGMENT AS
select 
count(*) as total_segments,
sum(extents) as total_extents,
sum(blocks) as total_blocks,
sum(bytes) / 1024 as total_size_kb
from USER_SEGMENTS;

select * from MDA_SEGMENT;

