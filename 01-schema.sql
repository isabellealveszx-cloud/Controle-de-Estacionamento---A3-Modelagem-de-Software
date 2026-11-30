-- ============================================================
-- 01-schema.sql : criação das tabelas do grupo (modelo físico)
-- Projeto A3 - Controle de Estacionamento - SQLite
-- Rodar DEPOIS do 00-base-fornecida.sql, em um banco novo.
-- Convenções:
--   * valores monetários em centavos (INTEGER);
--   * datas em TEXT ISO: 'AAAA-MM-DD' e 'AAAA-MM-DD HH:MM:SS';
--   * fim de vigência da TARIFA é exclusivo (a próxima começa nele);
--   * fim de vigência do CONTRATO é inclusivo (último dia coberto).
-- Tabelas criadas na ordem das dependências.
-- ============================================================

PRAGMA foreign_keys = ON;


-- ------------------------------------------------------------
-- Cadastros sem dependências
-- ------------------------------------------------------------
CREATE TABLE estacionamento (
    id_estacionamento INTEGER PRIMARY KEY CHECK(id_estacionamento = 1),
    nome TEXT NOT NULL,
    logradouro TEXT NOT NULL,
    numero TEXT NOT NULL,
    bairro TEXT NOT NULL,
    cidade TEXT NOT NULL,
    uf TEXT NOT NULL CHECK(length(uf) = 2),
    cep TEXT NOT NULL,
    capacidade INTEGER NOT NULL CHECK(capacidade > 0)
);

CREATE TABLE funcionario (
    id_funcionario INTEGER PRIMARY KEY,
    matricula TEXT NOT NULL UNIQUE,
    nome TEXT NOT NULL
);

CREATE TABLE cliente (
    id_cliente INTEGER PRIMARY KEY,
    nome TEXT NOT NULL,
    contato TEXT
);

CREATE TABLE loja_conveniada (
    id_loja INTEGER PRIMARY KEY,
    nome TEXT NOT NULL UNIQUE
);

CREATE TABLE tarifa (
    id_tarifa INTEGER PRIMARY KEY,
    inicio_vigencia TEXT NOT NULL UNIQUE,   -- inclusivo: YYYY-MM-DD
    fim_vigencia TEXT,                      -- exclusivo; NULL = sem fim
    valor_hora_centavos INTEGER NOT NULL CHECK(valor_hora_centavos > 0),
    CHECK (fim_vigencia IS NULL OR fim_vigencia > inicio_vigencia)
);


-- ------------------------------------------------------------
-- Veículos, contratos e mensalidades (mensalidade = entidade fraca)
-- ------------------------------------------------------------
CREATE TABLE veiculo (
    placa TEXT PRIMARY KEY CHECK(length(placa) = 7 AND placa = upper(placa)),
    cod_modelo INTEGER NOT NULL,
    id_cliente INTEGER,
    FOREIGN KEY (cod_modelo) REFERENCES modelo(cod_modelo),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

CREATE TABLE contrato (
    id_contrato INTEGER PRIMARY KEY,
    id_cliente INTEGER NOT NULL,
    placa TEXT NOT NULL,
    inicio_vigencia TEXT NOT NULL,          -- inclusivo
    fim_vigencia TEXT,                      -- inclusivo; NULL = aberto
    valor_mensal_centavos INTEGER NOT NULL CHECK(valor_mensal_centavos > 0),
    CHECK (fim_vigencia IS NULL OR fim_vigencia >= inicio_vigencia),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    FOREIGN KEY (placa) REFERENCES veiculo(placa)
);

CREATE TABLE mensalidade (
    id_contrato INTEGER NOT NULL,
    competencia TEXT NOT NULL,             -- YYYY-MM
    data_vencimento TEXT NOT NULL,
    data_pagamento TEXT,
    PRIMARY KEY (id_contrato, competencia),
    CHECK (length(competencia) = 7 AND substr(competencia,5,1)='-'
        AND CAST(substr(competencia,6,2) AS INTEGER) BETWEEN 1 AND 12),
    FOREIGN KEY (id_contrato) REFERENCES contrato(id_contrato)
);


-- ------------------------------------------------------------
-- Movimentação, cobrança e ocorrências
-- ------------------------------------------------------------
CREATE TABLE estadia (
    id_estadia INTEGER PRIMARY KEY,
    id_estacionamento INTEGER NOT NULL DEFAULT 1 CHECK(id_estacionamento = 1),
    placa TEXT NOT NULL,
    id_funcionario_entrada INTEGER NOT NULL,
    data_hora_entrada TEXT NOT NULL,      -- YYYY-MM-DD HH:MM:SS
    data_hora_saida TEXT,
    id_loja INTEGER,
    CHECK (data_hora_saida IS NULL OR data_hora_saida > data_hora_entrada),
    FOREIGN KEY (id_estacionamento) REFERENCES estacionamento(id_estacionamento),
    FOREIGN KEY (placa) REFERENCES veiculo(placa),
    FOREIGN KEY (id_funcionario_entrada) REFERENCES funcionario(id_funcionario),
    FOREIGN KEY (id_loja) REFERENCES loja_conveniada(id_loja)
);

CREATE TABLE pagamento (
    id_pagamento INTEGER PRIMARY KEY,
    id_estadia INTEGER NOT NULL UNIQUE,
    id_funcionario INTEGER NOT NULL,
    data_hora_pagamento TEXT NOT NULL,
    forma TEXT NOT NULL CHECK(forma IN ('DINHEIRO','DEBITO','CREDITO','PIX')),
    valor_centavos INTEGER NOT NULL CHECK(valor_centavos > 0),
    FOREIGN KEY (id_estadia) REFERENCES estadia(id_estadia),
    FOREIGN KEY (id_funcionario) REFERENCES funcionario(id_funcionario)
);

CREATE TABLE ocorrencia (
    id_ocorrencia INTEGER PRIMARY KEY,
    id_estadia INTEGER NOT NULL,
    id_funcionario INTEGER NOT NULL,
    data_hora TEXT NOT NULL,
    tipo TEXT NOT NULL,
    descricao TEXT NOT NULL CHECK(length(trim(descricao)) > 0),
    FOREIGN KEY (id_estadia) REFERENCES estadia(id_estadia),
    FOREIGN KEY (id_funcionario) REFERENCES funcionario(id_funcionario)
);


-- ------------------------------------------------------------
-- Índices (apoio às consultas)
-- ------------------------------------------------------------
CREATE INDEX idx_tarifa_periodo ON tarifa(inicio_vigencia, fim_vigencia);
CREATE INDEX idx_contrato_placa_periodo ON contrato(placa, inicio_vigencia, fim_vigencia);
CREATE INDEX idx_mensalidade_pendentes ON mensalidade(data_pagamento, data_vencimento);
CREATE INDEX idx_estadia_placa ON estadia(placa, data_hora_entrada);
CREATE INDEX idx_estadia_abertas ON estadia(id_estacionamento, data_hora_saida);
CREATE INDEX idx_ocorrencia_tipo ON ocorrencia(tipo);
