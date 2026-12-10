-- Execute para retirar os índices após medir a base pequena e antes de carregar a base massiva.
USE db_financetec_23556;
GO
DROP INDEX IF EXISTS idx_clientes_nome ON dbo.tbl_clientes;
DROP INDEX IF EXISTS idx_transacoes_data_cliente ON dbo.tbl_transacoes;
DROP INDEX IF EXISTS idx_transacoes_cliente_tipo_valor ON dbo.tbl_transacoes;
GO
