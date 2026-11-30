# Modelo Lógico

Diagrama: [`modelo_logico.png`](modelo_logico.png) — arquivo do projeto: [`modelo_logico.dot`](modelo_logico.dot)
(Graphviz; para regerar a imagem: `dot -Tpng modelo_logico.dot -o modelo_logico.png`).

São **13 tabelas** e **14 chaves estrangeiras**. Notação: <u>sublinhado</u> = chave primária;
`→ tabela` = chave estrangeira.

## Esquema relacional

```
marca           (cod_marca, nome)                                          -- base fornecida
modelo          (cod_modelo, nome, carroceria, cod_marca → marca)          -- base fornecida

estacionamento  (id_estacionamento, nome, logradouro, numero, bairro, cidade, uf, cep, capacidade)
funcionario     (id_funcionario, matricula, nome)
cliente         (id_cliente, nome, contato)
loja_conveniada (id_loja, nome)
tarifa          (id_tarifa, inicio_vigencia, fim_vigencia, valor_hora_centavos)

veiculo         (placa, cod_modelo → modelo, id_cliente → cliente [opcional])
contrato        (id_contrato, id_cliente → cliente, placa → veiculo,
                 inicio_vigencia, fim_vigencia, valor_mensal_centavos)
mensalidade     (id_contrato → contrato, competencia, data_vencimento, data_pagamento)
                 PK composta (id_contrato, competencia)

estadia         (id_estadia, id_estacionamento → estacionamento, placa → veiculo,
                 id_funcionario_entrada → funcionario, data_hora_entrada,
                 data_hora_saida, id_loja → loja_conveniada [opcional])
pagamento       (id_pagamento, id_estadia → estadia [única], id_funcionario → funcionario,
                 data_hora_pagamento, forma, valor_centavos)
ocorrencia      (id_ocorrencia, id_estadia → estadia, id_funcionario → funcionario,
                 data_hora, tipo, descricao)
```

## Tradução do conceitual para o lógico

| No conceitual | No lógico | Por quê |
|---|---|---|
| Marca possui Modelo (1:N) | `modelo.cod_marca → marca` | FK no lado N |
| Modelo classifica Veículo (1:N) | `veiculo.cod_modelo → modelo` | FK no lado N |
| Cliente associa Veículo (1:N, opcional) | `veiculo.id_cliente → cliente`, aceita NULL | mínimo 0 no lado do veículo (RN02) |
| Estacionamento recebe Estadia (1:N) | `estadia.id_estacionamento → estacionamento` | FK no lado N |
| Veículo realiza Estadia (1:N) | `estadia.placa → veiculo` | FK no lado N |
| Funcionário registra entrada (1:N) | `estadia.id_funcionario_entrada → funcionario` | FK no lado N |
| Estadia vincula Loja (N:1, opcional) | `estadia.id_loja → loja_conveniada`, aceita NULL | no máximo uma loja por estadia (RN11) |
| Estadia gera Pagamento (1:1, opcional) | `pagamento.id_estadia → estadia` com **UNIQUE** | um único pagamento por estadia (RN10); FK fica no lado obrigatório |
| Funcionário recebe Pagamento (1:N) | `pagamento.id_funcionario → funcionario` | FK no lado N |
| Estadia possui Ocorrência (1:N) | `ocorrencia.id_estadia → estadia` | FK no lado N |
| Funcionário registra Ocorrência (1:N) | `ocorrencia.id_funcionario → funcionario` | FK no lado N |
| Cliente titular de Contrato (1:N) | `contrato.id_cliente → cliente` | FK no lado N |
| Contrato inclui Veículo (N:1) | `contrato.placa → veiculo` | um único veículo por contrato (RN12) |
| Mensalidade (entidade fraca) | PK composta `(id_contrato, competencia)` | identificada pelo dono + identificador parcial |
| Endereço (atributo composto) | colunas `logradouro, numero, bairro, cidade, uf, cep` | o lógico só aceita valores simples |
| Vagas livres (atributo derivado) | **não é coluna**; calculado por consulta (consulta 13) | evita redundância e inconsistência |
| Estadia — tarifa aplicável | **não é FK**; tarifa encontrada pela data de entrada | ver justificativa abaixo |

Não há relacionamento N:N no modelo, por isso não há tabela associativa.

**Tarifa sem FK na estadia:** a regra diz que vale a tarifa vigente **na data da entrada** (RN08, RN09).
Como a tarifa é totalmente determinada pela data, guardar `id_tarifa` na estadia seria uma informação
derivada, que poderia ficar inconsistente com a data. Além disso, estadias de mensalista não têm
tarifa (RN07). A consulta 14 faz a junção pela data.

## Normalização (até a 3FN)

**1FN** — todos os atributos são atômicos e não há grupos repetidos: o endereço composto virou colunas,
a competência é um único valor `AAAA-MM` e não existem atributos multivalorados.

**2FN** — as tabelas com chave simples já estão em 2FN. A única chave composta é a de `mensalidade`
`(id_contrato, competencia)`, e todos os seus atributos (`data_vencimento`, `data_pagamento`) dependem da
chave inteira: cada competência de cada contrato tem o seu vencimento e o seu pagamento. Nenhum atributo
depende só do contrato (o valor mensal, que depende só do contrato, fica em `contrato`).

**3FN** — não há dependências transitivas:
- `veiculo` guarda só `cod_modelo`; a marca é obtida via `modelo → marca` (não há coluna de marca no veículo).
- `estadia` não guarda nome do cliente, modelo, tarifa nem valor: tudo isso é obtido pelas FKs ou calculado.
- `pagamento` guarda o valor efetivamente pago, que é um fato do pagamento (o valor recebido),
  não uma cópia de outra tabela.
- `contrato` guarda `id_cliente` e `placa`. O titular do contrato não é derivado do dono do veículo, porque
  um veículo pode mudar de dono ao longo do tempo e o contrato precisa registrar quem foi o titular
  naquela vigência (RN12).
- Tipo de estadia (rotativa/mensalista) e vagas livres não são armazenados, porque são deriváveis.
