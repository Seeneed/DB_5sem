ALTER SESSION SET NLS_DATE_LANGUAGE = 'AMERICAN';

BEGIN
    DBMS_SCHEDULER.DROP_JOB('JOB_MOVE_DATA');
EXCEPTION WHEN OTHERS THEN NULL; END;
/

BEGIN
    DBMS_SCHEDULER.CREATE_JOB(
        job_name        => 'JOB_MOVE_DATA',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'move_data_per_week',  
        start_date      => NEXT_DAY(TRUNC(SYSDATE), 'SUNDAY') + 3/24,
        repeat_interval => 'FREQ=WEEKLY; BYDAY=SUN; BYHOUR=3; BYMINUTE=0; BYSECOND=0',
        enabled         => TRUE        
    );
    DBMS_OUTPUT.PUT_LINE('Scheduler Job created: JOB_MOVE_DATA');
END;
/

SELECT job_name, job_action, start_date, repeat_interval, enabled, state, next_run_date
FROM USER_SCHEDULER_JOBS WHERE job_name = 'JOB_MOVE_DATA';

BEGIN
    DBMS_SCHEDULER.RUN_JOB(JOB_NAME => 'JOB_MOVE_DATA');
    DBMS_OUTPUT.PUT_LINE('Scheduler Job ran manually');
END;
/

SELECT * FROM job_log ORDER BY id DESC FETCH FIRST 1 ROWS ONLY;

BEGIN
    DBMS_SCHEDULER.DISABLE('JOB_MOVE_DATA');
    DBMS_OUTPUT.PUT_LINE('Scheduler Job disabled');
END;
/

BEGIN
    DBMS_SCHEDULER.ENABLE('JOB_MOVE_DATA');
    DBMS_OUTPUT.PUT_LINE('Scheduler Job enabled');
END;
/

BEGIN
    DBMS_SCHEDULER.SET_ATTRIBUTE(
        name      => 'JOB_MOVE_DATA',
        attribute => 'start_date', 
        value     => TRUNC(SYSDATE + 1) + 3/24
    );
    DBMS_OUTPUT.PUT_LINE('Scheduler Job start_date updated');
END;
/

BEGIN
    DBMS_SCHEDULER.DROP_JOB('JOB_MOVE_DATA');
    DBMS_OUTPUT.PUT_LINE('Scheduler Job dropped');
END;
/