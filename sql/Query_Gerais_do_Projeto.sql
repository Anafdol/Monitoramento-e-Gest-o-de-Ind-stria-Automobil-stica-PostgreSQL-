CREATE TABLE planta (
    id_planta BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    localizacao VARCHAR(150) NOT NULL,
    responsavel VARCHAR(100)
);

INSERT INTO planta (nome, localizacao, responsavel)
VALUES (
    'Fábrica Automobilística Principal',
    'São Paulo - SP',
    'Ana Flavia de Oliveira'
);

SELECT * FROM planta;

DELETE FROM planta
WHERE id_planta = 1;

CREATE TABLE linha_producao (
    id_linha BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_planta BIGINT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(200),

    FOREIGN KEY (id_planta) REFERENCES planta (id_planta)
);

INSERT INTO linha_producao (id_planta, nome, descricao)
VALUES (
    2,
    'Linha de Montagem',
    'Montagem de componentes dos veículos'
);

SELECT * FROM linha_producao;

CREATE TABLE equipamento (
    id_equipamento BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_linha BIGINT NOT NULL,
    codigo VARCHAR(50) NOT NULL UNIQUE,
    nome VARCHAR(100) NOT NULL,
    fabricante VARCHAR(100),
    modelo VARCHAR(100),
    data_instalacao DATE,
    status VARCHAR(20) NOT NULL,

    FOREIGN KEY (id_linha) REFERENCES linha_producao (id_linha)
);

SELECT * FROM equipamento;

SELECT id_linha, nome, id_planta
FROM linha_producao;


  INSERT INTO equipamento (
    id_linha,
    codigo,
    nome,
    fabricante,
    modelo,
    data_instalacao,
    status
)
VALUES
    (1, 'ROBO-MONTAGEM-002', 'Robô de Montagem', 'Fabricante ABB', 'Modelo C', '2024-01-15', 'ativo'),
    (1, 'ROBO-MONTAGEM-003', 'Robô de Montagem', 'Fabricante KUKA', 'Modelo A', '2023-01-15', 'ativo'),
    (1, 'ROBO-MONTAGEM-004', 'Robô de Montagem', 'Fabricante Yaskawa', 'Modelo A', '2025-10-11', 'ativo'),
    (1, 'ROBO-MONTAGEM-005', 'Robô de Montagem', 'Fabricante Yaskawa', 'Modelo A', '2025-01-15', 'ativo'),
    (1, 'ROBO-MONTAGEM-006', 'Robô de Montagem', 'Fabricante Universal', 'Modelo A', '2025-01-15', 'ativo'),
    (1, 'ROBO-MONTAGEM-007', 'Robô de Montagem', 'Fabricante Yaskawa', 'Modelo B', '2024-06-05', 'ativo'),
    (1, 'ROBO-MONTAGEM-008', 'Robô de Montagem', 'Fabricante Comau', 'Modelo A', '2024-09-15', 'ativo'),
    (1, 'ROBO-MONTAGEM-009', 'Robô de Montagem', 'Fabricante FANUC', 'Modelo A', '2021-02-07', 'ativo'),
    (1, 'ROBO-MONTAGEM-010', 'Robô de Montagem', 'Fabricante ABB Robotics', 'Modelo A', '2022-08-01', 'ativo');


CREATE TABLE tipo_sensor (
    id_tipo_sensor BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao VARCHAR(200)
);

INSERT INTO tipo_sensor (nome, descricao)
VALUES
    ('Temperatura', 'Mede a temperatura do equipamento'),
    ('Vibração', 'Mede a vibração do equipamento');

SELECT * FROM tipo_sensor;

CREATE TABLE unidade_medida (
    id_unidade BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    sigla VARCHAR(20) NOT NULL UNIQUE
);

INSERT INTO unidade_medida (nome, sigla)
VALUES
    ('Graus Celsius', '°C'),
    ('Milímetros por segundo', 'mm/s');

SELECT * FROM unidade_medida;

CREATE TABLE sensor (
    id_sensor BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_equipamento BIGINT NOT NULL,
    id_tipo_sensor BIGINT NOT NULL,
    id_unidade BIGINT NOT NULL,
    codigo VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(200),
    limite_inferior NUMERIC(12, 2),
    limite_superior NUMERIC(12, 2),

    FOREIGN KEY (id_equipamento)
        REFERENCES equipamento (id_equipamento),

    FOREIGN KEY (id_tipo_sensor)
        REFERENCES tipo_sensor (id_tipo_sensor),

    FOREIGN KEY (id_unidade)
        REFERENCES unidade_medida (id_unidade),

    CHECK (limite_inferior <= limite_superior)
);

SELECT id_equipamento, codigo, nome
FROM equipamento;

SELECT id_tipo_sensor, nome
FROM tipo_sensor;


SELECT id_unidade, nome, sigla
FROM unidade_medida;

INSERT INTO sensor (
    id_equipamento,
    id_tipo_sensor,
    id_unidade,
    codigo,
    descricao,
    limite_inferior,
    limite_superior
)
VALUES (
    11,
    1,
    1,
    'TEMP-002',
    'Sensor de temperatura do robô de montagem',
    0,
    80
);

SELECT * FROM sensor;

CREATE TABLE leitura (
    id_leitura BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_sensor BIGINT NOT NULL,
    data_hora TIMESTAMPTZ NOT NULL,
    valor NUMERIC(12, 2) NOT NULL,
    qualidade VARCHAR(20) NOT NULL,

    FOREIGN KEY (id_sensor)
        REFERENCES sensor (id_sensor)
);


INSERT INTO leitura (id_sensor, data_hora, valor, qualidade)
VALUES
    (1, '2026-11-25 08:00:00-03', 45.50, 'boa'),
    (1, '2026-11-25 14:00:00-03', 62.30, 'boa'),
    (1, '2026-11-26 08:00:00-03', 75.00, 'boa'),
    (1, '2026-11-26 14:00:00-03', 85.00, 'boa'),
    (1, '2026-11-27 08:00:00-03', 58.20, 'boa');

SELECT * FROM leitura;

CREATE TABLE alerta (
    id_alerta BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_leitura BIGINT NOT NULL UNIQUE,
    data_hora TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    severidade VARCHAR(20) NOT NULL,
    descricao VARCHAR(200) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'aberto',

    FOREIGN KEY (id_leitura)
        REFERENCES leitura (id_leitura)
);

INSERT INTO alerta (
    id_leitura,
    severidade,
    descricao
)
VALUES (
    4,
    'alta',
    'Temperatura acima do limite superior de 80 °C'
);

SELECT * FROM alerta;

CREATE TABLE tipo_manutencao (
    id_tipo_manutencao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao VARCHAR(200)
);

INSERT INTO tipo_manutencao (nome, descricao)
VALUES
    ('Preventiva', 'Manutenção planejada para prevenir problemas'),
    ('Corretiva', 'Manutenção realizada para corrigir um problema');

SELECT * FROM tipo_manutencao;

CREATE TABLE manutencao (
    id_manutencao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_equipamento BIGINT NOT NULL,
    id_tipo_manutencao BIGINT NOT NULL,
    data_inicio TIMESTAMPTZ NOT NULL,
    data_fim TIMESTAMPTZ,
    descricao VARCHAR(200) NOT NULL,
    status VARCHAR(20) NOT NULL,

    FOREIGN KEY (id_equipamento)
        REFERENCES equipamento (id_equipamento),

    FOREIGN KEY (id_tipo_manutencao)
        REFERENCES tipo_manutencao (id_tipo_manutencao),

    CHECK (data_fim >= data_inicio)
);

INSERT INTO manutencao (
    id_equipamento,
    id_tipo_manutencao,
    data_inicio,
    data_fim,
    descricao,
    status
)
VALUES (
    11,
    1,
    '2026-11-20 08:00:00-03',
    '2026-11-20 10:00:00-03',
    'Inspeção preventiva do robô de montagem',
    'concluida'
);

SELECT * FROM manutencao;

SELECT
    m.id_manutencao,
    e.codigo AS codigo_equipamento,
    e.nome AS equipamento,
    t.nome AS tipo_manutencao,
    m.data_inicio,
    m.data_fim,
    m.status
FROM manutencao AS m
JOIN equipamento AS e
    ON m.id_equipamento = e.id_equipamento
JOIN tipo_manutencao AS t
    ON m.id_tipo_manutencao = t.id_tipo_manutencao;


CREATE OR REPLACE FUNCTION verificar_limites_sensor()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO alerta (id_leitura, severidade, descricao)
    SELECT
        NEW.id_leitura,
        'alta',
        'Leitura fora dos limites do sensor'
    FROM sensor
    WHERE id_sensor = NEW.id_sensor
      AND (
          NEW.valor < limite_inferior
          OR NEW.valor > limite_superior
      );

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trigger_verificar_limites
AFTER INSERT ON leitura
FOR EACH ROW
EXECUTE FUNCTION verificar_limites_sensor();


INSERT INTO leitura (id_sensor, data_hora, valor, qualidade)
VALUES (1, CURRENT_TIMESTAMP, 90.00, 'boa');

SELECT * FROM alerta
ORDER BY id_alerta;

UPDATE alerta
SET status = 'em_analise'
WHERE id_alerta = 2;

SELECT id_alerta, id_leitura, descricao, status
FROM alerta
ORDER BY id_alerta;

CREATE TABLE tecnico (
    id_tecnico BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    especialidade VARCHAR(100),
    contato VARCHAR(100)
);

ALTER TABLE manutencao
ADD COLUMN id_tecnico BIGINT REFERENCES tecnico (id_tecnico);


INSERT INTO tecnico (nome, especialidade, contato)
VALUES (
    'Fabricio Deluca',
    'Manutenção de robôs industriais',
    'Fabricio.deluca@exemplo.com'
)
RETURNING *;


SELECT * FROM tecnico;

UPDATE manutencao
SET id_tecnico = 3
WHERE id_manutencao = 3;

SELECT * FROM manutencao;

SELECT
    m.id_manutencao,
    e.codigo AS codigo_equipamento,
    e.nome AS equipamento,
    tm.nome AS tipo_manutencao,
    t.nome AS tecnico,
    m.data_inicio,
    m.data_fim,
    m.status
FROM manutencao AS m
JOIN equipamento AS e
    ON m.id_equipamento = e.id_equipamento
JOIN tipo_manutencao AS tm
    ON m.id_tipo_manutencao = tm.id_tipo_manutencao
JOIN tecnico AS t
    ON m.id_tecnico = t.id_tecnico;

SELECT *
FROM manutencao
WHERE id_tecnico IS NULL;

ALTER TABLE manutencao
ALTER COLUMN id_tecnico SET NOT NULL;

SELECT
    a.id_alerta,
    e.codigo AS codigo_equipamento,
    s.codigo AS codigo_sensor,
    l.data_hora AS data_leitura,
    l.valor AS valor_medido,
    u.sigla AS unidade,
    s.limite_inferior,
    s.limite_superior,
    a.descricao,
    a.status
FROM alerta AS a
JOIN leitura AS l
    ON a.id_leitura = l.id_leitura
JOIN sensor AS s
    ON l.id_sensor = s.id_sensor
JOIN equipamento AS e
    ON s.id_equipamento = e.id_equipamento
JOIN unidade_medida AS u
    ON s.id_unidade = u.id_unidade
ORDER BY a.id_alerta;


UPDATE alerta
SET status = 'resolvido'
WHERE id_alerta = 2
  AND status = 'em_analise'
RETURNING id_alerta, descricao, status;

SELECT DISTINCT status
FROM alerta;


ALTER TABLE alerta
ADD CONSTRAINT chk_alerta_status
CHECK (status IN ('aberto', 'em_analise', 'resolvido'));

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

CREATE VIEW vw_alertas_detalhados AS
SELECT
    a.id_alerta,
    e.codigo AS codigo_equipamento,
    s.codigo AS codigo_sensor,
    l.data_hora AS data_leitura,
    l.valor AS valor_medido,
    u.sigla AS unidade,
    a.descricao,
    a.status
FROM alerta AS a
JOIN leitura AS l
    ON a.id_leitura = l.id_leitura
JOIN sensor AS s
    ON l.id_sensor = s.id_sensor
JOIN equipamento AS e
    ON s.id_equipamento = e.id_equipamento
JOIN unidade_medida AS u
    ON s.id_unidade = u.id_unidade;

SELECT * FROM vw_alertas_detalhados
ORDER BY id_alerta;


CREATE VIEW vw_resumo_leituras AS
SELECT
    s.id_sensor,
    s.codigo AS codigo_sensor,
    e.codigo AS codigo_equipamento,
    u.sigla AS unidade,
    COUNT(l.id_leitura) AS total_leituras,
    ROUND(AVG(l.valor), 2) AS media,
    MIN(l.valor) AS menor_valor,
    MAX(l.valor) AS maior_valor
FROM sensor AS s
JOIN equipamento AS e
    ON s.id_equipamento = e.id_equipamento
JOIN unidade_medida AS u
    ON s.id_unidade = u.id_unidade
JOIN leitura AS l
    ON l.id_sensor = s.id_sensor
GROUP BY
    s.id_sensor,
    s.codigo,
    e.codigo,
    u.sigla;

	
SELECT * FROM vw_resumo_leituras;

CREATE FUNCTION media_leituras_periodo(
    p_id_sensor BIGINT,
    p_inicio TIMESTAMPTZ,
    p_fim TIMESTAMPTZ
)
RETURNS NUMERIC
LANGUAGE SQL
AS $$
    SELECT ROUND(AVG(valor), 2)
    FROM leitura
    WHERE id_sensor = p_id_sensor
      AND data_hora >= p_inicio
      AND data_hora < p_fim;
$$;

SELECT media_leituras_periodo(
    1,
    '2026-11-25 00:00:00-03',
    '2026-11-28 00:00:00-03'
) AS media_temperatura;


CREATE PROCEDURE registrar_manutencao(
    p_id_equipamento BIGINT,
    p_id_tipo_manutencao BIGINT,
    p_id_tecnico BIGINT,
    p_data_inicio TIMESTAMPTZ,
    p_data_fim TIMESTAMPTZ,
    p_descricao VARCHAR,
    p_status VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO manutencao (
        id_equipamento,
        id_tipo_manutencao,
        id_tecnico,
        data_inicio,
        data_fim,
        descricao,
        status
    )
    VALUES (
        p_id_equipamento,
        p_id_tipo_manutencao,
        p_id_tecnico,
        p_data_inicio,
        p_data_fim,
        p_descricao,
        p_status
    );

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION
            'Equipamento, tipo de manutenção ou técnico não encontrado.';
END;
$$;

CALL registrar_manutencao(
    11,
    2,
    2,
    '2026-11-28 09:00:00-03',
    NULL,
    'Verificação do sistema de refrigeração',
    'em_andamento'
);

SELECT *
FROM manutencao
ORDER BY id_manutencao;

CALL registrar_manutencao(
    11,
    2,
    999,
    '2026-11-28 09:00:00-03',
    NULL,
    'Teste de tratamento de erro',
    'em_andamento'
);

SELECT *
FROM manutencao
WHERE descricao = 'Teste de tratamento de erro';

CREATE FUNCTION contar_alertas_abertos(
    p_id_equipamento BIGINT
)
RETURNS BIGINT
LANGUAGE SQL
AS $$
    SELECT COUNT(*)
    FROM alerta AS a
    JOIN leitura AS l
        ON a.id_leitura = l.id_leitura
    JOIN sensor AS s
        ON l.id_sensor = s.id_sensor
    WHERE s.id_equipamento = p_id_equipamento
      AND a.status = 'aberto';
$$;

SELECT contar_alertas_abertos(11) AS total_alertas_abertos;

SELECT *
FROM vw_alertas_detalhados
WHERE status = 'aberto'
ORDER BY id_alerta;

SELECT rolname, rolcanlogin
FROM pg_roles
WHERE rolname IN (
    'admin_industrial',
    'operador',
    'gestor',
    'engenheiro',
    'somente_leitura'
);

CREATE ROLE admin_industrial
WITH LOGIN PASSWORD 'AdminTeste123';

CREATE ROLE operador
WITH LOGIN PASSWORD 'OperadorTeste123';

CREATE ROLE gestor
WITH LOGIN PASSWORD 'GestorTeste123';

CREATE ROLE somente_leitura
WITH LOGIN PASSWORD 'LeituraTeste123';

SELECT rolname, rolcanlogin
FROM pg_roles
WHERE rolname IN (
    'admin_industrial',
    'operador',
    'gestor',
    'somente_leitura'
)
ORDER BY rolname;

GRANT USAGE ON SCHEMA public TO gestor;

GRANT SELECT ON
    public.vw_alertas_detalhados,
    public.vw_resumo_leituras
TO gestor;


SELECT
    has_table_privilege(
        'gestor', 'public.vw_alertas_detalhados', 'SELECT'
    ) AS acesso_alertas,
    has_table_privilege(
        'gestor', 'public.vw_resumo_leituras', 'SELECT'
    ) AS acesso_resumo;


GRANT USAGE ON SCHEMA public TO somente_leitura;

GRANT SELECT ON ALL TABLES IN SCHEMA public
TO somente_leitura;

SELECT
    has_table_privilege(
        'somente_leitura', 'public.leitura', 'SELECT'
    ) AS pode_consultar,
    has_table_privilege(
        'somente_leitura', 'public.leitura', 'INSERT'
    ) AS pode_inserir;

GRANT USAGE ON SCHEMA public TO operador;

GRANT SELECT ON
    public.leitura,
    public.alerta,
    public.sensor
TO operador;

GRANT INSERT ON
    public.leitura,
    public.alerta
TO operador;

SELECT
    pg_get_serial_sequence(
        'public.leitura', 'id_leitura'
    ) AS sequencia_leitura,
    pg_get_serial_sequence(
        'public.alerta', 'id_alerta'
    ) AS sequencia_alerta;

GRANT USAGE ON SEQUENCE
    public.leitura_id_leitura_seq,
    public.alerta_id_alerta_seq
TO operador;


SELECT
    has_table_privilege(
        'operador', 'public.leitura', 'INSERT'
    ) AS inserir_leitura,
    has_table_privilege(
        'operador', 'public.alerta', 'INSERT'
    ) AS inserir_alerta,
    has_sequence_privilege(
        'operador', 'public.leitura_id_leitura_seq', 'USAGE'
    ) AS usar_seq_leitura,
    has_sequence_privilege(
        'operador', 'public.alerta_id_alerta_seq', 'USAGE'
    ) AS usar_seq_alerta;

GRANT USAGE, CREATE ON SCHEMA public
TO admin_industrial;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public
TO admin_industrial;

GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public
TO admin_industrial;

GRANT EXECUTE ON ALL ROUTINES IN SCHEMA public
TO admin_industrial;

SELECT
    has_table_privilege(
        'admin_industrial', 'public.leitura', 'SELECT'
    ) AS pode_consultar,
    has_table_privilege(
        'admin_industrial', 'public.leitura', 'INSERT'
    ) AS pode_inserir,
    has_table_privilege(
        'admin_industrial', 'public.leitura', 'UPDATE'
    ) AS pode_atualizar,
    has_table_privilege(
        'admin_industrial', 'public.leitura', 'DELETE'
    ) AS pode_excluir;

SET ROLE somente_leitura;

SELECT * FROM public.leitura;

DELETE FROM public.leitura
WHERE FALSE;

RESET ROLE;

REVOKE EXECUTE ON PROCEDURE public.registrar_manutencao(
    BIGINT,
    BIGINT,
    BIGINT,
    TIMESTAMPTZ,
    TIMESTAMPTZ,
    VARCHAR,
    VARCHAR
) FROM PUBLIC;

SELECT
    p.proname AS procedure,
    has_function_privilege(
        'admin_industrial', p.oid, 'EXECUTE'
    ) AS administrador,
    has_function_privilege(
        'operador', p.oid, 'EXECUTE'
    ) AS operador,
    has_function_privilege(
        'gestor', p.oid, 'EXECUTE'
    ) AS gestor,
    has_function_privilege(
        'somente_leitura', p.oid, 'EXECUTE'
    ) AS somente_leitura
FROM pg_proc AS p
JOIN pg_namespace AS n
    ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.proname = 'registrar_manutencao'
  AND p.prokind = 'p';

SET ROLE gestor;

SELECT * FROM public.vw_resumo_leituras;

SELECT * FROM public.leitura;


SELECT *
FROM public.leitura
WHERE id_sensor = 1
ORDER BY data_hora DESC
LIMIT 1;

BEGIN;

BEGIN;

SET LOCAL ROLE operador;

INSERT INTO public.leitura (
    id_sensor,
    data_hora,
    valor,
    qualidade
)
VALUES (
    1,
    CURRENT_TIMESTAMP,
    85.00,
    'boa'
)
RETURNING *;


SELECT *
FROM public.alerta
WHERE id_leitura = 7;

ROLLBACK;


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
    current_user AS usuario,
    current_database() AS banco;
