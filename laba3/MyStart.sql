--1
select name, open_mode, total_size from V$PDBS;

--2
select INSTANCE_NAME, HOST_NAME, VERSION, STARTUP_TIME, STATUS from V$INSTANCE;

--3
select COMP_NAME, VERSION, STATUS FROM DBA_REGISTRY;
