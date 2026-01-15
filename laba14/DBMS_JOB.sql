SET SERVEROUTPUT ON;

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE TESTTABLE1 PURGE';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE TESTTABLE2 PURGE';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE JOB_LOG PURGE';
EXCEPTION WHEN OTHERS THEN NULL; END;
/

CREATE TABLE TESTTABLE1(
    id number GENERATED ALWAYS AS IDENTITY,
    text varchar2(50),
    data_ date
);

CREATE TABLE TESTTABLE2 AS
    SELECT * FROM TESTTABLE1 
    WHERE 1 = 0;

CREATE TABLE JOB_LOG (
    id         NUMBER GENERATED ALWAYS AS IDENTITY,
    job_name   VARCHAR2(100),
    run_time   DATE,
    job_status VARCHAR2(20),
    error_msg  VARCHAR2(4000)
);

BEGIN
    FOR x in 1..20 LOOP          
        INSERT INTO TESTTABLE1(text, data_) values ('new text ' || x, SYSDATE);
    end loop;
    FOR x in 21..40 LOOP          
        INSERT INTO TESTTABLE1(text, data_) values ('old text ' || x, SYSDATE - 12);
    end loop;
    COMMIT;
END;
/

SELECT count(*) as count_table1 FROM TESTTABLE1;

CREATE OR REPLACE PROCEDURE move_data_per_week IS
    v_err VARCHAR2(4000);
BEGIN
    INSERT INTO TESTTABLE2 (id, text, data_)
    SELECT id, text, data_
    FROM TESTTABLE1
    WHERE data_ < TRUNC(SYSDATE) - 7;

    DELETE FROM TESTTABLE1
    WHERE data_ < TRUNC(SYSDATE) - 7;

    COMMIT;

    INSERT INTO JOB_LOG (job_name, run_time, job_status)
    VALUES ('MOVE_DATA_JOB', SYSDATE, 'SUCCESS');
    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        v_err := SQLERRM;
        ROLLBACK;
        
        INSERT INTO JOB_LOG (job_name, run_time, job_status, error_msg)
        VALUES ('MOVE_DATA_JOB', SYSDATE, 'ERROR', v_err);
        COMMIT;
        RAISE;
END;
/

ALTER SESSION SET NLS_DATE_LANGUAGE = 'AMERICAN';

DECLARE
    v_job NUMBER;
BEGIN
    DBMS_JOB.SUBMIT(
        job       => v_job,
        what      => 'move_data_per_week;',  
        next_date => NEXT_DAY(TRUNC(SYSDATE), 'SUNDAY') + 3/24, 
        interval  => 'NEXT_DAY(TRUNC(SYSDATE), ''SUNDAY'') + 3/24'
    );
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('DBMS_JOB Created. Job ID: ' || v_job);
END;
/

SELECT job, next_date, broken, interval, what FROM USER_JOBS WHERE what LIKE '%move_data%';

DECLARE
    v_job_id NUMBER;
BEGIN
    SELECT job INTO v_job_id FROM USER_JOBS WHERE what LIKE '%move_data_per_week%' AND ROWNUM = 1;
    
    DBMS_JOB.RUN(v_job_id);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('DBMS_JOB Manual Run executed for ID: ' || v_job_id);
END;
/

SELECT * FROM JOB_LOG ORDER BY id DESC FETCH FIRST 1 ROWS ONLY;
SELECT count(*) as count_table1_after FROM TESTTABLE1;
SELECT count(*) as count_table2_after FROM TESTTABLE2;

DECLARE
    v_job_id NUMBER;
BEGIN
    SELECT job INTO v_job_id FROM USER_JOBS WHERE what LIKE '%move_data_per_week%' AND ROWNUM = 1;
    DBMS_JOB.BROKEN(v_job_id, true);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('DBMS_JOB Broken set to TRUE for ID: ' || v_job_id);
END;
/

DECLARE
    v_job_id NUMBER;
BEGIN
    SELECT job INTO v_job_id FROM USER_JOBS WHERE what LIKE '%move_data_per_week%' AND ROWNUM = 1;
    DBMS_JOB.BROKEN(v_job_id, false);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('DBMS_JOB Broken set to FALSE for ID: ' || v_job_id);
END;
/

DECLARE
    v_job_id NUMBER;
BEGIN
    SELECT job INTO v_job_id FROM USER_JOBS WHERE what LIKE '%move_data_per_week%' AND ROWNUM = 1;
    DBMS_JOB.NEXT_DATE(v_job_id, TRUNC(SYSDATE + 1) + 3/24);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('DBMS_JOB Next Date changed for ID: ' || v_job_id);
END;
/

DECLARE
    v_job_id NUMBER;
BEGIN
    FOR r IN (SELECT job FROM USER_JOBS WHERE what LIKE '%move_data_per_week%') LOOP
        DBMS_JOB.REMOVE(r.job);
        DBMS_OUTPUT.PUT_LINE('DBMS_JOB Removed ID: ' || r.job);
    END LOOP;
    COMMIT;
END;
/