-- Execute antes do arquivo 07_indices.sql.
-- Teste A: varredura total (a saída pode ser muito grande).
SELECT * FROM tbl_clientes;
SELECT * FROM tbl_transacoes;

-- Teste B1: intervalo de data sem índice criado especificamente para este filtro.
SELECT id, id_cliente, valor, data_hora
FROM tbl_transacoes
WHERE data_hora BETWEEN '2022-01-01 00:00:00' AND '2023-01-01 00:00:00';

-- Teste B2: busca textual parcial. LIKE '%Silva%' não é sargable em índice B-tree comum.
SELECT id, nome, email
FROM tbl_clientes
WHERE nome LIKE '%Silva%';

-- Teste C: agregação pesada.
SELECT c.id, c.nome, COUNT(t.id) AS qtd_transacoes, SUM(t.valor) AS total
FROM tbl_clientes c
INNER JOIN tbl_transacoes t ON t.id_cliente = c.id
GROUP BY c.id, c.nome
ORDER BY total DESC;

-- Planos: execute separadamente e salve a saída/print.
EXPLAIN ANALYZE
SELECT id, id_cliente, valor, data_hora
FROM tbl_transacoes
WHERE data_hora BETWEEN '2022-01-01 00:00:00' AND '2023-01-01 00:00:00';

-- Plano de execução da agregação pesada (Teste C).
EXPLAIN ANALYZE
SELECT c.id, c.nome, COUNT(t.id) AS qtd_transacoes, SUM(t.valor) AS total
FROM tbl_clientes c
INNER JOIN tbl_transacoes t ON t.id_cliente = c.id
GROUP BY c.id, c.nome
ORDER BY total DESC;
