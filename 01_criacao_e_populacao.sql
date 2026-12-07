-- =====================================================================
-- EventosCeres - Sistema de Gerenciamento de Eventos
-- Script 1: criação do banco, das tabelas e inserção dos registros
-- Banco de Dados I - Sistemas de Informação - IF Goiano Campus Ceres
-- Prof. Paulo Henrique Araujo
-- =====================================================================

-- Apaga o banco se ele já existir, assim o script pode ser rodado
-- de novo do zero sem dar erro.
DROP DATABASE IF EXISTS eventos_ceres;

CREATE DATABASE eventos_ceres
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;

USE eventos_ceres;


-- ---------------------------------------------------------------------
-- 1) CRIAÇÃO DAS TABELAS
-- A ordem importa: primeiro as tabelas que não dependem de ninguém
-- (categoria, local_evento, organizador, participante), depois evento
-- e por último inscricao, que depende de evento e de participante.
-- ---------------------------------------------------------------------

-- Tipos de evento (tecnologia, agropecuária, saúde...)
CREATE TABLE categoria (
  id_categoria INT AUTO_INCREMENT,
  nome         VARCHAR(50)  NOT NULL,
  descricao    VARCHAR(150),
  PRIMARY KEY (id_categoria),
  UNIQUE (nome)
);

-- Lugares onde os eventos acontecem
CREATE TABLE local_evento (
  id_local   INT AUTO_INCREMENT,
  nome       VARCHAR(100) NOT NULL,
  endereco   VARCHAR(150) NOT NULL,
  cidade     VARCHAR(60)  NOT NULL,
  capacidade INT          NOT NULL,
  PRIMARY KEY (id_local),
  CHECK (capacidade > 0)
);

-- Quem organiza o evento (coordenação, centro acadêmico, prefeitura...)
CREATE TABLE organizador (
  id_organizador INT AUTO_INCREMENT,
  nome           VARCHAR(100) NOT NULL,
  email          VARCHAR(100) NOT NULL,
  telefone       VARCHAR(15),
  PRIMARY KEY (id_organizador),
  UNIQUE (email)
);

-- Pessoas que se inscrevem nos eventos
CREATE TABLE participante (
  id_participante INT AUTO_INCREMENT,
  nome            VARCHAR(100) NOT NULL,
  cpf             CHAR(14)     NOT NULL,
  email           VARCHAR(100) NOT NULL,
  telefone        VARCHAR(15),
  cidade          VARCHAR(60)  NOT NULL,
  data_nascimento DATE,
  PRIMARY KEY (id_participante),
  UNIQUE (cpf),
  UNIQUE (email)
);

-- Tabela principal: cada evento tem UMA categoria, acontece em UM local
-- e é organizado por UM organizador.
CREATE TABLE evento (
  id_evento       INT AUTO_INCREMENT,
  titulo          VARCHAR(120)  NOT NULL,
  descricao       VARCHAR(255),
  data_evento     DATE          NOT NULL,
  hora_inicio     TIME          NOT NULL,
  valor_inscricao DECIMAL(8,2)  NOT NULL DEFAULT 0.00,
  vagas           INT           NOT NULL,
  status          VARCHAR(20)   NOT NULL DEFAULT 'Aberto',
  id_categoria    INT           NOT NULL,
  id_local        INT           NOT NULL,
  id_organizador  INT           NOT NULL,
  PRIMARY KEY (id_evento),
  FOREIGN KEY (id_categoria)   REFERENCES categoria (id_categoria),
  FOREIGN KEY (id_local)       REFERENCES local_evento (id_local),
  FOREIGN KEY (id_organizador) REFERENCES organizador (id_organizador),
  CHECK (valor_inscricao >= 0),
  CHECK (vagas > 0)
);

-- Liga participante e evento (relacionamento N:N).
-- Um participante pode se inscrever em vários eventos e um evento
-- pode ter vários participantes. O UNIQUE impede que a mesma pessoa
-- se inscreva duas vezes no mesmo evento.
CREATE TABLE inscricao (
  id_inscricao     INT AUTO_INCREMENT,
  id_evento        INT          NOT NULL,
  id_participante  INT          NOT NULL,
  data_inscricao   DATE         NOT NULL,
  status_pagamento VARCHAR(20)  NOT NULL DEFAULT 'Pendente',
  valor_pago       DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (id_inscricao),
  FOREIGN KEY (id_evento)       REFERENCES evento (id_evento),
  FOREIGN KEY (id_participante) REFERENCES participante (id_participante),
  UNIQUE (id_evento, id_participante),
  CHECK (valor_pago >= 0)
);


-- ---------------------------------------------------------------------
-- 2) INSERÇÃO DOS DADOS
-- Os dados são fictícios, mas pensados para a região de Ceres.
-- Algumas tabelas têm mais de 10 registros porque no script 2 a gente
-- exclui alguns, e mesmo assim continua com pelo menos 10.
-- ---------------------------------------------------------------------

INSERT INTO categoria (nome, descricao) VALUES
('Tecnologia',       'Eventos sobre programação, sistemas e informática'),
('Agropecuária',     'Dias de campo, exposições e palestras do setor rural'),
('Saúde',            'Palestras e campanhas sobre saúde física e mental'),
('Educação',         'Formações para professores e estudantes'),
('Meio Ambiente',    'Atividades sobre preservação e natureza'),
('Cultura',          'Saraus, shows, teatro e apresentações artísticas'),
('Esporte',          'Torneios, corridas e competições esportivas'),
('Empreendedorismo', 'Feiras e palestras sobre negócios'),
('Gastronomia',      'Festivais e oficinas de culinária'),
('Ciências',         'Mostras científicas e apresentações de pesquisa');

INSERT INTO local_evento (nome, endereco, cidade, capacidade) VALUES
('Auditório do IF Goiano',            'Rodovia GO-154, Km 218',        'Ceres',               300),
('Laboratório de Informática 1',      'Rodovia GO-154, Km 218',        'Ceres',                40),
('Centro Cultural de Ceres',          'Rua 10, nº 450, Centro',        'Ceres',               500),
('Parque de Exposições de Ceres',     'Av. Bernardo Sayão, s/n',       'Ceres',              2000),
('Ginásio Municipal de Rialma',       'Rua Goiás, nº 120',             'Rialma',              800),
('Salão Paroquial de Rubiataba',      'Praça da Matriz, nº 15',        'Rubiataba',           150),
('Auditório da UEG Goianésia',        'Av. Brasil, nº 1200',           'Goianésia',           250),
('Fazenda-Escola do IF Goiano',       'Zona Rural, GO-154',            'Ceres',               120),
('Câmara Municipal de Carmo',         'Rua Principal, nº 80',          'Carmo do Rio Verde',  100),
('Praça Cívica de Uruana',            'Praça Cívica, Centro',          'Uruana',             1000);

INSERT INTO organizador (nome, email, telefone) VALUES
('Coordenação de Sistemas de Informação', 'coord.si@ifgoiano.edu.br',      '(62) 3307-7100'),
('Centro Acadêmico de Zootecnia',         'cazootecnia.ceres@gmail.com',   '(62) 99811-2034'),
('Secretaria de Cultura de Ceres',        'cultura@ceres.go.gov.br',       '(62) 3323-1500'),
('Associação Comercial de Ceres',         'contato@acceres.com.br',        '(62) 3323-2211'),
('Atlética IF Goiano Ceres',              'atletica.ifceres@gmail.com',    '(62) 99654-7788'),
('Grupo de Pesquisa em Ecologia',         'ecologia.ceres@ifgoiano.edu.br','(62) 3307-7150'),
('Sindicato Rural de Ceres',              'sindicatorural@ceres.com.br',   '(62) 3323-4040'),
('Clube de Programação CodeCeres',        'codeceres@gmail.com',           '(62) 99123-4567'),
('Liga Acadêmica de Saúde Mental',        'ligasaudemental@gmail.com',     '(62) 99876-5432'),
('Núcleo de Gastronomia do Vale',         'gastrovale@gmail.com',          '(62) 99345-6789');

INSERT INTO participante (nome, cpf, email, telefone, cidade, data_nascimento) VALUES
('Ana Clara Mendes',        '101.202.303-01', 'anaclara.mendes@gmail.com',   '(62) 99101-0001', 'Ceres',              '2004-03-15'),
('Bruno Henrique Alves',    '102.203.304-02', 'brunoh.alves@hotmail.com',    '(62) 99102-0002', 'Rialma',             '2003-07-22'),
('Carla Fernanda Souza',    '103.204.305-03', 'carlafsouza@gmail.com',       '(62) 99103-0003', 'Ceres',              '2005-01-09'),
('Diego Martins Rocha',     '104.205.306-04', 'diego.rocha@outlook.com',     '(62) 99104-0004', 'Rubiataba',          '2001-11-30'),
('Eduarda Lima Pereira',    '105.206.307-05', 'eduarda.lp@gmail.com',        '(62) 99105-0005', 'Goianésia',          '2004-09-12'),
('Felipe Augusto Nunes',    '106.207.308-06', 'felipe.nunes@gmail.com',      '(62) 99106-0006', 'Ceres',              '2002-05-03'),
('Gabriela Santos Silva',   '107.208.309-07', 'gabi.santos@hotmail.com',     '(62) 99107-0007', 'Uruana',             '2006-02-18'),
('Henrique Oliveira Costa', '108.209.310-08', 'henrique.oc@gmail.com',       '(62) 99108-0008', 'Carmo do Rio Verde', '1999-08-25'),
('Isabela Rodrigues Faria', '109.210.311-09', 'isabela.faria@gmail.com',     '(62) 99109-0009', 'Ceres',              '2005-06-07'),
('João Pedro Barbosa',      '110.211.312-10', 'jp.barbosa@outlook.com',      '(62) 99110-0010', 'Rialma',             '2003-12-14'),
('Larissa Moreira Dias',    '111.212.313-11', 'larissa.mdias@gmail.com',     '(62) 99111-0011', 'Itapaci',            '2004-10-01'),
('Marcos Vinícius Teixeira','112.213.314-12', 'marcosv.teixeira@gmail.com',  '(62) 99112-0012', 'Nova Glória',        '2000-04-20');

-- Status usados: 'Aberto', 'Realizado' e 'Cancelado'.
-- Os eventos 8 e 9 já passaram mas ainda estão como 'Aberto' de propósito:
-- eles serão corrigidos com UPDATE no script 2.
INSERT INTO evento (titulo, descricao, data_evento, hora_inicio, valor_inscricao, vagas, status, id_categoria, id_local, id_organizador) VALUES
('Semana de Sistemas de Informação 2026', 'Palestras e minicursos do curso de SI',              '2026-05-18', '19:00:00',  0.00,  300, 'Realizado', 1,  1, 1),
('Workshop de Banco de Dados com MySQL',  'Prática de modelagem e SQL no Workbench',            '2026-06-10', '14:00:00', 25.00,   40, 'Realizado', 1,  2, 1),
('Dia de Campo: Manejo de Pastagens',     'Demonstração de manejo e adubação de pastagens',     '2026-07-22', '08:00:00', 15.00,  120, 'Realizado', 2,  8, 2),
('Festival Gastronômico do Vale',         'Barracas de comidas típicas da região',              '2026-08-15', '18:00:00', 30.00, 1000, 'Realizado', 9, 10, 10),
('Torneio Interclasses de Futsal',        'Campeonato entre as turmas do campus',               '2026-09-05', '08:00:00', 10.00,  800, 'Realizado', 7,  5, 5),
('Minicurso de Python para Iniciantes',   'Lógica de programação com Python',                   '2026-10-08', '19:00:00', 20.00,   40, 'Realizado', 1,  2, 8),
('Palestra: Saúde Mental na Universidade','Roda de conversa com psicólogos convidados',         '2026-10-20', '19:30:00',  0.00,  250, 'Realizado', 3,  7, 9),
('Exposição Agropecuária de Ceres',       'Exposição de animais, máquinas e leilões',           '2026-11-12', '09:00:00', 40.00, 2000, 'Aberto',    2,  4, 7),
('Feira do Empreendedor',                 'Estandes de pequenos negócios da cidade',            '2026-11-28', '14:00:00',  0.00,  500, 'Aberto',    8,  3, 4),
('Mostra de Ciências do Vale',            'Apresentação de trabalhos de alunos da região',      '2026-12-12', '08:00:00',  0.00,  300, 'Aberto',   10,  1, 6),
('Workshop de Fotografia de Natureza',    'Técnicas de fotografia em trilha na fazenda-escola', '2026-12-18', '14:00:00', 35.00,   30, 'Aberto',    5,  8, 6),
('Sarau Cultural de Fim de Ano',          'Música e poesia com artistas locais',                '2026-12-20', '19:00:00',  5.00,  150, 'Cancelado', 6,  6, 3);

-- Status de pagamento usados: 'Pago', 'Pendente', 'Isento' (evento gratuito)
-- e 'Cancelado' (a pessoa desistiu).
INSERT INTO inscricao (id_evento, id_participante, data_inscricao, status_pagamento, valor_pago) VALUES
-- Evento 1 (gratuito)
(1,  1, '2026-05-02', 'Isento',     0.00),
(1,  2, '2026-05-03', 'Isento',     0.00),
(1,  3, '2026-05-05', 'Isento',     0.00),
(1,  6, '2026-05-06', 'Isento',     0.00),
(1,  9, '2026-05-10', 'Isento',     0.00),
(1, 10, '2026-05-12', 'Isento',     0.00),
-- Evento 2 (R$ 25,00)
(2,  1, '2026-05-25', 'Pago',      25.00),
(2,  3, '2026-05-27', 'Pago',      25.00),
(2,  6, '2026-06-01', 'Pago',      25.00),
(2,  9, '2026-06-02', 'Cancelado',  0.00),
(2, 10, '2026-06-03', 'Pago',      25.00),
-- Evento 3 (R$ 15,00)
(3,  2, '2026-07-01', 'Pago',      15.00),
(3,  4, '2026-07-05', 'Pago',      15.00),
(3,  8, '2026-07-10', 'Pago',      15.00),
-- Evento 4 (R$ 30,00)
(4,  1, '2026-08-01', 'Pago',      30.00),
(4,  5, '2026-08-02', 'Pago',      30.00),
(4,  7, '2026-08-05', 'Pago',      30.00),
(4,  8, '2026-08-09', 'Pago',      30.00),
-- Evento 5 (R$ 10,00)
(5,  2, '2026-08-20', 'Pago',      10.00),
(5,  4, '2026-08-22', 'Cancelado',  0.00),
(5,  6, '2026-08-25', 'Pago',      10.00),
(5, 10, '2026-08-28', 'Pago',      10.00),
-- Evento 6 (R$ 20,00)
(6,  3, '2026-09-20', 'Pago',      20.00),
(6,  5, '2026-09-25', 'Pago',      20.00),
(6,  9, '2026-09-28', 'Pago',      20.00),
-- Evento 7 (gratuito)
(7,  1, '2026-10-05', 'Isento',     0.00),
(7,  5, '2026-10-06', 'Isento',     0.00),
(7,  7, '2026-10-10', 'Isento',     0.00),
-- Evento 8 (R$ 40,00) - o Bruno ainda não pagou
(8,  2, '2026-10-30', 'Pendente',   0.00),
(8,  4, '2026-11-01', 'Pago',      40.00),
(8,  8, '2026-11-03', 'Pago',      40.00),
-- Evento 9 (gratuito)
(9,  3, '2026-11-15', 'Isento',     0.00),
(9,  6, '2026-11-18', 'Isento',     0.00),
-- Evento 11 (R$ 35,00)
(11, 7, '2026-11-25', 'Pago',      35.00),
(11, 9, '2026-12-01', 'Pendente',   0.00);

-- Os eventos 10 e 12 ficaram sem inscrições de propósito
-- (aparecem na consulta com LEFT JOIN no script 2).

-- Conferindo quantos registros ficaram em cada tabela
-- (bom para tirar print como evidência da inserção)
SELECT COUNT(*) AS total_categorias    FROM categoria;
SELECT COUNT(*) AS total_locais        FROM local_evento;
SELECT COUNT(*) AS total_organizadores FROM organizador;
SELECT COUNT(*) AS total_participantes FROM participante;
SELECT COUNT(*) AS total_eventos       FROM evento;
SELECT COUNT(*) AS total_inscricoes    FROM inscricao;
