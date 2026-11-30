.# Modelo Físico (SQLite)

Script: [`sql/01-schema.sql`](../../sql/01-schema.sql). Ele começa com `PRAGMA foreign_keys = ON;`
e cria as tabelas na ordem das dependências (cadastros → veículo → contrato → mensalidade →
estadia → pagamento → ocorrência).

## Tipos de dados

| Dado | Tipo | Motivo |
|---|---|---|
| Identificadores | `INTEGER PRIMARY KEY` | apelido do rowid no SQLite, rápido e autoincrementável |
| Placa | `TEXT PRIMARY KEY` | identificador natural do veículo (RN01) |
| Valores em dinheiro | `INTEGER` em centavos | evita erro de arredondamento de `REAL` (ex.: 0,1 + 0,2) |
| Datas | `TEXT` `'AAAA-MM-DD'` | padrão ISO, compara corretamente como texto e funciona com `date()` |
| Data e hora | `TEXT` `'AAAA-MM-DD HH:MM:SS'` | funciona com `strftime()` e `julianday()` para calcular permanência |
| Competência | `TEXT` `'AAAA-MM'` | ordena e compara como texto |

## Restrições

**PRIMARY KEY** em todas as 13 tabelas (composta em `mensalidade`) e **FOREIGN KEY** em todos os 14 relacionamentos.

**NOT NULL** em tudo o que as regras tornam obrigatório. Ficam opcionais (aceitam NULL):
`veiculo.id_cliente` (RN02), `estadia.data_hora_saida` (RN06), `estadia.id_loja` (RN11),
`mensalidade.data_pagamento` (RN13: NULL = pendente), `contrato.fim_vigencia` e `tarifa.fim_vigencia`
(vigência em aberto) e `cliente.contato`.

**CHECK** com sentido de negócio:

| Tabela | Regra |
|---|---|
| pagamento | `forma IN ('DINHEIRO','DEBITO','CREDITO','PIX')` (RN10) e `valor_centavos > 0` |
| estadia | `data_hora_saida > data_hora_entrada`; `id_estacionamento = 1` |
| tarifa | `valor_hora_centavos > 0`; `fim_vigencia > inicio_vigencia` |
| contrato | `valor_mensal_centavos > 0`; `fim_vigencia >= inicio_vigencia` |
| estacionamento | `capacidade > 0`; `id_estacionamento = 1`; `length(uf) = 2` |
| mensalidade | competência no formato `AAAA-MM` com mês entre 01 e 12 |
| veiculo | placa com 7 caracteres, em maiúsculas |
| ocorrencia | descrição não vazia |

**UNIQUE**: `funcionario.matricula`, `loja_conveniada.nome`, `tarifa.inicio_vigencia` (duas tarifas
não começam no mesmo dia) e `pagamento.id_estadia` (um único pagamento por estadia, RN10).

**DEFAULT**: `estadia.id_estacionamento DEFAULT 1` (o sistema controla uma única unidade).

## Regras verificadas por consulta (não bloqueadas pelo banco)

Como pede o enunciado, RN05 (uma estadia aberta por veículo) e RN14 (contratos sem sobreposição)
não são bloqueadas por restrição: são verificadas pelas consultas de auditoria 16 e 17, que retornam
vazio com os dados de teste. O mesmo vale para RN07/RN08 (estadia de mensalista sem pagamento e valor
pago igual ao devido), conferidos pela consulta 14.

## Índices

| Índice | Uso |
|---|---|
| `idx_estadia_abertas (id_estacionamento, data_hora_saida)` | veículos dentro e vagas livres (consultas 1, 13, 16) |
| `idx_estadia_placa (placa, data_hora_entrada)` | estadias por veículo (consultas 9, 15) |
| `idx_contrato_placa_periodo (placa, inicio_vigencia, fim_vigencia)` | contrato vigente na entrada e sobreposição (14, 15, 17) |
| `idx_tarifa_periodo (inicio_vigencia, fim_vigencia)` | tarifa vigente em uma data (4, 14) |
| `idx_mensalidade_pendentes (data_pagamento, data_vencimento)` | mensalidades pendentes (3) |
| `idx_ocorrencia_tipo (tipo)` | ocorrências por tipo (7) |
