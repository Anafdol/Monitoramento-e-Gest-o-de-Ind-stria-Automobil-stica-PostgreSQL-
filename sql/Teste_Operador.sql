SELECT
    current_user AS usuario,
    current_database() AS banco;
SELECT *
FROM public.leitura
LIMIT 5;

DELETE FROM public.leitura
WHERE FALSE;
