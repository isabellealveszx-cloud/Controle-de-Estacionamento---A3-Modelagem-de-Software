
-- PROJETO A3 - MODELAGEM DE SOFTWARE
-- SISTEMA DE CONTROLE DE ESTACIONAMENTO
-- 17 CONSULTAS OBRIGATORIAS

-- ===========================================
-- CONSULTA 01
-- Veiculos dentro do estacionamento
-- ===========================================

SELECT
    placa,
    data_hora_entrada
FROM estadia
WHERE data_hora_saida IS NULL
ORDER BY data_hora_entrada;


-- ===========================================
-- CONSULTA 02
-- Veiculos sem cliente associado
-- ===========================================

SELECT
    v.placa,
    m.nome AS modelo
FROM veiculo v
JOIN modelo m
    ON v.cod_modelo = m.cod_modelo
WHERE v.id_cliente IS NULL
ORDER BY v.placa;


-- ===========================================
-- CONSULTA 03
-- Mensalidades pendentes
-- ===========================================

SELECT
    id_contrato,
    competencia,
    data_vencimento
FROM mensalidade
WHERE data_pagamento IS NULL
ORDER BY data_vencimento;


-- ===========================================
-- CONSULTA 04
-- Tarifa vigente em 05/03/2024
-- ===========================================

SELECT
    id_tarifa,
    inicio_vigencia,
    fim_vigencia,
    valor_hora_centavos / 100.0
        AS valor_hora_reais
FROM tarifa
WHERE inicio_vigencia <= '2024-03-05'
  AND (
      fim_vigencia IS NULL
      OR fim_vigencia > '2024-03-05'
  );


-- ===========================================
-- CONSULTA 05
-- Quantidade de estadias por dia
-- ===========================================

SELECT
    DATE(data_hora_entrada) AS dia,
    COUNT(*) AS total_estadias
FROM estadia
GROUP BY DATE(data_hora_entrada)
ORDER BY dia;


-- ===========================================
-- CONSULTA 06
-- Total recebido por forma de pagamento
-- ===========================================

SELECT
    forma AS forma_pagamento,
    COUNT(*) AS quantidade_pagamentos,
    ROUND(
        SUM(valor_centavos) / 100.0, 2
    ) AS total_recebido_reais
FROM pagamento
GROUP BY forma
ORDER BY forma;


-- ===========================================
-- CONSULTA 07
-- Quantidade de ocorrencias por tipo
-- ===========================================

SELECT
    tipo,
    COUNT(*) AS quantidade_ocorrencias
FROM ocorrencia
GROUP BY tipo
ORDER BY tipo;


-- ===========================================
-- CONSULTA 08
-- Permanencia media em minutos
-- ===========================================

SELECT
    ROUND(
        AVG(
            (julianday(data_hora_saida) -
             julianday(data_hora_entrada)) * 1440
        ), 2
    ) AS permanencia_media_minutos
FROM estadia
WHERE data_hora_saida IS NOT NULL;


-- ===========================================
-- CONSULTA 09
-- Placa, marca e modelo de cada estadia
-- ===========================================

SELECT
    e.id_estadia,
    v.placa,
    ma.nome AS marca,
    m.nome AS modelo
FROM estadia e
JOIN veiculo v
    ON e.placa = v.placa
JOIN modelo m
    ON v.cod_modelo = m.cod_modelo
JOIN marca ma
    ON m.cod_marca = ma.cod_marca
ORDER BY e.id_estadia;


-- ===========================================
-- CONSULTA 10
-- Contratos com cliente, placa e modelo
-- ===========================================

SELECT
    c.id_contrato,
    cl.nome AS cliente,
    v.placa,
    m.nome AS modelo
FROM contrato c
JOIN cliente cl
    ON c.id_cliente = cl.id_cliente
JOIN veiculo v
    ON c.placa = v.placa
JOIN modelo m
    ON v.cod_modelo = m.cod_modelo
ORDER BY c.id_contrato;


-- ===========================================
-- CONSULTA 11
-- Estadias por loja conveniada
-- Inclui lojas com zero estadias
-- ===========================================

SELECT
    l.id_loja,
    l.nome AS loja,
    COUNT(e.id_estadia) AS total_estadias
FROM loja_conveniada l
LEFT JOIN estadia e
    ON l.id_loja = e.id_loja
GROUP BY l.id_loja, l.nome
ORDER BY l.id_loja;


-- ===========================================
-- CONSULTA 12
-- Ocorrencias com placa e funcionario
-- ===========================================

SELECT
    o.data_hora,
    o.tipo,
    v.placa,
    f.nome AS funcionario
FROM ocorrencia o
JOIN estadia e
    ON o.id_estadia = e.id_estadia
JOIN veiculo v
    ON e.placa = v.placa
JOIN funcionario f
    ON o.id_funcionario = f.id_funcionario
ORDER BY o.data_hora;


-- ===========================================
-- CONSULTA 13
-- Quantidade de vagas livres
-- ===========================================

SELECT
    est.capacidade,
    COUNT(e.id_estadia) AS vagas_ocupadas,
    est.capacidade - COUNT(e.id_estadia)
        AS vagas_livres
FROM estacionamento est
LEFT JOIN estadia e
    ON est.id_estacionamento =
       e.id_estacionamento
    AND e.data_hora_saida IS NULL
GROUP BY
    est.id_estacionamento,
    est.capacidade;


-- ===========================================
-- CONSULTA 14
-- Valor devido por estadia rotativa encerrada
-- ===========================================

SELECT
    e.id_estadia,
    e.placa,
    e.data_hora_entrada,
    e.data_hora_saida,

    (
        strftime('%s', e.data_hora_saida) -
        strftime('%s', e.data_hora_entrada)
        + 3599
    ) / 3600 AS horas_cobradas,

    t.valor_hora_centavos / 100.0
        AS tarifa_hora_reais,

    ROUND(
        (
            (
                strftime('%s', e.data_hora_saida) -
                strftime('%s', e.data_hora_entrada)
                + 3599
            ) / 3600
        ) * t.valor_hora_centavos / 100.0,
        2
    ) AS valor_devido_reais

FROM estadia e

JOIN tarifa t
    ON DATE(e.data_hora_entrada)
       >= t.inicio_vigencia
    AND (
        t.fim_vigencia IS NULL
        OR DATE(e.data_hora_entrada)
           < t.fim_vigencia
    )

WHERE e.data_hora_saida IS NOT NULL

AND NOT EXISTS (
    SELECT 1
    FROM contrato c
    WHERE c.placa = e.placa
      AND DATE(e.data_hora_entrada)
          >= c.inicio_vigencia
      AND (
          c.fim_vigencia IS NULL
          OR DATE(e.data_hora_entrada)
             <= c.fim_vigencia
      )
)

ORDER BY e.id_estadia;


-- ===========================================
-- CONSULTA 15
-- Classificar estadias
-- Mensalista ou rotativa
-- ===========================================

SELECT
    e.id_estadia,
    e.placa,
    e.data_hora_entrada,

    CASE
        WHEN EXISTS (
            SELECT 1
            FROM contrato c
            WHERE c.placa = e.placa
              AND DATE(e.data_hora_entrada)
                  >= c.inicio_vigencia
              AND (
                  c.fim_vigencia IS NULL
                  OR DATE(e.data_hora_entrada)
                     <= c.fim_vigencia
              )
        )
        THEN 'MENSALISTA'
        ELSE 'ROTATIVA'
    END AS tipo_estadia

FROM estadia e
ORDER BY e.id_estadia;


-- ===========================================
-- CONSULTA 16
-- Auditoria RN05
-- Veiculos com mais de uma estadia aberta
-- Resultado esperado: zero linhas
-- ===========================================

SELECT
    placa,
    COUNT(*) AS estadias_abertas
FROM estadia
WHERE data_hora_saida IS NULL
GROUP BY placa
HAVING COUNT(*) > 1
ORDER BY placa;


-- ===========================================
-- CONSULTA 17
-- Auditoria RN14
-- Contratos sobrepostos para o mesmo veiculo
-- Resultado esperado: zero linhas
-- ===========================================

SELECT
    a.id_contrato AS contrato_1,
    b.id_contrato AS contrato_2,
    a.placa,
    a.inicio_vigencia AS inicio_1,
    a.fim_vigencia AS fim_1,
    b.inicio_vigencia AS inicio_2,
    b.fim_vigencia AS fim_2
FROM contrato a
JOIN contrato b
    ON a.placa = b.placa
    AND a.id_contrato < b.id_contrato
WHERE
    a.inicio_vigencia <=
        COALESCE(b.fim_vigencia, '9999-12-31')
    AND
    b.inicio_vigencia <=
        COALESCE(a.fim_vigencia, '9999-12-31')
ORDER BY a.placa, a.id_contrato;
