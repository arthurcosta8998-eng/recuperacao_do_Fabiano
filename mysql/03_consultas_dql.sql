-- FinanceTec | RM 23556 | Seis consultas exigidas no enunciado.
USE db_financetec_23556;

-- Q1 - Extrato legível: CONCAT, UPPER, DATE_FORMAT e ROUND.
SELECT
    CONCAT('Transação #', t.id) AS identificacao,
    UPPER(c.nome) AS cliente,
    op.descricao AS operacao,
    DATE_FORMAT(t.data_hora, '%d/%m/%Y %H:%i') AS data_operacao,
    CONCAT('R$ ', ROUND(t.valor, 2)) AS valor,
    ROUND(t.taxa_aplicada, 2) AS total_com_taxas
FROM tbl_transacoes t
INNER JOIN tbl_clientes c ON c.id = t.id_cliente
INNER JOIN tbl_tipos_operacao op ON op.id = t.id_tipo
ORDER BY t.data_hora DESC
LIMIT 100;

-- Q2 - INNER JOIN nas quatro tabelas + BETWEEN + IN.
SELECT
    a.codigo_agencia,
    a.cidade,
    c.nome AS cliente,
    t.id AS id_transacao,
    op.descricao AS operacao,
    t.valor,
    t.data_hora
FROM tbl_agencias a
INNER JOIN tbl_clientes c ON c.id_agencia = a.id
INNER JOIN tbl_transacoes t ON t.id_cliente = c.id
INNER JOIN tbl_tipos_operacao op ON op.id = t.id_tipo
WHERE t.valor BETWEEN 100.00 AND 10000.00
  AND op.descricao IN ('PIX', 'TED')
ORDER BY t.valor DESC
LIMIT 100;

-- Q3A - Clientes que nunca realizaram transações (LEFT JOIN + IS NULL).
SELECT c.id, c.nome, c.cpf, a.codigo_agencia, a.cidade
FROM tbl_clientes c
INNER JOIN tbl_agencias a ON a.id = c.id_agencia
LEFT JOIN tbl_transacoes t ON t.id_cliente = c.id
WHERE t.id IS NULL;

-- Q3B - Agências sem nenhuma transação associada a seus clientes.
SELECT a.id, a.codigo_agencia, a.cidade, a.uf
FROM tbl_agencias a
LEFT JOIN (
    SELECT DISTINCT c.id_agencia
    FROM tbl_clientes c
    INNER JOIN tbl_transacoes t ON t.id_cliente = c.id
) agencias_com_transacao ON agencias_com_transacao.id_agencia = a.id
WHERE agencias_com_transacao.id_agencia IS NULL;

-- Q4 - Agregação por cidade e descrição; média acima de R$ 2.000,00.
SELECT
    a.cidade,
    op.descricao AS operacao,
    COUNT(t.id) AS quantidade,
    SUM(t.valor) AS soma_valores,
    AVG(t.valor) AS media_valores,
    MAX(t.valor) AS maior_transacao
FROM tbl_agencias a
INNER JOIN tbl_clientes c ON c.id_agencia = a.id
INNER JOIN tbl_transacoes t ON t.id_cliente = c.id
INNER JOIN tbl_tipos_operacao op ON op.id = t.id_tipo
GROUP BY a.cidade, op.descricao
HAVING AVG(t.valor) > 2000.00
ORDER BY media_valores DESC;

-- Q5 - Clientes cujo volume transacionado supera a média da própria agência.
WITH volume_cliente AS (
    SELECT c.id, c.nome, c.id_agencia, COALESCE(SUM(t.valor), 0) AS volume_total
    FROM tbl_clientes c
    LEFT JOIN tbl_transacoes t ON t.id_cliente = c.id
    GROUP BY c.id, c.nome, c.id_agencia
), media_agencia AS (
    SELECT id_agencia, AVG(volume_total) AS media_volume_agencia
    FROM volume_cliente
    GROUP BY id_agencia
)
SELECT vc.id, vc.nome, a.cidade, vc.volume_total, ma.media_volume_agencia
FROM volume_cliente vc
INNER JOIN media_agencia ma ON ma.id_agencia = vc.id_agencia
INNER JOIN tbl_agencias a ON a.id = vc.id_agencia
WHERE vc.volume_total > ma.media_volume_agencia
ORDER BY vc.volume_total DESC;

-- Q6 - Consulta da view aplicando a Stored Function.
SELECT
    v.id,
    v.id_cliente,
    v.id_tipo,
    v.valor,
    v.taxa_aplicada,
    fn_calcular_custo_operacao(v.valor, op.taxa_base) AS total_recalculado,
    v.data_hora
FROM vw_operacoes_validas v
INNER JOIN tbl_tipos_operacao op ON op.id = v.id_tipo
ORDER BY v.data_hora DESC
LIMIT 100;
