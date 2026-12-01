/*
  Pergunta de Negócio #01 (issue #2)

  "Quais equipamentos mais geraram receita de locação nos últimos 12 meses,
   qual a posição de cada um dentro do seu fabricante e quanto representam
   do faturamento total?"

  Objetivo de negócio: identificar os equipamentos mais rentáveis da frota
  para orientar novas compras e negociações com fabricantes.

  Objetos e estruturas: CTE, JOIN, funções de janela (DENSE_RANK e SUM OVER).
  Tabelas: contratos, itens_contrato, equipamentos
*/

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Índice: permite Index Seek no filtro dos últimos 12 meses (data_inicio).
-- Também é reaproveitado pela pergunta 4 (receita no período).
-- Cria só se ainda não existir: o script pode rodar várias vezes sem erro
-- e sem recriar à toa um índice que já está no banco.
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'idx_contratos_data_inicio'
                 AND object_id = OBJECT_ID('dbo.contratos'))
    CREATE NONCLUSTERED INDEX idx_contratos_data_inicio
        ON dbo.contratos (data_inicio);
GO

EXEC sp_helpindex 'dbo.contratos';
GO

-- Evidência do plano: no SSMS ative "Incluir Plano de Execução Real" (Ctrl+M)
-- antes de executar o bloco abaixo.
SET STATISTICS IO ON;
GO

WITH receita AS (
    SELECT ic.cod_equipamento,
           COUNT(DISTINCT c.cod_contrato) AS qtd_contratos,
           SUM(ic.valor_acordado)         AS receita_total
    FROM dbo.contratos AS c
    INNER JOIN dbo.itens_contrato AS ic
        ON ic.cod_contrato = c.cod_contrato
    WHERE c.data_inicio >= DATEADD(MONTH, -12, CAST(GETDATE() AS date))
    GROUP BY ic.cod_equipamento
)
SELECT e.fabricante,
       e.nome,
       e.modelo,
       r.qtd_contratos,
       r.receita_total,
       DENSE_RANK() OVER (PARTITION BY e.fabricante
                          ORDER BY r.receita_total DESC) AS ranking_fabricante,
       CONVERT(numeric(5,2),
               100.0 * r.receita_total / SUM(r.receita_total) OVER ()) AS pct_faturamento
FROM receita AS r
INNER JOIN dbo.equipamentos AS e
    ON e.cod_equipamento = r.cod_equipamento
ORDER BY r.receita_total DESC;
GO

SET STATISTICS IO OFF;
GO
