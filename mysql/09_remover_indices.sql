-- Execute para retirar os índices após medir a base pequena e antes de carregar a base massiva.
USE db_financetec_23556;
DROP INDEX idx_clientes_nome ON tbl_clientes;
DROP INDEX idx_transacoes_data_cliente ON tbl_transacoes;
DROP INDEX idx_transacoes_cliente_tipo_valor ON tbl_transacoes;
