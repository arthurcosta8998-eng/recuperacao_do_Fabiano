-- Execute cada teste separadamente. Os erros esperados fazem parte da validação.
USE db_financetec_23556;

-- 1) Preparar um cliente bloqueado de teste (execute uma vez).
INSERT INTO tbl_clientes (cpf, nome, email, score_credito, status_conta, id_agencia)
SELECT '99999999999', 'Cliente Teste Bloqueado', 'teste.bloqueado@financetec.local', 100, 'Bloqueada', 1
WHERE NOT EXISTS (SELECT 1 FROM tbl_clientes WHERE cpf = '99999999999');

-- 2) Esperado: erro SQLSTATE 45000 por ultrapassar R$ 22.500,00.
-- INSERT INTO tbl_transacoes (id_cliente, id_tipo, valor) VALUES (1, 1, 22500.01);

-- 3) Esperado: erro SQLSTATE 45000 por cliente bloqueado.
-- SET @id_bloqueado = (SELECT id FROM tbl_clientes WHERE cpf = '99999999999');
-- INSERT INTO tbl_transacoes (id_cliente, id_tipo, valor) VALUES (@id_bloqueado, 1, 100.00);

-- 4) Esperado: erro de CHECK OPTION ao tentar tirar uma linha da condição da view.
-- SET @id_view = (SELECT MIN(id) FROM vw_operacoes_validas);
-- UPDATE vw_operacoes_validas
-- SET status_auditoria = 'Suspeita'
-- WHERE id = @id_view;
