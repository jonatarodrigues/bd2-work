CREATE NONCLUSTERED INDEX idx_chamados_equip_abertura
    ON chamados (cod_equipamento, data_abertura)
    INCLUDE (prioridade, data_fechamento);
GO
 
WITH ch AS (
  SELECT cod_equipamento, data_abertura, data_fechamento, prioridade,
      LAG(data_abertura) OVER (PARTITION BY cod_equipamento
        ORDER BY data_abertura) AS abertura_anterior
  FROM chamados
  WHERE data_abertura >= DATEADD(MONTH, -12, GETDATE())
)
 
SELECT e.nome, e.fabricante, e.numero_serie,
    COUNT(*) AS total_chamados,
    SUM(CASE WHEN DATEDIFF(DAY, ch.abertura_anterior, ch.data_abertura) <= 30
          THEN 1 ELSE 0 END) AS reincidencias_30d,
    SUM(CASE WHEN ch.prioridade = 'urgente' THEN 1 ELSE 0 END) AS chamados_urgentes,
    AVG(CAST(DATEDIFF(HOUR, ch.data_abertura, ch.data_fechamento) AS DECIMAL(10,2))) AS tempo_medio_resolucao_h
FROM ch
INNER JOIN equipamentos e ON e.cod_equipamento = ch.cod_equipamento
GROUP BY e.nome, e.fabricante, e.numero_serie
HAVING SUM(CASE WHEN DATEDIFF(DAY, ch.abertura_anterior, ch.data_abertura) <= 30
        THEN 1 ELSE 0 END) >= 1
ORDER BY reincidencias_30d DESC, total_chamados DESC;
GO