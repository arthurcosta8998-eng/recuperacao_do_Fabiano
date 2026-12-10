-- FinanceTec | RM 23556 | Consultas equivalentes em T-SQL.
USE db_financetec_23556;
GO

-- Q1 - Extrato legível (CONCAT, UPPER, CONVERT e ROUND).
SELECT TOP (100)
    CONCAT('Transação #', t.id) AS identificacao,
    UPPER(c.nome) AS cliente,
    op.descricao AS operacao,
    CONVERT(VARCHAR(16), t.data_hora, 103) + ' ' + CONVERT(VARCHAR(5), t.data_hora, 108) AS data_operacao,
    ROUND(t.valor, 2) AS valor,
    ROUND(t.taxa_aplicada, 2) AS total_com_taxas
FROM dbo.tbl_transacoes t
INNER JOIN dbo.tbl_clientes c ON c.id = t.id_cliente
INNER JOIN dbo.tbl_tipos_operacao op ON op.id = t.id_tipo
ORDER BY t.data_hora DESC;
GO

-- Q2 - INNER JOIN nas quatro tabelas + BETWEEN + IN.
SELECT TOP (100)
    a.codigo_agencia, a.cidade, c.nome AS cliente,
    t.id AS id_transacao, op.descricao AS operacao, t.valor, t.data_hora
FROM dbo.tbl_agencias a
INNER JOIN dbo.tbl_clientes c ON c.id_agencia = a.id
INNER JOIN dbo.tbl_transacoes t ON t.id_cliente = c.id
INNER JOIN dbo.tbl_tipos_operacao op ON op.id = t.id_tipo
WHERE t.valor BETWEEN 100.00 AND 10000.00
  AND op.descricao IN ('PIX', 'TED')
ORDER BY t.valor DESC;
GO

-- Q3A - Clientes que nunca realizaram transações.
SELECT c.id, c.nome, c.cpf, a.codigo_agencia, a.cidade
FROM dbo.tbl_clientes c
INNER JOIN dbo.tbl_agencias a ON a.id = c.id_agencia
LEFT JOIN dbo.tbl_transacoes t ON t.id_cliente = c.id
WHERE t.id IS NULL;
GO

-- Q3B - Agências sem nenhuma transação associada aos seus clientes.
SELECT a.id, a.codigo_agencia, a.cidade, a.uf
FROM dbo.tbl_agencias a
LEFT JOIN (
    SELECT DISTINCT c.id_agencia
    FROM dbo.tbl_clientes c
    INNER JOIN dbo.tbl_transacoes t ON t.id_cliente = c.id
) agencias_com_transacao ON agencias_com_transacao.id_agencia = a.id
WHERE agencias_com_transacao.id_agencia IS NULL;
GO

-- Q4 - Agregação por cidade/operação e média acima de R$ 2.000,00.
SELECT
    a.cidade, op.descricao AS operacao,
    COUNT(t.id) AS quantidade,
    SUM(t.valor) AS soma_valores,
    AVG(t.valor) AS media_valores,
    MAX(t.valor) AS maior_transacao
FROM dbo.tbl_agencias a
INNER JOIN dbo.tbl_clientes c ON c.id_agencia = a.id
INNER JOIN dbo.tbl_transacoes t ON t.id_cliente = c.id
INNER JOIN dbo.tbl_tipos_operacao op ON op.id = t.id_tipo
GROUP BY a.cidade, op.descricao
HAVING AVG(t.valor) > 2000.00
ORDER BY media_valores DESC;
GO

-- Q5 - Clientes cujo volume supera a média de volume por cliente da própria agência.
WITH volume_cliente AS (
    SELECT c.id, c.nome, c.id_agencia, COALESCE(SUM(t.valor), 0) AS volume_total
    FROM dbo.tbl_clientes c
    LEFT JOIN dbo.tbl_transacoes t ON t.id_cliente = c.id
    GROUP BY c.id, c.nome, c.id_agencia
), media_agencia AS (
    SELECT id_agencia, AVG(CONVERT(DECIMAL(18,2), volume_total)) AS media_volume_agencia
    FROM volume_cliente
    GROUP BY id_agencia
)
SELECT vc.id, vc.nome, a.cidade, vc.volume_total, ma.media_volume_agencia
FROM volume_cliente vc
INNER JOIN media_agencia ma ON ma.id_agencia = vc.id_agencia
INNER JOIN dbo.tbl_agencias a ON a.id = vc.id_agencia
WHERE vc.volume_total > ma.media_volume_agencia
ORDER BY vc.volume_total DESC;
GO

-- Q6 - Consulta sobre a view usando a função escalar.
SELECT TOP (100)
    v.id, v.id_cliente, v.id_tipo, v.valor, v.taxa_aplicada,
    dbo.fn_calcular_custo_operacao(v.valor, op.taxa_base) AS total_recalculado,
    v.data_hora
FROM dbo.vw_operacoes_validas v
INNER JOIN dbo.tbl_tipos_operacao op ON op.id = v.id_tipo
ORDER BY v.data_hora DESC;
GO
