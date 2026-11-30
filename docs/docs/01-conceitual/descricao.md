# Modelo Conceitual

Arquivo do projeto: [`DER_conceitual.drawio`](DER_conceitual.drawio), editável no diagrams.net (draw.io).
Imagem: [`DER_conceitual.png`](DER_conceitual.png).

O DER está em **notação Chen**: retângulo = entidade, losango = relacionamento, elipse = atributo.
O arquivo tem três abas:

1. **DER completo (Chen)**: todas as entidades, atributos, relacionamentos e cardinalidades.
2. **Mapa de relacionamentos**: visão resumida dos vínculos, agrupada por área.
3. **Atributos por entidade**: dicionário visual dos atributos.

## Legenda de cardinalidade

Cada lado do relacionamento mostra o par **(mínimo, máximo)**: quantas vezes uma ocorrência da
entidade daquele lado participa do relacionamento.

| Notação | Leitura |
|---|---|
| (0,1) | opcional, no máximo uma |
| (1,1) | obrigatória, exatamente uma |
| (0,N) | opcional, zero ou várias |
| (1,N) | obrigatória, uma ou várias |

Outras convenções: identificador **sublinhado**; atributo **derivado** com contorno tracejado;
**entidade fraca** e seu relacionamento identificador com contorno duplo; identificador parcial tracejado.

## Entidades

| Entidade | Identificador | Atributos principais |
|---|---|---|
| Marca (base fornecida) | cod marca | nome |
| Modelo (base fornecida) | cod modelo | nome, carroceria |
| Veículo | placa | — |
| Cliente | id cliente | nome, contato |
| Estacionamento | id estacionamento | nome, endereço (composto), capacidade, vagas livres (derivado) |
| Funcionário | id funcionário | matrícula, nome |
| Loja conveniada | id loja | nome |
| Tarifa | id tarifa | início vigência, fim vigência (opcional), valor hora |
| Estadia | id estadia | data/hora entrada, data/hora saída (opcional) |
| Pagamento | id pagamento | data/hora, forma, valor |
| Ocorrência | id ocorrência | data/hora, tipo, descrição |
| Contrato | id contrato | início vigência, fim vigência (opcional), valor mensal |
| Mensalidade (fraca) | contrato + competência (parcial) | vencimento, data de pagamento (opcional) |

## Relacionamentos

| Relacionamento | Cardinalidade | Regra |
|---|---|---|
| Marca **possui** Modelo | Marca (0,N) — Modelo (1,1) | base fornecida |
| Modelo **classifica** Veículo | Modelo (0,N) — Veículo (1,1) | RN01 |
| Cliente **associa** Veículo | Cliente (0,N) — Veículo (0,1) | RN02 |
| Estacionamento **recebe** Estadia | Estacionamento (0,N) — Estadia (1,1) | RN03, RN04 |
| Veículo **realiza** Estadia | Veículo (0,N) — Estadia (1,1) | RN06 |
| Funcionário **registra entrada** de Estadia | Funcionário (0,N) — Estadia (1,1) | RN06 |
| Estadia **vincula loja** Loja conveniada | Estadia (0,1) — Loja (0,N) | RN11 |
| Estadia **gera pagamento** Pagamento | Estadia (0,1) — Pagamento (1,1) | RN10 |
| Funcionário **recebe** Pagamento | Funcionário (0,N) — Pagamento (1,1) | RN10 |
| Estadia **possui ocorrência** Ocorrência | Estadia (0,N) — Ocorrência (1,1) | RN15 |
| Funcionário **registra** Ocorrência | Funcionário (0,N) — Ocorrência (1,1) | RN15 |
| Cliente **é titular** de Contrato | Cliente (0,N) — Contrato (1,1) | RN12 |
| Contrato **inclui veículo** Veículo | Veículo (0,N) — Contrato (1,1) | RN12 |
| Contrato **possui** Mensalidade (identificador) | Contrato (0,N) — Mensalidade (1,1) | RN13 |
| Estadia — **tarifa aplicável*** Tarifa | Tarifa (0,N) — Estadia (0,1) | RN08, RN09 |

\* **Tarifa aplicável** é um relacionamento conceitual que não vira chave estrangeira: a tarifa de
uma estadia é encontrada pela data de entrada (a que estava vigente naquele dia), e só se aplica
a estadias rotativas. Ver `docs/decisoes.md`.

**Vagas livres** é atributo derivado: capacidade − estadias sem saída (RN04).
