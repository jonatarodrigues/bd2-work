-- Pergunta 05: qual a taxa de ocupação da frota por fabricante (locados, em manutenção e disponíveis)

-- Trigger: a consulta conta os equipamentos pelo status, então a trigger garante que ele esteja certo
-- quando o contrato é devolvido ela muda os equipamentos pra disponivel e o contrato pra encerrado sozinha
-- não roda no SELECT, ela trabalha antes mantendo os dados certos
-- AFTER UPDATE: dispara depois de qualquer alteração em contratos
-- deleted = linha antes da alteração / inserted = linha depois
-- só age se a data_devolucao era nula e agora foi preenchida (acabou de ser devolvido)
CREATE OR ALTER TRIGGER trg_devolucao_contrato
ON contratos
AFTER UPDATE
AS
BEGIN
    UPDATE e
    SET    e.status = 'disponivel'
    FROM   equipamentos AS e
    INNER JOIN itens_contrato AS i   ON i.cod_equipamento = e.cod_equipamento
    INNER JOIN inserted       AS ins ON ins.cod_contrato  = i.cod_contrato
    INNER JOIN deleted        AS del ON del.cod_contrato  = ins.cod_contrato
    WHERE  del.data_devolucao IS NULL
      AND  ins.data_devolucao IS NOT NULL
      AND  e.status = 'locado';

    UPDATE c
    SET    c.status = 'encerrado'
    FROM   contratos AS c
    INNER JOIN inserted AS ins ON ins.cod_contrato = c.cod_contrato
    INNER JOIN deleted  AS del ON del.cod_contrato = ins.cod_contrato
    WHERE  del.data_devolucao IS NULL
      AND  ins.data_devolucao IS NOT NULL;
END
GO

-- Indice por fabricante pq a consulta agrupa por fabricante: os dados já ficam ordenados e o GROUP BY não precisa de Sort
-- INCLUDE (status) cobre a outra coluna usada
-- no plano aparece Index Scan, o que é esperado pq a consulta olha a frota inteira (sem filtro)
IF EXISTS(SELECT 1 FROM sys.indexes
          WHERE name = 'ix_equipamentos_fabricante')
    DROP INDEX ix_equipamentos_fabricante ON equipamentos;
GO
CREATE NONCLUSTERED INDEX ix_equipamentos_fabricante
    ON equipamentos (fabricante)
    INCLUDE (status);
GO

EXEC sp_helpindex equipamentos;
GO

-- Função pq o calculo de percentual aparece 3 vezes na consulta: deixa a formula num lugar só
-- e diferente da procedure ela pode ser chamada dentro do SELECT
CREATE OR ALTER FUNCTION fn_percentual (@parte int, @total int) RETURNS numeric(5,2) AS
BEGIN
    DECLARE @percentual numeric(5,2)
    SELECT @percentual = 100.0 * @parte / @total
    RETURN @percentual
END
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- SUM(CASE): o CASE da 1 quando está no status e 0 quando não está, o SUM soma -> conta os status numa leitura só
-- subconsulta: taxa da frota inteira (70%) pra comparar cada fabricante com a média
-- SUM(COUNT(*)) OVER (): função de janela, da o total da frota sem perder o agrupamento por fabricante
SELECT  fabricante,
        COUNT(*)                                                   AS total_equipamentos,
        SUM(CASE WHEN status = 'locado'     THEN 1 ELSE 0 END)     AS locados,
        SUM(CASE WHEN status = 'manutencao' THEN 1 ELSE 0 END)     AS em_manutencao,
        SUM(CASE WHEN status = 'disponivel' THEN 1 ELSE 0 END)     AS disponiveis,
        dbo.fn_percentual(SUM(CASE WHEN status = 'locado' THEN 1 ELSE 0 END), COUNT(*)) AS taxa_ocupacao,
        (SELECT dbo.fn_percentual(SUM(CASE WHEN e2.status = 'locado' THEN 1 ELSE 0 END), COUNT(*))
         FROM equipamentos AS e2)                                  AS taxa_ocupacao_frota,
        dbo.fn_percentual(COUNT(*), SUM(COUNT(*)) OVER ())         AS participacao_na_frota
FROM    equipamentos
GROUP BY fabricante
ORDER BY taxa_ocupacao DESC, total_equipamentos DESC;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- Demonstração da trigger: devolve o contrato 19 e os equipamentos 8 e 13 passam de locado pra disponivel
-- tudo dentro de uma transação com ROLLBACK no final, então não altera os dados do banco
BEGIN TRAN;

SELECT cod_contrato, status, data_devolucao FROM contratos WHERE cod_contrato = 19;
SELECT cod_equipamento, nome, status FROM equipamentos WHERE cod_equipamento IN (8, 13);

UPDATE contratos SET data_devolucao = '2026-12-02' WHERE cod_contrato = 19;

SELECT cod_contrato, status, data_devolucao FROM contratos WHERE cod_contrato = 19;
SELECT cod_equipamento, nome, status FROM equipamentos WHERE cod_equipamento IN (8, 13);

ROLLBACK;
GO
