SELECT
    rolname AS usuario,
    rolcanlogin AS pode_fazer_login,
    has_table_privilege(
        rolname, 'public.leitura', 'SELECT'
    ) AS consultar_leituras,
    has_table_privilege(
        rolname, 'public.leitura', 'INSERT'
    ) AS inserir_leituras,
    has_table_privilege(
        rolname, 'public.leitura', 'DELETE'
    ) AS excluir_leituras,
    has_table_privilege(
        rolname, 'public.vw_resumo_leituras', 'SELECT'
    ) AS consultar_view
FROM pg_roles
WHERE rolname IN (
    'admin_industrial',
    'operador',
    'gestor',
    'somente_leitura'
)
ORDER BY rolname;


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


SHOW hba_file;

SELECT
    rolname AS usuario,
    rolcanlogin AS pode_fazer_login,
    has_table_privilege(
        rolname, 'public.leitura', 'SELECT'
    ) AS consultar_leituras,
    has_table_privilege(
        rolname, 'public.leitura', 'INSERT'
    ) AS inserir_leituras,
    has_table_privilege(
        rolname, 'public.leitura', 'DELETE'
    ) AS excluir_leituras,
    has_table_privilege(
        rolname, 'public.vw_resumo_leituras', 'SELECT'
    ) AS consultar_view
FROM pg_roles
WHERE rolname IN (
    'admin_industrial',
    'operador',
    'gestor',
    'somente_leitura'
)
ORDER BY rolname;



SELECT
    current_database() AS banco,
    inet_server_addr() AS endereco,
    inet_server_port() AS porta;



