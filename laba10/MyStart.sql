--1
ALTER TABLE TEACHER ADD (
    BIRTHDAY DATE,
    SALARY NUMBER(10,2)
);

UPDATE TEACHER SET BIRTHDAY = TO_DATE('15.05.1970', 'DD.MM.YYYY'), SALARY = 3500 WHERE TEACHER = 'СМЛВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('20.03.1965', 'DD.MM.YYYY'), SALARY = 2800 WHERE TEACHER = 'АКНВЧ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('01.01.1980', 'DD.MM.YYYY'), SALARY = 2600 WHERE TEACHER = 'КЛСНВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('10.07.1972', 'DD.MM.YYYY'), SALARY = 2720 WHERE TEACHER = 'ГРМН';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('25.11.1968', 'DD.MM.YYYY'), SALARY = 2780 WHERE TEACHER = 'ЛЩНК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('03.09.1985', 'DD.MM.YYYY'), SALARY = 2650 WHERE TEACHER = 'БРКВЧ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('12.12.1975', 'DD.MM.YYYY'), SALARY = 2700 WHERE TEACHER = 'ДДК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('28.02.1960', 'DD.MM.YYYY'), SALARY = 2850 WHERE TEACHER = 'КБЛ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('17.06.1978', 'DD.MM.YYYY'), SALARY = 1680 WHERE TEACHER = 'УРБ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('08.04.1982', 'DD.MM.YYYY'), SALARY = 2620 WHERE TEACHER = 'РМНК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('09.10.1971', 'DD.MM.YYYY'), SALARY = 5730 WHERE TEACHER = 'ПСТВЛВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('05.08.1973', 'DD.MM.YYYY'), SALARY = 2690 WHERE TEACHER = 'ГРН';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('22.01.1988', 'DD.MM.YYYY'), SALARY = 7580 WHERE TEACHER = 'ЖЛК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('14.03.1967', 'DD.MM.YYYY'), SALARY = 3790 WHERE TEACHER = 'БРТШВЧ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('19.09.1959', 'DD.MM.YYYY'), SALARY = 8820 WHERE TEACHER = 'ЮДНКВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('06.02.1970', 'DD.MM.YYYY'), SALARY = 1710 WHERE TEACHER = 'БРНВСК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('11.04.1963', 'DD.MM.YYYY'), SALARY = 2760 WHERE TEACHER = 'НВРВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('23.07.1981', 'DD.MM.YYYY'), SALARY = 3130 WHERE TEACHER = 'РВКЧ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('04.10.1976', 'DD.MM.YYYY'), SALARY = 6170 WHERE TEACHER = 'ДМДК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('29.05.1966', 'DD.MM.YYYY'), SALARY = 7370 WHERE TEACHER = 'МШКВСК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('18.08.1974', 'DD.MM.YYYY'), SALARY = 7500 WHERE TEACHER = 'ЛБХ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('21.06.1969', 'DD.MM.YYYY'), SALARY = 7420 WHERE TEACHER = 'ЗВГЦВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('07.11.1955', 'DD.MM.YYYY'), SALARY = 9100 WHERE TEACHER = 'БЗБРДВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('24.12.1977', 'DD.MM.YYYY'), SALARY = 6160 WHERE TEACHER = 'ПРКПЧК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('16.03.1964', 'DD.MM.YYYY'), SALARY = 7820 WHERE TEACHER = 'НСКВЦ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('30.01.1979', 'DD.MM.YYYY'), SALARY = 6430 WHERE TEACHER = 'МХВ';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('13.04.1958', 'DD.MM.YYYY'), SALARY = 8840 WHERE TEACHER = 'ЕЩНК';
UPDATE TEACHER SET BIRTHDAY = TO_DATE('26.09.1961', 'DD.MM.YYYY'), SALARY = 8140 WHERE TEACHER = 'ЖРСК';

COMMIT;

select * from TEACHER;

ALTER TABLE TEACHER DROP (BIRTHDAY, SALARY);

--2
SELECT
    TEACHER_NAME,
    SUBSTR(TEACHER_NAME, 1, INSTR(TEACHER_NAME, ' ') - 1) || ' ' ||
    SUBSTR(TEACHER_NAME, INSTR(TEACHER_NAME, ' ', 1, 1) + 1, 1) || '.' ||
    SUBSTR(TEACHER_NAME, INSTR(TEACHER_NAME, ' ', 1, 2) + 1, 1) || '.' as SHORT_NAME
FROM TEACHER;

--3
select TEACHER_NAME, BIRTHDAY from TEACHER
where TO_CHAR(BIRTHDAY, 'D') = '1';

--4
CREATE OR REPLACE VIEW V_BIRTHDAY_NEXT_MONTH AS
SELECT TEACHER, TEACHER_NAME, BIRTHDAY
FROM TEACHER
WHERE TO_CHAR(BIRTHDAY, 'MM') = TO_CHAR(ADD_MONTHS(SYSDATE, 1), 'MM');
SELECT * FROM V_BIRTHDAY_NEXT_MONTH;

--5
CREATE OR REPLACE VIEW V_MONTH_BIRTHDAY_STATS AS
SELECT
    TO_CHAR(BIRTHDAY, 'MM') AS MONTH_NUM,
    TO_CHAR(BIRTHDAY, 'Month') AS MONTH_NAME,
    COUNT(*) AS TEACHER_COUNT
FROM TEACHER
GROUP BY TO_CHAR(BIRTHDAY, 'MM'), TO_CHAR(BIRTHDAY, 'Month')
ORDER BY MONTH_NUM;
select * from V_MONTH_BIRTHDAY_STATS;

--6
DECLARE
    CURSOR special_date IS
        SELECT TEACHER_NAME, BIRTHDAY
        from TEACHER;
    next_year NUMBER := EXTRACT(YEAR FROM SYSDATE) + 1;
    age_next_year NUMBER;
    rec special_date%ROWTYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Список юбиляров в ' || next_year || ' году:');
    open special_date;
    LOOP
        FETCH special_date into rec;
        exit when special_date %notfound;
        age_next_year := next_year - EXTRACT(YEAR FROM rec.BIRTHDAY);
        if mod(age_next_year, 5) = 0 then
            DBMS_OUTPUT.PUT_LINE(rec.TEACHER_NAME || ' - исполнится ' || age_next_year);
        END if;
    end loop;
    close special_date;
end;
/

--7
DECLARE
    CURSOR avg_salary IS
        select
            F.FACULTY_NAME,
            P.PULPIT_NAME,
            FLOOR(AVG(T.SALARY)) as AVG_SAL
        FROM TEACHER T
        join PULPIT P on T.PULPIT = P.PULPIT
        join FACULTY F on P.FACULTY = F.FACULTY
        GROUP by ROLLUP(F.FACULTY_NAME, P.PULPIT_NAME);
    rec avg_salary%ROWTYPE;
BEGIN
    open avg_salary;
    LOOP
        fetch avg_salary into rec;
        exit when avg_salary %notfound;
        if rec.FACULTY_NAME is null then
            DBMS_OUTPUT.PUT_LINE('Всего по университету: ' || rec.AVG_SAL);
        elsif rec.PULPIT_NAME is null THEN
            DBMS_OUTPUT.PUT_LINE('Средняя по факультету (' || rec.FACULTY_NAME || '): ' || rec.AVG_SAL);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Кафедра ' || rec.PULPIT_NAME || ': ' || rec.AVG_SAL);
        end if;
    end loop;
    close avg_salary;
end;
/

--8
declare
    type Address_Record is RECORD (
        City VARCHAR2(50),
        Street VARCHAR2(50)
    );

    type Employee_Record is RECORD (
        ID NUMBER,
        Name VARCHAR2(100),
        Address Address_Record
    );

    employee1 Employee_Record;
    employee2 Employee_Record;
BEGIN
    employee1.ID := 101;
    employee1.Name := 'Иван';
    employee1.Address.City := 'Минск';
    employee1.Address.Street := 'ул.Белорусская';
    DBMS_OUTPUT.PUT_LINE('----- Сотрудник 1 -----');
    DBMS_OUTPUT.PUT_LINE('ID: ' || employee1.ID);
    DBMS_OUTPUT.PUT_LINE('Имя: ' || employee1.Name);
    DBMS_OUTPUT.PUT_LINE('Город: ' || employee1.Address.City);
    DBMS_OUTPUT.PUT_LINE('Улица: ' || employee1.Address.Street);
    employee2 := employee1;
    employee2.Name := 'Петр';
    DBMS_OUTPUT.PUT_LINE('----- Сотрудник 2 -----');
    DBMS_OUTPUT.PUT_LINE('ID: ' || employee2.ID);
    DBMS_OUTPUT.PUT_LINE('Имя: ' || employee2.Name);
    DBMS_OUTPUT.PUT_LINE('Город: ' || employee2.Address.City);
    DBMS_OUTPUT.PUT_LINE('Улица: ' || employee2.Address.Street);
END;
/

