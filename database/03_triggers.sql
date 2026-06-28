CREATE OR REPLACE FUNCTION public.snils_check_trigger_func() 
RETURNS TRIGGER AS $$
DECLARE
    v_clean CHAR(11);
BEGIN
    v_clean := snils.clean(NEW.raw_snils);
    
    IF v_clean IS NULL OR TRIM(v_clean) = '' OR NOT snils.is_valid_clean(v_clean) THEN
        RAISE EXCEPTION 'Некорректный СНИЛС: %', NEW.raw_snils;
    END IF;
    
    NEW.clean_snils := v_clean;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS snils_check_trigger ON public.users;

CREATE TRIGGER snils_check_trigger
BEFORE INSERT OR UPDATE OF raw_snils ON public.users
FOR EACH ROW
EXECUTE FUNCTION public.snils_check_trigger_func();
