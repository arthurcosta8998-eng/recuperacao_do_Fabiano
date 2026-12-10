-- FinanceTec | RM 23556 | MySQL 8+
-- D1=5 (ímpar): bloqueia valor acima de R$ 22.500,00.
-- D2=5: taxa administrativa = (5+3)% = 8%.

USE db_financetec_23556;

DROP VIEW IF EXISTS vw_operacoes_validas;
DROP TRIGGER IF EXISTS trg_transacoes_bi;
DROP TRIGGER IF EXISTS trg_clientes_au;
DROP FUNCTION IF EXISTS fn_calcular_custo_operacao;

DELIMITER $$

CREATE FUNCTION fn_calcular_custo_operacao(
    p_valor DECIMAL(12,2),
    p_taxa_base DECIMAL(5,2)
)
RETURNS DECIMAL(14,2)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_taxa_total DECIMAL(7,2);
    DECLARE v_total DECIMAL(14,2);

    -- A taxa efetiva soma a taxa-base da operação aos 8% definidos pelo RM.
    SET v_taxa_total = p_taxa_base + 8.00;
    SET v_total = p_valor + (p_valor * v_taxa_total / 100.00);
    RETURN ROUND(v_total, 2);
END$$

CREATE TRIGGER trg_transacoes_bi
BEFORE INSERT ON tbl_transacoes
FOR EACH ROW
BEGIN
    DECLARE v_status_cliente VARCHAR(10);
    DECLARE v_taxa_base DECIMAL(5,2);
    DECLARE v_nao_encontrado BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_nao_encontrado = TRUE;

    SELECT c.status_conta, op.taxa_base
      INTO v_status_cliente, v_taxa_base
      FROM tbl_clientes c
      JOIN tbl_tipos_operacao op ON op.id = NEW.id_tipo
     WHERE c.id = NEW.id_cliente;

    IF v_nao_encontrado THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'FINANCETEC: cliente ou tipo de operação não encontrado.';
    END IF;

    IF NEW.valor > 22500.00 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'FINANCETEC: transação bloqueada. O limite individual é R$ 22.500,00.';
    END IF;

    IF v_status_cliente = 'Bloqueada' THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'FINANCETEC: transação bloqueada. O cliente está com a conta Bloqueada.';
    END IF;

    SET NEW.taxa_aplicada = fn_calcular_custo_operacao(NEW.valor, v_taxa_base);
    SET NEW.status_cliente_snapshot = v_status_cliente;
END$$

CREATE TRIGGER trg_clientes_au
AFTER UPDATE ON tbl_clientes
FOR EACH ROW
BEGIN
    IF OLD.status_conta <> NEW.status_conta THEN
        UPDATE tbl_transacoes
           SET status_cliente_snapshot = NEW.status_conta
         WHERE id_cliente = NEW.id;
    END IF;
END$$

DELIMITER ;

-- A view usa apenas tbl_transacoes para continuar atualizável no MySQL.
-- status_cliente_snapshot é preenchido/sincronizado pelos triggers acima.
CREATE OR REPLACE VIEW vw_operacoes_validas AS
SELECT
    id,
    id_cliente,
    id_tipo,
    valor,
    taxa_aplicada,
    data_hora,
    status_auditoria,
    status_cliente_snapshot
FROM tbl_transacoes
WHERE status_cliente_snapshot = 'Ativa'
  AND status_auditoria = 'Normal'
WITH CASCADED CHECK OPTION;

-- Procedure de carga em lotes de até 10.000 linhas.
-- O roteiro chama primeiro (100,500) e depois (449900,449500) para totalizar 450.000 em cada tabela.
DROP PROCEDURE IF EXISTS sp_carga_dados;
DELIMITER $$
CREATE PROCEDURE sp_carga_dados(
    IN p_qtd_clientes INT,
    IN p_qtd_transacoes INT
)
BEGIN
    DECLARE v_i INT DEFAULT 1;
    DECLARE v_lote INT DEFAULT 0;
    DECLARE v_cliente_base BIGINT DEFAULT 1;

    IF p_qtd_clientes < 1 OR p_qtd_transacoes < 1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Informe quantidades positivas de clientes e transações.';
    END IF;

    SELECT COALESCE(MAX(id), 0) + 1 INTO v_cliente_base FROM tbl_clientes;

    DROP TEMPORARY TABLE IF EXISTS tmp_financetec_numeros;
    CREATE TEMPORARY TABLE tmp_financetec_numeros (
        n INT NOT NULL PRIMARY KEY
    ) ENGINE=MEMORY;

    INSERT INTO tmp_financetec_numeros (n)
    SELECT a.d + (10 * b.d) + (100 * c.d) + (1000 * d.d) + 1
    FROM
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) a
    CROSS JOIN
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) b
    CROSS JOIN
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) c
    CROSS JOIN
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d;

    -- Clientes: todos ativos na carga de benchmark para que o trigger aceite as transações.
    SET v_i = 1;
    WHILE v_i <= p_qtd_clientes DO
        SET v_lote = LEAST(10000, p_qtd_clientes - v_i + 1);
        INSERT INTO tbl_clientes
            (cpf, nome, email, score_credito, status_conta, id_agencia)
        SELECT
            LPAD(CAST(10000000000 + v_cliente_base + v_i + n - 2 AS CHAR), 11, '0'),
            CONCAT('Cliente ', v_cliente_base + v_i + n - 2,
                   CASE WHEN MOD(v_cliente_base + v_i + n - 2, 3) = 0 THEN ' Silva' ELSE '' END),
            CONCAT('cliente', v_cliente_base + v_i + n - 2, '@financetec.local'),
            MOD(v_cliente_base + v_i + n - 2, 1001),
            'Ativa',
            MOD(v_cliente_base + v_i + n - 3, 5) + 1
        FROM tmp_financetec_numeros
        WHERE n <= v_lote;
        SET v_i = v_i + v_lote;
    END WHILE;

    -- Transações vinculadas somente aos clientes recém-inseridos nesta execução.
    SET v_i = 1;
    WHILE v_i <= p_qtd_transacoes DO
        SET v_lote = LEAST(10000, p_qtd_transacoes - v_i + 1);
        INSERT INTO tbl_transacoes
            (id_cliente, id_tipo, valor, data_hora, status_auditoria)
        SELECT
            v_cliente_base + MOD(v_i + n - 2, p_qtd_clientes),
            MOD(v_i + n - 2, 4) + 1,
            ROUND(1000.00 + (MOD((v_i + n - 2) * 37, 350000) / 100.00), 2),
            DATE_ADD('2020-01-01 00:00:00', INTERVAL MOD(v_i + n - 2, 2000) DAY),
            CASE WHEN MOD(v_i + n - 2, 20) = 0 THEN 'Suspeita' ELSE 'Normal' END
        FROM tmp_financetec_numeros
        WHERE n <= v_lote;
        SET v_i = v_i + v_lote;
    END WHILE;

    DROP TEMPORARY TABLE IF EXISTS tmp_financetec_numeros;
END$$
DELIMITER ;
