DO $$ 
DECLARE 
    v_start_time TIMESTAMP := clock_timestamp(); 
BEGIN 
    RAISE NOTICE 'Отключение триггера snils_check_trigger...'; 
    ALTER TABLE public.users DISABLE TRIGGER snils_check_trigger; 

    RAISE NOTICE 'Очистка таблицы...'; 
    TRUNCATE TABLE public.users RESTART IDENTITY; 

    RAISE NOTICE 'Генерация 900 000 ВАЛИДНЫХ СНИЛС...'; 
    INSERT INTO public.users (full_name, raw_snils, clean_snils) 
    SELECT 
        'Тестовый Пользователь Валидный ' || row_number() OVER (), 
        SUBSTR(d, 1, 3) || '-' || SUBSTR(d, 4, 3) || '-' || SUBSTR(d, 7, 3) || ' ' || ch, 
        d || ch 
    FROM (
        SELECT DISTINCT d, ch
        FROM (
            SELECT 
                d, 
                CASE 
                    WHEN (sum_calc % 101) = 100 OR (sum_calc % 101) = 101 THEN '00' 
                    ELSE LPAD((sum_calc % 101)::text, 2, '0') 
                END as ch 
            FROM (
                SELECT 
                    d, 
                    (SUBSTR(d, 1, 1)::int * 9) + 
                    (SUBSTR(d, 2, 1)::int * 8) + 
                    (SUBSTR(d, 3, 1)::int * 7) + 
                    (SUBSTR(d, 4, 1)::int * 6) + 
                    (SUBSTR(d, 5, 1)::int * 5) + 
                    (SUBSTR(d, 6, 1)::int * 4) + 
                    (SUBSTR(d, 7, 1)::int * 3) + 
                    (SUBSTR(d, 8, 1)::int * 2) + 
                    (SUBSTR(d, 9, 1)::int * 1) as sum_calc 
                FROM (
                    SELECT LPAD((1001999 + (floor(random() * 700000000)))::bigint::text, 9, '0') as d 
                    FROM generate_series(1, 950000) 
                ) k
            ) l
        ) m
        LIMIT 900000
    ) unique_valid; 

    RAISE NOTICE 'Генерация 100 000 НЕВАЛИДНЫХ СНИЛС...'; 
    INSERT INTO public.users (full_name, raw_snils, clean_snils) 
    SELECT 
        'Тестовый Пользователь Ошибочный ' || row_number() OVER (), 
        SUBSTR(d, 1, 3) || '-' || SUBSTR(d, 4, 3) || '-' || SUBSTR(d, 7, 3) || ' ' || bad_ch, 
        d || bad_ch 
    FROM (
        SELECT d, bad_ch
        FROM (
            SELECT 
                d, 
                CASE WHEN (sum_calc % 101) = 50 THEN '00' ELSE '50' END as bad_ch
            FROM (
                SELECT 
                    d, 
                    (SUBSTR(d, 1, 1)::int * 9) + 
                    (SUBSTR(d, 2, 1)::int * 8) + 
                    (SUBSTR(d, 3, 1)::int * 7) + 
                    (SUBSTR(d, 4, 1)::int * 6) + 
                    (SUBSTR(d, 5, 1)::int * 5) + 
                    (SUBSTR(d, 6, 1)::int * 4) + 
                    (SUBSTR(d, 7, 1)::int * 3) + 
                    (SUBSTR(d, 8, 1)::int * 2) + 
                    (SUBSTR(d, 9, 1)::int * 1) as sum_calc 
                FROM (
                    SELECT LPAD((900000000 + i)::text, 9, '0') as d 
                    FROM generate_series(1, 100000) i
                ) k
            ) l
        ) m
    ) unique_invalid; 

    RAISE NOTICE 'Включение триггера snils_check_trigger обратно...'; 
    ALTER TABLE public.users ENABLE TRIGGER snils_check_trigger; 

    RAISE NOTICE 'Генерация успешно завершена за %', (clock_timestamp() - v_start_time); 
END $$;
