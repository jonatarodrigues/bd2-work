CREATE NONCLUSTERED INDEX idx_financeiro_em_aberto
ON dbo.financeiro (data_vencimento)
INCLUDE (cod_contrato, valor)
WHERE data_pagamento IS NULL;
GO

CREATE OR ALTER PROCEDURE dbo.sp_clientes_inadimplentes
    @data_referencia date = NULL,
    @uf char(2) = NULL
AS
BEGIN
    SET @data_referencia = ISNULL(@data_referencia, GETDATE());

    SELECT
        cl.cod_cliente,
        cl.nome,
        cl.tipo_pessoa,
        cl.cidade,
        cl.uf,
        COUNT(*) AS parcelas_em_atraso,
        SUM(f.valor) AS valor_em_atraso,
        MAX(DATEDIFF(DAY, f.data_vencimento, @data_referencia)) AS maior_atraso_dias
    FROM dbo.financeiro AS f
    INNER JOIN dbo.contratos AS c
        ON c.cod_contrato = f.cod_contrato
    INNER JOIN dbo.clientes AS cl
        ON cl.cod_cliente = c.cod_cliente
    WHERE f.data_pagamento IS NULL
      AND f.data_vencimento < @data_referencia
      AND (@uf IS NULL OR cl.uf = @uf)
    GROUP BY
        cl.cod_cliente,
        cl.nome,
        cl.tipo_pessoa,
        cl.cidade,
        cl.uf
    ORDER BY valor_em_atraso DESC;
END;
GO

EXEC dbo.sp_clientes_inadimplentes @uf = 'SC';
