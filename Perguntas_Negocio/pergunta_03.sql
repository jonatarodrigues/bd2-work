CREATE NONCLUSTERED INDEX idx_equipamentos_prox_calibracao
ON dbo.equipamentos (data_proxima_calibracao)
INCLUDE (cod_equipamento, nome, modelo, numero_serie);
GO

CREATE NONCLUSTERED INDEX idx_itens_contrato_equipamento
ON dbo.itens_contrato (cod_equipamento);
GO

SELECT
    e.nome,
    e.modelo,
    e.numero_serie,
    e.data_proxima_calibracao,
    DATEDIFF(DAY, GETDATE(), e.data_proxima_calibracao) AS dias_restantes,
    (
        SELECT cl.nome
        FROM dbo.itens_contrato AS ic
        INNER JOIN dbo.contratos AS c
            ON c.cod_contrato = ic.cod_contrato
        INNER JOIN dbo.clientes AS cl
            ON cl.cod_cliente = c.cod_cliente
        WHERE ic.cod_equipamento = e.cod_equipamento
          AND c.data_devolucao IS NULL
          AND c.data_inicio = (
              SELECT MAX(c2.data_inicio)
              FROM dbo.itens_contrato AS ic2
              INNER JOIN dbo.contratos AS c2
                  ON c2.cod_contrato = ic2.cod_contrato
              WHERE ic2.cod_equipamento = e.cod_equipamento
                AND c2.data_devolucao IS NULL
          )
    ) AS cliente_atual
FROM dbo.equipamentos AS e
WHERE e.data_proxima_calibracao IS NOT NULL
  AND e.data_proxima_calibracao <= DATEADD(DAY, 30, GETDATE())
  AND e.cod_equipamento IN (
      SELECT ic.cod_equipamento
      FROM dbo.itens_contrato AS ic
      INNER JOIN dbo.contratos AS c
          ON c.cod_contrato = ic.cod_contrato
      WHERE c.data_devolucao IS NULL
  )
ORDER BY e.data_proxima_calibracao;
