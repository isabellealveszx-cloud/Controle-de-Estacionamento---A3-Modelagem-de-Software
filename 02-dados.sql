-- ============================================================
-- 02-dados.sql : dados de teste (todos fictícios)
-- Projeto A3 - Controle de Estacionamento
-- Rodar DEPOIS do 01-schema.sql, com as chaves estrangeiras ativas.
-- Valores monetários em centavos (850 = R$ 8,50).
-- ============================================================

PRAGMA foreign_keys = ON;

-- ESTACIONAMENTO (1 registro, capacidade de 80 veículos)
INSERT INTO estacionamento (id_estacionamento, nome, logradouro, numero, bairro, cidade, uf, cep, capacidade) VALUES
(1, 'Estacionamento Exemplo', 'Rua Ficticia', '100', 'Bairro Exemplo', 'Sao Paulo', 'SP', '00000-000', 80);

-- FUNCIONÁRIOS (3)
INSERT INTO funcionario (id_funcionario, matricula, nome) VALUES
(1, 'FUNC001', 'Funcionario Exemplo 01'),
(2, 'FUNC002', 'Funcionario Exemplo 02'),
(3, 'FUNC003', 'Funcionario Exemplo 03');

-- CLIENTES (5)
INSERT INTO cliente (id_cliente, nome, contato) VALUES
(1, 'Cliente Exemplo 01', 'contato-ficticio-1'),
(2, 'Cliente Exemplo 02', 'contato-ficticio-2'),
(3, 'Cliente Exemplo 03', 'contato-ficticio-3'),
(4, 'Cliente Exemplo 04', 'contato-ficticio-4'),
(5, 'Cliente Exemplo 05', 'contato-ficticio-5');

-- LOJAS CONVENIADAS (3; a "Loja Exemplo 03" não tem estadia vinculada)
INSERT INTO loja_conveniada (id_loja, nome) VALUES
(1, 'Loja Exemplo 01'),
(2, 'Loja Exemplo 02'),
(3, 'Loja Exemplo 03');

-- TARIFAS em centavos/hora (fim exclusivo; a tarifa 1 vale em 05/03/2024)
INSERT INTO tarifa (id_tarifa, inicio_vigencia, fim_vigencia, valor_hora_centavos) VALUES
(1, '2024-01-01', '2024-07-01', 850),
(2, '2024-07-01', '2026-01-01', 1000),
(3, '2026-01-01', NULL, 1250);

-- VEÍCULOS (15, de 15 modelos e 7 marcas; 3 sem cliente associado)
INSERT INTO veiculo (placa, cod_modelo, id_cliente) VALUES
('ZZZ0Z01', 1, 1),
('ZZZ0Z02', 7, 2),
('ZZZ0Z03', 15, 3),
('ZZZ0Z04', 22, 4),
('ZZZ0Z05', 33, 5),
('ZZZ0Z06', 44, 1),
('ZZZ0Z07', 53, 2),
('ZZZ0Z08', 9, 3),
('ZZZ0Z09', 18, 4),
('ZZZ0Z10', 35, 5),
('ZZZ0Z11', 24, 1),
('ZZZ0Z12', 54, 2),
('ZZZ0Z13', 2, NULL),
('ZZZ0Z14', 8, NULL),
('ZZZ0Z15', 16, NULL);

-- CONTRATOS (3, de clientes diferentes; fim inclusivo; o contrato 2 já foi encerrado)
INSERT INTO contrato (id_contrato, id_cliente, placa, inicio_vigencia, fim_vigencia, valor_mensal_centavos) VALUES
(1, 1, 'ZZZ0Z01', '2024-01-01', NULL, 18000),
(2, 2, 'ZZZ0Z02', '2024-02-01', '2024-12-31', 20000),
(3, 3, 'ZZZ0Z03', '2024-03-01', NULL, 21000);

-- MENSALIDADES (6: 3 pagas e 3 pendentes)
INSERT INTO mensalidade (id_contrato, competencia, data_vencimento, data_pagamento) VALUES
(1, '2024-03', '2024-03-10', '2024-03-08'),
(1, '2024-04', '2024-04-10', NULL),
(2, '2024-03', '2024-03-10', '2024-03-09'),
(2, '2024-08', '2024-08-10', NULL),
(3, '2024-03', '2024-03-12', '2024-03-11'),
(3, '2026-11', '2026-11-12', NULL);

-- ESTADIAS (30, em 4 dias; 3 em aberto; 7 de mensalistas; 18 com fração de hora; 12 com loja)
INSERT INTO estadia (id_estadia, id_estacionamento, placa, id_funcionario_entrada, data_hora_entrada, data_hora_saida, id_loja) VALUES
(1, 1, 'ZZZ0Z01', 1, '2024-03-05 08:00:00', '2024-03-05 09:00:00', 2),
(2, 1, 'ZZZ0Z02', 2, '2024-03-05 09:00:00', '2024-03-05 11:30:00', 1),
(3, 1, 'ZZZ0Z03', 3, '2024-03-05 10:00:00', '2024-03-05 10:45:00', NULL),
(4, 1, 'ZZZ0Z04', 1, '2024-03-05 11:00:00', '2024-03-05 12:15:00', NULL),
(5, 1, 'ZZZ0Z05', 2, '2024-03-05 12:00:00', '2024-03-05 16:00:00', 2),
(6, 1, 'ZZZ0Z06', 3, '2024-03-05 13:00:00', '2024-03-05 13:30:00', 1),
(7, 1, 'ZZZ0Z07', 1, '2024-03-05 14:00:00', '2024-03-05 17:00:00', NULL),
(8, 1, 'ZZZ0Z08', 2, '2024-03-05 15:00:00', '2024-03-05 16:50:00', NULL),
(9, 1, 'ZZZ0Z09', 3, '2024-03-05 16:00:00', '2024-03-05 18:05:00', 2),
(10, 1, 'ZZZ0Z10', 1, '2024-03-05 17:00:00', '2024-03-05 21:00:00', 1),
(11, 1, 'ZZZ0Z11', 2, '2024-03-05 18:00:00', '2024-03-05 19:20:00', NULL),
(12, 1, 'ZZZ0Z12', 3, '2024-03-05 19:00:00', '2024-03-05 19:40:00', NULL),
(13, 1, 'ZZZ0Z01', 1, '2024-08-10 08:00:00', '2024-08-10 09:00:00', 2),
(14, 1, 'ZZZ0Z02', 2, '2024-08-10 09:00:00', '2024-08-10 11:30:00', 1),
(15, 1, 'ZZZ0Z03', 3, '2024-08-10 10:00:00', '2024-08-10 10:45:00', NULL),
(16, 1, 'ZZZ0Z04', 1, '2024-08-10 11:00:00', '2024-08-10 12:15:00', NULL),
(17, 1, 'ZZZ0Z05', 2, '2024-08-10 12:00:00', '2024-08-10 16:00:00', 2),
(18, 1, 'ZZZ0Z06', 3, '2024-08-10 13:00:00', '2024-08-10 13:30:00', 1),
(19, 1, 'ZZZ0Z07', 1, '2024-08-10 14:00:00', '2024-08-10 17:00:00', NULL),
(20, 1, 'ZZZ0Z08', 2, '2024-08-10 15:00:00', '2024-08-10 16:50:00', NULL),
(21, 1, 'ZZZ0Z09', 3, '2024-08-10 16:00:00', '2024-08-10 18:05:00', 2),
(22, 1, 'ZZZ0Z10', 1, '2024-08-10 17:00:00', '2024-08-10 21:00:00', 1),
(23, 1, 'ZZZ0Z11', 2, '2024-08-10 18:00:00', '2024-08-10 19:20:00', NULL),
(24, 1, 'ZZZ0Z12', 3, '2024-08-10 19:00:00', '2024-08-10 19:40:00', NULL),
(25, 1, 'ZZZ0Z13', 1, '2026-11-07 07:15:00', '2026-11-07 08:15:00', NULL),
(26, 1, 'ZZZ0Z14', 2, '2026-11-07 08:15:00', '2026-11-07 10:45:00', NULL),
(27, 1, 'ZZZ0Z15', 3, '2026-11-07 09:15:00', '2026-11-07 10:00:00', NULL),
(28, 1, 'ZZZ0Z01', 1, '2026-11-09 09:20:00', NULL, NULL),
(29, 1, 'ZZZ0Z04', 2, '2026-11-09 12:20:00', NULL, NULL),
(30, 1, 'ZZZ0Z05', 3, '2026-11-09 13:20:00', NULL, NULL);

-- PAGAMENTOS (21: um por estadia rotativa encerrada, nas 4 formas; valor em centavos)
INSERT INTO pagamento (id_pagamento, id_estadia, id_funcionario, data_hora_pagamento, forma, valor_centavos) VALUES
(1, 4, 2, '2024-03-05 12:18:00', 'PIX', 1700),
(2, 5, 3, '2024-03-05 16:03:00', 'DINHEIRO', 3400),
(3, 6, 1, '2024-03-05 13:33:00', 'DEBITO', 850),
(4, 7, 2, '2024-03-05 17:03:00', 'CREDITO', 2550),
(5, 8, 3, '2024-03-05 16:53:00', 'PIX', 1700),
(6, 9, 1, '2024-03-05 18:08:00', 'DINHEIRO', 2550),
(7, 10, 2, '2024-03-05 21:03:00', 'DEBITO', 3400),
(8, 11, 3, '2024-03-05 19:23:00', 'CREDITO', 1700),
(9, 12, 1, '2024-03-05 19:43:00', 'PIX', 850),
(10, 16, 2, '2024-08-10 12:18:00', 'DINHEIRO', 2000),
(11, 17, 3, '2024-08-10 16:03:00', 'DEBITO', 4000),
(12, 18, 1, '2024-08-10 13:33:00', 'CREDITO', 1000),
(13, 19, 2, '2024-08-10 17:03:00', 'PIX', 3000),
(14, 20, 3, '2024-08-10 16:53:00', 'DINHEIRO', 2000),
(15, 21, 1, '2024-08-10 18:08:00', 'DEBITO', 3000),
(16, 22, 2, '2024-08-10 21:03:00', 'CREDITO', 4000),
(17, 23, 3, '2024-08-10 19:23:00', 'PIX', 2000),
(18, 24, 1, '2024-08-10 19:43:00', 'DINHEIRO', 1000),
(19, 25, 2, '2026-11-07 08:18:00', 'DEBITO', 1250),
(20, 26, 3, '2026-11-07 10:48:00', 'CREDITO', 3750),
(21, 27, 1, '2026-11-07 10:03:00', 'PIX', 1250);

-- OCORRÊNCIAS (5, de 2 tipos)
INSERT INTO ocorrencia (id_ocorrencia, id_estadia, id_funcionario, data_hora, tipo, descricao) VALUES
(1, 2, 2, '2024-03-05 09:05:00', 'ATENDIMENTO', 'Solicitacao de informacoes'),
(2, 6, 3, '2024-03-05 13:05:00', 'OBJETO ESQUECIDO', 'Item encontrado na recepcao'),
(3, 16, 1, '2024-08-10 11:05:00', 'ATENDIMENTO', 'Duvida sobre o pagamento'),
(4, 22, 2, '2024-08-10 17:05:00', 'OBJETO ESQUECIDO', 'Objeto entregue ao responsavel'),
(5, 27, 3, '2026-11-07 09:20:00', 'ATENDIMENTO', 'Cliente solicitou orientacao');
