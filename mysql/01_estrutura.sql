-- FinanceTec | RM 23556
-- MySQL 8.0.16+ (CHECK constraints enforced)
-- Execute uma vez em um banco novo.

SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS db_financetec_23556
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db_financetec_23556;

CREATE TABLE IF NOT EXISTS tbl_agencias (
    id INT NOT NULL AUTO_INCREMENT,
    codigo_agencia VARCHAR(10) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    uf CHAR(2) NOT NULL,
    CONSTRAINT pk_tbl_agencias PRIMARY KEY (id),
    CONSTRAINT uq_tbl_agencias_codigo UNIQUE (codigo_agencia)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tbl_clientes (
    id BIGINT NOT NULL AUTO_INCREMENT,
    cpf CHAR(11) NOT NULL,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(160) NOT NULL,
    score_credito SMALLINT NOT NULL,
    status_conta VARCHAR(10) NOT NULL DEFAULT 'Ativa',
    id_agencia INT NOT NULL,
    CONSTRAINT pk_tbl_clientes PRIMARY KEY (id),
    CONSTRAINT uq_tbl_clientes_cpf UNIQUE (cpf),
    CONSTRAINT uq_tbl_clientes_email UNIQUE (email),
    CONSTRAINT ck_tbl_clientes_score CHECK (score_credito BETWEEN 0 AND 1000),
    CONSTRAINT ck_tbl_clientes_status CHECK (status_conta IN ('Ativa', 'Bloqueada')),
    CONSTRAINT fk_tbl_clientes_agencias FOREIGN KEY (id_agencia)
      REFERENCES tbl_agencias(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tbl_tipos_operacao (
    id TINYINT NOT NULL AUTO_INCREMENT,
    descricao VARCHAR(20) NOT NULL,
    taxa_base DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_tbl_tipos_operacao PRIMARY KEY (id),
    CONSTRAINT uq_tbl_tipos_operacao_descricao UNIQUE (descricao),
    CONSTRAINT ck_tbl_tipos_operacao_descricao
      CHECK (descricao IN ('PIX', 'TED', 'Empréstimo', 'Cartão')),
    CONSTRAINT ck_tbl_tipos_operacao_taxa CHECK (taxa_base >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tbl_transacoes (
    id BIGINT NOT NULL AUTO_INCREMENT,
    id_cliente BIGINT NOT NULL,
    id_tipo TINYINT NOT NULL,
    valor DECIMAL(12,2) NOT NULL,
    taxa_aplicada DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_auditoria VARCHAR(10) NOT NULL DEFAULT 'Normal',
    -- Coluna auxiliar sincronizada por trigger para manter a view atualizável
    -- e permitir WITH CHECK OPTION no MySQL.
    status_cliente_snapshot VARCHAR(10) NOT NULL DEFAULT 'Ativa',
    CONSTRAINT pk_tbl_transacoes PRIMARY KEY (id),
    CONSTRAINT ck_tbl_transacoes_valor CHECK (valor > 0),
    CONSTRAINT ck_tbl_transacoes_auditoria
      CHECK (status_auditoria IN ('Normal', 'Suspeita', 'Bloqueada')),
    CONSTRAINT ck_tbl_transacoes_status_cliente
      CHECK (status_cliente_snapshot IN ('Ativa', 'Bloqueada')),
    CONSTRAINT fk_tbl_transacoes_clientes FOREIGN KEY (id_cliente)
      REFERENCES tbl_clientes(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tbl_transacoes_tipos FOREIGN KEY (id_tipo)
      REFERENCES tbl_tipos_operacao(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tbl_log_fraudes (
    id_log BIGINT NOT NULL AUTO_INCREMENT,
    id_cliente BIGINT NULL,
    valor_tentado DECIMAL(12,2) NOT NULL,
    motivo VARCHAR(500) NOT NULL,
    data_tentativa DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario_mysql VARCHAR(160) NOT NULL,
    CONSTRAINT pk_tbl_log_fraudes PRIMARY KEY (id_log)
) ENGINE=InnoDB;

-- Dados fixos necessários às chaves estrangeiras e aos formulários PHP.
INSERT INTO tbl_agencias (codigo_agencia, cidade, uf)
SELECT v.codigo_agencia, v.cidade, v.uf
FROM (
    SELECT '0001' codigo_agencia, 'Cruzeiro' cidade, 'SP' uf UNION ALL
    SELECT '0002', 'São Paulo', 'SP' UNION ALL
    SELECT '0003', 'Lorena', 'SP' UNION ALL
    SELECT '0004', 'Resende', 'RJ' UNION ALL
    SELECT '0005', 'Itajubá', 'MG'
) v
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_agencias a WHERE a.codigo_agencia = v.codigo_agencia
);

INSERT INTO tbl_tipos_operacao (descricao, taxa_base)
SELECT v.descricao, v.taxa_base
FROM (
    SELECT 'PIX' descricao, 0.50 taxa_base UNION ALL
    SELECT 'TED', 1.00 UNION ALL
    SELECT 'Empréstimo', 2.50 UNION ALL
    SELECT 'Cartão', 1.50
) v
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_tipos_operacao t WHERE t.descricao = v.descricao
);
