SET SERVEROUTPUT ON;

--1
BEGIN
    NULL;
END;
/

--2
BEGIN
    DBMS_OUTPUT.PUT_LINE('Hello World!');
END;
/

--3
DECLARE
    x NUMBER;
BEGIN
    x := 10 / 0;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Код ошибки: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Сообщение: ' || SQLERRM);
END;
/

--4
declare 
    x NUMBER := 10;
    y NUMBER := 11;
    z NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('x = '||x|| ', y = '||y );
BEGIN
    x := y / z;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Код ошибки: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Сообщение: ' || SQLERRM);
END;
DBMS_OUTPUT.PUT_LINE('z = '||z);
END;
/

--5
select name, value from V$PARAMETER where name = 'plsql_warnings';

--6
select keyword from V$RESERVED_WORDS
where length = 1 and keyword != 'A'
/

--7
select keyword from V$RESERVED_WORDS
where length > 1 and keyword != 'A' order by keyword
/

--8
select name, value, description
from V$PARAMETER
where name like '%plsql%';

--в SQLPlus
--SHOW PARAMETER plsql;

--9-17
DECLARE
    -- 10
    x NUMBER(5) := 10;
    y NUMBER(5) := 3;
    result_div NUMBER;
    
    -- 12
    fixed_value NUMBER(5, 2) := 123.45;
    
    -- 13
    scale_value NUMBER(5, -2) := 12355; 
    
    -- 14
    binary_float_value BINARY_FLOAT := 1.5f;
    
    -- 15
    binary_double_value BINARY_DOUBLE := 1234.5678d;
    
    -- 16
    exp_value NUMBER := 1.5E2;
    
    -- 17
    bool_value BOOLEAN := TRUE;
    
BEGIN
    -- 11
    DBMS_OUTPUT.PUT_LINE('Сумма: ' || (x + y));
    DBMS_OUTPUT.PUT_LINE('Деление: ' || (x / y));
    
    result_div := MOD(x, y);
    DBMS_OUTPUT.PUT_LINE('Остаток от деления (MOD): ' || result_div);
    
    DBMS_OUTPUT.PUT_LINE('--- Типы данных ---');
    DBMS_OUTPUT.PUT_LINE('Значение с фиксированной точкой: ' || fixed_value);
    DBMS_OUTPUT.PUT_LINE('Значение с фиксированной точкой и отрицательным округлением: ' || scale_value);
    DBMS_OUTPUT.PUT_LINE('Binary Float: ' || binary_float_value);
    DBMS_OUTPUT.PUT_LINE('Binary Double: ' || binary_double_value);
    DBMS_OUTPUT.PUT_LINE('Экспонента: ' || exp_value);
    
    DBMS_OUTPUT.PUT_LINE('Boolean value: ' || 
        CASE WHEN bool_value THEN 'TRUE' ELSE 'FALSE' END
    );
END;
/

--18
DECLARE
    const_pi CONSTANT number := 3.14;
    const_text CONSTANT VARCHAR2(10) := 'Hello';
    const_symbol CONSTANT CHAR(1) := 'A';
BEGIN
    DBMS_OUTPUT.PUT_LINE('Число пи: ' || const_pi);
    DBMS_OUTPUT.PUT_LINE('Сообщение: ' || const_text);
    DBMS_OUTPUT.PUT_LINE('Символ: ' || const_symbol);
    DBMS_OUTPUT.PUT_LINE('Площадь круга: ' || (const_pi * 5 * 5));
end;
/

--19
DECLARE
    x number := 100;
    y x%TYPE;
BEGIN
    y := 200;
    DBMS_OUTPUT.PUT_LINE('Первое значение: ' || x);
    DBMS_OUTPUT.PUT_LINE('Второе значение: ' || y);
END;
/

--20
DECLARE
    user_info USER_USERS%ROWTYPE;
BEGIN
    SELECT * INTO user_info from USER_USERS where rownum = 1;
    DBMS_OUTPUT.put_line('Имя пользователя: ' || user_info.username);
    DBMS_OUTPUT.put_line('Статус аккаунта: ' || user_info.account_status);
END;
/

--21-22
declare 
    x NUMBER := 20;
BEGIN
    IF x > 10 THEN
        DBMS_OUTPUT.PUT_LINE('Больше 10');
    END IF;

    IF x > 100 THEN
        DBMS_OUTPUT.PUT_LINE('Больше 100');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Не больше 100');
    END IF;

    IF x = 10 THEN
        DBMS_OUTPUT.PUT_LINE('Значение равно 10');
    ELSIF x = 20 THEN
        DBMS_OUTPUT.PUT_LINE('Значение равно 20');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Переменная имеет другое значение');
    END IF;
END;
/

--23
DECLARE
    mark NUMBER := 5;
BEGIN
    case mark
        WHEN 5 then dbms_output.PUT_LINE('Отлично');
        else DBMS_OUTPUT.PUT_LINE('Другая оценка');
    end case;
end;
/

--24
DECLARE
    counter NUMBER := 1;
BEGIN
    LOOP
        DBMS_OUTPUT.PUT_LINE('Итерация: ' || counter);
        counter := counter + 1;
        EXIT WHEN counter > 5;
    end LOOP;
end;
/

--25
DECLARE
    counter NUMBER := 1;
BEGIN
    WHILE counter <= 5 LOOP
        DBMS_OUTPUT.PUT_LINE('Итерация: ' || counter);
        counter := counter + 1;
    end LOOP;
END;
/

--26
BEGIN
    for i in 1..5 LOOP
        DBMS_OUTPUT.PUT_LINE('Итерация: ' || i);
    end loop;
end;
/
