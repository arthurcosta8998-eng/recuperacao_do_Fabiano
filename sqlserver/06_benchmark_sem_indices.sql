-- Execute antes do arquivo 07_indices.sql.
USE db_financetec_23556;
GO
SET STATISTICS TIME ON;
SET STATISTICS IO ON;
GO

-- Teste A: varredura total (a saída pode ser muito grande).
SELECT * FROM dbo.tbl_clientes;
SELECT * FROM dbo.tbl_transacoes;
GO

-- Teste B1: filtro por intervalo de data.
SELECT id, id_cliente, valor, data_hora
FROM dbo.tbl_transacoes
WHERE data_hora BETWEEN '2022-01-01T00:00:00' AND '2023-01-01T00:00:00';
GO

-- Teste B2: busca textual parcial.
SELECT id, nome, email
FROM dbo.tbl_clientes
WHERE nome LIKE '%Silva%';
GO

-- Teste C: agregação pesada.
SELECT c.id, c.nome, COUNT(t.id) AS qtd_transacoes, SUM(t.valor) AS total
FROM dbo.tbl_clientes c
INNER JOIN dbo.tbl_transacoes t ON t.id_cliente = c.id
GROUP BY c.id, c.nome
ORDER BY total DESC;
GO

-- Para capturar o plano real: no SSMS habilite Include Actual Execution Plan (Ctrl+M)
-- antes de executar B e C. Registre CPU time, elapsed time e logical reads.
GO
