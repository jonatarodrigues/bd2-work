/*
  Pergunta de Negócio #06

  "Quais equipamentos tiveram chamados de suporte reincidentes (um novo
   chamado em até 30 dias após o anterior) nos últimos 12 meses, quantos
   foram urgentes e qual o tempo médio de resolução desses chamados?"

  Objetivo de negócio: identificar equipamentos com defeito crônico ou
  conserto mal feito, que afetam a segurança do paciente e geram custo
  com atendimentos, deslocamentos e trocas. Orienta revisões completas,
  troca de fornecedor ou retirada do equipamento da frota.

  Objetos e estruturas: CTE, JOIN, subconsulta correlacionada,
  agregação condicional (SUM com CASE).
  Tabelas: chamados, equipamentos
*/
  
  SET ANSI_NULLS ON;
  SET QUOTED_IDENTIFIER ON;
  GO

-- Índice: chave (cod_equipamento, data_abertura) permite Index Seek na
-- subconsulta correlacionada, que busca o chamado anterior por data.
-- O INCLUDE cobre prioridade e data_fechamento,
-- evitando que o SQL Server volte à tabela para buscar essas colunas.
-- Cria o index apenas se não existir.
    
  IF NOT EXISTS (SELECT 1 FROM sys.indexes
                 WHERE name = 'idx_chamados_equip_abertura'
                   AND object_id = OBJECT_ID('dbo.chamados'))
      CREATE NONCLUSTERED INDEX idx_chamados_equip_abertura
          ON dbo.chamados (cod_equipamento, data_abertura)
          INCLUDE (prioridade, data_fechamento);
  GO
  
  EXEC sp_helpindex 'dbo.chamados';
  GO

-- Evidência do plano: no SSMS ative "Incluir Plano de Execução Real" (Ctrl+M)

  SET STATISTICS IO ON;
  GO
  
  WITH ch AS (
      SELECT c.cod_equipamento,
             c.data_abertura,
             c.data_fechamento,
             c.prioridade,
           -- chamado anterior do mesmo equipamento, dentro dos últimos 12 meses
             (SELECT MAX(ant.data_abertura)
              FROM dbo.chamados AS ant
              WHERE ant.cod_equipamento = c.cod_equipamento
                AND ant.data_abertura < c.data_abertura
                AND ant.data_abertura >= DATEADD(MONTH, -12, GETDATE())
             ) AS abertura_anterior
      FROM dbo.chamados AS c
      WHERE c.data_abertura >= DATEADD(MONTH, -12, GETDATE())
  )
  SELECT e.nome,
         e.fabricante,
         e.numero_serie,
         COUNT(*) AS total_chamados,
         SUM(CASE WHEN DATEDIFF(DAY, ch.abertura_anterior, ch.data_abertura) <= 30
                  THEN 1 ELSE 0 END) AS reincidencias_30d,
         SUM(CASE WHEN ch.prioridade = 'urgente'
                  THEN 1 ELSE 0 END) AS chamados_urgentes,
         AVG(CAST(DATEDIFF(HOUR, ch.data_abertura, ch.data_fechamento)
                  AS decimal(10,2))) AS tempo_medio_resolucao_h
  FROM ch
  INNER JOIN dbo.equipamentos AS e
      ON e.cod_equipamento = ch.cod_equipamento
  GROUP BY e.nome, e.fabricante, e.numero_serie
  HAVING SUM(CASE WHEN DATEDIFF(DAY, ch.abertura_anterior, ch.data_abertura) <= 30
                  THEN 1 ELSE 0 END) >= 1
  ORDER BY reincidencias_30d DESC, total_chamados DESC;
  GO
  
  SET STATISTICS IO OFF;
  GO
