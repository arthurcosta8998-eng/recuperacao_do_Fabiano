-- FinanceTec | RM 23556 | SQL Server
-- Equivalentes para manter as regras e permitir benchmark nos dois SGBDs.
USE db_financetec_23556;
GO

CREATE OR ALTER FUNCTION dbo.fn_calcular_custo_operacao
(
    @p_valor DECIMAL(12,2),
    @p_taxa_base DECIMAL(5,2)
)
RETURNS DECIMAL(14,2)
AS
BEGIN
    DECLARE @taxa_total DECIMAL(7,2);
    SET @taxa_total = @p_taxa_base + 8.00;
    RETURN ROUND(@p_valor + (@p_valor * @taxa_total / 100.00), 2);
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_transacoes_ai
ON dbo.tbl_transacoes
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN dbo.tbl_clientes c ON c.id = i.id_cliente
        WHERE i.valor > 22500.00 OR c.status_conta = 'Bloqueada'
    )
    BEGIN
        THROW 51000, 'FINANCETEC: transação bloqueada. Verifique o limite individual de R$ 22.500,00 e o status da conta.', 1;
    END;

    UPDATE t
       SET t.taxa_aplicada = dbo.fn_calcular_custo_operacao(t.valor, op.taxa_base),
           t.status_cliente_snapshot = c.status_conta
    FROM dbo.tbl_transacoes t
    INNER JOIN inserted i ON i.id = t.id
    INNER JOIN dbo.tbl_clientes c ON c.id = t.id_cliente
    INNER JOIN dbo.tbl_tipos_operacao op ON op.id = t.id_tipo;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_clientes_au
ON dbo.tbl_clientes
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE t
       SET t.status_cliente_snapshot = i.status_conta
    FROM dbo.tbl_transacoes t
    INNER JOIN inserted i ON i.id = t.id_cliente
    INNER JOIN deleted d ON d.id = i.id
    WHERE i.status_conta <> d.status_conta;
END;
GO

CREATE OR ALTER VIEW dbo.vw_operacoes_validas
AS
    SELECT id, id_cliente, id_tipo, valor, taxa_aplicada,
           data_hora, status_auditoria, status_cliente_snapshot
    FROM dbo.tbl_transacoes
    WHERE status_cliente_snapshot = 'Ativa'
      AND status_auditoria = 'Normal'
WITH CHECK OPTION;
GO

CREATE OR ALTER PROCEDURE dbo.sp_carga_dados
    @qtd_clientes INT,
    @qtd_transacoes INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @qtd_clientes < 1 OR @qtd_transacoes < 1
        THROW 51001, 'Informe quantidades positivas de clientes e transações.', 1;

    DECLARE @cliente_base BIGINT = (SELECT ISNULL(MAX(id), 0) + 1 FROM dbo.tbl_clientes);
    DECLARE @i INT = 1;
    DECLARE @lote INT;

    CREATE TABLE #Numeros (n INT NOT NULL PRIMARY KEY);
    INSERT INTO #Numeros(n)
    SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL))
    FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) a(x)
    CROSS JOIN (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) b(x)
    CROSS JOIN (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) c(x)
    CROSS JOIN (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) d(x);

    WHILE @i <= @qtd_clientes
    BEGIN
        SET @lote = CASE WHEN @qtd_clientes - @i + 1 > 10000 THEN 10000 ELSE @qtd_clientes - @i + 1 END;
        INSERT INTO dbo.tbl_clientes(cpf,nome,email,score_credito,status_conta,id_agencia)
        SELECT
            RIGHT(REPLICATE('0',11) + CONVERT(VARCHAR(20), 10000000000 + @cliente_base + @i + n - 2), 11),
            CONCAT('Cliente ', @cliente_base + @i + n - 2,
                   CASE WHEN (@cliente_base + @i + n - 2) % 3 = 0 THEN ' Silva' ELSE '' END),
            CONCAT('cliente', @cliente_base + @i + n - 2, '@financetec.local'),
            CONVERT(SMALLINT, (@cliente_base + @i + n - 2) % 1001),
            'Ativa',
            CONVERT(INT, (@cliente_base + @i + n - 3) % 5 + 1)
        FROM #Numeros WHERE n <= @lote;
        SET @i += @lote;
    END;

    SET @i = 1;
    WHILE @i <= @qtd_transacoes
    BEGIN
        SET @lote = CASE WHEN @qtd_transacoes - @i + 1 > 10000 THEN 10000 ELSE @qtd_transacoes - @i + 1 END;
        INSERT INTO dbo.tbl_transacoes(id_cliente,id_tipo,valor,data_hora,status_auditoria)
        SELECT
            @cliente_base + ((@i + n - 2) % @qtd_clientes),
            CONVERT(TINYINT, (@i + n - 2) % 4 + 1),
            CONVERT(DECIMAL(12,2), 1000.00 + (((@i + n - 2) * 37) % 350000) / 100.00),
            DATEADD(DAY, (@i + n - 2) % 2000, CONVERT(DATETIME2(0), '2020-01-01')),
            CASE WHEN (@i + n - 2) % 20 = 0 THEN 'Suspeita' ELSE 'Normal' END
        FROM #Numeros WHERE n <= @lote;
        SET @i += @lote;
    END;

    DROP TABLE #Numeros;
END;
GO
