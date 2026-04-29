/*
    Script: 02-carga.sql
    Objetivo: Popular as tabelas com dados sintéticos realistas.
    Estrategia: Insercoes em lote (set-based), mais rapidas que loop linha a linha.
*/

USE DemoViewIndexada;
GO

SET NOCOUNT ON;
GO

-- Etapa 1: Configuracao de volume de dados.
DECLARE @total_clientes INT = 100000;
DECLARE @total_produtos INT = 3000;
DECLARE @total_lojas INT = 500;
DECLARE @total_vendas INT = 3000000; -- 3 milhoes de linhas
GO

-- Etapa 2: Carga da tabela de calendario (5 anos).
;WITH serie_datas AS
(
    SELECT CAST('2020-01-01' AS DATE) AS dt
    UNION ALL
    SELECT DATEADD(DAY, 1, dt)
    FROM serie_datas
    WHERE dt < '2024-12-31'
)
INSERT INTO dbo.calendario (data_referencia, ano, mes, nome_mes)
SELECT
    dt,
    DATEPART(YEAR, dt),
    DATEPART(MONTH, dt),
    DATENAME(MONTH, dt)
FROM serie_datas
OPTION (MAXRECURSION 2000);
GO

-- Etapa 3: Carga de clientes com dados comuns no Brasil.
DECLARE @total_clientes INT = 100000;

;WITH N AS
(
    SELECT TOP (@total_clientes)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects A
    CROSS JOIN sys.all_objects B
)
INSERT INTO dbo.clientes
(
    nome_completo,
    cpf,
    email,
    telefone,
    data_nascimento,
    cep,
    logradouro,
    numero,
    complemento,
    bairro,
    cidade,
    uf
)
SELECT
    CONCAT('Cliente ', n),
    RIGHT(CONCAT(REPLICATE('0', 11), CAST(n AS VARCHAR(11))), 11),
    CONCAT('cliente', n, '@email.com'),
    CONCAT('11', RIGHT(CONCAT(REPLICATE('0', 9), CAST(n AS VARCHAR(9))), 9)),
    DATEADD(DAY, -((n % 18000) + 6000), CAST(GETDATE() AS DATE)),
    RIGHT(CONCAT(REPLICATE('0', 8), CAST((10000000 + (n % 89999999)) AS VARCHAR(8))), 8),
    CONCAT('Rua ', ((n - 1) % 800) + 1),
    CAST(((n - 1) % 9999) + 1 AS VARCHAR(10)),
    CASE WHEN n % 4 = 0 THEN 'Apto 101' ELSE NULL END,
    CONCAT('Bairro ', ((n - 1) % 400) + 1),
    CONCAT('Cidade ', ((n - 1) % 120) + 1),
    CHOOSE((n % 10) + 1, 'SP', 'RJ', 'MG', 'PR', 'SC', 'RS', 'BA', 'PE', 'CE', 'GO')
FROM N;
GO

-- Etapa 4: Carga de produtos.
DECLARE @total_produtos INT = 3000;

;WITH N AS
(
    SELECT TOP (@total_produtos)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects A
    CROSS JOIN sys.all_objects B
)
INSERT INTO dbo.produtos (nome_produto, categoria, preco_base)
SELECT
    CONCAT('Produto ', n),
    CHOOSE((n % 6) + 1, 'Eletronicos', 'Alimentos', 'Vestuarios', 'Casa', 'Esportes', 'Livros'),
    CAST(10 + (n % 2000) / 10.0 AS DECIMAL(10,2))
FROM N;
GO

-- Etapa 5: Carga de lojas.
DECLARE @total_lojas INT = 500;

;WITH N AS
(
    SELECT TOP (@total_lojas)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects
)
INSERT INTO dbo.lojas
(
    nome_loja,
    cep,
    logradouro,
    numero,
    complemento,
    bairro,
    cidade,
    uf
)
SELECT
    CONCAT('Loja ', n),
    RIGHT(CONCAT(REPLICATE('0', 8), CAST((10000000 + (n % 89999999)) AS VARCHAR(8))), 8),
    CONCAT('Avenida ', ((n - 1) % 300) + 1),
    CAST(((n - 1) % 9000) + 1 AS VARCHAR(10)),
    CASE WHEN n % 5 = 0 THEN 'Sala 2' ELSE NULL END,
    CONCAT('Centro ', ((n - 1) % 90) + 1),
    CONCAT('Cidade ', ((n - 1) % 120) + 1),
    CHOOSE((n % 10) + 1, 'SP', 'RJ', 'MG', 'PR', 'SC', 'RS', 'BA', 'PE', 'CE', 'GO')
FROM N;
GO

-- Etapa 6: Carga de vendas com milhoes de linhas.
DECLARE @total_vendas INT = 3000000;

;WITH N AS
(
    SELECT TOP (@total_vendas)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects A
    CROSS JOIN sys.all_objects B
    CROSS JOIN sys.all_objects C
)
INSERT INTO dbo.vendas
(
    cliente_id,
    produto_id,
    loja_id,
    data_venda,
    quantidade,
    preco_unitario,
    valor_desconto
)
SELECT
    ((n - 1) % 100000) + 1 AS cliente_id,
    ((n - 1) % 3000) + 1 AS produto_id,
    ((n - 1) % 500) + 1 AS loja_id,
    DATEADD(DAY, (n - 1) % 1827, CAST('2020-01-01' AS DATE)) AS data_venda,
    (n % 5) + 1 AS quantidade,
    CAST(20 + ((n % 2500) / 10.0) AS DECIMAL(10,2)) AS preco_unitario,
    CAST((n % 15) * 0.3 AS DECIMAL(10,2)) AS valor_desconto
FROM N;
GO

-- Etapa 7: Contagem para confirmacao da carga.
SELECT 'clientes' AS tabela, COUNT(*) AS total_linhas FROM dbo.clientes
UNION ALL
SELECT 'produtos', COUNT(*) FROM dbo.produtos
UNION ALL
SELECT 'lojas', COUNT(*) FROM dbo.lojas
UNION ALL
SELECT 'calendario', COUNT(*) FROM dbo.calendario
UNION ALL
SELECT 'vendas', COUNT(*) FROM dbo.vendas;
GO
