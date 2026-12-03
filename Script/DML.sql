-- Carga de dados de exemplo (DDL V2), no minimo 20 registros nas tabelas principais
-- os dados fazem sentido entre si: equipamento locado está num contrato não devolvido,
-- o cliente do chamado é o dono do contrato e nenhum equipamento está em dois contratos ao mesmo tempo
-- ordem dos INSERTs por causa das FKs: tabelas pai primeiro (fornecedores, funcoes, clientes...)
-- tudo numa transação: ou entra tudo ou nada
BEGIN TRAN;
GO

INSERT INTO fornecedores (nome, cnpj, uf, telefone, email, ranking) VALUES
  ('MedTech Equipamentos Ltda', '12345371000194', 'SP', '(11) 3001-4007', 'contato@medtech.com.br', 3),
  ('Philips Healthcare Brasil', '12345742000138', 'SP', '(11) 3002-4014', 'contato@philips.com.br', 5),
  ('GE Saúde Brasil', '12346113000122', 'SP', '(11) 3003-4021', 'contato@ge.com.br', 2),
  ('Mindray do Brasil', '12346484000104', 'SP', '(11) 3004-4028', 'contato@mindray.com.br', 4),
  ('Fanem Ltda', '12346855000158', 'SP', '(11) 3005-4035', 'contato@fanem.com.br', 1),
  ('Lumiar Healthcare', '12347226000142', 'SP', '(11) 3006-4042', 'contato@lumiar.com.br', 3),
  ('Magnamed Tecnologia Médica', '12347597000124', 'SP', '(11) 3007-4049', 'contato@magnamed.com.br', 5),
  ('Ortobras Indústria', '12347968000178', 'RS', '(51) 3008-4056', 'contato@ortobras.com.br', 2),
  ('Jaguaribe Hospitalar', '12348339000162', 'SC', '(48) 3009-4063', 'contato@jaguaribe.com.br', 4),
  ('Sul Médica Distribuidora', '12348710000196', 'SC', '(48) 3010-4070', 'contato@sul.com.br', 1),
  ('Cirúrgica Catarinense', '12349081000119', 'SC', '(48) 3011-4077', 'contato@cirurgica.com.br', 3),
  ('Freedom Cadeiras de Rodas', '12349452000162', 'RS', '(51) 3012-4084', 'contato@freedom.com.br', 5),
  ('Biocare Equipamentos', '12349823000106', 'PR', '(41) 3013-4091', 'contato@biocare.com.br', 2),
  ('Instramed Ind. Médico Hosp.', '12350194000134', 'RS', '(51) 3014-4098', 'contato@instramed.com.br', 4),
  ('Oxigênio Vida Ltda', '12350565000188', 'SC', '(48) 3015-4105', 'contato@oxigenio.com.br', 1),
  ('Hospimetal Mobiliário', '12350936000121', 'MG', '(31) 3016-4112', 'contato@hospimetal.com.br', 3),
  ('CMOS Drake', '12351307000116', 'MG', '(31) 3017-4119', 'contato@cmos.com.br', 5),
  ('Bioland Medical', '12351678000106', 'PR', '(41) 3018-4126', 'contato@bioland.com.br', 2),
  ('Respira Sul Gases Medicinais', '12352049000192', 'SC', '(48) 3019-4133', 'contato@respira.com.br', 4),
  ('Ultramed Assistência Técnica', '12352420000116', 'SC', '(48) 3020-4140', 'contato@ultramed.com.br', 1);
GO

INSERT INTO funcoes (nome_funcao, descricao_funcao) VALUES
  ('Gerente Comercial', 'Responsável pela negociação e aprovação de contratos de locação'),
  ('Vendedor', 'Atende clientes, elabora orçamentos e fecha contratos'),
  ('Técnico Biomédico', 'Executa manutenção preventiva, corretiva e calibração dos equipamentos'),
  ('Motorista', 'Realiza entregas e retiradas de equipamentos nos endereços dos clientes'),
  ('Atendente Suporte', 'Recebe e acompanha chamados de suporte abertos pelos clientes');
GO

INSERT INTO funcionarios (nome_funcionario, data_contratacao, data_demissao, data_nasc_funcionario, cod_funcao, remuneracao) VALUES
  ('Carlos Eduardo Martins', '2019-02-02', NULL, '1978-06-12', 1, 8500.00),
  ('Fernanda Souza Lima', '2020-03-03', NULL, '1981-11-23', 2, 3800.00),
  ('Rafael Costa Pereira', '2021-04-04', NULL, '1984-04-07', 2, 3650.00),
  ('Juliana Alves Rocha', '2022-05-05', NULL, '1987-09-18', 2, 3900.00),
  ('Marcos Vinícius Dal Pont', '2023-06-06', NULL, '1990-02-02', 3, 5200.00),
  ('Patrícia Bez Batti', '2024-07-07', NULL, '1993-07-13', 3, 5400.00),
  ('Lucas de Bona', '2018-08-08', NULL, '1996-12-24', 3, 4900.00),
  ('Diego Zanette', '2019-09-09', NULL, '1999-05-08', 3, 5100.00),
  ('Anderson Fabris', '2020-10-10', NULL, '1977-10-19', 4, 2900.00),
  ('Gilberto Mazzuco', '2021-11-11', NULL, '1980-03-03', 4, 2850.00),
  ('Roberto Cardoso', '2022-12-12', NULL, '1983-08-14', 4, 2950.00),
  ('Thiago Milanez', '2023-01-13', NULL, '1986-01-25', 4, 2800.00),
  ('Camila Rovaris', '2024-02-14', NULL, '1989-06-09', 5, 2600.00),
  ('Bruna Spillere', '2018-03-15', NULL, '1992-11-20', 5, 2650.00),
  ('Vanessa Pirola', '2019-04-16', NULL, '1995-04-04', 5, 2700.00),
  ('Eduardo Feltrin', '2020-05-17', '2026-06-30', '1998-09-15', 5, 2550.00),
  ('Mariana Frasson', '2021-06-18', NULL, '1976-02-26', 1, 8200.00),
  ('Gustavo Cechinel', '2022-07-19', NULL, '1979-07-10', 2, 3700.00),
  ('Aline Damiani', '2023-08-20', NULL, '1982-12-21', 3, 5000.00),
  ('Henrique Colombo', '2024-09-21', NULL, '1985-05-05', 4, 2900.00);
GO

-- clientes guarda o que é comum, clientes_pf e clientes_pj guardam o especifico de cada tipo (especialização)
-- senha_hash recebe o hash da senha, nunca a senha em texto puro
INSERT INTO clientes (tipo_pessoa, nome, telefone, email, senha_hash, cep, logradouro, numero, complemento, bairro, cidade, uf, data_cadastro) VALUES
  ('F', 'Maria Aparecida Bortolotto', '(48) 99103-1041', 'maria.bortolotto@email.com', '$2b$10$caae655b2617405e721d27d433331d27adb871354ce6c9be45acc', '88837013', 'Av. Centenário', '117', NULL, 'Centro', 'Criciúma', 'SC', '2025-01-18'),
  ('F', 'José Carlos Ghislandi', '(48) 99106-1082', 'jose.ghislandi@email.com', '$2b$10$d2c1e5a11019ad30e5e19ea15ad1f0ec0ea5107159099e34c66f7', '88874026', 'Rua Cel. Pedro Benedet', '134', NULL, 'Pinheirinho', 'Criciúma', 'SC', '2025-02-04'),
  ('J', 'Hospital São José de Criciúma', '(48) 99109-1123', 'contato3@criciuma.com.br', '$2b$10$937d7927a86d7619c9f3ac27584b726a57495e170c6c3374373a0', '88811039', 'Rua João Pessoa', '151', 'Sala 2', 'Centro', 'Criciúma', 'SC', '2025-02-21'),
  ('F', 'Ana Paula Netto', '(48) 99112-1164', 'ana.netto@email.com', '$2b$10$b6a538131909740cab61b2b9c63b5a128092660d5c36f505158e1', '88848052', 'Av. Universitária', '168', NULL, 'Michel', 'Criciúma', 'SC', '2025-03-10'),
  ('J', 'Clínica Vida Plena Ltda', '(48) 99115-1205', 'contato5@ltda.com.br', '$2b$10$d737cd0a6ac7cb2807438fc74fb94c4f826b9e9112cc0eedcb130', '88885065', 'Rua Marechal Floriano', '185', 'Sala 2', 'Comerciário', 'Criciúma', 'SC', '2025-03-27'),
  ('F', 'Antônio Rampinelli', '(48) 99118-1246', 'antonio.rampinelli@email.com', '$2b$10$3bd5661c09a3cf1623b252d7632cfcae7d1ad71c4ff43eafeee45', '88822078', 'Rua Joaquim Nabuco', '202', 'Apto 603', 'Santa Bárbara', 'Criciúma', 'SC', '2025-04-13'),
  ('J', 'Home Care Sul Atendimento Domiciliar', '(48) 99121-1287', 'contato7@domiciliar.com.br', '$2b$10$9d7f3b710c2adf07baf829712bb1b6850eb774c6c2875b54b79f9', '88859091', 'Rua Seis de Janeiro', '219', 'Sala 2', 'Centro', 'Içara', 'SC', '2025-04-30'),
  ('F', 'Luiza Generoso', '(48) 99124-1328', 'luiza.generoso@email.com', '$2b$10$7b912061d773e3084e6e4b421060dc1df7a99568e0f34fa876063', '88896104', 'Rua Santo Antônio', '236', NULL, 'Centro', 'Içara', 'SC', '2025-05-17'),
  ('F', 'Pedro Henrique Biff', '(48) 99127-1369', 'pedro.biff@email.com', '$2b$10$cd3295318a9882306e63e4e0c0f962bc8e8b60dfef877c5a0473c', '88833117', 'Rua Desembargador Pedro Silva', '253', 'Apto 902', 'Próspera', 'Criciúma', 'SC', '2025-06-03'),
  ('J', 'Hospital Regional de Araranguá', '(48) 99130-1410', 'contato10@ararangua.com.br', '$2b$10$8ae0cbf1b336987081cd7d86fd83ef02d872db9808bef06601fff', '88970130', 'Rua Henrique Lage', '270', NULL, 'Centro', 'Araranguá', 'SC', '2025-06-20'),
  ('F', 'Terezinha Vieira', '(48) 99133-1451', 'terezinha.vieira@email.com', '$2b$10$f6f06a02fd8f143930192a825646f6a89d9a7b0935b243e59edff', '88807143', 'Av. Centenário', '287', NULL, 'Rio Maina', 'Criciúma', 'SC', '2025-07-07'),
  ('J', 'Clínica Ortopédica Sul', '(48) 99136-1492', 'contato12@sul.com.br', '$2b$10$1472edfa073c0e550f4d4fcc8bfbc67617687e44e6ef4ceb64874', '88744156', 'Rua Cel. Pedro Benedet', '304', 'Apto 1201', 'Centro', 'Tubarão', 'SC', '2025-07-24'),
  ('F', 'Sebastião Pavei', '(48) 99139-1533', 'sebastiao.pavei@email.com', '$2b$10$54cd65d02656c976a9872ed6e48f8bb58d0b090a350d56f239187', '88881169', 'Rua João Pessoa', '321', NULL, 'São Luiz', 'Criciúma', 'SC', '2025-08-10'),
  ('F', 'Helena Cardoso Mendes', '(48) 99142-1574', 'helena.mendes@email.com', '$2b$10$3160f4c0a33bbbe4c571652e27d2234d309afb38fd642f8b431b7', '88818182', 'Av. Universitária', '338', NULL, 'Centro', 'Forquilhinha', 'SC', '2025-08-27'),
  ('J', 'Lar de Idosos Recanto Feliz', '(48) 99145-1615', 'contato15@feliz.com.br', '$2b$10$22808fc4e5e499adad36ee21077733b831a3b88c96ecd3be9a641', '88855195', 'Rua Marechal Floriano', '355', 'Sala 2', 'Centro', 'Nova Veneza', 'SC', '2025-09-13'),
  ('F', 'Francisco Dagostin', '(48) 99148-1656', 'francisco.dagostin@email.com', '$2b$10$7b68de73dfee34e76df0148ded6146e8a33aba946e4a95f056d7b', '88892208', 'Rua Joaquim Nabuco', '372', NULL, 'Centro', 'Cocal do Sul', 'SC', '2025-09-30'),
  ('F', 'Rosângela Bonfante', '(48) 99151-1697', 'rosangela.bonfante@email.com', '$2b$10$743516f1538fc7eb8dd4f286b548498ea308d69b5c4c8f45129e8', '88829221', 'Rua Seis de Janeiro', '389', NULL, 'Pio Corrêa', 'Criciúma', 'SC', '2025-10-17'),
  ('J', 'UPA 24h Próspera', '(48) 99154-1738', 'contato18@prospera.com.br', '$2b$10$b444a2ebe67d23377093e9ca19bf4324230e195f158b846e75069', '88866234', 'Rua Santo Antônio', '406', 'Apto 1803', 'Próspera', 'Criciúma', 'SC', '2025-11-03'),
  ('F', 'Valdir Frassetto', '(48) 99157-1779', 'valdir.frassetto@email.com', '$2b$10$bfd3c29732c689ba13ad7bcda5ff5104250244566050f8dcc09ee', '88803247', 'Rua Desembargador Pedro Silva', '423', NULL, 'Centro', 'Morro da Fumaça', 'SC', '2025-11-20'),
  ('J', 'Fisio Center Reabilitação', '(48) 99160-1820', 'contato20@reabilitacao.com.br', '$2b$10$ec834c1fbc4da7fd6ca1782174869def5898ead7ba9f938bfd2b8', '88840260', 'Rua Henrique Lage', '440', NULL, 'Centro', 'Urussanga', 'SC', '2025-12-07');
GO

INSERT INTO clientes_pf (cod_cliente, cpf, data_nascimento) VALUES
  (1, '12345791977', '1943-02-04'),
  (2, '12346583804', '1946-03-07'),
  (4, '12348167689', '1952-05-13'),
  (6, '12349751490', '1958-07-19'),
  (8, '12351335244', '1964-09-25'),
  (9, '12352127181', '1967-10-01'),
  (11, '12353710930', '1973-12-07'),
  (13, '12355294798', '1979-02-13'),
  (14, '12356086625', '1982-03-16'),
  (16, '12357670436', '1943-05-22'),
  (17, '12358462373', '1946-06-25'),
  (19, '12360046128', '1952-08-04');
GO

INSERT INTO clientes_pj (cod_cliente, cnpj, inscricao_estadual) VALUES
  (3, '08767733000168', '250003702'),
  (5, '08769555000104', '250006170'),
  (7, '08771377000156', '250008638'),
  (10, '08774110000112', '250012340'),
  (12, '08775932000118', '250014808'),
  (15, '08778665000132', '250018510'),
  (18, '08781398000152', '250022212'),
  (20, '08783220000140', '250024680');
GO

-- status sem acento (disponivel, locado, manutencao) por causa do CHECK do DDL V2
INSERT INTO equipamentos (nome, modelo, fabricante, numero_serie, peso_kg, data_aquisicao, valor_aquisicao, data_ultima_calibracao, data_proxima_calibracao, status, cod_fornecedor) VALUES
  ('Concentrador de Oxigênio', 'EverFlo 5L', 'Philips', 'PHI-EVER-20230001', 14.00, '2023-02-02', 6500.00, '2025-09-02', '2026-09-02', 'locado', 2),
  ('Concentrador de Oxigênio', 'EverFlo 5L', 'Philips', 'PHI-EVER-20230002', 14.00, '2023-02-25', 6500.00, '2023-02-25', '2024-02-25', 'locado', 2),
  ('Concentrador de Oxigênio', 'Stratus 5', 'Lumiar', 'LUM-STRA-20230003', 15.50, '2023-03-20', 5200.00, '2026-05-04', '2027-05-04', 'locado', 6),
  ('Cama Hospitalar Elétrica', 'CH-3M Motorizada', 'Hospimetal', 'HOS-CH-3-20230004', 98.00, '2023-04-12', 8900.00, '2025-09-05', '2026-09-05', 'disponivel', 16),
  ('Cama Hospitalar Elétrica', 'CH-3M Motorizada', 'Hospimetal', 'HOS-CH-3-20230005', 98.00, '2023-05-05', 8900.00, '2026-04-02', '2027-04-02', 'locado', 16),
  ('Cama Hospitalar Manual', 'Fawler 2 Manivelas', 'Jaguaribe', 'JAG-FAWL-20230006', 75.00, '2023-05-28', 2800.00, '2023-05-28', '2024-05-28', 'locado', 9),
  ('Cadeira de Rodas', 'Freedom SL', 'Freedom', 'FRE-FREE-20230007', 16.00, '2023-06-20', 1900.00, '2023-06-20', '2024-06-20', 'locado', 12),
  ('Cadeira de Rodas Motorizada', 'Freedom Compact', 'Freedom', 'FRE-FREE-20230008', 52.00, '2023-07-13', 12500.00, '2023-07-13', '2024-07-13', 'locado', 12),
  ('Monitor Multiparamétrico', 'uMEC 10', 'Mindray', 'MIN-UMEC-20230009', 4.50, '2023-08-05', 18500.00, '2025-12-16', '2026-12-16', 'locado', 4),
  ('Monitor Multiparamétrico', 'B40', 'GE', 'GE-B40-20230010', 6.20, '2023-08-28', 21000.00, '2025-11-25', '2026-11-25', 'locado', 3),
  ('Ventilador Pulmonar', 'Fleximag Plus', 'Magnamed', 'MAG-FLEX-20230011', 9.80, '2023-09-20', 78000.00, '2025-11-20', '2026-11-20', 'locado', 7),
  ('CPAP Automático', 'DreamStation Auto', 'Philips', 'PHI-DREA-20230012', 1.40, '2023-10-13', 4200.00, '2025-12-10', '2026-12-10', 'manutencao', 2),
  ('BiPAP', 'DreamStation BiPAP', 'Philips', 'PHI-DREA-20230013', 1.50, '2023-11-05', 7800.00, '2026-10-06', '2027-10-06', 'locado', 2),
  ('Bomba de Infusão', 'SA-I', 'Mindray', 'MIN-SA-I-20230014', 2.30, '2023-11-28', 9500.00, '2023-11-28', '2024-11-28', 'locado', 4),
  ('Desfibrilador DEA', 'Cardiomax', 'Instramed', 'INS-CARD-20230015', 3.10, '2023-12-21', 11500.00, '2023-12-21', '2024-12-21', 'disponivel', 14),
  ('Aspirador Cirúrgico', 'Aspiramax MA-520', 'NS', 'NS-ASPI-20230016', 6.00, '2024-01-13', 2400.00, '2026-01-13', '2027-01-13', 'locado', 10),
  ('Andador Articulado', 'AA-01', 'Ortobras', 'ORT-AA-0-20230017', 3.00, '2024-02-05', 380.00, '2024-02-05', '2025-02-05', 'locado', 8),
  ('Colchão Pneumático', 'Pyramid Anti-escaras', 'Bioland', 'BIO-PYRA-20230018', 3.50, '2024-02-28', 520.00, '2024-02-28', '2025-02-28', 'disponivel', 18),
  ('Oxímetro de Mesa', 'PM-60', 'Mindray', 'MIN-PM-6-20230019', 0.80, '2024-03-22', 2100.00, '2026-04-12', '2027-04-12', 'manutencao', 4),
  ('Cilindro de Oxigênio 7m³', 'Alumínio C-7', 'Respira Sul', 'RES-ALUM-20230020', 22.00, '2024-04-14', 1500.00, '2026-05-04', '2027-05-04', 'disponivel', 19);
GO

INSERT INTO valores_locacao (cod_equipamento, valor_mensal, vigencia_inicio, vigencia_fim) VALUES
  (1, 450.00, '2025-01-01', NULL),
  (2, 450.00, '2025-01-01', NULL),
  (3, 351.00, '2025-01-01', '2025-12-31'),
  (3, 390.00, '2026-01-01', NULL),
  (4, 690.00, '2025-01-01', NULL),
  (5, 690.00, '2025-01-01', NULL),
  (6, 252.00, '2025-01-01', '2025-12-31'),
  (6, 280.00, '2026-01-01', NULL),
  (7, 150.00, '2025-01-01', NULL),
  (8, 890.00, '2025-01-01', NULL),
  (9, 1080.00, '2025-01-01', '2025-12-31'),
  (9, 1200.00, '2026-01-01', NULL),
  (10, 1350.00, '2025-01-01', NULL),
  (11, 4800.00, '2025-01-01', NULL),
  (12, 288.00, '2025-01-01', '2025-12-31'),
  (12, 320.00, '2026-01-01', NULL),
  (13, 520.00, '2025-01-01', NULL),
  (14, 610.00, '2025-01-01', NULL),
  (15, 702.00, '2025-01-01', '2025-12-31'),
  (15, 780.00, '2026-01-01', NULL),
  (16, 210.00, '2025-01-01', NULL),
  (17, 60.00, '2025-01-01', NULL),
  (18, 81.00, '2025-01-01', '2025-12-31'),
  (18, 90.00, '2026-01-01', NULL),
  (19, 140.00, '2025-01-01', NULL),
  (20, 180.00, '2025-01-01', NULL);
GO

INSERT INTO contratos (cod_cliente, cod_funcionario, data_inicio, data_fim_prevista, data_devolucao, status) VALUES
  (1, 2, '2025-06-02', '2025-09-02', '2025-09-01', 'encerrado'),
  (3, 1, '2025-06-15', '2025-12-15', '2025-12-14', 'encerrado'),
  (2, 3, '2025-07-01', '2025-09-01', '2025-09-03', 'encerrado'),
  (5, 4, '2025-08-10', '2025-12-10', '2025-12-09', 'encerrado'),
  (4, 2, '2025-09-05', '2025-12-05', '2025-12-04', 'encerrado'),
  (7, 17, '2025-10-01', '2026-04-01', '2026-03-31', 'encerrado'),
  (6, 3, '2025-11-12', '2026-01-12', '2026-01-11', 'encerrado'),
  (10, 1, '2025-12-01', '2026-12-01', NULL, 'ativo'),
  (8, 18, '2026-01-08', '2026-04-08', '2026-04-10', 'encerrado'),
  (12, 4, '2026-02-01', '2026-06-01', '2026-06-01', 'encerrado'),
  (9, 2, '2026-03-03', '2026-05-03', '2026-05-02', 'encerrado'),
  (11, 3, '2026-04-15', '2026-10-15', NULL, 'atrasado'),
  (15, 17, '2026-05-01', '2027-05-01', NULL, 'ativo'),
  (13, 18, '2026-06-10', '2026-09-10', '2026-09-09', 'encerrado'),
  (14, 2, '2026-07-01', '2026-10-01', NULL, 'atrasado'),
  (18, 1, '2026-07-20', '2027-01-20', NULL, 'ativo'),
  (16, 3, '2026-08-05', '2026-10-05', '2026-10-04', 'encerrado'),
  (17, 4, '2026-09-01', '2027-01-01', NULL, 'ativo'),
  (20, 18, '2026-10-10', '2027-04-10', NULL, 'ativo'),
  (19, 2, '2026-11-03', '2027-02-03', NULL, 'ativo');
GO

-- itens_contrato resolve o N x N entre contratos e equipamentos, com o valor negociado
INSERT INTO itens_contrato (cod_contrato, cod_equipamento, valor_acordado) VALUES
  (1, 1, 450.00),
  (1, 7, 150.00),
  (2, 9, 1080.00),
  (2, 14, 549.00),
  (2, 15, 702.00),
  (3, 4, 690.00),
  (3, 18, 90.00),
  (4, 12, 320.00),
  (5, 1, 450.00),
  (5, 17, 60.00),
  (6, 4, 634.80),
  (6, 5, 634.80),
  (6, 2, 414.00),
  (6, 18, 82.80),
  (7, 6, 280.00),
  (7, 16, 210.00),
  (8, 10, 1188.00),
  (8, 11, 4224.00),
  (9, 7, 150.00),
  (9, 19, 140.00),
  (10, 8, 845.50),
  (11, 3, 390.00),
  (11, 20, 180.00),
  (12, 6, 280.00),
  (12, 17, 60.00),
  (13, 5, 621.00),
  (14, 12, 320.00),
  (14, 19, 140.00),
  (15, 1, 450.00),
  (15, 7, 150.00),
  (16, 9, 1080.00),
  (16, 14, 549.00),
  (17, 13, 520.00),
  (18, 2, 450.00),
  (19, 8, 845.50),
  (19, 13, 494.00),
  (20, 3, 390.00),
  (20, 16, 210.00);
GO

-- uma parcela por mês de contrato, com algumas em atraso pra pergunta de inadimplencia
INSERT INTO financeiro (cod_contrato, valor, data_vencimento, data_pagamento, forma_pagamento, status) VALUES
  (1, 600.00, '2025-06-07', '2025-06-06', 'boleto', 'pago'),
  (1, 600.00, '2025-07-07', '2025-07-05', 'cartao', 'pago'),
  (1, 600.00, '2025-08-07', '2025-08-04', 'transferencia', 'pago'),
  (2, 2331.00, '2025-06-20', '2025-06-18', 'cartao', 'pago'),
  (2, 2331.00, '2025-07-20', '2025-07-17', 'transferencia', 'pago'),
  (2, 2331.00, '2025-08-20', '2025-08-20', 'pix', 'pago'),
  (2, 2331.00, '2025-09-20', '2025-09-23', 'boleto', 'pago'),
  (2, 2331.00, '2025-10-20', '2025-10-18', 'cartao', 'pago'),
  (2, 2331.00, '2025-11-20', NULL, NULL, 'atrasado'),
  (3, 780.00, '2025-07-06', '2025-07-03', 'transferencia', 'pago'),
  (3, 780.00, '2025-08-06', '2025-08-06', 'pix', 'pago'),
  (4, 320.00, '2025-08-15', '2025-08-15', 'pix', 'pago'),
  (4, 320.00, '2025-09-15', '2025-09-18', 'boleto', 'pago'),
  (4, 320.00, '2025-10-15', '2025-10-13', 'cartao', 'pago'),
  (4, 320.00, '2025-11-15', '2025-11-12', 'transferencia', 'pago'),
  (5, 510.00, '2025-09-10', '2025-09-13', 'boleto', 'pago'),
  (5, 510.00, '2025-10-10', '2025-10-08', 'cartao', 'pago'),
  (5, 510.00, '2025-11-10', '2025-11-07', 'transferencia', 'pago'),
  (6, 1766.40, '2025-10-06', '2025-10-04', 'cartao', 'pago'),
  (6, 1766.40, '2025-11-06', '2025-11-03', 'transferencia', 'pago'),
  (6, 1766.40, '2025-12-06', '2025-12-06', 'pix', 'pago'),
  (6, 1766.40, '2026-01-06', '2026-01-05', 'boleto', 'pago'),
  (6, 1766.40, '2026-02-06', '2026-02-09', 'cartao', 'pago'),
  (6, 1766.40, '2026-03-06', '2026-03-03', 'transferencia', 'pago'),
  (7, 490.00, '2025-11-17', '2025-11-14', 'transferencia', 'pago'),
  (7, 490.00, '2025-12-17', '2025-12-17', 'pix', 'pago'),
  (8, 5412.00, '2025-12-06', '2025-12-06', 'pix', 'pago'),
  (8, 5412.00, '2026-01-06', '2026-01-05', 'boleto', 'pago'),
  (8, 5412.00, '2026-02-06', '2026-02-09', 'cartao', 'pago'),
  (8, 5412.00, '2026-03-06', '2026-03-03', 'transferencia', 'pago'),
  (8, 5412.00, '2026-04-06', '2026-04-06', 'pix', 'pago'),
  (8, 5412.00, '2026-05-06', '2026-05-05', 'boleto', 'pago'),
  (8, 5412.00, '2026-06-06', '2026-06-04', 'cartao', 'pago'),
  (8, 5412.00, '2026-07-06', '2026-07-09', 'transferencia', 'pago'),
  (8, 5412.00, '2026-08-06', '2026-08-06', 'pix', 'pago'),
  (8, 5412.00, '2026-09-06', '2026-09-05', 'boleto', 'pago'),
  (8, 5412.00, '2026-10-06', '2026-10-04', 'cartao', 'pago'),
  (8, 5412.00, '2026-11-06', '2026-11-03', 'transferencia', 'pago'),
  (9, 290.00, '2026-01-13', '2026-01-12', 'boleto', 'pago'),
  (9, 290.00, '2026-02-13', '2026-02-16', 'cartao', 'pago'),
  (9, 290.00, '2026-03-13', '2026-03-10', 'transferencia', 'pago'),
  (10, 845.50, '2026-02-06', '2026-02-09', 'cartao', 'pago'),
  (10, 845.50, '2026-03-06', '2026-03-03', 'transferencia', 'pago'),
  (10, 845.50, '2026-04-06', '2026-04-06', 'pix', 'pago'),
  (10, 845.50, '2026-05-06', '2026-05-05', 'boleto', 'pago'),
  (11, 570.00, '2026-03-08', '2026-03-05', 'transferencia', 'pago'),
  (11, 570.00, '2026-04-08', '2026-04-08', 'pix', 'pago'),
  (12, 340.00, '2026-04-20', '2026-04-20', 'pix', 'pago'),
  (12, 340.00, '2026-05-20', '2026-05-19', 'boleto', 'pago'),
  (12, 340.00, '2026-06-20', '2026-06-18', 'cartao', 'pago'),
  (12, 340.00, '2026-07-20', '2026-07-23', 'transferencia', 'pago'),
  (12, 340.00, '2026-08-20', NULL, NULL, 'atrasado'),
  (12, 340.00, '2026-09-20', NULL, NULL, 'atrasado'),
  (13, 621.00, '2026-05-06', '2026-05-05', 'boleto', 'pago'),
  (13, 621.00, '2026-06-06', '2026-06-04', 'cartao', 'pago'),
  (13, 621.00, '2026-07-06', '2026-07-09', 'transferencia', 'pago'),
  (13, 621.00, '2026-08-06', '2026-08-06', 'pix', 'pago'),
  (13, 621.00, '2026-09-06', '2026-09-05', 'boleto', 'pago'),
  (13, 621.00, '2026-10-06', '2026-10-04', 'cartao', 'pago'),
  (13, 621.00, '2026-11-06', '2026-11-03', 'transferencia', 'pago'),
  (13, 621.00, '2026-12-06', NULL, NULL, 'pendente'),
  (14, 460.00, '2026-06-15', '2026-06-13', 'cartao', 'pago'),
  (14, 460.00, '2026-07-15', '2026-07-18', 'transferencia', 'pago'),
  (14, 460.00, '2026-08-15', '2026-08-15', 'pix', 'pago'),
  (15, 600.00, '2026-07-06', '2026-07-09', 'transferencia', 'pago'),
  (15, 600.00, '2026-08-06', NULL, NULL, 'atrasado'),
  (15, 600.00, '2026-09-06', NULL, NULL, 'atrasado'),
  (16, 1629.00, '2026-07-25', '2026-07-25', 'pix', 'pago'),
  (16, 1629.00, '2026-08-25', '2026-08-24', 'boleto', 'pago'),
  (16, 1629.00, '2026-09-25', '2026-09-23', 'cartao', 'pago'),
  (16, 1629.00, '2026-10-25', '2026-10-22', 'transferencia', 'pago'),
  (16, 1629.00, '2026-11-25', NULL, NULL, 'pendente'),
  (17, 520.00, '2026-08-10', '2026-08-09', 'boleto', 'pago'),
  (17, 520.00, '2026-09-10', NULL, NULL, 'atrasado'),
  (18, 450.00, '2026-09-06', '2026-09-04', 'cartao', 'pago'),
  (18, 450.00, '2026-10-06', '2026-10-03', 'transferencia', 'pago'),
  (18, 450.00, '2026-11-06', '2026-11-09', 'pix', 'pago'),
  (18, 450.00, '2026-12-06', NULL, NULL, 'pendente'),
  (19, 1339.50, '2026-10-15', '2026-10-12', 'transferencia', 'pago'),
  (19, 1339.50, '2026-11-15', '2026-11-18', 'pix', 'pago'),
  (19, 1339.50, '2026-12-15', NULL, NULL, 'pendente'),
  (20, 600.00, '2026-11-08', '2026-11-11', 'pix', 'pago'),
  (20, 600.00, '2026-12-08', NULL, NULL, 'pendente');
GO

INSERT INTO manutencoes (cod_equipamento, cod_funcionario, cod_fornecedor, tipo, data_entrada, data_saida, motivo, custo) VALUES
  (1, 5, NULL, 'preventiva', '2025-09-02', '2025-09-03', 'Troca de filtros e verificação de concentração de O2', 180.00),
  (7, 6, NULL, 'corretiva', '2025-09-04', '2025-09-09', 'Pneu traseiro furado e freio desregulado', 240.00),
  (9, 7, 4, 'preventiva', '2025-12-16', '2025-12-19', 'Calibração anual dos módulos de PNI e SpO2', 650.00),
  (14, 8, 4, 'corretiva', '2025-12-16', '2025-12-28', 'Alarme de oclusão disparando indevidamente', 1350.00),
  (4, 19, NULL, 'preventiva', '2025-09-05', '2025-09-07', 'Lubrificação dos atuadores e teste do controle', 220.00),
  (12, 5, NULL, 'preventiva', '2025-12-10', '2025-12-11', 'Higienização e troca do filtro de ar', 90.00),
  (2, 6, 2, 'corretiva', '2026-04-02', '2026-04-09', 'Compressor com ruído excessivo', 980.00),
  (5, 7, NULL, 'preventiva', '2026-04-02', '2026-04-04', 'Revisão elétrica e teste de motores', 260.00),
  (6, 8, NULL, 'corretiva', '2026-01-13', '2026-01-17', 'Manivela da cabeceira quebrada', 310.00),
  (16, 19, NULL, 'preventiva', '2026-01-13', '2026-01-14', 'Teste de vácuo e troca de mangueiras', 120.00),
  (11, 5, 7, 'preventiva', '2025-11-20', '2025-11-23', 'Calibração de sensores de fluxo e pressão', 2400.00),
  (19, 6, NULL, 'preventiva', '2026-04-12', '2026-04-13', 'Verificação de precisão com simulador', 150.00),
  (8, 7, 12, 'corretiva', '2026-06-03', '2026-06-18', 'Bateria não segura carga', 2100.00),
  (3, 8, NULL, 'preventiva', '2026-05-04', '2026-05-06', 'Troca de filtros e teste de pureza de O2', 170.00),
  (20, 19, 19, 'preventiva', '2026-05-04', '2026-05-05', 'Teste hidrostático e troca de válvula', 350.00),
  (12, 5, NULL, 'corretiva', '2026-09-10', '2026-09-16', 'Umidificador com vazamento', 280.00),
  (13, 6, NULL, 'preventiva', '2026-10-06', '2026-10-08', 'Higienização e atualização de firmware', 200.00),
  (10, 7, 3, 'preventiva', '2025-11-25', '2025-11-27', 'Calibração do módulo de ECG', 600.00),
  (12, 8, 2, 'corretiva', '2026-11-10', NULL, 'Motor não atinge a pressão configurada', 420.00),
  (19, 19, NULL, 'preventiva', '2026-11-12', NULL, 'Calibração anual com simulador de SpO2', 150.00),
  (20, 5, 19, 'corretiva', '2026-07-14', '2026-07-23', 'Regulador de pressão com vazamento', 520.00),
  (16, 6, 10, 'corretiva', '2026-06-08', '2026-06-18', 'Motor de sucção queimado', 460.00),
  (18, 7, NULL, 'corretiva', '2026-04-06', '2026-04-11', 'Compressor de ar do colchão sem pressão', 310.00);
GO

INSERT INTO orcamentos (cod_cliente, valor_orcamento, descricao, valor_previsto, valor_total_gasto) VALUES
  (1, 427.50, 'Locação de concentrador de oxigênio por 1 mês(es)', 450.00, 427.50),
  (8, 1380.00, 'Locação de cama hospitalar elétrica por 2 mês(es)', 1380.00, 1380.00),
  (15, 3600.00, 'Locação de cadeira de rodas por 3 mês(es)', 3600.00, 3600.00),
  (2, 18240.00, 'Locação de monitor multiparamétrico por 4 mês(es)', 19200.00, 0.00),
  (9, 1600.00, 'Locação de bipap por 5 mês(es)', 1600.00, 1600.00),
  (16, 900.00, 'Locação de aspirador cirúrgico por 6 mês(es)', 900.00, 900.00),
  (3, 845.50, 'Locação de oxímetro de mesa por 1 mês(es)', 890.00, 845.50),
  (10, 1220.00, 'Locação de concentrador de oxigênio por 2 mês(es)', 1220.00, 0.00),
  (17, 2340.00, 'Locação de cama hospitalar elétrica por 3 mês(es)', 2340.00, 2340.00),
  (4, 1064.00, 'Locação de cadeira de rodas motorizada por 4 mês(es)', 1120.00, 1064.00),
  (11, 2250.00, 'Locação de ventilador pulmonar por 5 mês(es)', 2250.00, 2250.00),
  (18, 4140.00, 'Locação de bomba de infusão por 6 mês(es)', 4140.00, 0.00),
  (5, 1140.00, 'Locação de andador articulado por 1 mês(es)', 1200.00, 1140.00),
  (12, 9600.00, 'Locação de cilindro de oxigênio 7m³ por 2 mês(es)', 9600.00, 9600.00),
  (19, 960.00, 'Locação de concentrador de oxigênio por 3 mês(es)', 960.00, 960.00),
  (6, 570.00, 'Locação de cama hospitalar manual por 4 mês(es)', 600.00, 0.00),
  (13, 4450.00, 'Locação de monitor multiparamétrico por 5 mês(es)', 4450.00, 4450.00),
  (20, 3660.00, 'Locação de cpap automático por 6 mês(es)', 3660.00, 3660.00),
  (7, 741.00, 'Locação de desfibrilador dea por 1 mês(es)', 780.00, 741.00),
  (14, 560.00, 'Locação de colchão pneumático por 2 mês(es)', 560.00, 0.00);
GO

-- chamados repetidos no mesmo equipamento em até 30 dias pra pergunta 06 (defeitos recorrentes)
INSERT INTO chamados (cod_cliente, cod_funcionario, cod_contrato, cod_equipamento, descricao, prioridade, status, data_abertura, data_fechamento) VALUES
  (1, 13, 1, 1, 'Equipamento não liga', 'baixa', 'resolvido', '20250612 08:00:00', '20250612 10:00:00'),
  (5, 14, 4, 12, 'Alarme disparando sem motivo', 'urgente', 'fechado', '20250821 09:07:00', '20250822 12:11:00'),
  (6, 15, 7, 6, 'Dúvida sobre uso do equipamento', 'alta', 'resolvido', '20251124 10:14:00', '20251126 14:22:00'),
  (12, 13, 10, 8, 'Solicitação de troca de acessório', 'moderado', 'fechado', '20260214 11:21:00', '20260217 16:33:00'),
  (15, 14, 13, 5, 'Ruído anormal durante o uso', 'baixa', 'resolvido', '20260515 12:28:00', '20260515 18:44:00'),
  (18, 15, 16, 14, 'Bateria descarregando rápido', 'urgente', 'em andamento', '20260804 13:35:00', NULL),
  (20, 13, 19, 8, 'Solicitação de retirada antecipada', 'alta', 'resolvido', '20261026 14:42:00', '20261028 17:06:00'),
  (3, 14, 2, 14, 'Controle remoto com defeito', 'moderado', 'fechado', '20250702 15:49:00', '20250705 19:17:00'),
  (4, 15, 5, 1, 'Vazamento no umidificador', 'baixa', 'resolvido', '20250923 16:56:00', '20250923 21:28:00'),
  (10, 13, 8, 11, 'Solicitação de 2ª via de boleto', 'urgente', 'fechado', '20251220 08:03:00', '20251221 14:39:00'),
  (9, 14, 11, 3, 'Equipamento não liga', 'alta', 'resolvido', '20260323 09:10:00', '20260325 11:50:00'),
  (13, 15, 14, 19, 'Alarme disparando sem motivo', 'moderado', 'fechado', '20260701 10:17:00', '20260704 13:01:00'),
  (16, 13, 17, 13, 'Dúvida sobre uso do equipamento', 'baixa', 'resolvido', '20260827 11:24:00', '20260827 15:12:00'),
  (19, 14, 20, 16, 'Solicitação de troca de acessório', 'urgente', 'aberto', '20261120 12:31:00', NULL),
  (2, 15, 3, 4, 'Ruído anormal durante o uso', 'alta', 'resolvido', '20250725 13:38:00', '20250727 19:34:00'),
  (7, 13, 6, 18, 'Bateria descarregando rápido', 'moderado', 'fechado', '20251026 14:45:00', '20251029 16:45:00'),
  (8, 14, 9, 7, 'Solicitação de retirada antecipada', 'baixa', 'resolvido', '20260203 15:52:00', '20260203 18:56:00'),
  (11, 15, 12, 17, 'Controle remoto com defeito', 'urgente', 'fechado', '20260512 16:59:00', '20260513 20:07:00'),
  (14, 13, 15, 1, 'Vazamento no umidificador', 'alta', 'resolvido', '20260729 08:06:00', '20260731 13:18:00'),
  (17, 14, 18, 2, 'Solicitação de 2ª via de boleto', 'moderado', 'em andamento', '20260930 09:13:00', NULL),
  (18, 13, 16, 14, 'Alarme de oclusão voltou a disparar', 'urgente', 'resolvido', '20260820 09:00:00', '20260821 15:30:00'),
  (18, 14, 16, 14, 'Bateria descarregando rápido novamente', 'alta', 'fechado', '20260910 10:15:00', '20260912 11:00:00'),
  (20, 15, 19, 8, 'Cadeira desligando sozinha', 'alta', 'resolvido', '20261110 14:00:00', '20261111 09:45:00'),
  (17, 13, 18, 2, 'Equipamento com ruído excessivo', 'moderado', 'resolvido', '20261015 08:30:00', '20261016 16:20:00'),
  (10, 14, 8, 11, 'Alarme de pressão alta no ventilador', 'urgente', 'resolvido', '20260105 07:40:00', '20260105 13:10:00'),
  (10, 15, 8, 11, 'Sensor de fluxo com leitura instável', 'urgente', 'fechado', '20260128 22:15:00', '20260129 10:30:00'),
  (15, 13, 13, 5, 'Motor da cabeceira travando', 'alta', 'resolvido', '20260602 09:20:00', '20260603 14:00:00'),
  (11, 14, 12, 17, 'Trava do andador soltando', 'moderado', 'resolvido', '20260530 10:05:00', '20260601 09:15:00'),
  (12, 15, 10, 8, 'Joystick da cadeira sem resposta', 'alta', 'fechado', '20260305 15:30:00', '20260307 11:45:00'),
  (14, 13, 15, 1, 'Concentrador desligando durante o uso', 'urgente', 'resolvido', '20260815 06:50:00', '20260815 12:20:00'),
  (13, 14, 14, 19, 'Leitura de SpO2 oscilando', 'alta', 'resolvido', '20260720 11:00:00', '20260721 16:40:00'),
  (16, 15, 17, 13, 'Máscara com vazamento de ar', 'moderado', 'fechado', '20260912 08:10:00', '20260914 10:00:00'),
  (19, 13, 20, 16, 'Aspirador perdendo sucção', 'alta', 'aberto', '20261127 14:25:00', NULL),
  (17, 14, 18, 2, 'Ruído no compressor voltou', 'alta', 'em andamento', '20261105 09:35:00', NULL);
GO

INSERT INTO logistica (cod_contrato, cod_funcionario, tipo, data_prevista, data_realizada, cep, endereco, cidade, uf, observacao, status) VALUES
  (1, 10, 'entrega', '2025-06-01', '2025-06-01', '88837013', 'Av. Centenário, 117 - Centro', 'Criciúma', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (1, 11, 'retirada', '2025-09-01', '2025-09-01', '88837013', 'Av. Centenário, 117 - Centro', 'Criciúma', 'SC', NULL, 'concluida'),
  (2, 11, 'entrega', '2025-06-14', '2025-06-14', '88811039', 'Rua João Pessoa, 151 - Sala 2 - Centro', 'Criciúma', 'SC', NULL, 'concluida'),
  (2, 12, 'retirada', '2025-12-14', '2025-12-14', '88811039', 'Rua João Pessoa, 151 - Sala 2 - Centro', 'Criciúma', 'SC', NULL, 'concluida'),
  (3, 12, 'entrega', '2025-06-30', '2025-06-30', '88874026', 'Rua Cel. Pedro Benedet, 134 - Pinheirinho', 'Criciúma', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (3, 20, 'retirada', '2025-09-03', '2025-09-03', '88874026', 'Rua Cel. Pedro Benedet, 134 - Pinheirinho', 'Criciúma', 'SC', NULL, 'concluida'),
  (4, 20, 'entrega', '2025-08-09', '2025-08-09', '88885065', 'Rua Marechal Floriano, 185 - Sala 2 - Comerciário', 'Criciúma', 'SC', NULL, 'concluida'),
  (4, 9, 'retirada', '2025-12-09', '2025-12-09', '88885065', 'Rua Marechal Floriano, 185 - Sala 2 - Comerciário', 'Criciúma', 'SC', NULL, 'concluida'),
  (5, 9, 'entrega', '2025-09-04', '2025-09-04', '88848052', 'Av. Universitária, 168 - Michel', 'Criciúma', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (5, 10, 'retirada', '2025-12-04', '2025-12-04', '88848052', 'Av. Universitária, 168 - Michel', 'Criciúma', 'SC', NULL, 'concluida'),
  (6, 10, 'entrega', '2025-09-30', '2025-09-30', '88859091', 'Rua Seis de Janeiro, 219 - Sala 2 - Centro', 'Içara', 'SC', NULL, 'concluida'),
  (6, 11, 'retirada', '2026-03-31', '2026-03-31', '88859091', 'Rua Seis de Janeiro, 219 - Sala 2 - Centro', 'Içara', 'SC', NULL, 'concluida'),
  (7, 11, 'entrega', '2025-11-11', '2025-11-11', '88822078', 'Rua Joaquim Nabuco, 202 - Apto 603 - Santa Bárbara', 'Criciúma', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (7, 12, 'retirada', '2026-01-11', '2026-01-11', '88822078', 'Rua Joaquim Nabuco, 202 - Apto 603 - Santa Bárbara', 'Criciúma', 'SC', NULL, 'concluida'),
  (8, 12, 'entrega', '2025-11-30', '2025-11-30', '88970130', 'Rua Henrique Lage, 270 - Centro', 'Araranguá', 'SC', NULL, 'concluida'),
  (9, 20, 'entrega', '2026-01-07', '2026-01-07', '88896104', 'Rua Santo Antônio, 236 - Centro', 'Içara', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (9, 9, 'retirada', '2026-04-10', '2026-04-10', '88896104', 'Rua Santo Antônio, 236 - Centro', 'Içara', 'SC', NULL, 'concluida'),
  (10, 9, 'entrega', '2026-01-31', '2026-01-31', '88744156', 'Rua Cel. Pedro Benedet, 304 - Apto 1201 - Centro', 'Tubarão', 'SC', NULL, 'concluida'),
  (10, 10, 'retirada', '2026-06-01', '2026-06-01', '88744156', 'Rua Cel. Pedro Benedet, 304 - Apto 1201 - Centro', 'Tubarão', 'SC', NULL, 'concluida'),
  (11, 10, 'entrega', '2026-03-02', '2026-03-02', '88833117', 'Rua Desembargador Pedro Silva, 253 - Apto 902 - Próspera', 'Criciúma', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (11, 11, 'retirada', '2026-05-02', '2026-05-02', '88833117', 'Rua Desembargador Pedro Silva, 253 - Apto 902 - Próspera', 'Criciúma', 'SC', NULL, 'concluida'),
  (12, 11, 'entrega', '2026-04-14', '2026-04-14', '88807143', 'Av. Centenário, 287 - Rio Maina', 'Criciúma', 'SC', NULL, 'concluida'),
  (12, 12, 'retirada', '2026-11-24', NULL, '88807143', 'Av. Centenário, 287 - Rio Maina', 'Criciúma', 'SC', 'Contrato vencido - aguardando contato com o cliente', 'agendada'),
  (13, 12, 'entrega', '2026-04-30', '2026-04-30', '88855195', 'Rua Marechal Floriano, 355 - Sala 2 - Centro', 'Nova Veneza', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (14, 20, 'entrega', '2026-06-09', '2026-06-09', '88881169', 'Rua João Pessoa, 321 - São Luiz', 'Criciúma', 'SC', NULL, 'concluida'),
  (14, 9, 'retirada', '2026-09-09', '2026-09-09', '88881169', 'Rua João Pessoa, 321 - São Luiz', 'Criciúma', 'SC', NULL, 'concluida'),
  (15, 9, 'entrega', '2026-06-30', '2026-06-30', '88818182', 'Av. Universitária, 338 - Centro', 'Forquilhinha', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (15, 10, 'retirada', '2026-11-24', NULL, '88818182', 'Av. Universitária, 338 - Centro', 'Forquilhinha', 'SC', 'Contrato vencido - aguardando contato com o cliente', 'agendada'),
  (16, 10, 'entrega', '2026-07-19', '2026-07-19', '88866234', 'Rua Santo Antônio, 406 - Apto 1803 - Próspera', 'Criciúma', 'SC', NULL, 'concluida'),
  (17, 11, 'entrega', '2026-08-04', '2026-08-04', '88892208', 'Rua Joaquim Nabuco, 372 - Centro', 'Cocal do Sul', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (17, 12, 'retirada', '2026-10-04', '2026-10-04', '88892208', 'Rua Joaquim Nabuco, 372 - Centro', 'Cocal do Sul', 'SC', NULL, 'concluida'),
  (18, 12, 'entrega', '2026-08-31', '2026-08-31', '88829221', 'Rua Seis de Janeiro, 389 - Pio Corrêa', 'Criciúma', 'SC', NULL, 'concluida'),
  (19, 20, 'entrega', '2026-10-09', '2026-10-09', '88840260', 'Rua Henrique Lage, 440 - Centro', 'Urussanga', 'SC', 'Cliente orientado sobre o uso', 'concluida'),
  (20, 9, 'entrega', '2026-11-02', '2026-11-02', '88803247', 'Rua Desembargador Pedro Silva, 423 - Centro', 'Morro da Fumaça', 'SC', NULL, 'concluida');
GO

-- conferencia: quantidade de linhas por tabela antes do COMMIT
SELECT 'fornecedores' AS tabela, COUNT(*) AS linhas FROM fornecedores UNION ALL
SELECT 'funcoes', COUNT(*) FROM funcoes UNION ALL
SELECT 'funcionarios', COUNT(*) FROM funcionarios UNION ALL
SELECT 'clientes', COUNT(*) FROM clientes UNION ALL
SELECT 'clientes_pf', COUNT(*) FROM clientes_pf UNION ALL
SELECT 'clientes_pj', COUNT(*) FROM clientes_pj UNION ALL
SELECT 'equipamentos', COUNT(*) FROM equipamentos UNION ALL
SELECT 'valores_locacao', COUNT(*) FROM valores_locacao UNION ALL
SELECT 'contratos', COUNT(*) FROM contratos UNION ALL
SELECT 'itens_contrato', COUNT(*) FROM itens_contrato UNION ALL
SELECT 'financeiro', COUNT(*) FROM financeiro UNION ALL
SELECT 'manutencoes', COUNT(*) FROM manutencoes UNION ALL
SELECT 'orcamentos', COUNT(*) FROM orcamentos UNION ALL
SELECT 'chamados', COUNT(*) FROM chamados UNION ALL
SELECT 'logistica', COUNT(*) FROM logistica;
GO

-- @@TRANCOUNT tem que ser 1 (a transação aberta no começo)
SELECT @@TRANCOUNT AS transacoes_abertas;
GO
COMMIT;
GO