DROP SCHEMA IF EXISTS snils CASCADE;
CREATE SCHEMA snils;

CREATE OR REPLACE FUNCTION snils.clean(p_snils TEXT) 
RETURNS CHAR(11) AS $$
    SELECT COALESCE(REGEXP_REPLACE(p_snils, '[^\d]', '', 'g'), '')::CHAR(11);
$$ LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE;

CREATE OR REPLACE FUNCTION snils.is_valid_clean(p_snils CHAR(11)) 
RETURNS BOOLEAN AS $$
DECLARE
    v_clean_text TEXT;
    v_sum INT;
    v_calc_check INT;
    v_given_check INT;
BEGIN
    v_clean_text := TRIM(p_snils);
    
    IF v_clean_text IS NULL OR LENGTH(v_clean_text) != 11 THEN 
        RETURN FALSE; 
    END IF;
    
    IF LEFT(v_clean_text, 9)::BIGINT <= 1001998 THEN 
        RETURN TRUE; 
    END IF;

    v_sum := (SUBSTR(v_clean_text, 1, 1)::INT * 9) +
             (SUBSTR(v_clean_text, 2, 1)::INT * 8) +
             (SUBSTR(v_clean_text, 3, 1)::INT * 7) +
             (SUBSTR(v_clean_text, 4, 1)::INT * 6) +
             (SUBSTR(v_clean_text, 5, 1)::INT * 5) +
             (SUBSTR(v_clean_text, 6, 1)::INT * 4) +
             (SUBSTR(v_clean_text, 7, 1)::INT * 3) +
             (SUBSTR(v_clean_text, 8, 1)::INT * 2) +
             (SUBSTR(v_clean_text, 9, 1)::INT * 1);

    v_calc_check := v_sum % 101;
    IF v_calc_check = 100 OR v_calc_check = 101 THEN 
        v_calc_check := 0; 
    END IF;

    v_given_check := RIGHT(v_clean_text, 2)::INT;
    RETURN v_calc_check = v_given_check;
END;
$$ LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE;

CREATE OR REPLACE FUNCTION snils.is_valid(p_snils TEXT) 
RETURNS BOOLEAN AS $$
    SELECT snils.is_valid_clean(snils.clean(p_snils));
$$ LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE;

CREATE OR REPLACE FUNCTION snils.is_valid(p_snils BIGINT) 
RETURNS BOOLEAN AS $$
    SELECT snils.is_valid_clean(LPAD(p_snils::TEXT, 11, '0')::CHAR(11));
$$ LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE;

CREATE OR REPLACE PROCEDURE snils.mass_check_users() AS $$
DECLARE
    v_start_time TIMESTAMP;
    v_end_time TIMESTAMP;
    v_total_rows INT;
    v_invalid_rows INT;
BEGIN
    v_start_time := clock_timestamp();
    
    SELECT COUNT(*), COUNT(*) FILTER (WHERE NOT snils.is_valid(raw_snils))
    INTO v_total_rows, v_invalid_rows
    FROM public.users;
    
    v_end_time := clock_timestamp();
    
    RAISE NOTICE '=== РЕЗУЛЬТАТЫ МАССОВОЙ ПРОВЕРКИ ===';
    RAISE NOTICE 'Обработано строк: %', v_total_rows;
    RAISE NOTICE 'Найдено невалидных СНИЛС: %', v_invalid_rows;
    RAISE NOTICE 'Время выполнения: %', (v_end_time - v_start_time);
END;
$$ LANGUAGE plpgsql;
