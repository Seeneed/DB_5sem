set SERVEROUTPUT on;

--1
create table TESTTABLE (
    Id NUMBER PRIMARY KEY,
    Value NVARCHAR2(50)
);

drop TABLE TESTTABLE;

--2
INSERT ALL
    INTO TESTTABLE (Id, Value) VALUES (1, 'str1')
    INTO TESTTABLE (Id, Value) VALUES (2, 'str2')
    INTO TESTTABLE (Id, Value) VALUES (3, 'str3')
    INTO TESTTABLE (Id, Value) VALUES (4, 'str4')
    INTO TESTTABLE (Id, Value) VALUES (5, 'str5')
    INTO TESTTABLE (Id, Value) VALUES (6, 'str6')
    INTO TESTTABLE (Id, Value) VALUES (7, 'str7')
    INTO TESTTABLE (Id, Value) VALUES (8, 'str8')
    INTO TESTTABLE (Id, Value) VALUES (9, 'str9')
    INTO TESTTABLE (Id, Value) VALUES (10, 'str10')
SELECT * FROM dual;
COMMIT;

--3-4
create or REPLACE TRIGGER before_operations_trigger
BEFORE INSERT or delete or update on TESTTABLE
begin
    DBMS_OUTPUT.PUT_LINE('before_operations_trigger');
end;
/

--5-6
create or REPLACE trigger before_operations_trigger_row
before insert or delete or update on TESTTABLE
for EACH row
BEGIN
    if inserting THEN
        DBMS_OUTPUT.PUT_LINE('insert');
    ELSIF updating THEN
        DBMS_OUTPUT.PUT_LINE('update');
    ELSIF deleting THEN
        DBMS_OUTPUT.PUT_LINE('delete');
    end if;
end;
/

--7
create or REPLACE TRIGGER after_operations_trigger
after insert or delete or update on TESTTABLE
BEGIN
    DBMS_OUTPUT.PUT_LINE('after_operations_trigger');
end;
/

update TESTTABLE set VALUE = 'Test' where ID = 1;

--8
create or REPLACE trigger after_operations_trigger_row
after insert or delete or update on TESTTABLE
for EACH row
BEGIN
    if inserting THEN
        DBMS_OUTPUT.PUT_LINE('insert');
    ELSIF updating THEN
        DBMS_OUTPUT.PUT_LINE('update');
    ELSIF deleting THEN
        DBMS_OUTPUT.PUT_LINE('delete');
    end if;
end;
/

update TESTTABLE set VALUE = 'Test1' where ID = 2;

--9
CREATE table AUDIT_LOG (
    OperationDate DATE,
    OperationType VARCHAR2(20),
    TriggerName VARCHAR2(50),
    Data VARCHAR2(200)
);

drop table AUDIT_LOG;

--10
create or replace trigger before_operations_trigger_row
before insert or update or delete on TESTTABLE
for each row
begin
    if inserting then
        dbms_output.put_line(
            'before_insert_row: old = ' || :old.Value || ' new = ' || :new.Value
        );
        INSERT INTO AUDIT_LOG (OperationDate, OperationType, TriggerName, Data)
        VALUES (SYSDATE, 'INSERT', 'before_operations_trigger_row', 
                'old = ' || :old.Value || ' new = ' || :new.Value);
                
    elsif updating then
        dbms_output.put_line(
            'before_update_row: old = ' || :old.Value || ' new = ' || :new.Value
        );
        INSERT INTO AUDIT_LOG (OperationDate, OperationType, TriggerName, Data)
        VALUES (SYSDATE, 'UPDATE', 'before_operations_trigger_row', 
                'old = ' || :old.Value || ' new = ' || :new.Value);
                
    elsif deleting then
        dbms_output.put_line(
            'before_delete_row: old = ' || :old.Value || ' new = ' || :new.Value
        );
        INSERT INTO AUDIT_LOG (OperationDate, OperationType, TriggerName, Data)
        VALUES (SYSDATE, 'DELETE', 'before_operations_trigger_row', 
                'old = ' || :old.Value || ' new = ' || :new.Value);
    end if;
end;
/

create or replace trigger after_operations_trigger_row
after insert or update or delete on TESTTABLE
for each row
begin
    if inserting then
        dbms_output.put_line(
            'after_insert_row: old = ' || :old.Value || ' new = ' || :new.Value
        );
        INSERT INTO AUDIT_LOG (OperationDate, OperationType, TriggerName, Data)
        VALUES (SYSDATE, 'INSERT', 'after_operations_trigger_row', 
                'old = ' || :old.Value || ' new = ' || :new.Value);

    elsif updating then
        dbms_output.put_line(
            'after_update_row: old = ' || :old.Value || ' new = ' || :new.Value
        );
        INSERT INTO AUDIT_LOG (OperationDate, OperationType, TriggerName, Data)
        VALUES (SYSDATE, 'UPDATE', 'after_operations_trigger_row', 
                'old = ' || :old.Value || ' new = ' || :new.Value);

    elsif deleting then
        dbms_output.put_line(
            'after_delete_row: old = ' || :old.Value || ' new = ' || :new.Value
        );
        INSERT INTO AUDIT_LOG (OperationDate, OperationType, TriggerName, Data)
        VALUES (SYSDATE, 'DELETE', 'after_operations_trigger_row', 
                'old = ' || :old.Value || ' new = ' || :new.Value);
    end if;
end;
/

--11
insert into TESTTABLE (Id, VALUE) values (1, 'Copy');

select * from AUDIT_LOG order by OPERATIONDATE desc;

--12
create or REPLACE TRIGGER ban_dropped_table
before drop on SCHEMA
BEGIN
    if ORA_DICT_OBJ_NAME = 'TESTTABLE' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Удаление таблицы TestTable запрещено');
    end if;
end;
/

drop TRIGGER ban_dropped_table;

drop table TESTTABLE;

--13
drop table AUDIT_LOG;
SELECT object_name, object_type, status 
FROM USER_OBJECTS 
WHERE object_name IN ('BEFORE_OPERATIONS_TRIGGER', 'AFTER_OPERATIONS_TRIGGER_ROW');

--14
create or replace view TESTTABLE_VIEW as
select Id as id, Value as val
from TESTTABLE;

create or replace trigger instead_of_trigger
INSTEAD of insert or update or delete on TESTTABLE_VIEW
for each row
BEGIN
    if inserting then
        dbms_output.put_line('insert view: ' || :new.id);
        INSERT INTO TESTTABLE (ID, VALUE) VALUES (:new.id, :new.val);

    elsif updating then
        dbms_output.put_line('update view: ' || :old.val || ' -> ' || :new.val);
        UPDATE TESTTABLE SET VALUE = :new.val WHERE ID = :old.id;
        
    elsif deleting then
        dbms_output.put_line('delete view: ' || :old.id);
        DELETE FROM TESTTABLE WHERE ID = :old.id;
    end if;
end;
/

INSERT INTO TESTTABLE_VIEW (id, val) VALUES (200, 'View Insert');
SELECT * FROM TESTTABLE WHERE ID = 200;

drop view TESTTABLE_VIEW;

