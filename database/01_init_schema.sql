CREATE TABLE IF NOT EXISTS public.users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name TEXT NOT NULL,
    raw_snils VARCHAR(20) NOT NULL,
    clean_snils CHAR(11) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
    CONSTRAINT uq_users_clean_snils UNIQUE (clean_snils),
    CONSTRAINT chk_clean_snils_format CHECK (clean_snils ~ '^\d{11}$')
);
