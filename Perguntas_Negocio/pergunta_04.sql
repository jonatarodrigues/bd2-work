-- Pergunta 04: quais equipamentos custaram mais em manutenção do que renderam em locação no ano
-- (candidatos a descarte ou substituição)

-- Indice na data de entrada pq a consulta filtra as manutenções pelo período -> Index Seek
-- INCLUDE (cod_equipamento, custo) pra não precisar voltar na tabela (sem Key Lookup)
-- IF EXISTS pra poder rodar o script várias vezes sem erro
IF EXISTS(SELECT 1 FROM sys.indexes
          WHERE name = 'ix_manutencoes_data_entrada')
    DROP INDEX ix_manutencoes_data_entrada ON manutencoes;
GO
CREATE NONCLUSTERED INDEX ix_manutencoes_data_entrada
    ON manutencoes (data_entrada)
    INCLUDE (cod_equipamento, custo);
GO

EXEC sp_helpindex manutencoes;
GO

-- Procedure pq o relatório depende do período: com @inicio e @fim da pra rodar
-- pra qualquer período só mudando o EXEC
-- CREATE OR ALTER cria se não existe ou altera se já existe
CREATE OR ALTER PROCEDURE pr_candidatos_descarte (@inicio date, @fim date) AS
BEGIN
    -- CTE 1: quanto cada equipamento custou em manutenção no período
    WITH custo_manutencao AS (
        SELECT  cod_equipamento,
                COUNT(*)   AS qtd_manutencoes,
                SUM(custo) AS custo_total
        FROM    manutencoes
        WHERE   data_entrada BETWEEN @inicio AND @fim
        GROUP BY cod_equipamento
    ),
    -- CTE 2: quanto cada equipamento rendeu de aluguel no período
    -- receita = valor mensal x dias alugados / 30 (DATEDIFF igual ao da fn_idade da aula)
    -- os CASE contam só os dias dentro do período
    receita_locacao AS (
        SELECT  i.cod_equipamento,
                SUM(i.valor_acordado *
                    DATEDIFF(DAY,
                             CASE WHEN c.data_inicio > @inicio THEN c.data_inicio ELSE @inicio END,
                             CASE WHEN c.data_devolucao IS NULL OR c.data_devolucao > @fim THEN @fim ELSE c.data_devolucao END
                    ) / 30.0) AS receita_total
        FROM    contratos AS c
        INNER JOIN itens_contrato AS i ON i.cod_contrato = c.cod_contrato
        WHERE   c.data_inicio <= @fim
          AND   (c.data_devolucao IS NULL OR c.data_devolucao >= @inicio)
        GROUP BY i.cod_equipamento
    )
    -- junta custo e receita e mostra só quem deu prejuízo
    -- LEFT JOIN pra não perder equipamento que teve manutenção mas não foi alugado (receita 0)
    SELECT  e.cod_equipamento,
            e.nome,
            e.modelo,
            e.numero_serie,
            m.qtd_manutencoes,
            m.custo_total                                                             AS custo_manutencao,
            ROUND(CASE WHEN r.receita_total IS NULL THEN 0 ELSE r.receita_total END, 2) AS receita_locacao,
            ROUND(m.custo_total - CASE WHEN r.receita_total IS NULL THEN 0 ELSE r.receita_total END, 2) AS prejuizo
    FROM    custo_manutencao AS m
    INNER JOIN equipamentos  AS e ON e.cod_equipamento = m.cod_equipamento
    LEFT JOIN receita_locacao AS r ON r.cod_equipamento = m.cod_equipamento
    WHERE   m.custo_total > CASE WHEN r.receita_total IS NULL THEN 0 ELSE r.receita_total END
    ORDER BY prejuizo DESC;
END
GO

-- STATISTICS IO e TIME mostram as leituras e o tempo (comparar com e sem o indice)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- Resultado esperado: cilindro de oxigênio, aspirador cirúrgico e colchão pneumático
EXEC pr_candidatos_descarte '2026-01-01', '2026-11-20';
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
