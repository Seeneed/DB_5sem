SET SERVEROUTPUT ON;

--1
DECLARE
    teacher_name TEACHER.TEACHER_NAME%TYPE;
BEGIN
    SELECT TEACHER_NAME INTO teacher_name
    from TEACHER
    WHERE TEACHER = 'СМЛВ';
    DBMS_OUTPUT.PUT_LINE('Преподаватель: ' || teacher_name);
END;
/

--2
DECLARE
    teacher_name TEACHER.TEACHER_NAME%TYPE;
BEGIN
    select TEACHER_NAME INTO teacher_name
    FROM TEACHER
    WHERE PULPIT = 'ИСиТ';
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Код ошибки: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Сообщение: ' || SQLERRM);
END;
/

--3
DECLARE
    subject_name SUBJECT.SUBJECT_NAME%TYPE;
BEGIN
    select SUBJECT_NAME INTO subject_name
    from SUBJECT
    where PULPIT = 'ИСиТ';
EXCEPTION
    when TOO_MANY_ROWS THEN
        dbms_output.PUT_LINE('Ошибка: ожидалась одна строка, а вернулось много.');
END;
/ 

--4
DECLARE
    capacity AUDITORIUM.AUDITORIUM_CAPACITY%TYPE;
BEGIN
    update AUDITORIUM set AUDITORIUM_CAPACITY = AUDITORIUM_CAPACITY + 1
    where AUDITORIUM_TYPE = 'ЛК';
    DBMS_OUTPUT.put_line('Обновлено строк: ' || SQL%ROWCOUNT);
    select AUDITORIUM_CAPACITY into capacity
    from AUDITORIUM
    where AUDITORIUM = '999-1';
EXCEPTION
    when no_data_found then
        dbms_output.PUT_LINE('Ошибка: такой аудитории не найдено');
end;
/

--5
BEGIN
    update FACULTY
    set FACULTY_NAME = 'Химической технологии и техники'
    where FACULTY = 'ХТиТ';
    DBMS_OUTPUT.PUT_LINE('Команда выполнено. Обновлено строк: ' || SQL%ROWCOUNT);
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Изменения отменены. Данные остались прежним');
end;
/

--6
BEGIN
    UPDATE PULPIT
    SET PULPIT = 'ПОиСОИ'
    where PULPIT = 'ИСиТ';
EXCEPTION
    WHEN dup_val_on_index then
        DBMS_OUTPUT.PUT_LINE('Ошибка: кафедра с таким кодом уже существует');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка');
END;
/

--7
BEGIN
    INSERT into AUDITORIUM_TYPE (AUDITORIUM_TYPE, AUDITORIUM_TYPENAME)
    values ('Спортзал', 'Спортивный зал');
    commit;
    DBMS_OUTPUT.PUT_LINE('Новый тип аудитории добавлен');
end;
/

--8
BEGIN
    INSERT into FACULTY(FACULTY, FACULTY_NAME)
    VALUES('ТОВ', 'Технологии органических веществ');
EXCEPTION
    when dup_val_on_index THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка вставки: Факультет с кодом ТОВ уже существует');
end;
/

--9
BEGIN
    DELETE from AUDITORIUM_TYPE
    where AUDITORIUM_TYPE = 'Спортзал';
    commit;
    DBMS_OUTPUT.PUT_LINE('Запись удалена');
end;
/

--10
BEGIN
    DELETE from FACULTY where FACULTY = 'ИДиП';
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: Удалить запись нельзя, так как она используется в других таблицах');
        DBMS_OUTPUT.PUT_LINE('Код ошибки: ' || sqlcode);
        DBMS_OUTPUT.PUT_LINE('Детали: ' || sqlerrm);
end;
/

--11
DECLARE
    CURSOR teachers IS
        SELECT TEACHER, TEACHER_NAME FROM TEACHER;
    teacher_code TEACHER.TEACHER%TYPE;
    teacher_name TEACHER.TEACHER_NAME%TYPE;
BEGIN
    open teachers;
    LOOP
        FETCH teachers into teacher_code, teacher_name;
        exit when teachers%notfound;
        DBMS_OUTPUT.PUT_LINE(TRIM(teacher_code) || ' : ' || teacher_name);
    end loop;
    close teachers;
END;
/

--12
DECLARE
    cursor subjects IS
        SELECT * from SUBJECT;
    subject_record SUBJECT%ROWTYPE;
BEGIN
    open subjects;
    FETCH subjects into subject_record;
    while subjects%FOUND LOOP
        DBMS_OUTPUT.PUT_LINE(TRIM(subject_record.SUBJECT) || ' - ' || subject_record.SUBJECT_NAME);
        FETCH subjects INTO subject_record;
    end loop;
end;
/

--13
BEGIN
    for x in (
        select P.PULPIT_NAME, T.TEACHER_NAME
        from TEACHER T
        join PULPIT P on T.PULPIT = P.PULPIT
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE('Кафедра: ' || x.PULPIT_NAME || '- Преподаватель: ' || x.TEACHER_NAME);
    end loop;
end;
/

--14
DECLARE
    cursor auditorium_cursor(min_value NUMBER, max_value NUMBER) IS
        select AUDITORIUM, AUDITORIUM_CAPACITY
        from AUDITORIUM
        where AUDITORIUM_CAPACITY BETWEEN min_value and max_value;
    auditorium_value AUDITORIUM%ROWTYPE;
BEGIN
    DBMS_OUTPUT.put_line('Basic Loop');
    open auditorium_cursor(0, 19);
    loop
        FETCH auditorium_cursor into auditorium_value.AUDITORIUM, auditorium_value.AUDITORIUM_CAPACITY;
        exit when auditorium_cursor%notfound;
        DBMS_OUTPUT.PUT_LINE(auditorium_value.AUDITORIUM || auditorium_value.AUDITORIUM_CAPACITY);
    end loop;
    close auditorium_cursor;

    DBMS_OUTPUT.put_line('While Loop');
    open auditorium_cursor(21, 30);
    FETCH auditorium_cursor into auditorium_value.AUDITORIUM, auditorium_value.AUDITORIUM_CAPACITY;
    while auditorium_cursor%found LOOP
        DBMS_OUTPUT.PUT_LINE(auditorium_value.AUDITORIUM || auditorium_value.AUDITORIUM_CAPACITY);
        FETCH auditorium_cursor into auditorium_value.AUDITORIUM, auditorium_value.AUDITORIUM_CAPACITY;
    end LOOP;
    close auditorium_cursor;

    DBMS_OUTPUT.put_line('For Loop');
    for x in auditorium_cursor(31, 60) LOOP
        DBMS_OUTPUT.PUT_LINE(x.AUDITORIUM || x.AUDITORIUM_CAPACITY);
    end loop;
    
    for x in auditorium_cursor(61, 80) LOOP
        DBMS_OUTPUT.PUT_LINE(x.AUDITORIUM || x.AUDITORIUM_CAPACITY);
    end loop;

    for x in auditorium_cursor(81, 100) LOOP
        DBMS_OUTPUT.PUT_LINE(x.AUDITORIUM || x.AUDITORIUM_CAPACITY);
    end loop;
end;
/

--15
declare
    auditorium_cursor SYS_REFCURSOR;
    name_value AUDITORIUM.AUDITORIUM_NAME%TYPE;
    capacity_value AUDITORIUM.AUDITORIUM_CAPACITY%TYPE;
    capacity_value_for_filter NUMBER := 80;
begin
    open auditorium_cursor FOR
        select AUDITORIUM_NAME, AUDITORIUM_CAPACITY
        from AUDITORIUM
        where AUDITORIUM_CAPACITY > capacity_value_for_filter;
    loop
        fetch auditorium_cursor into name_value, capacity_value;
        exit when auditorium_cursor%notfound;
        dbms_output.PUT_LINE('Аудитория: ' || name_value || ' мест: ' || capacity_value);
        end loop;
    close auditorium_cursor;
end;
/

--16
begin
    for x in (
        select * from (
            select TEACHER_NAME, PULPIT
            from TEACHER
            where pulpit = 'ИСиТ'
        ) where rownum <= 5
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE('Преподаватель: ' || x.TEACHER_NAME);
    end loop;
end;
/

--17
declare
    cursor auditorium_cursor is
        select AUDITORIUM_CAPACITY
        from AUDITORIUM
        where AUDITORIUM_CAPACITY BETWEEN 40 AND 80
        FOR update;
    capacity_value AUDITORIUM.AUDITORIUM_CAPACITY%TYPE;
begin
    open auditorium_cursor;
    loop
        fetch auditorium_cursor into capacity_value;
        exit when auditorium_cursor%notfound;
        update AUDITORIUM
        set AUDITORIUM_CAPACITY = AUDITORIUM_CAPACITY * 0.9
        where current of auditorium_cursor;
    end loop;
    close auditorium_cursor;
    dbms_output.PUT_LINE('Вместимость обновлена');
    commit;
end;
/

--18
declare
    CURSOR delete_cursor is
    select AUDITORIUM
    from AUDITORIUM
    where AUDITORIUM_CAPACITY between 0 and 20
    for update;
    auditorium_value AUDITORIUM.AUDITORIUM%TYPE;
BEGIN
    open delete_cursor;
    fetch delete_cursor into auditorium_value;
    while delete_cursor%found LOOP
        delete from AUDITORIUM where current of delete_cursor;
        DBMS_OUTPUT.PUT_LINE('Удалена аудитория: ' || auditorium_value);
        fetch delete_cursor into auditorium_value;
    end loop;
    close delete_cursor;
    COMMIT;
end;
/

--19
declare
    rowid_value ROWID;
    teacher_name_value TEACHER.TEACHER_NAME%TYPE;
BEGIN
    select ROWID, TEACHER_NAME into rowid_value, teacher_name_value
    from TEACHER
    where TEACHER = 'СМЛВ';
    DBMS_OUTPUT.PUT_LINE('ROWID преподавателя: ' || rowid_value);
    update TEACHER
    set TEACHER_NAME = 'Смелов В.В.'
    where ROWID = rowid_value;
    DBMS_OUTPUT.PUT_LINE('Обновление успешно');
    COMMIT;
end;
/

--20
DECLARE
    counter_value NUMBER := 0;
begin
    for x in (select TEACHER_NAME FROM TEACHER) LOOP
        counter_value := counter_value + 1;
        DBMS_OUTPUT.PUT_LINE(counter_value || '. ' || x.TEACHER_NAME);
        if mod(counter_value, 3) = 0 THEN
            dbms_output.PUT_LINE('----------');
        end if;
    end loop;
end;
/

