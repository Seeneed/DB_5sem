DECLARE
    --1
    PROCEDURE GET_TEACHERS (PCODE IN TEACHER.PULPIT%TYPE) IS
        CURSOR get_teachers IS
            SELECT TEACHER_NAME FROM TEACHER WHERE PULPIT = PCODE;
        name_teacher TEACHER.TEACHER_NAME%TYPE;
    BEGIN
        DBMS_OUTPUT.PUT_LINE('----- Преподаватели кафедры ' || PCODE || ' -----');
        OPEN get_teachers;
        LOOP
            FETCH get_teachers into name_teacher;
            exit when get_teachers %notfound;
            DBMS_OUTPUT.PUT_LINE(name_teacher);
        end LOOP;
        close get_teachers;
    end GET_TEACHERS;

    --2
    FUNCTION GET_NUM_TEACHERS (PCODE IN TEACHER.PULPIT%TYPE) RETURN NUMBER IS
        counter NUMBER;
    BEGIN
        select COUNT(*) into counter from TEACHER where PULPIT = PCODE;
        return counter;
    END GET_NUM_TEACHERS;
BEGIN
    GET_TEACHERS('ИСиТ');
    DBMS_OUTPUT.PUT_LINE('Количество преподавателей на кафедре ИСиТ: ' || GET_NUM_TEACHERS('ИСиТ'));
END;
/

--3
create or REPLACE PROCEDURE GET_TEACHERS(FCODE FACULTY.FACULTY%TYPE) IS
    CURSOR get_teachers IS
        SELECT T.TEACHER_NAME
        FROM TEACHER T
        JOIN PULPIT P ON T.PULPIT = P.PULPIT
        WHERE P.FACULTY = FCODE;
    rec get_teachers%ROWTYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----- Преподаватели факультета ' || FCODE || ' -----');
    for rec in get_teachers LOOP
        DBMS_OUTPUT.PUT_LINE(rec.TEACHER_NAME);
    end loop;
end GET_TEACHERS;
/

BEGIN
    GET_TEACHERS('ИДиП');
END;
/

CREATE or REPLACE PROCEDURE GET_SUBJECTS (PCODE SUBJECT.PULPIT%TYPE) IS
    CURSOR get_objects IS
        SELECT SUBJECT_NAME FROM SUBJECT where PULPIT = PCODE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('----- Дисциплины кафедры ' || PCODE || ' -----');
    for x in get_objects LOOP
        DBMS_OUTPUT.PUT_LINE(x.SUBJECT_NAME);
    end loop;
end GET_SUBJECTS;
/

BEGIN
    GET_SUBJECTS('ИСиТ');
END;
/

--4
CREATE or REPLACE FUNCTION GET_NUM_TEACHERS (FCODE FACULTY.FACULTY%TYPE) return NUMBER IS
    counter NUMBER;
BEGIN
    select count(*)
    into counter
    from TEACHER T
    join PULPIT P on T.PULPIT = P.PULPIT
    where P.FACULTY = FCODE;
    return counter;
end GET_NUM_TEACHERS;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('Количество преподавателей на ХТиТ: ' || GET_NUM_TEACHERS('ХТиТ'));
END;
/

create or replace FUNCTION GET_NUM_SUBJECTS (PCODE SUBJECT.PULPIT%TYPE) RETURN NUMBER IS
    counter NUMBER;
BEGIN
    select count(*) into counter from SUBJECT where PULPIT = PCODE;
    return counter;
end GET_NUM_SUBJECTS;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('Количество дисциплин на ИСиТ: ' || GET_NUM_SUBJECTS('ИСиТ'));
END;
/

--5
create or replace PACKAGE TEACHERS IS
    PROCEDURE GET_TEACHERS (FCODE FACULTY.FACULTY%TYPE);
    PROCEDURE GET_SUBJECTS (PCODE SUBJECT.PULPIT%TYPE);
    FUNCTION GET_NUM_TEACHERS (FCODE FACULTY.FACULTY%TYPE) RETURN NUMBER;
    FUNCTION GET_NUM_SUBJECTS (PCODE SUBJECT.PULPIT%TYPE) RETURN NUMBER;
end TEACHERS;
/

CREATE OR REPLACE PACKAGE BODY TEACHERS IS
    PROCEDURE GET_TEACHERS (FCODE FACULTY.FACULTY%TYPE) IS
        BEGIN
            DBMS_OUTPUT.PUT_LINE('Список преподавателей ' || FCODE);
            FOR rec IN (
                SELECT T.TEACHER_NAME 
                FROM TEACHER T 
                JOIN PULPIT P ON T.PULPIT = P.PULPIT 
                WHERE P.FACULTY = FCODE
            ) LOOP
                DBMS_OUTPUT.PUT_LINE(rec.TEACHER_NAME);
            END LOOP;
        END GET_TEACHERS;

        PROCEDURE GET_SUBJECTS (PCODE SUBJECT.PULPIT%TYPE) IS
        BEGIN
            DBMS_OUTPUT.PUT_LINE('Список дисциплин ' || PCODE);
            FOR rec IN (SELECT SUBJECT_NAME FROM SUBJECT WHERE PULPIT = PCODE) LOOP
                DBMS_OUTPUT.PUT_LINE(rec.SUBJECT_NAME);
            END LOOP;
        END GET_SUBJECTS;

        FUNCTION GET_NUM_TEACHERS (FCODE FACULTY.FACULTY%TYPE) RETURN NUMBER IS
            counter NUMBER;
        BEGIN
            SELECT COUNT(*) INTO counter
            FROM TEACHER T
            JOIN PULPIT P ON T.PULPIT = P.PULPIT
            WHERE P.FACULTY = FCODE;
            RETURN counter;
        END GET_NUM_TEACHERS;

        FUNCTION GET_NUM_SUBJECTS (PCODE SUBJECT.PULPIT%TYPE) RETURN NUMBER IS
            counter NUMBER;
        BEGIN
            SELECT COUNT(*) INTO counter
            FROM SUBJECT WHERE PULPIT = PCODE;
            RETURN counter;
        END GET_NUM_SUBJECTS;
end TEACHERS;
/

--6
declare
    faculty_code FACULTY.FACULTY%TYPE := 'ИДиП';
    pulpit_code SUBJECT.PULPIT%TYPE := 'ИСиТ';
    counter NUMBER;
BEGIN
    TEACHERS.GET_TEACHERS(faculty_code);
    counter := TEACHERS.GET_NUM_TEACHERS(faculty_code);
    DBMS_OUTPUT.PUT_LINE('Количество преподавателей на ' || faculty_code || ': ' || counter);
    TEACHERS.GET_SUBJECTS(pulpit_code);
    counter := TEACHERS.GET_NUM_SUBJECTS(pulpit_code);
    DBMS_OUTPUT.PUT_LINE('Количество дисциплин на кафедре ' || pulpit_code || ': ' || counter);
END;
/

