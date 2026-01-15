--1
create TABLESPACE TS_MDA
DATAFILE '/opt/oracle/oradata/XE/XEPDB1/TS_MDA.dbf'
SIZE 7 M
AUTOEXTEND ON NEXT 5 M
MAXSIZE 20 M;

--2
create temporary TABLESPACE TS_MDA_TEMP
tempfile '/opt/oracle/oradata/XE/XEPDB1/TS_MDA_TEMP.dbf'
size 5 M
AUTOEXTEND on next 3 M
MAXSIZE 30 M;

--3
select tablespace_name, status, contents logging from SYS.DBA_TABLESPACES;
select tablespace_name, file_name, bytes / 1024 / 1024 as size_mb, status from DBA_DATA_FILES; 
select tablespace_name, file_name, bytes / 1024 / 1024 as size_mb, status from DBA_TEMP_FILES;

--4
create role RL_MDACORE;
GRANT 
create session,
create table,
create view, 
CREATE PROCEDURE to RL_MDACORE;

--5
select * from DBA_SYS_PRIVS where GRANTEE = 'RL_MDACORE';

--6
create profile PF_MDACORE LIMIT
PASSWORD_LIFE_TIME 180
SESSIONS_PER_USER 3
FAILED_LOGIN_ATTEMPTS 7
PASSWORD_LOCK_TIME 1
PASSWORD_REUSE_TIME 10
PASSWORD_GRACE_TIME DEFAULT
CONNECT_TIME 180
IDLE_TIME 30;

--7
select * from DBA_PROFILES;
select * from DBA_PROFILES where PROFILE = 'PF_MDACORE';
select * from DBA_PROFILES where PROFILE = 'DEFAULT';

--8
create USER MDACORE IDENTIFIED BY 12345
default TABLESPACE TS_MDA QUOTA UNLIMITED ON TS_MDA
TEMPORARY TABLESPACE TS_MDA_TEMP
profile PF_MDACORE
account unlock
PASSWORD EXPIRE

GRANT RL_MDACORE to MDACORE

SELECT username, created, account_status
FROM dba_users
WHERE username = 'MDACORE';

--9 через CMD

--11
create TABLESPACE MDA_QDATA
datafile '/opt/oracle/oradata/XE/XEPDB1/MDA_QDATA.dbf'
size 10 M
offline;

alter TABLESPACE MDA_QDATA online;

alter user MDACORE QUOTA 2 M on MDA_QDATA;
