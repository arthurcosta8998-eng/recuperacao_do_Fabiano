-- Testes de validação do SQL Server. Execute os blocos separadamente.
USE db_financetec_23556;
GO

-- Preparar um cliente bloqueado para teste, se ainda não existir.
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_clientes WHERE cpf = '99999999999')
    INSERT INTO dbo.tbl_clientes(cpf,nome,email,score_credito,status_conta,id_agencia)
    VALUES('99999999999','Cliente Teste Bloqueado','teste.bloqueado@financetec.local',100,'Bloqueada',1);
GO

-- Esperado: captura a exceção 51000 ao ultrapassar R$ 22.500,00.
BEGIN TRY
    INSERT INTO dbo.tbl_transacoes(id_cliente,id_tipo,valor) VALUES(1,1,22500.01);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numero_erro, ERROR_MESSAGE() AS mensagem_esperada;
END CATCH;
GO

-- Esperado: captura a exceção 51000 para conta bloqueada.
DECLARE @id_bloqueado BIGINT = (SELECT id FROM dbo.tbl_clientes WHERE cpf = '99999999999');
BEGIN TRY
    INSERT INTO dbo.tbl_transacoes(id_cliente,id_tipo,valor) VALUES(@id_bloqueado,1,100.00);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numero_erro, ERROR_MESSAGE() AS mensagem_esperada;
END CATCH;
GO

-- Esperado: erro de WITH CHECK OPTION ao tentar sair da condição da view.
DECLARE @id_view BIGINT = (SELECT MIN(id) FROM dbo.vw_operacoes_validas);
BEGIN TRY
    UPDATE dbo.vw_operacoes_validas SET status_auditoria = 'Suspeita' WHERE id = @id_view;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numero_erro, ERROR_MESSAGE() AS mensagem_esperada;
END CATCH;
GO
