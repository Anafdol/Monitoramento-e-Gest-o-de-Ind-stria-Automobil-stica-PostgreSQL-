SELECT id_leitura, id_sensor, data_hora, valor, qualidade
FROM leitura
WHERE data_hora >= '2026-11-25 00:00:00-03'
  AND data_hora <  '2026-11-28 00:00:00-03'
ORDER BY data_hora;


SELECT *
FROM vw_resumo_leituras;


SELECT *
FROM vw_alertas_detalhados
WHERE status = 'aberto'
ORDER BY id_alerta;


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


SELECT *
FROM leitura
WHERE id_sensor = 1
ORDER BY data_hora DESC
LIMIT 1;

SELECT
    s.id_sensor,
    s.codigo AS codigo_sensor,
    u.sigla AS unidade,
    COUNT(l.id_leitura) AS total_leituras,
    ROUND(AVG(l.valor), 2) AS media_leituras
FROM sensor AS s
JOIN leitura AS l
    ON l.id_sensor = s.id_sensor
JOIN unidade_medida AS u
    ON u.id_unidade = s.id_unidade
GROUP BY s.id_sensor, s.codigo, u.sigla
ORDER BY s.id_sensor;


SELECT
    l.id_leitura,
    s.codigo AS codigo_sensor,
    l.data_hora,
    l.valor,
    s.limite_inferior,
    s.limite_superior
FROM leitura AS l
JOIN sensor AS s
    ON l.id_sensor = s.id_sensor
WHERE l.valor < s.limite_inferior
   OR l.valor > s.limite_superior
ORDER BY l.data_hora DESC;

SELECT
    e.id_equipamento,
    e.codigo AS codigo_equipamento,
    e.nome AS equipamento,
    COUNT(a.id_alerta) AS total_alertas_abertos
FROM equipamento AS e
JOIN sensor AS s
    ON s.id_equipamento = e.id_equipamento
JOIN leitura AS l
    ON l.id_sensor = s.id_sensor
JOIN alerta AS a
    ON a.id_leitura = l.id_leitura
WHERE a.status = 'aberto'
GROUP BY e.id_equipamento, e.codigo, e.nome
ORDER BY total_alertas_abertos DESC, e.codigo;



