-- ============================================================
-- 03-consultas.sql : as 17 consultas obrigatórias
-- Rodar depois de 00, 01 e 02. Cada consulta traz a pergunta e o
-- resultado obtido com os dados de teste do grupo (sql/02-dados.sql).
-- Valores monetários em centavos (1250 = R$ 12,50).
-- ============================================================

PRAGMA foreign_keys = ON;

-- ------------------------------------------------------------
-- CONSULTA 1 (Básico | RN06)
-- Quais veículos estão no estacionamento agora (entrada sem saída)? Mostre placa e horário de entrada, do mais antigo ao mais recente.
-- ------------------------------------------------------------
SELECT placa, data_hora_entrada
FROM estadia
WHERE data_hora_saida IS NULL
ORDER BY data_hora_entrada;

/* Resultado (3 linhas):
   placa   | data_hora_entrada
   --------+--------------------
   ZZZ0Z01 | 2026-11-09 09:20:00
   ZZZ0Z04 | 2026-11-09 12:20:00
   ZZZ0Z05 | 2026-11-09 13:20:00
*/

-- ------------------------------------------------------------
-- CONSULTA 2 (Básico | RN02)
-- Quais veículos cadastrados não têm cliente associado?
-- ------------------------------------------------------------
SELECT v.placa, mo.nome AS modelo
FROM veiculo v
JOIN modelo mo ON mo.cod_modelo = v.cod_modelo
WHERE v.id_cliente IS NULL
ORDER BY v.placa;

/* Resultado (3 linhas):
   placa   | modelo
   --------+----------
   ZZZ0Z13 | Polo
   ZZZ0Z14 | Mobi
   ZZZ0Z15 | Onix Plus
*/

-- ------------------------------------------------------------
-- CONSULTA 3 (Básico | RN13)
-- Quais mensalidades ainda não foram pagas? Mostre contrato, competência e vencimento.
-- ------------------------------------------------------------
SELECT id_contrato, competencia, data_vencimento
FROM mensalidade
WHERE data_pagamento IS NULL
ORDER BY data_vencimento;

/* Resultado (3 linhas):
   id_contrato | competencia | data_vencimento
   ------------+-------------+----------------
   1           | 2024-04     | 2024-04-10
   2           | 2024-08     | 2024-08-10
   3           | 2026-11     | 2026-11-12
*/

-- ------------------------------------------------------------
-- CONSULTA 4 (Básico | RN09)
-- Qual era a tarifa por hora vigente em 05/03/2024?
-- ------------------------------------------------------------
-- fim_vigencia da tarifa é exclusivo (ver docs/decisoes.md)
SELECT id_tarifa,
       valor_hora_centavos,
       replace(printf('R$ %.2f', valor_hora_centavos / 100.0), '.', ',') AS valor_hora
FROM tarifa
WHERE inicio_vigencia <= '2024-03-05'
  AND (fim_vigencia IS NULL OR fim_vigencia > '2024-03-05');

/* Resultado (1 linha):
   id_tarifa | valor_hora_centavos | valor_hora
   ----------+---------------------+-----------
   1         | 850                 | R$ 8,50
*/

-- ------------------------------------------------------------
-- CONSULTA 5 (Agregação | RN06)
-- Quantas estadias começaram em cada dia?
-- ------------------------------------------------------------
SELECT date(data_hora_entrada) AS dia,
       COUNT(*) AS qtd_estadias
FROM estadia
GROUP BY date(data_hora_entrada)
ORDER BY dia;

/* Resultado (4 linhas):
   dia        | qtd_estadias
   -----------+-------------
   2024-03-05 | 12
   2024-08-10 | 12
   2026-11-07 | 3
   2026-11-09 | 3
*/

-- ------------------------------------------------------------
-- CONSULTA 6 (Agregação | RN10)
-- Quanto foi recebido em cada forma de pagamento?
-- ------------------------------------------------------------
SELECT forma,
       COUNT(*) AS qtd_pagamentos,
       SUM(valor_centavos) AS total_centavos,
       replace(printf('R$ %.2f', SUM(valor_centavos) / 100.0), '.', ',') AS total
FROM pagamento
GROUP BY forma
ORDER BY forma;

/* Resultado (4 linhas):
   forma    | qtd_pagamentos | total_centavos | total
   ---------+----------------+----------------+----------
   CREDITO  | 5              | 13000          | R$ 130,00
   DEBITO   | 5              | 12500          | R$ 125,00
   DINHEIRO | 5              | 10950          | R$ 109,50
   PIX      | 6              | 10500          | R$ 105,00
*/

-- ------------------------------------------------------------
-- CONSULTA 7 (Agregação | RN15)
-- Quantas ocorrências houve de cada tipo?
-- ------------------------------------------------------------
SELECT tipo, COUNT(*) AS qtd_ocorrencias
FROM ocorrencia
GROUP BY tipo
ORDER BY tipo;

/* Resultado (2 linhas):
   tipo             | qtd_ocorrencias
   -----------------+----------------
   ATENDIMENTO      | 3
   OBJETO ESQUECIDO | 2
*/

-- ------------------------------------------------------------
-- CONSULTA 8 (Agregação | RN06)
-- Qual a permanência média, em minutos, das estadias encerradas?
-- ------------------------------------------------------------
SELECT ROUND(AVG((julianday(data_hora_saida) - julianday(data_hora_entrada)) * 24 * 60), 2)
         AS permanencia_media_min
FROM estadia
WHERE data_hora_saida IS NOT NULL;

/* Resultado (1 linha):
   permanencia_media_min
   ---------------------
   111.3
*/

-- ------------------------------------------------------------
-- CONSULTA 9 (Junções | RN01)
-- Para cada estadia, mostrar a placa, a marca e o modelo do veículo.
-- ------------------------------------------------------------
SELECT e.id_estadia, e.placa, ma.nome AS marca, mo.nome AS modelo
FROM estadia e
JOIN veiculo v ON v.placa = e.placa
JOIN modelo mo ON mo.cod_modelo = v.cod_modelo
JOIN marca ma  ON ma.cod_marca  = mo.cod_marca
ORDER BY e.id_estadia;

/* Resultado (30 linhas):
   id_estadia | placa   | marca      | modelo
   -----------+---------+------------+----------
   1          | ZZZ0Z01 | Volkswagen | Gol
   2          | ZZZ0Z02 | Fiat       | Uno
   3          | ZZZ0Z03 | Chevrolet  | Onix
   4          | ZZZ0Z04 | Ford       | Ka
   5          | ZZZ0Z05 | Toyota     | Etios
   6          | ZZZ0Z06 | Hyundai    | HB20
   7          | ZZZ0Z07 | Jeep       | Renegade
   8          | ZZZ0Z08 | Fiat       | Argo
   9          | ZZZ0Z09 | Chevrolet  | Tracker
   10         | ZZZ0Z10 | Toyota     | Corolla
   11         | ZZZ0Z11 | Ford       | EcoSport
   12         | ZZZ0Z12 | Jeep       | Compass
   13         | ZZZ0Z01 | Volkswagen | Gol
   14         | ZZZ0Z02 | Fiat       | Uno
   15         | ZZZ0Z03 | Chevrolet  | Onix
   16         | ZZZ0Z04 | Ford       | Ka
   17         | ZZZ0Z05 | Toyota     | Etios
   18         | ZZZ0Z06 | Hyundai    | HB20
   19         | ZZZ0Z07 | Jeep       | Renegade
   20         | ZZZ0Z08 | Fiat       | Argo
   21         | ZZZ0Z09 | Chevrolet  | Tracker
   22         | ZZZ0Z10 | Toyota     | Corolla
   23         | ZZZ0Z11 | Ford       | EcoSport
   24         | ZZZ0Z12 | Jeep       | Compass
   25         | ZZZ0Z13 | Volkswagen | Polo
   26         | ZZZ0Z14 | Fiat       | Mobi
   27         | ZZZ0Z15 | Chevrolet  | Onix Plus
   28         | ZZZ0Z01 | Volkswagen | Gol
   29         | ZZZ0Z04 | Ford       | Ka
   30         | ZZZ0Z05 | Toyota     | Etios
*/

-- ------------------------------------------------------------
-- CONSULTA 10 (Junções | RN12)
-- Listar os contratos com o nome do cliente, a placa e o modelo do veículo.
-- ------------------------------------------------------------
SELECT c.id_contrato, cl.nome AS cliente, c.placa, mo.nome AS modelo,
       c.inicio_vigencia, c.fim_vigencia
FROM contrato c
JOIN cliente cl ON cl.id_cliente = c.id_cliente
JOIN veiculo v  ON v.placa = c.placa
JOIN modelo mo  ON mo.cod_modelo = v.cod_modelo
ORDER BY c.id_contrato;

/* Resultado (3 linhas):
   id_contrato | cliente            | placa   | modelo | inicio_vigencia | fim_vigencia
   ------------+--------------------+---------+--------+-----------------+-------------
   1           | Cliente Exemplo 01 | ZZZ0Z01 | Gol    | 2024-01-01      | NULL
   2           | Cliente Exemplo 02 | ZZZ0Z02 | Uno    | 2024-02-01      | 2024-12-31
   3           | Cliente Exemplo 03 | ZZZ0Z03 | Onix   | 2024-03-01      | NULL
*/

-- ------------------------------------------------------------
-- CONSULTA 11 (Junções | RN11)
-- Quantas estadias cada loja conveniada vinculou, incluindo as lojas sem nenhuma?
-- ------------------------------------------------------------
SELECT l.id_loja, l.nome AS loja, COUNT(e.id_estadia) AS qtd_estadias
FROM loja_conveniada l
LEFT JOIN estadia e ON e.id_loja = l.id_loja
GROUP BY l.id_loja, l.nome
ORDER BY qtd_estadias DESC, l.nome;

/* Resultado (3 linhas):
   id_loja | loja            | qtd_estadias
   --------+-----------------+-------------
   1       | Loja Exemplo 01 | 6
   2       | Loja Exemplo 02 | 6
   3       | Loja Exemplo 03 | 0
*/

-- ------------------------------------------------------------
-- CONSULTA 12 (Junções | RN15)
-- Listar as ocorrências com data e hora, tipo, placa do veículo e nome do funcionário que registrou.
-- ------------------------------------------------------------
SELECT o.id_ocorrencia, o.data_hora, o.tipo, e.placa, f.nome AS funcionario
FROM ocorrencia o
JOIN estadia e     ON e.id_estadia = o.id_estadia
JOIN funcionario f ON f.id_funcionario = o.id_funcionario
ORDER BY o.data_hora;

/* Resultado (5 linhas):
   id_ocorrencia | data_hora           | tipo             | placa   | funcionario
   --------------+---------------------+------------------+---------+-----------------------
   1             | 2024-03-05 09:05:00 | ATENDIMENTO      | ZZZ0Z02 | Funcionario Exemplo 02
   2             | 2024-03-05 13:05:00 | OBJETO ESQUECIDO | ZZZ0Z06 | Funcionario Exemplo 03
   3             | 2024-08-10 11:05:00 | ATENDIMENTO      | ZZZ0Z04 | Funcionario Exemplo 01
   4             | 2024-08-10 17:05:00 | OBJETO ESQUECIDO | ZZZ0Z10 | Funcionario Exemplo 02
   5             | 2026-11-07 09:20:00 | ATENDIMENTO      | ZZZ0Z15 | Funcionario Exemplo 03
*/

-- ------------------------------------------------------------
-- CONSULTA 13 (Avançado | RN03, RN04)
-- Quantas vagas estão livres agora?
-- ------------------------------------------------------------
SELECT s.capacidade,
       (SELECT COUNT(*) FROM estadia e
         WHERE e.id_estacionamento = s.id_estacionamento
           AND e.data_hora_saida IS NULL) AS ocupadas,
       s.capacidade - (SELECT COUNT(*) FROM estadia e
         WHERE e.id_estacionamento = s.id_estacionamento
           AND e.data_hora_saida IS NULL) AS vagas_livres
FROM estacionamento s;

/* Resultado (1 linha):
   capacidade | ocupadas | vagas_livres
   -----------+----------+-------------
   80         | 3        | 77
*/

-- ------------------------------------------------------------
-- CONSULTA 14 (Avançado | RN08, RN09)
-- Qual o valor devido em cada estadia rotativa encerrada, pela tarifa vigente na data da entrada, com fração contando como hora cheia?
-- ------------------------------------------------------------
-- Rotativa = sem contrato vigente na data da entrada (RN07).
-- Horas cobradas = teto(minutos / 60), calculado em segundos inteiros.
SELECT e.id_estadia, e.placa, e.data_hora_entrada, e.data_hora_saida,
       t.valor_hora_centavos,
       (strftime('%s', e.data_hora_saida) - strftime('%s', e.data_hora_entrada) + 3599) / 3600
         AS horas_cobradas,
       t.valor_hora_centavos *
       ((strftime('%s', e.data_hora_saida) - strftime('%s', e.data_hora_entrada) + 3599) / 3600)
         AS valor_devido_centavos
FROM estadia e
JOIN tarifa t
  ON t.inicio_vigencia <= date(e.data_hora_entrada)
 AND (t.fim_vigencia IS NULL OR t.fim_vigencia > date(e.data_hora_entrada))
WHERE e.data_hora_saida IS NOT NULL
  AND NOT EXISTS (
        SELECT 1 FROM contrato c
        WHERE c.placa = e.placa
          AND c.inicio_vigencia <= date(e.data_hora_entrada)
          AND (c.fim_vigencia IS NULL OR c.fim_vigencia >= date(e.data_hora_entrada)))
ORDER BY e.id_estadia;

/* Resultado (21 linhas):
   id_estadia | placa   | data_hora_entrada   | data_hora_saida     | valor_hora_centavos | horas_cobradas | valor_devido_centavos
   -----------+---------+---------------------+---------------------+---------------------+----------------+----------------------
   4          | ZZZ0Z04 | 2024-03-05 11:00:00 | 2024-03-05 12:15:00 | 850                 | 2              | 1700
   5          | ZZZ0Z05 | 2024-03-05 12:00:00 | 2024-03-05 16:00:00 | 850                 | 4              | 3400
   6          | ZZZ0Z06 | 2024-03-05 13:00:00 | 2024-03-05 13:30:00 | 850                 | 1              | 850
   7          | ZZZ0Z07 | 2024-03-05 14:00:00 | 2024-03-05 17:00:00 | 850                 | 3              | 2550
   8          | ZZZ0Z08 | 2024-03-05 15:00:00 | 2024-03-05 16:50:00 | 850                 | 2              | 1700
   9          | ZZZ0Z09 | 2024-03-05 16:00:00 | 2024-03-05 18:05:00 | 850                 | 3              | 2550
   10         | ZZZ0Z10 | 2024-03-05 17:00:00 | 2024-03-05 21:00:00 | 850                 | 4              | 3400
   11         | ZZZ0Z11 | 2024-03-05 18:00:00 | 2024-03-05 19:20:00 | 850                 | 2              | 1700
   12         | ZZZ0Z12 | 2024-03-05 19:00:00 | 2024-03-05 19:40:00 | 850                 | 1              | 850
   16         | ZZZ0Z04 | 2024-08-10 11:00:00 | 2024-08-10 12:15:00 | 1000                | 2              | 2000
   17         | ZZZ0Z05 | 2024-08-10 12:00:00 | 2024-08-10 16:00:00 | 1000                | 4              | 4000
   18         | ZZZ0Z06 | 2024-08-10 13:00:00 | 2024-08-10 13:30:00 | 1000                | 1              | 1000
   19         | ZZZ0Z07 | 2024-08-10 14:00:00 | 2024-08-10 17:00:00 | 1000                | 3              | 3000
   20         | ZZZ0Z08 | 2024-08-10 15:00:00 | 2024-08-10 16:50:00 | 1000                | 2              | 2000
   21         | ZZZ0Z09 | 2024-08-10 16:00:00 | 2024-08-10 18:05:00 | 1000                | 3              | 3000
   22         | ZZZ0Z10 | 2024-08-10 17:00:00 | 2024-08-10 21:00:00 | 1000                | 4              | 4000
   23         | ZZZ0Z11 | 2024-08-10 18:00:00 | 2024-08-10 19:20:00 | 1000                | 2              | 2000
   24         | ZZZ0Z12 | 2024-08-10 19:00:00 | 2024-08-10 19:40:00 | 1000                | 1              | 1000
   25         | ZZZ0Z13 | 2026-11-07 07:15:00 | 2026-11-07 08:15:00 | 1250                | 1              | 1250
   26         | ZZZ0Z14 | 2026-11-07 08:15:00 | 2026-11-07 10:45:00 | 1250                | 3              | 3750
   27         | ZZZ0Z15 | 2026-11-07 09:15:00 | 2026-11-07 10:00:00 | 1250                | 1              | 1250
*/

-- ------------------------------------------------------------
-- CONSULTA 15 (Avançado | RN07)
-- Classificar cada estadia como rotativa ou de mensalista (veículo com contrato vigente na data da entrada).
-- ------------------------------------------------------------
SELECT e.id_estadia, e.placa, e.data_hora_entrada,
       CASE WHEN EXISTS (
              SELECT 1 FROM contrato c
              WHERE c.placa = e.placa
                AND c.inicio_vigencia <= date(e.data_hora_entrada)
                AND (c.fim_vigencia IS NULL OR c.fim_vigencia >= date(e.data_hora_entrada)))
            THEN 'MENSALISTA' ELSE 'ROTATIVA' END AS tipo_estadia
FROM estadia e
ORDER BY e.id_estadia;

/* Resultado (30 linhas):
   id_estadia | placa   | data_hora_entrada   | tipo_estadia
   -----------+---------+---------------------+-------------
   1          | ZZZ0Z01 | 2024-03-05 08:00:00 | MENSALISTA
   2          | ZZZ0Z02 | 2024-03-05 09:00:00 | MENSALISTA
   3          | ZZZ0Z03 | 2024-03-05 10:00:00 | MENSALISTA
   4          | ZZZ0Z04 | 2024-03-05 11:00:00 | ROTATIVA
   5          | ZZZ0Z05 | 2024-03-05 12:00:00 | ROTATIVA
   6          | ZZZ0Z06 | 2024-03-05 13:00:00 | ROTATIVA
   7          | ZZZ0Z07 | 2024-03-05 14:00:00 | ROTATIVA
   8          | ZZZ0Z08 | 2024-03-05 15:00:00 | ROTATIVA
   9          | ZZZ0Z09 | 2024-03-05 16:00:00 | ROTATIVA
   10         | ZZZ0Z10 | 2024-03-05 17:00:00 | ROTATIVA
   11         | ZZZ0Z11 | 2024-03-05 18:00:00 | ROTATIVA
   12         | ZZZ0Z12 | 2024-03-05 19:00:00 | ROTATIVA
   13         | ZZZ0Z01 | 2024-08-10 08:00:00 | MENSALISTA
   14         | ZZZ0Z02 | 2024-08-10 09:00:00 | MENSALISTA
   15         | ZZZ0Z03 | 2024-08-10 10:00:00 | MENSALISTA
   16         | ZZZ0Z04 | 2024-08-10 11:00:00 | ROTATIVA
   17         | ZZZ0Z05 | 2024-08-10 12:00:00 | ROTATIVA
   18         | ZZZ0Z06 | 2024-08-10 13:00:00 | ROTATIVA
   19         | ZZZ0Z07 | 2024-08-10 14:00:00 | ROTATIVA
   20         | ZZZ0Z08 | 2024-08-10 15:00:00 | ROTATIVA
   21         | ZZZ0Z09 | 2024-08-10 16:00:00 | ROTATIVA
   22         | ZZZ0Z10 | 2024-08-10 17:00:00 | ROTATIVA
   23         | ZZZ0Z11 | 2024-08-10 18:00:00 | ROTATIVA
   24         | ZZZ0Z12 | 2024-08-10 19:00:00 | ROTATIVA
   25         | ZZZ0Z13 | 2026-11-07 07:15:00 | ROTATIVA
   26         | ZZZ0Z14 | 2026-11-07 08:15:00 | ROTATIVA
   27         | ZZZ0Z15 | 2026-11-07 09:15:00 | ROTATIVA
   28         | ZZZ0Z01 | 2026-11-09 09:20:00 | MENSALISTA
   29         | ZZZ0Z04 | 2026-11-09 12:20:00 | ROTATIVA
   30         | ZZZ0Z05 | 2026-11-09 13:20:00 | ROTATIVA
*/

-- ------------------------------------------------------------
-- CONSULTA 16 (Avançado | RN05)
-- Auditoria: quais placas têm mais de uma estadia em aberto? (deve retornar vazio)
-- ------------------------------------------------------------
SELECT placa, COUNT(*) AS estadias_abertas
FROM estadia
WHERE data_hora_saida IS NULL
GROUP BY placa
HAVING COUNT(*) > 1;

/* Resultado (0 linhas):
   (vazio)
*/

-- ------------------------------------------------------------
-- CONSULTA 17 (Avançado | RN14)
-- Auditoria: quais contratos do mesmo veículo têm períodos sobrepostos? (deve retornar vazio)
-- ------------------------------------------------------------
-- Dois períodos se sobrepõem quando cada um começa antes (ou no dia) do fim do outro.
-- Fim NULL = contrato em aberto, tratado como '9999-12-31'.
SELECT c1.placa, c1.id_contrato AS contrato_a, c2.id_contrato AS contrato_b
FROM contrato c1
JOIN contrato c2
  ON c2.placa = c1.placa
 AND c2.id_contrato > c1.id_contrato
WHERE c1.inicio_vigencia <= COALESCE(c2.fim_vigencia, '9999-12-31')
  AND c2.inicio_vigencia <= COALESCE(c1.fim_vigencia, '9999-12-31');

/* Resultado (0 linhas):
   (vazio)
*/
