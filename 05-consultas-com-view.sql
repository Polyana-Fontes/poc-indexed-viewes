/*
    Script: 05-consultas-com-view.sql
    Objetivo: Reexecutar as consultas do baseline utilizando a view indexada.
    Resultado esperado: Menor tempo e menor leitura lógica.
*/

USE DemoViewIndexada;
GO

SET NOCOUNT ON;
GO

-- Etapa 1: Ativar métricas de desempenho para comparar com o script 03.
SET STATISTICS TIME ON;
SET STATISTICS IO ON;
GO

-- Etapa 2: Consulta equivalente à Consulta 1 do baseline.
-- Em edições onde o otimizador não expande automaticamente a view indexada,
-- o hint NOEXPAND ajuda a forçar o uso da materialização.
SELECT
    V.ano,
    V.mes,
    V.uf,
    V.categoria,
    V.total_transacoes,
    V.total_itens,
    V.receita_liquida
FROM dbo.vw_vendas_agg_mes_uf_categoria AS V WITH (NOEXPAND)
WHERE
    V.ano BETWEEN 2022 AND 2024
    AND V.uf IN ('SP', 'RJ', 'MG')
ORDER BY
    V.ano,
    V.mes,
    V.uf,
    V.categoria;
GO

-- Etapa 3: Consulta equivalente à Consulta 2 do baseline.
-- Aqui somamos dados já pré-agregados na view para montar o ranking por estado.
SELECT TOP (20)
    V.uf,
    SUM(V.receita_liquida) AS receita_liquida,
    SUM(V.total_itens) AS itens_vendidos,
    SUM(V.total_transacoes) AS total_vendas
FROM dbo.vw_vendas_agg_mes_uf_categoria AS V WITH (NOEXPAND)
WHERE
    (V.ano = 2023 OR V.ano = 2024)
    AND V.categoria IN ('Eletronicos', 'Casa', 'Esportes')
GROUP BY
    V.uf
ORDER BY
    receita_liquida DESC;
GO

-- Etapa 4: Desativar métricas para não afetar outros scripts.
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO

-- Etapa 5: Checklist final da apresentação.
-- Compare os resultados anotados entre scripts 03 e 05:
-- 1) Elapsed time (deve reduzir).
-- 2) CPU time (deve reduzir).
-- 3) Logical reads (deve reduzir bastante).
-- 4) Plano de execução (menos custo em agregações pesadas).
-- 5) Discussão de trade-off: escrita pode ficar mais cara por manutenção da view.
