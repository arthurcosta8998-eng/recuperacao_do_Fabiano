-- Execute uma única vez, depois dos testes sem índices.
USE db_financetec_23556;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'idx_clientes_nome' AND object_id = OBJECT_ID('dbo.tbl_clientes'))
    CREATE INDEX idx_clientes_nome ON dbo.tbl_clientes(nome);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'idx_transacoes_data_cliente' AND object_id = OBJECT_ID('dbo.tbl_transacoes'))
    CREATE INDEX idx_transacoes_data_cliente ON dbo.tbl_transacoes(data_hora, id_cliente);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'idx_transacoes_cliente_tipo_valor' AND object_id = OBJECT_ID('dbo.tbl_transacoes'))
    CREATE INDEX idx_transacoes_cliente_tipo_valor ON dbo.tbl_transacoes(id_cliente, id_tipo, valor);
GO
-- Repita Testes B e C e compare elapsed time, CPU time e logical reads.
-- LIKE '%Silva%' com curinga inicial normalmente não realiza Index Seek em índice B-tree.
