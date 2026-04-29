/*
    Script: 01-tabelas.sql
    Objetivo: Criar as tabelas da demonstracao de performance com view indexada.
    Banco alvo: SQL Server (versoes recentes).
*/

-- Etapa 1: Criar um banco dedicado para a apresentacao (opcional).
IF DB_ID('DemoViewIndexada') IS NULL
BEGIN
    CREATE DATABASE DemoViewIndexada;
END;
GO

USE DemoViewIndexada;
GO

-- Etapa 2: Remover objetos antigos em ordem inversa de dependencia.
IF OBJECT_ID('dbo.vendas', 'U') IS NOT NULL DROP TABLE dbo.vendas;
IF OBJECT_ID('dbo.clientes', 'U') IS NOT NULL DROP TABLE dbo.clientes;
IF OBJECT_ID('dbo.produtos', 'U') IS NOT NULL DROP TABLE dbo.produtos;
IF OBJECT_ID('dbo.lojas', 'U') IS NOT NULL DROP TABLE dbo.lojas;
IF OBJECT_ID('dbo.calendario', 'U') IS NOT NULL DROP TABLE dbo.calendario;
GO

-- Etapa 3: Criar tabelas de dimensao.
CREATE TABLE dbo.clientes
(
    cliente_id          INT IDENTITY(1,1) PRIMARY KEY,
    nome_completo       VARCHAR(120) NOT NULL,
    cpf                 CHAR(11) NOT NULL UNIQUE,
    email               VARCHAR(150) NULL,
    telefone            VARCHAR(20) NULL,
    data_nascimento     DATE NULL,
    cep                 CHAR(8) NOT NULL,
    logradouro          VARCHAR(120) NOT NULL,
    numero              VARCHAR(10) NOT NULL,
    complemento         VARCHAR(60) NULL,
    bairro              VARCHAR(80) NOT NULL,
    cidade              VARCHAR(80) NOT NULL,
    uf                  CHAR(2) NOT NULL,
    data_cadastro       DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dbo.produtos
(
    produto_id          INT IDENTITY(1,1) PRIMARY KEY,
    nome_produto        VARCHAR(120) NOT NULL,
    categoria           VARCHAR(60) NOT NULL,
    preco_base          DECIMAL(10,2) NOT NULL CHECK (preco_base > 0)
);
GO

CREATE TABLE dbo.lojas
(
    loja_id             INT IDENTITY(1,1) PRIMARY KEY,
    nome_loja           VARCHAR(120) NOT NULL,
    cep                 CHAR(8) NOT NULL,
    logradouro          VARCHAR(120) NOT NULL,
    numero              VARCHAR(10) NOT NULL,
    complemento         VARCHAR(60) NULL,
    bairro              VARCHAR(80) NOT NULL,
    cidade              VARCHAR(80) NOT NULL,
    uf                  CHAR(2) NOT NULL
);
GO

CREATE TABLE dbo.calendario
(
    data_referencia     DATE PRIMARY KEY,
    ano                 SMALLINT NOT NULL,
    mes                 TINYINT NOT NULL,
    nome_mes            VARCHAR(20) NOT NULL
);
GO

-- Etapa 4: Criar tabela fato com relacionamentos.
CREATE TABLE dbo.vendas
(
    venda_id            BIGINT IDENTITY(1,1) PRIMARY KEY,
    cliente_id          INT NOT NULL,
    produto_id          INT NOT NULL,
    loja_id             INT NOT NULL,
    data_venda          DATE NOT NULL,
    quantidade          INT NOT NULL CHECK (quantidade > 0),
    preco_unitario      DECIMAL(10,2) NOT NULL CHECK (preco_unitario > 0),
    valor_desconto      DECIMAL(10,2) NOT NULL DEFAULT (0) CHECK (valor_desconto >= 0),
    data_registro       DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_vendas_clientes FOREIGN KEY (cliente_id) REFERENCES dbo.clientes(cliente_id),
    CONSTRAINT FK_vendas_produtos FOREIGN KEY (produto_id) REFERENCES dbo.produtos(produto_id),
    CONSTRAINT FK_vendas_lojas FOREIGN KEY (loja_id) REFERENCES dbo.lojas(loja_id),
    CONSTRAINT FK_vendas_calendario FOREIGN KEY (data_venda) REFERENCES dbo.calendario(data_referencia)
);
GO

-- Etapa 5: Criar indices de apoio para as consultas sem view.
CREATE INDEX IX_vendas_data ON dbo.vendas (data_venda);
CREATE INDEX IX_vendas_loja_produto ON dbo.vendas (loja_id, produto_id) INCLUDE (quantidade, preco_unitario, valor_desconto);
CREATE INDEX IX_vendas_cliente ON dbo.vendas (cliente_id);
CREATE INDEX IX_produtos_categoria ON dbo.produtos (categoria);
CREATE INDEX IX_lojas_uf ON dbo.lojas (uf);
GO

-- Etapa 6: Validacao rapida.
SELECT
    'Tabelas criadas com sucesso.' AS mensagem,
    DB_NAME() AS banco_atual;
GO
