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


SELECT contar_alertas_abertos(11)
    AS total_alertas_abertos;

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

SELECT
    e.id_equipamento,
    e.codigo AS equipamento,
    tm.id_tipo_manutencao,
    tm.nome AS tipo_manutencao,
    t.id_tecnico,
    t.nome AS tecnico
FROM equipamento AS e
CROSS JOIN tipo_manutencao AS tm
CROSS JOIN tecnico AS t
WHERE e.id_equipamento = 11
ORDER BY tm.id_tipo_manutencao, t.id_tecnico
LIMIT 1;

BEGIN;

CALL registrar_manutencao(
    11,
    1,
    1,
    CURRENT_TIMESTAMP,
    NULL,
    'Teste temporario do relatorio',
    'em_andamento'
);

SELECT
    id_manutencao,
    id_equipamento,
    id_tipo_manutencao,
    id_tecnico,
    descricao,
    status
FROM manutencao
WHERE descricao = 'Teste temporario do relatorio'
ORDER BY id_manutencao DESC
LIMIT 1;

ROLLBACK;

SELECT NOT EXISTS (
    SELECT 1
    FROM tecnico
    WHERE id_tecnico = -1
) AS tecnico_inexistente;


BEGIN;

CALL registrar_manutencao(
    11,
    1,
    -1,
    CURRENT_TIMESTAMP,
    NULL,
    'Teste de tratamento de excecao',
    'em_andamento'
);

ROLLBACK;

SELECT
    id_sensor,
    codigo,
    limite_inferior,
    limite_superior
FROM sensor
WHERE id_sensor = 1;


BEGIN;

INSERT INTO leitura (id_sensor, data_hora, valor, qualidade)
VALUES (1, CURRENT_TIMESTAMP, 95.25, 'boa');

SELECT
    l.id_leitura,
    l.id_sensor,
    l.data_hora,
    l.valor,
    a.id_alerta,
    a.severidade,
    a.descricao,
    a.status
FROM leitura AS l
JOIN alerta AS a
    ON a.id_leitura = l.id_leitura
WHERE l.id_sensor = 1
  AND l.data_hora = CURRENT_TIMESTAMP
  AND l.valor = 95.25
ORDER BY l.id_leitura DESC
LIMIT 1;


SELECT
    (SELECT COUNT(*) FROM leitura WHERE id_leitura = 8)
        AS leituras_restantes,
    (SELECT COUNT(*) FROM alerta WHERE id_alerta = 4)
        AS alertas_restantes;



