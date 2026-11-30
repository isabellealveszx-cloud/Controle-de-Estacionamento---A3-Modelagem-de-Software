# Controle de Estacionamento — Projeto A3

**UC Modelagem de Software — 2026/2 — Butantã**
Prof. Marcelo Amorim

Banco de dados em **SQLite** para um sistema de controle de estacionamento. Ele registra veículos
(identificados pela placa e ligados à base fornecida de marcas e modelos), clientes, entradas e saídas
(estadias), tarifas por hora com histórico de vigência, pagamentos das estadias rotativas, contratos e
mensalidades de mensalistas, lojas conveniadas e ocorrências. O projeto é só o banco de dados: não há
interface nem programa.

## Integrantes

| Nome completo | RA |
|---|---|
| Isabelle Alves Rodrigues | 823160535 |
| Edgleyson Kauan Leles da Silva | 82429903 |
| Erick Neves Pinto | 8261104634 |
| Giulia Braga Mantovani | 825157315 |
| Endel Dias de Deus | 823125598 |

## Estrutura do repositório

```
README.md
LICENSE
docs/
  01-conceitual/   DER_conceitual.drawio, DER_conceitual.png, descricao.md
  02-logico/       modelo_logico.dot, modelo_logico.png, esquema_relacional.md (esquema + 3FN)
  03-fisico/       decisoes_fisicas.md (tipos, restrições e índices)
  decisoes.md      decisões tomadas onde as regras eram omissas
sql/
  00-base-fornecida.sql   marcas e modelos (fornecido pelo professor, sem alterações)
  01-schema.sql           criação das 11 tabelas do grupo e dos índices
  02-dados.sql            dados de teste (fictícios)
  03-consultas.sql        as 17 consultas obrigatórias, com os resultados em comentário
```

## Como reproduzir o banco

Os scripts devem ser executados **nesta ordem**, em um **banco novo e vazio**:

1. `sql/00-base-fornecida.sql`
2. `sql/01-schema.sql`
3. `sql/02-dados.sql`
4. `sql/03-consultas.sql`

### No DB Browser for SQLite

1. Clone o repositório: `git clone https://github.com/isabellealveszx-cloud/Controle-de-Estacionamento---A3-Modelagem-de-Software.git`
2. Abra o DB Browser e clique em **Novo Banco de Dados**. Salve, por exemplo, como `estacionamento.db`
   e feche a janela de criação de tabela que aparece (clique em **Cancelar**).
3. Vá na aba **Executar SQL**.
4. Para cada script, na ordem acima: clique em **Abrir arquivo SQL** (ícone de pasta), selecione o
   arquivo e clique em **Executar tudo** (▶ ou `Ctrl+Enter`).
5. Depois do `02-dados.sql`, clique em **Escrever modificações** (`Ctrl+S`) para gravar.
6. Abra o `03-consultas.sql` e execute cada consulta separadamente (selecione o trecho e use
   `Ctrl+Enter`) para ver o resultado. O resultado esperado está em comentário logo abaixo de cada uma.

> Se precisar refazer, crie um **banco novo**. Rodar os scripts duas vezes no mesmo arquivo gera erro de
> tabela/registro duplicado.

### Pela linha de comando (opcional)

```bash
sqlite3 estacionamento.db < sql/00-base-fornecida.sql
sqlite3 estacionamento.db < sql/01-schema.sql
sqlite3 estacionamento.db < sql/02-dados.sql
sqlite3 -header -column estacionamento.db < sql/03-consultas.sql
```

## Diagramas

- **Conceitual (DER, notação Chen):** [`docs/01-conceitual/DER_conceitual.png`](docs/01-conceitual/DER_conceitual.png) —
  arquivo editável [`DER_conceitual.drawio`](docs/01-conceitual/DER_conceitual.drawio) — descrição e legenda em
  [`descricao.md`](docs/01-conceitual/descricao.md)
- **Lógico:** [`docs/02-logico/modelo_logico.png`](docs/02-logico/modelo_logico.png) — esquema relacional,
  tradução e 3FN em [`esquema_relacional.md`](docs/02-logico/esquema_relacional.md)
- **Físico:** [`sql/01-schema.sql`](sql/01-schema.sql) — decisões em [`docs/03-fisico/decisoes_fisicas.md`](docs/03-fisico/decisoes_fisicas.md)

![Modelo lógico](docs/02-logico/modelo_logico.png)

## Resumo do modelo

- **13 tabelas** (2 fornecidas + 11 do grupo) e **14 chaves estrangeiras**.
- Valores em **centavos** (`INTEGER`) e datas em texto ISO.
- Tarifa aplicada pela **data de entrada**; estadia de mensalista é a que tem contrato vigente na data da entrada.
- Vagas livres e tipo de estadia são **calculados**, não armazenados.
- As decisões estão em [`docs/decisoes.md`](docs/decisoes.md).

## Dados de teste

| Entidade | Quantidade | Detalhamento |
|---|---:|---|
| Estacionamentos | 1 | 80 vagas |
| Funcionários | 3 | 3 funcionários cadastrados |
| Clientes | 5 | 5 clientes cadastrados |
| Veículos | 15 | 15 modelos de 7 marcas, sendo 3 sem cliente vinculado |
| Tarifas | 3 | 3 tarifas cadastradas, sendo 1 vigente em 05/03/2024 |
| Contratos | 3 | 1 contrato encerrado |
| Mensalidades | 6 | 3 pagas e 3 pendentes |
| Lojas | 3 | 1 loja sem estadia vinculada |
| Estadias | 30 | 4 dias, 3 em aberto, 7 de mensalistas, 18 com fração de hora e 12 com loja vinculada |
| Pagamentos | 21 | Distribuídos entre as 4 formas de pagamento |
| Ocorrências | 5 | Distribuídas em 2 tipos |

1 estacionamento (80 vagas), 3 funcionários, 5 clientes, 15 veículos (15 modelos de 7 marcas; 3 sem cliente),
3 tarifas (uma vigente em 05/03/2024), 3 contratos (1 encerrado), 6 mensalidades (3 pagas, 3 pendentes),
3 lojas (1 sem estadia), 30 estadias (4 dias, 3 em aberto, 7 de mensalistas, 18 com fração de hora,
12 com loja), 21 pagamentos (nas 4 formas) e 5 ocorrências (2 tipos). Todos os dados são fictícios.

## Ferramentas

- **SQLite** e **DB Browser for SQLite** — criação, carga e consultas
- **diagrams.net (draw.io)** — modelo conceitual
- **Graphviz** — diagrama do modelo lógico
- **GitHub** — versionamento e entrega

## Licença

Código SQL e documentação sob a licença **MIT** (ver [`LICENSE`](LICENSE)).
Os dados de teste são fictícios e podem ser usados livremente, sob a mesma licença.
A base `00-base-fornecida.sql` é material da disciplina, fornecido pelo professor.
