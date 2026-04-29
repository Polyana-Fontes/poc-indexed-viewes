/*
    Script: 03-consultas-sem-view.sql
    Objetivo: Executar consultas analíticas pesadas SEM usar view indexada.
    Resultado esperado: Servir de baseline para comparação de desempenho.
*/

USE DemoViewIndexada;
GO

SET NOCOUNT ON;
GO

-- Etapa 1: Ativar métricas de desempenho.
-- STATISTICS TIME: mostra tempo de CPU e tempo total.
-- STATISTICS IO: mostra leituras lógicas/físicas por tabela.
SET STATISTICS TIME ON;
SET STATISTICS IO ON;
GO

-- Etapa 2: Consulta 1 (agregação por ano, mês, estado e categoria).
-- Esta consulta usa JOIN em várias tabelas + GROUP BY.
SELECT
    C.ano,
    C.mes,
    L.uf,
    P.categoria,
    COUNT_BIG(*) AS total_transacoes,
    SUM(V.quantidade) AS total_itens,
    SUM(V.quantidade * V.preco_unitario - V.valor_desconto) AS receita_liquida
FROM dbo.vendas AS V
INNER JOIN dbo.calendario AS C ON C.data_referencia = V.data_venda
INNER JOIN dbo.lojas AS L ON L.loja_id = V.loja_id
INNER JOIN dbo.produtos AS P ON P.produto_id = V.produto_id
INNER JOIN dbo.clientes AS CL ON CL.cliente_id = V.cliente_id
WHERE
    C.ano BETWEEN 2022 AND 2024
    AND L.uf IN ('SP', 'RJ', 'MG')
GROUP BY
    C.ano,
    C.mes,
    L.uf,
    P.categoria
ORDER BY
    C.ano,
    C.mes,
    L.uf,
    P.categoria;
GO

-- Etapa 3: Consulta 2 (ranking de estados por receita em um período).
SELECT TOP (20)
    L.uf,
    SUM(V.quantidade * V.preco_unitario - V.valor_desconto) AS receita_liquida,
    SUM(V.quantidade) AS itens_vendidos,
    COUNT_BIG(*) AS total_vendas
FROM dbo.vendas AS V
INNER JOIN dbo.lojas AS L ON L.loja_id = V.loja_id
INNER JOIN dbo.produtos AS P ON P.produto_id = V.produto_id
INNER JOIN dbo.calendario AS C ON C.data_referencia = V.data_venda
WHERE
    C.data_referencia >= '2023-01-01'
    AND C.data_referencia < '2025-01-01'
    AND P.categoria IN ('Eletronicos', 'Casa', 'Esportes')
GROUP BY
    L.uf
ORDER BY
    receita_liquida DESC;
GO

-- Etapa 4: Desativar métricas para não poluir outras execuções.
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO

-- Etapa 5: Checklist de comparação (anotar para usar no script 05).
-- 1) Tempo de execução total (Elapsed time).
-- 2) Tempo de CPU (CPU time).
-- 3) Leituras lógicas (logical reads) por tabela.
-- 4) Operadores mais caros no plano de execução.
