-- Execute uma única vez, depois dos testes sem índices.
USE db_financetec_23556;
CREATE INDEX idx_clientes_nome ON tbl_clientes (nome);
CREATE INDEX idx_transacoes_data_cliente ON tbl_transacoes (data_hora, id_cliente);
CREATE INDEX idx_transacoes_cliente_tipo_valor ON tbl_transacoes (id_cliente, id_tipo, valor);

-- Repita os Testes B e C de 06_benchmark_sem_indices.sql e compare os tempos.
-- Observação: idx_clientes_nome não transforma LIKE '%Silva%' em busca por faixa;
-- o curinga inicial geralmente continua exigindo varredura.
