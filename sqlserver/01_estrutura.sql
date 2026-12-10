-- FinanceTec | RM 23556 | Microsoft SQL Server 2019+
-- Execute em uma instância com permissão para criar bancos.
IF DB_ID(N'db_financetec_23556') IS NULL
    CREATE DATABASE db_financetec_23556;
GO
USE db_financetec_23556;
GO

IF OBJECT_ID(N'dbo.tbl_log_fraudes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_log_fraudes (
        id_log BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT pk_tbl_log_fraudes PRIMARY KEY,
        id_cliente BIGINT NULL,
        valor_tentado DECIMAL(12,2) NOT NULL,
        motivo VARCHAR(500) NOT NULL,
        data_tentativa DATETIME2(0) NOT NULL CONSTRAINT df_log_data DEFAULT SYSDATETIME(),
        usuario_mysql VARCHAR(160) NOT NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tbl_agencias', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_agencias (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT pk_tbl_agencias PRIMARY KEY,
        codigo_agencia VARCHAR(10) NOT NULL CONSTRAINT uq_tbl_agencias_codigo UNIQUE,
        cidade VARCHAR(80) NOT NULL,
        uf CHAR(2) NOT NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tbl_clientes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_clientes (
        id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT pk_tbl_clientes PRIMARY KEY,
        cpf CHAR(11) NOT NULL CONSTRAINT uq_tbl_clientes_cpf UNIQUE,
        nome VARCHAR(120) NOT NULL,
        email VARCHAR(160) NOT NULL CONSTRAINT uq_tbl_clientes_email UNIQUE,
        score_credito SMALLINT NOT NULL,
        status_conta VARCHAR(10) NOT NULL CONSTRAINT df_clientes_status DEFAULT 'Ativa',
        id_agencia INT NOT NULL,
        CONSTRAINT ck_tbl_clientes_score CHECK (score_credito BETWEEN 0 AND 1000),
        CONSTRAINT ck_tbl_clientes_status CHECK (status_conta IN ('Ativa', 'Bloqueada')),
        CONSTRAINT fk_tbl_clientes_agencias FOREIGN KEY (id_agencia)
            REFERENCES dbo.tbl_agencias(id) ON DELETE NO ACTION ON UPDATE CASCADE
    );
END;
GO

IF OBJECT_ID(N'dbo.tbl_tipos_operacao', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_tipos_operacao (
        id TINYINT IDENTITY(1,1) NOT NULL CONSTRAINT pk_tbl_tipos_operacao PRIMARY KEY,
        descricao VARCHAR(20) NOT NULL CONSTRAINT uq_tbl_tipos_operacao_descricao UNIQUE,
        taxa_base DECIMAL(5,2) NOT NULL CONSTRAINT df_tipos_taxa DEFAULT 0.00,
        CONSTRAINT ck_tbl_tipos_descricao CHECK (descricao IN ('PIX', 'TED', 'Empréstimo', 'Cartão')),
        CONSTRAINT ck_tbl_tipos_taxa CHECK (taxa_base >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.tbl_transacoes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_transacoes (
        id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT pk_tbl_transacoes PRIMARY KEY,
        id_cliente BIGINT NOT NULL,
        id_tipo TINYINT NOT NULL,
        valor DECIMAL(12,2) NOT NULL,
        taxa_aplicada DECIMAL(14,2) NOT NULL CONSTRAINT df_transacoes_taxa DEFAULT 0.00,
        data_hora DATETIME2(0) NOT NULL CONSTRAINT df_transacoes_data DEFAULT SYSDATETIME(),
        status_auditoria VARCHAR(10) NOT NULL CONSTRAINT df_transacoes_auditoria DEFAULT 'Normal',
        status_cliente_snapshot VARCHAR(10) NOT NULL CONSTRAINT df_transacoes_status_cliente DEFAULT 'Ativa',
        CONSTRAINT ck_tbl_transacoes_valor CHECK (valor > 0),
        CONSTRAINT ck_tbl_transacoes_auditoria CHECK (status_auditoria IN ('Normal', 'Suspeita', 'Bloqueada')),
        CONSTRAINT ck_tbl_transacoes_status_cliente CHECK (status_cliente_snapshot IN ('Ativa', 'Bloqueada')),
        CONSTRAINT fk_tbl_transacoes_clientes FOREIGN KEY (id_cliente)
            REFERENCES dbo.tbl_clientes(id) ON DELETE NO ACTION ON UPDATE CASCADE,
        CONSTRAINT fk_tbl_transacoes_tipos FOREIGN KEY (id_tipo)
            REFERENCES dbo.tbl_tipos_operacao(id) ON DELETE NO ACTION ON UPDATE CASCADE
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.tbl_agencias WHERE codigo_agencia = '0001') INSERT INTO dbo.tbl_agencias(codigo_agencia,cidade,uf) VALUES ('0001','Cruzeiro','SP');
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_agencias WHERE codigo_agencia = '0002') INSERT INTO dbo.tbl_agencias(codigo_agencia,cidade,uf) VALUES ('0002','São Paulo','SP');
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_agencias WHERE codigo_agencia = '0003') INSERT INTO dbo.tbl_agencias(codigo_agencia,cidade,uf) VALUES ('0003','Lorena','SP');
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_agencias WHERE codigo_agencia = '0004') INSERT INTO dbo.tbl_agencias(codigo_agencia,cidade,uf) VALUES ('0004','Resende','RJ');
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_agencias WHERE codigo_agencia = '0005') INSERT INTO dbo.tbl_agencias(codigo_agencia,cidade,uf) VALUES ('0005','Itajubá','MG');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_tipos_operacao WHERE descricao = 'PIX') INSERT INTO dbo.tbl_tipos_operacao(descricao,taxa_base) VALUES ('PIX',0.50);
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_tipos_operacao WHERE descricao = 'TED') INSERT INTO dbo.tbl_tipos_operacao(descricao,taxa_base) VALUES ('TED',1.00);
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_tipos_operacao WHERE descricao = 'Empréstimo') INSERT INTO dbo.tbl_tipos_operacao(descricao,taxa_base) VALUES ('Empréstimo',2.50);
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_tipos_operacao WHERE descricao = 'Cartão') INSERT INTO dbo.tbl_tipos_operacao(descricao,taxa_base) VALUES ('Cartão',1.50);
GO
