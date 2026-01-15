--1-2
show SGA;

--3
SELECT component, 
       current_size / 1024 / 1024 AS "Current Size (MB)", 
       granule_size / 1024 / 1024 AS "Granule Size (MB)"
FROM v$sga_dynamic_components
WHERE current_size > 0;

--4
SELECT pool, name, ROUND(bytes/1024/1024, 2) AS "Size (MB)"
FROM v$sgastat
WHERE name = 'free memory';

--5
show PARAMETER sga;

--6
select
    name AS "Pool Name",
    ROUND(block_size * buffers / 1024 / 1024, 2) as "Size (MB)",
    buffers as "Number of Buffers"
FROM V$BUFFER_POOL;

--7
create table table_one(
    id number PRIMARY KEY,
    str VARCHAR2(50)
)
STORAGE (
    BUFFER_POOL KEEP
);

select segment_name, segment_type, BUFFER_POOL from USER_SEGMENTS where SEGMENT_NAME = 'TABLE_ONE';

drop table table_one;

--8
create table table_two(
    id number primary key,
    str VARCHAR2(50)
)
STORAGE (
    BUFFER_POOL DEFAULT
);

select segment_name, segment_type, BUFFER_POOL from USER_SEGMENTS where SEGMENT_NAME = 'TABLE_TWO';

drop table table_two;

--9
select name, round(bytes / 1024 / 1024, 2) as "Size (MB)"
from V$SGAINFO
WHERE name = 'Redo Buffers';

--10
select name, round(bytes / 1024 / 1024, 2) as "Size (MB)"
from V$SGASTAT
WHERE pool = 'large pool' and name = 'free memory'; 

--11
select username, program, server, status from V$SESSION where type = 'USER';

--12
SELECT spid as "OS Process ID", pname as "Process Name", program as "Program Path"
from V$PROCESS
where pname is not null;

--13
select spid as "OS Process ID", username, program
from V$PROCESS
where pname is null;

--14
select count(*) as "Count DBW Processes"
from V$PROCESS
WHERE pname like 'DBW%';

--15
select name as "Service Name"
from V$ACTIVE_SERVICES;

--16
SELECT
    name AS "Parameter Name",
    display_value AS "Value",
    description AS "Description"
FROM v$parameter;

--17
-- lsnrctl status

--18
-- /opt/oracle/homes/OraDBHome21cXE/network/admin -> cat listener.ora

--19
-- lsnrctl -> help 

--20
-- lsnrctl -> services