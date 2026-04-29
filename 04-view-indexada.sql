/*
    Script: 04-view-indexada.sql
    Objetivo: Criar uma view indexada para pré-agregar dados de vendas.
    Resultado esperado: Reduzir custo de consultas repetitivas de leitura.
*/

USE DemoViewIndexada;
GO

-- Etapa 1: Configurações obrigatórias de sessão para view indexada.
-- Estas opções são necessárias no momento da criação da view/índice.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- Etapa 2: Remover objetos antigos para permitir reexecução.
IF OBJECT_ID('dbo.vw_vendas_agg_mes_uf_categoria', 'V') IS NOT NULL
BEGIN
    DROP VIEW dbo.vw_vendas_agg_mes_uf_categoria;
END;
GO

-- Etapa 3: Criar view com SCHEMABINDING.
-- Importante:
-- 1) Usar nomes com esquema (dbo.Tabela).
-- 2) Não usar SELECT *.
-- 3) Em agregação, incluir COUNT_BIG(*).
CREATE VIEW dbo.vw_vendas_agg_mes_uf_categoria
WITH SCHEMABINDING
AS
SELECT
    C.ano,
    C.mes,
    L.uf,
    P.categoria,
    COUNT_BIG(*) AS total_transacoes,
    SUM(CONVERT(BIGINT, V.quantidade)) AS total_itens,
    SUM(CONVERT(DECIMAL(19,2), V.quantidade * V.preco_unitario - V.valor_desconto)) AS receita_liquida
FROM dbo.vendas AS V
INNER JOIN dbo.calendario AS C ON C.data_referencia = V.data_venda
INNER JOIN dbo.lojas AS L ON L.loja_id = V.loja_id
INNER JOIN dbo.produtos AS P ON P.produto_id = V.produto_id
GROUP BY
    C.ano,
    C.mes,
    L.uf,
    P.categoria;
GO

-- Etapa 4: Criar o índice clustered único.
-- A view só passa a ser materializada após este índice.
CREATE UNIQUE CLUSTERED INDEX CIX_vw_vendas_agg_mes_uf_categoria
    ON dbo.vw_vendas_agg_mes_uf_categoria
    (
        ano,
        mes,
        uf,
        categoria
    );
GO

-- Etapa 5: Índice adicional opcional para filtros por categoria e estado.
CREATE INDEX IX_vw_vendas_categoria_uf
    ON dbo.vw_vendas_agg_mes_uf_categoria (categoria, uf)
    INCLUDE (receita_liquida, total_itens, total_transacoes);
GO

-- Etapa 6: Validação rápida.
SELECT TOP (10)
    ano,
    mes,
    uf,
    categoria,
    total_transacoes,
    total_itens,
    receita_liquida
FROM dbo.vw_vendas_agg_mes_uf_categoria
ORDER BY ano, mes, uf, categoria;
GO
