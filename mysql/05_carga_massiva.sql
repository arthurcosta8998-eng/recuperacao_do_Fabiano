-- ATENÇÃO: executa a carga massiva individual do RM 23556.
-- D3=6 => 300.000 + (6 x 25.000) = 450.000 registros.
-- Pressupõe que a carga pequena (100/500) já foi executada. Acrescenta
-- 449.900 clientes e 449.500 transações para atingir 450.000 em cada tabela.
-- Faça backup antes; a execução pode consumir tempo, memória e espaço em disco.
USE db_financetec_23556;
CALL sp_carga_dados(449900, 449500);
SELECT COUNT(*) AS total_clientes FROM tbl_clientes;
SELECT COUNT(*) AS total_transacoes FROM tbl_transacoes;
