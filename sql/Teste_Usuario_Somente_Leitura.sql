SELECT
    line_number,
    type,
    database,
    user_name,
    address,
    auth_method,
    error
FROM pg_hba_file_rules
ORDER BY line_number;


SELECT
    session_user AS usuario_conectado,
    current_database() AS banco;


SELECT *
FROM public.leitura
LIMIT 5;


DELETE FROM public.leitura
WHERE FALSE;
