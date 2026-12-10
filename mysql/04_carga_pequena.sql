-- Execute depois de 01_estrutura.sql e 02_rotinas_views.sql.
-- Base pequena exigida: 100 clientes e 500 transações.
USE db_financetec_23556;
CALL sp_carga_dados(100, 500);
SELECT COUNT(*) AS total_clientes FROM tbl_clientes;
SELECT COUNT(*) AS total_transacoes FROM tbl_transacoes;
