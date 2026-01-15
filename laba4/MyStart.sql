--1
select tablespace_name, file_name from DBA_DATA_FILES;
select TABLESPACE_NAME, file_name from DBA_TEMP_FILES;

--2
DROP USER MDA CASCADE;
DROP ROLE RL_MDA;
DROP PROFILE PF_MDA CASCADE;

DROP TABLESPACE MDA_QDATA INCLUDING CONTENTS AND DATAFILES;
DROP TABLESPACE TS_MDA INCLUDING CONTENTS AND DATAFILES;
DROP TABLESPACE TS_MDA_TEMP INCLUDING CONTENTS AND DATAFILES; 

CREATE TABLESPACE TS_MDA
  DATAFILE '/opt/oracle/oradata/XE/XEPDB1/TS_MDA.dbf'
  SIZE 7M
  AUTOEXTEND ON NEXT 5M MAXSIZE 20M;

CREATE TEMPORARY TABLESPACE TS_MDA_TEMP
  TEMPFILE '/opt/oracle/oradata/XE/XEPDB1/TS_MDA_TEMP.dbf'
  SIZE 5M
  AUTOEXTEND ON NEXT 3M MAXSIZE 30M;

CREATE ROLE RL_MDA;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE PROCEDURE TO RL_MDA;

CREATE PROFILE PF_MDA LIMIT
  PASSWORD_LIFE_TIME 180
  SESSIONS_PER_USER 3
  FAILED_LOGIN_ATTEMPTS 7
  PASSWORD_LOCK_TIME 1
  PASSWORD_REUSE_TIME 10
  PASSWORD_GRACE_TIME DEFAULT
  CONNECT_TIME 180
  IDLE_TIME 30;

CREATE USER MDA IDENTIFIED BY 12345
  DEFAULT TABLESPACE TS_MDA
  TEMPORARY TABLESPACE TS_MDA_TEMP
  PROFILE PF_MDA
  ACCOUNT UNLOCK;

ALTER USER MDA QUOTA UNLIMITED ON TS_MDA;

GRANT RL_MDA TO MDA;

CREATE TABLESPACE MDA_QDATA
  DATAFILE '/opt/oracle/oradata/XE/XEPDB1/MDA_QDATA.dbf'
  SIZE 10M
  OFFLINE;

ALTER TABLESPACE MDA_QDATA ONLINE;

ALTER USER MDA QUOTA 2M ON MDA_QDATA;

CONNECT MDA/12345@localhost:1521/XEPDB1

create table MDA_T1(
    id number(5) primary key,
    str varchar2(50)
) TABLESPACE MDA_QDATA;

INSERT ALL
into MDA_T1 (id, str) VALUES (1, 'test1')
into MDA_T1 (id, str) VALUES (2, 'test2')
into MDA_T1 (id, str) VALUES (3, 'test3')
select * from dual;

select * from MDA_T1;

--3
select segment_name, segment_type, owner, bytes / 1024 as size_kb from DBA_SEGMENTS where TABLESPACE_NAME = 'MDA_QDATA';

--4
CONNECT MDA/12345@localhost:1521/XEPDB1
drop table MDA_T1;
select object_name, original_name, type from USER_RECYCLEBIN;

--5
CONNECT MDA/12345@localhost:1521/XEPDB1
FLASHBACK TABLE MDA_T1 TO BEFORE DROP;
TRUNCATE TABLE MDA_T1;

--6
CONNECT MDA/12345@localhost:1521/XEPDB1
BEGIN
    for i in 1..10000 loop
    insert into MDA_T1 (id, str)
    values (i, 'Это тестовая строка ' || TO_CHAR(i));
    end loop;
    commit;
    end;

--7
select 
count(*) as total_extents,
sum(blocks) as total_blocks,
sum(bytes) / 1024 / 1024 as total_size_mb
from DBA_EXTENTS
where owner = 'MDA' and segment_name = 'MDA_T1' and segment_type = 'TABLE';

--8
DROP TABLESPACE MDA_QDATA INCLUDING CONTENTS AND DATAFILES;

--9
select 
group#,
thread#,
sequence#,
bytes / 1024 / 1024 as size_mb,
members,
status
FROM v$log;

select 
group#,
thread#,
sequence#,
bytes / 1024 / 1024 as size_mb,
members,
status
FROM v$log where status = 'CURRENT';

--10
select 
group#,
member,
status
from V$LOGFILE;

--11
connect sys/welcome123 as SYSDBA
select group#, sequence#, status from v$log;
select TO_CHAR(sysdate, 'DD-MON-YYYY HH24:MI:SS') as switch_time from dual;
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
ALTER SYSTEM SWITCH LOGFILE;

--12
SELECT group#, thread#, sequence#, status FROM v$log;
SELECT member FROM v$logfile;
SELECT group#, bytes / 1024 / 1024 AS size_mb FROM v$log;

CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
ALTER DATABASE ADD LOGFILE GROUP 4 (
  '/opt/oracle/oradata/XE/redo04a.log',
  '/opt/oracle/oradata/XE/redo04b.log',
  '/opt/oracle/oradata/XE/redo04c.log'
) SIZE 200M;

SELECT group#, sequence#, status FROM v$log WHERE status = 'CURRENT';
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
ALTER SYSTEM SWITCH LOGFILE;

--13
SELECT group#, thread#, sequence#, status FROM v$log;
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
ALTER SYSTEM CHECKPOINT;

CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
alter database drop logfile GROUP 4;

--14
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
select log_mode from v$database;

--15
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
SELECT MAX(sequence#) AS last_archive_seq
FROM v$archived_log;

--16 делается через SQLPlus
--sqlplus SYS/welcome123@localhost:1521/XE AS SYSDBA
--SHUTDOWN IMMEDIATE;
--connect sys as sysdba
--STARTUP MOUNT;
--ALTER DATABASE ARCHIVELOG;
--ALTER DATABASE OPEN;

--17
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
alter SYSTEM ARCHIVE log current;

select max(sequence#) as last_archive_seq from V$ARCHIVED_LOG;

-- в SQLPLUS прописать данные команды, чтобы убедиться в том, что область восстановления есть
-- show PARAMETER log_archive_dest;
-- show PARAMETER db_recovery_file_dest;
-- если области восстановления нет, то перейти в bash и создать директорию /opt/oracle/oradata/recovery_area

-- CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
-- alter system set db_recovery_file_dest = '/opt/oracle/oradata/recovery_area' SCOPE=BOTH;
-- alter system set db_recovery_file_dest_size = 10G SCOPE=BOTH;

CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
SELECT sequence#, first_change#, next_change#, 'ARCHIVED' as type FROM v$archived_log
UNION ALL
SELECT sequence#, first_change#, 0, 'REDO LOG' as type FROM v$log
ORDER BY first_change#;

--18 делается через SQLPlus
--sqlplus SYS/welcome123@localhost:1521/XE AS SYSDBA
--SHUTDOWN IMMEDIATE;
--connect sys as sysdba
--STARTUP MOUNT;
--ALTER DATABASE NOARCHIVELOG;
--ALTER DATABASE OPEN;

--19
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
select name, status from v$controlfile;

--20
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
alter DATABASE backup CONTROLFILE to trace;

CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
select value from v$diag_info where name = 'Default Trace File';

--21
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
SHOW PARAMETER spfile;

--22
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
create PFILE='/tmp/MDA_PFILE.ORA' from SPFILE;

--23 делается в CMD
-- внутри bash: find / -iname "orapwXE" 2>/dev/null
-- ls -l /opt/oracle/oradata/dbconfig/XE/orapwXE

--24
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
select name, value from v$diag_info;

--25
CONNECT SYS/welcome123@localhost:1521/XE AS SYSDBA
SELECT name, value FROM v$diag_info WHERE name = 'Diag Alert'; 
