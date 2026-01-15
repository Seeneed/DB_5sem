--4
create PLUGGABLE DATABASE MDA_PDB
ADMIN user MDA_PDB_ADMIN IDENTIFIED BY 12345
FILE_NAME_CONVERT = ('/opt/oracle/oradata/XE/pdbseed/', '/opt/oracle/oradata/XE/MDA_PDB/');

alter PLUGGABLE DATABASE MDA_PDB OPEN;

--5
SELECT name, open_mode, total_size from V$PDBS;

--6
alter SESSION set CONTAINER = MDA_PDB;

GRANT create TABLESPACE to MDA_PDB_ADMIN;
GRANT CREATE PROFILE to MDA_PDB_ADMIN;
GRANT CREATE ROLE to MDA_PDB_ADMIN;
GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE PROCEDURE TO MDA_PDB_ADMIN WITH ADMIN OPTION;
GRANT CREATE USER to MDA_PDB_ADMIN;
GRANT SELECT_CATALOG_ROLE TO MDA_PDB_ADMIN;

create TABLESPACE TS_MDA_PDB_DATA
datafile '/opt/oracle/oradata/XE/MDA_PDB/TS_MDA_PDB_DATA.dbf'
size 10 M
AUTOEXTEND on NEXT 5 M
MAXSIZE 100 M;

create profile PF_MDA_PDB_PROFILE LIMIT
PASSWORD_LIFE_TIME 180
SESSIONS_PER_USER 3
FAILED_LOGIN_ATTEMPTS 7
PASSWORD_LOCK_TIME 1
PASSWORD_REUSE_MAX 10
PASSWORD_GRACE_TIME DEFAULT
CONNECT_TIME 180
IDLE_TIME 30;

create role RL_MDA_PDB_ROLE;

GRANT CREATE SESSION,
CREATE TABLE,
CREATE VIEW,
CREATE PROCEDURE TO RL_MDA_PDB_ROLE;

create user U1_MDA_PDB IDENTIFIED by 1111
DEFAULT TABLESPACE TS_MDA_PDB_DATA QUOTA UNLIMITED ON TS_MDA_PDB_DATA
TEMPORARY TABLESPACE TEMP
PROFILE PF_MDA_PDB_PROFILE
ACCOUNT UNLOCK;

GRANT RL_MDA_PDB_ROLE to U1_MDA_PDB;

select username, default_tablespace, profile from dba_users where username = 'U1_MDA_PDB';

--7
create table U1_MDA_PDB.MDA_table (
    id number PRIMARY KEY,
    str VARCHAR2(100)
);

insert ALL
into U1_MDA_PDB.MDA_table (id, str) values (1, 'test1')
into U1_MDA_PDB.MDA_table (id, str) values (2, 'test2')
SELECT * from dual;

commit;

SELECT * from U1_MDA_PDB.MDA_table;

--8
SELECT TABLESPACE_NAME from DBA_TABLESPACES;
select file_name, TABLESPACE_NAME, bytes from DBA_DATA_FILES;
select file_name, TABLESPACE_NAME, bytes from DBA_TEMP_FILES;
select role from dba_roles;
select GRANTEE, PRIVILEGE from DBA_SYS_PRIVS;
select GRANTEE, PRIVILEGE from DBA_SYS_PRIVS where GRANTEE = 'RL_MDA_PDB_ROLE';
select profile, resource_name, limit from DBA_PROFILES;
select username, account_status, default_tablespace, profile from DBA_USERS;
select username, default_tablespace, profile from dba_users where username = 'U1_MDA_PDB';

--9
CONNECT system/welcome123@localhost:1521/XE

alter SESSION set CONTAINER = CDB$ROOT;

create user C##MDA IDENTIFIED by welcome123 CONTAINER = ALL;
grant create SESSION to C##MDA CONTAINER = ALL;

select username, common from cdb_users where USERNAME = 'C##MDA';

connect SYSTEM/welcome123@localhost:1521/MDA_PDB

grant create SESSION to C##MDA;
select username, common, con_id from cdb_users;

--10
CONNECT sys/welcome123@localhost:1521/XE as SYSDBA

alter PLUGGABLE DATABASE MDA_PDB close IMMEDIATE;

drop PLUGGABLE DATABASE MDA_PDB INCLUDING DATAFILES;

drop user C##MDA CASCADE;

select name, open_mode from v$pdbs;
select username from CDB_USERS where username = 'C##MDA';