-- Base pequena exigida: 100 clientes / 500 transações.
USE db_financetec_23556;
GO
EXEC dbo.sp_carga_dados @qtd_clientes = 100, @qtd_transacoes = 500;
SELECT COUNT(*) AS total_clientes FROM dbo.tbl_clientes;
SELECT COUNT(*) AS total_transacoes FROM dbo.tbl_transacoes;
GO
