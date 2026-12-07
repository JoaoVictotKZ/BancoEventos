-- =====================================================================
-- EventosCeres - Sistema de Gerenciamento de Eventos
-- Script 2: atualizações (UPDATE), exclusões (DELETE) e consultas
-- Rodar DEPOIS do script 01_criacao_e_populacao.sql
-- =====================================================================

USE eventos_ceres;

-- O MySQL Workbench vem com o "Safe Update Mode" ligado, que bloqueia
-- UPDATE e DELETE quando o WHERE não usa a chave primária (erro 1175).
-- Como alguns comandos abaixo filtram por outras colunas, desligamos aqui.
SET SQL_SAFE_UPDATES = 0;


-- =====================================================================
-- PARTE 1 - ATUALIZAÇÕES (UPDATE)
-- Antes e depois de cada UPDATE tem um SELECT para mostrar a mudança.
-- =====================================================================

-- UPDATE 1: o Bruno (participante 2) pagou a inscrição da
-- Exposição Agropecuária (evento 8), que estava pendente.
SELECT * FROM inscricao WHERE id_evento = 8 AND id_participante = 2;

UPDATE inscricao
SET status_pagamento = 'Pago',
    valor_pago = 40.00
WHERE id_evento = 8 AND id_participante = 2;

SELECT * FROM inscricao WHERE id_evento = 8 AND id_participante = 2;


-- UPDATE 2: eventos que já aconteceram mas continuam como 'Aberto'
-- passam para 'Realizado'. Considerando a data de hoje (07/12/2026),
-- isso pega a Exposição Agropecuária e a Feira do Empreendedor.
SELECT id_evento, titulo, data_evento, status FROM evento WHERE status = 'Aberto';

UPDATE evento
SET status = 'Realizado'
WHERE status = 'Aberto' AND data_evento < '2026-12-07';

SELECT id_evento, titulo, data_evento, status FROM evento ORDER BY data_evento;


-- UPDATE 3: a Mostra de Ciências (evento 10) foi adiada uma semana e
-- teve o número de vagas aumentado.
SELECT id_evento, titulo, data_evento, vagas FROM evento WHERE id_evento = 10;

UPDATE evento
SET data_evento = '2026-12-19',
    vagas = 350
WHERE id_evento = 10;

SELECT id_evento, titulo, data_evento, vagas FROM evento WHERE id_evento = 10;


-- UPDATE 4: o organizador CodeCeres trocou de e-mail.
SELECT * FROM organizador WHERE nome LIKE '%CodeCeres%';

UPDATE organizador
SET email = 'contato.codeceres@gmail.com'
WHERE nome LIKE '%CodeCeres%';

SELECT * FROM organizador WHERE nome LIKE '%CodeCeres%';


-- =====================================================================
-- PARTE 2 - EXCLUSÕES (DELETE)
-- Obs.: as chaves estrangeiras impedem excluir um evento ou participante
-- que ainda tenha inscrições. Por isso as exclusões abaixo foram
-- pensadas respeitando essa regra.
-- =====================================================================

-- DELETE 1: limpar as inscrições canceladas (pessoas que desistiram).
SELECT * FROM inscricao WHERE status_pagamento = 'Cancelado';

DELETE FROM inscricao
WHERE status_pagamento = 'Cancelado';

SELECT COUNT(*) AS total_inscricoes FROM inscricao;


-- DELETE 2: o Sarau Cultural (evento 12) foi cancelado e não tem nenhuma
-- inscrição, então pode sair do sistema.
SELECT id_evento, titulo, status FROM evento WHERE status = 'Cancelado';

DELETE FROM evento
WHERE status = 'Cancelado' AND id_evento = 12;

SELECT id_evento, titulo, status FROM evento;


-- DELETE 3: o participante Marcos (id 12) pediu para ter o cadastro
-- removido. Ele nunca se inscreveu em nenhum evento.
SELECT * FROM participante WHERE id_participante = 12;

DELETE FROM participante
WHERE id_participante = 12;

SELECT id_participante, nome FROM participante;


-- Teste (deixado comentado): tentar apagar um participante que TEM
-- inscrições dá erro de chave estrangeira, o que mostra que o banco
-- protege os dados. Pode ser rodado na apresentação para mostrar o erro.
-- DELETE FROM participante WHERE id_participante = 1;


-- =====================================================================
-- PARTE 3 - CONSULTAS
-- =====================================================================

-- CONSULTA 1 - Qual é a agenda de eventos, do mais antigo para o mais recente?
-- Recursos: SELECT, ORDER BY
SELECT titulo, data_evento, hora_inicio, status
FROM evento
ORDER BY data_evento;


-- CONSULTA 2 - Quais são os 5 eventos com a inscrição mais cara?
-- Recursos: SELECT, ORDER BY DESC, LIMIT
SELECT titulo, valor_inscricao
FROM evento
ORDER BY valor_inscricao DESC
LIMIT 5;


-- CONSULTA 3 - De quais cidades vêm os participantes cadastrados?
-- Recursos: DISTINCT, ORDER BY
SELECT DISTINCT cidade
FROM participante
ORDER BY cidade;


-- CONSULTA 4 - Quais eventos já aconteceram e foram gratuitos?
-- Recursos: WHERE, AND
SELECT titulo, data_evento, valor_inscricao
FROM evento
WHERE status = 'Realizado' AND valor_inscricao = 0;


-- CONSULTA 5 - Quais eventos são workshops ou minicursos?
-- Recursos: LIKE, OR
SELECT titulo, data_evento, valor_inscricao
FROM evento
WHERE titulo LIKE 'Workshop%' OR titulo LIKE 'Minicurso%';


-- CONSULTA 6 - Quais eventos acontecem entre outubro e dezembro de 2026?
-- Recursos: BETWEEN, ORDER BY
SELECT titulo, data_evento, status
FROM evento
WHERE data_evento BETWEEN '2026-10-01' AND '2026-12-31'
ORDER BY data_evento;


-- CONSULTA 7 - Quantos participantes estão cadastrados no sistema?
-- Recursos: COUNT
SELECT COUNT(*) AS total_participantes
FROM participante;


-- CONSULTA 8 - Quanto foi arrecadado no total com as inscrições pagas?
-- Recursos: SUM, WHERE
SELECT SUM(valor_pago) AS total_arrecadado
FROM inscricao
WHERE status_pagamento = 'Pago';


-- CONSULTA 9 - Considerando só os eventos pagos, qual é o valor médio,
-- o mais caro e o mais barato da inscrição?
-- Recursos: AVG, MAX, MIN, WHERE
SELECT AVG(valor_inscricao) AS valor_medio,
       MAX(valor_inscricao) AS mais_caro,
       MIN(valor_inscricao) AS mais_barato
FROM evento
WHERE valor_inscricao > 0;


-- CONSULTA 10 - Quantos eventos cada categoria tem?
-- Recursos: INNER JOIN, COUNT, GROUP BY, ORDER BY
SELECT c.nome AS categoria, COUNT(e.id_evento) AS qtd_eventos
FROM categoria c
INNER JOIN evento e ON e.id_categoria = c.id_categoria
GROUP BY c.nome
ORDER BY qtd_eventos DESC;


-- CONSULTA 11 - Quem está inscrito em cada evento, onde o evento acontece
-- e qual a situação do pagamento?
-- Recursos: INNER JOIN (4 tabelas), ORDER BY
SELECT e.titulo AS evento,
       l.nome   AS local,
       p.nome   AS participante,
       i.status_pagamento
FROM inscricao i
INNER JOIN evento       e ON e.id_evento       = i.id_evento
INNER JOIN participante p ON p.id_participante = i.id_participante
INNER JOIN local_evento l ON l.id_local        = e.id_local
ORDER BY e.titulo, p.nome;


-- CONSULTA 12 - Quantos inscritos e quanto cada evento arrecadou,
-- incluindo os eventos que ainda não têm nenhuma inscrição?
-- Recursos: LEFT JOIN, COUNT, SUM, GROUP BY, ORDER BY
-- (com INNER JOIN, a Mostra de Ciências não apareceria, porque ela
-- não tem inscrições. O LEFT JOIN mostra ela com 0 inscritos e o
-- arrecadado como NULL, porque não existe nenhum valor para somar.)
SELECT e.titulo,
       COUNT(i.id_inscricao) AS qtd_inscritos,
       SUM(i.valor_pago)     AS arrecadado
FROM evento e
LEFT JOIN inscricao i ON i.id_evento = e.id_evento
GROUP BY e.id_evento, e.titulo
ORDER BY qtd_inscritos DESC;
