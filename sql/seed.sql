-- =============================================================================
-- Projeto FBD (UFC 2026.2) - Prof.a Livia Almada
-- Aplicacao: Portal de Transparencia e Participacao Cidada
-- Script de dados iniciais (seed.sql) para testes no PostgreSQL
-- =============================================================================

BEGIN;

-- 1. LOCALIDADES
INSERT INTO localidade (id, nome, tipo, municipio_referencia, estado_referencia) VALUES
(1, 'Aldeota',   'bairro',    'Fortaleza', 'CE'),
(2, 'Messejana', 'bairro',    'Fortaleza', 'CE'),
(3, 'Fortaleza', 'municipio', 'Fortaleza', 'CE');

-- 2. ORGAOS PUBLICOS
INSERT INTO orgao (id, nome, sigla, esfera, cnpj, email, site) VALUES
(1, 'Secretaria Municipal de Infraestrutura', 'SEINF', 'municipal', '07.954.605/0001-60', 'contato@seinf.fortaleza.ce.gov.br', 'https://seinf.fortaleza.ce.gov.br'),
(2, 'Secretaria da Saude do Estado do Ceara', 'SESA',  'estadual',  '07.954.571/0001-04', 'ouvidoria@saude.ce.gov.br',         'https://www.saude.ce.gov.br');

-- 3. CATEGORIAS
INSERT INTO categoria (id, nome, descricao) VALUES
(1, 'Infraestrutura', 'Obras viarias, drenagem e mobilidade urbana'),
(2, 'Saude',          'Reforma e construcao de unidades de saude e equipamentos'),
(3, 'Educacao',       'Escolas, creches e projetos educacionais');

-- 4. USUARIOS E HERANCA
INSERT INTO usuario (id, nome, email, senha) VALUES
(1, 'Maria Clara Oliveira', 'maria.clara@email.com',   'senha1234'),
(2, 'Joao Pedro Santos',    'joao.pedro@email.com',    'senha5678'),
(3, 'Carlos Eduardo Lima',  'carlos.lima@seinf.gov.br','serv12345'),
(4, 'Ana Beatriz Souza',    'ana.souza@portal.gov.br', 'mod123456'),
(5, 'Rafael Costa Nunes',   'rafael.nunes@portal.gov.br','adm123456');

INSERT INTO cidadao (id_usuario, cpf, data_nascimento, id_localidade) VALUES
(1, '111.222.333-44', '1998-05-14', 1),
(2, '555.666.777-88', '1995-11-22', 2);

INSERT INTO usuario_interno (id_usuario, matricula, situacao, perfil) VALUES
(3, 'MAT-2026-001', 'ativo', 'servidor'),
(4, 'MAT-2026-002', 'ativo', 'moderador'),
(5, 'MAT-2026-003', 'ativo', 'administrador');

INSERT INTO servidor (id_usuario, id_orgao) VALUES (3, 1);
INSERT INTO moderador (id_usuario) VALUES (4);
INSERT INTO administrador (id_usuario) VALUES (5);

-- 5. PROJETOS E LOCALIDADES ATENDIDAS
INSERT INTO projeto (id, titulo, descricao, objetivo, data_inicio, data_termino_prevista, orcamento_previsto, situacao, id_orgao, id_categoria) VALUES
(1, 'Drenagem e Pavimentacao da Av. Desembargador Moreira',
    'Substituicao de galerias pluviais e recapeamento asfaltico completo.',
    'Reduzir alagamentos no periodo chuvoso e melhorar o fluxo viario.',
    '2026-02-01', '2026-12-20', 2500000.00, 'em andamento', 1, 1),
(2, 'Modernizacao da UPA Messejana',
    'Ampliacao da ala de observacao e aquisicao de novos equipamentos medicos.',
    'Aumentar a capacidade de atendimento de urgencia em 40%.',
    '2025-08-10', '2026-05-30', 1800000.00, 'concluido', 2, 2);

INSERT INTO projeto_localidade (id_projeto, id_localidade) VALUES
(1, 1),
(1, 3),
(2, 2);

-- 6. HISTORICO DE ATUALIZACAO DE ANDAMENTO (Entidade Fraca)
INSERT INTO atualizacao_andamento (id_projeto, n_sequencial, data_atualizacao, nova_situacao, percentual, texto, id_servidor) VALUES
(1, 1, '2026-03-01', 'em andamento', 25.00, 'Escavacao e instalacao inicial das galerias concluidas.', 3),
(1, 2, '2026-06-15', 'em andamento', 55.00, 'Trecho norte drenado; iniciada a etapa de pavimentacao.', 3),
(2, 1, '2026-05-30', 'concluido',   100.00, 'Obra entregue e novos equipamentos em operacao.', 3);

-- 7. RECURSOS FINANCEIROS
INSERT INTO recurso (id, id_projeto, valor, data_repasse, fonte, n_documento_origem, observacoes) VALUES
(1, 1, 1500000.00, '2026-01-25', 'municipal', 'DOT-MUN-2026-010', 'Primeira parcela do tesouro municipal'),
(2, 1, 1000000.00, '2026-04-10', 'federal',   'CONV-FED-2026-088', 'Repasse via convenio de infraestrutura'),
(3, 2, 1800000.00, '2025-08-01', 'estadual',  'DOT-EST-2025-412', 'Dotacao integral para a UPA Messejana');

-- 8. FORNECEDORES E TELEFONES (Multivalorado)
INSERT INTO fornecedor (id, nome_razao_social, cpf_cnpj, tipo_pessoa, municipio, email) VALUES
(1, 'Construtora Ceara Forte Ltda', '12.345.678/0001-90', 'juridica', 'Fortaleza', 'contato@cearaforte.com.br'),
(2, 'Marcos Antonio Engenharia ME', '98.765.432/0001-10', 'juridica', 'Caucaia',   'marcos.eng@email.com');

INSERT INTO fornecedor_telefone (id_fornecedor, telefone) VALUES
(1, '(85) 3222-1000'),
(1, '(85) 99988-7766'),
(2, '(85) 98877-6655');

-- 9. CONTRATOS E DESPESAS
INSERT INTO contrato (n_contrato, id_projeto, id_fornecedor, objeto, valor_contratado, data_assinatura, vigencia_final, modalidade) VALUES
('CT-2026-001', 1, 1, 'Execucao de obras de drenagem e pavimentacao', 2400000.00, '2026-01-28', '2027-01-28', 'concorrencia'),
('CT-2025-042', 2, 2, 'Reforma eletrica e climatizacao da UPA',     1750000.00, '2025-08-05', '2026-06-30', 'pregao');

INSERT INTO despesa (id, id_projeto, id_fornecedor, descricao, valor, data_pagamento, n_empenho, categoria_despesa) VALUES
(1, 1, 1, 'Medicao 01 - galerias pluviais e base',  650000.00, '2026-03-15', 'EMP-2026-101', 'obra'),
(2, 2, 2, 'Pagamento final reforma e climatizacao', 920000.00, '2026-05-25', 'EMP-2026-205', 'servico');

-- 10. DOCUMENTOS
INSERT INTO documento (id, id_projeto, id_servidor, titulo, tipo, arquivo, data_documento) VALUES
(1, 1, 3, 'Edital de Concorrencia 001/2026', 'edital',   'uploads/edital_001_2026.pdf', '2026-01-10'),
(2, 1, 3, 'Contrato CT-2026-001 Assinado',   'contrato', 'uploads/contrato_ct_2026_001.pdf', '2026-01-28');

-- 11. PARTICIPACAO CIDADA: ACOMPANHAMENTO, AVALIACAO, COMENTARIOS E DENUNCIAS
INSERT INTO acompanhamento (id_cidadao, id_projeto, data_inicio, notifica_email) VALUES
(1, 1, '2026-02-05', TRUE),
(2, 1, '2026-02-10', FALSE);

INSERT INTO avaliacao (id_cidadao, id_projeto, nota, justificativa, data_avaliacao) VALUES
(1, 1, 4, 'Obra avancando bem, sinalizacao adequada.', '2026-06-20'),
(2, 2, 5, 'Atendimento melhorou muito apos a reforma.', '2026-06-05');

INSERT INTO comentario (id, id_cidadao, id_projeto, id_comentario_origem, texto, situacao) VALUES
(1, 1, 1, NULL, 'Quando comeca o asfaltamento da quadra perto da praca?', 'visivel'),
(2, 2, 1, 1,    'Pelo cronograma da SEINF, deve iniciar na proxima semana.', 'visivel'),
(3, 2, 2, NULL, 'Comentario improprio para teste de moderacao.', 'oculto');

INSERT INTO denuncia_comentario (id_cidadao, id_comentario, motivo, id_moderador, decisao, justificativa, data_decisao) VALUES
(2, 1, 'outro',  4, 'manter',  'Duvida legitima do cidadao, nao viola regras.', CURRENT_TIMESTAMP),
(1, 3, 'ofensa', 4, 'ocultar', 'Linguagem inadequada conforme termos de uso.',   CURRENT_TIMESTAMP);

-- 12. MANIFESTACOES, ANEXOS E TRAMITACAO
INSERT INTO manifestacao (protocolo, id_cidadao, id_projeto, tipo, assunto, descricao, data_registro, anonima, situacao) VALUES
('PROT-2026-0001', 1,    1, 'reclamacao', 'Poeira excessiva no trecho 2', 'Solicito caminhão pipa para reduzir poeira durante a obra.', CURRENT_TIMESTAMP - INTERVAL '40 days', FALSE, 'aberta'),
('PROT-2026-0002', NULL, 2, 'elogio',     'Agilidade na entrega da UPA',  'A reforma ficou excelente e dentro do prazo.',              CURRENT_TIMESTAMP - INTERVAL '10 days', TRUE,  'respondida');

INSERT INTO manifestacao_anexo (id_anexo, protocolo_manifestacao, arquivo) VALUES
(1, 'PROT-2026-0001', 'uploads/foto_poeira_trecho2.jpg'),
(2, 'PROT-2026-0002', 'uploads/foto_upa_inaugurada.jpg');

INSERT INTO tramitacao (protocolo_manifestacao, n_sequencial, id_servidor, data_tramitacao, texto_resposta, nova_situacao) VALUES
('PROT-2026-0002', 1, 3, CURRENT_TIMESTAMP - INTERVAL '5 days', 'Agradecemos o registro. Seguimos monitorando os servicos.', 'respondida');

-- Sincronizar sequences SERIAL com os IDs inseridos manualmente
SELECT setval(pg_get_serial_sequence('localidade', 'id'), COALESCE((SELECT MAX(id) FROM localidade), 1));
SELECT setval(pg_get_serial_sequence('orgao', 'id'), COALESCE((SELECT MAX(id) FROM orgao), 1));
SELECT setval(pg_get_serial_sequence('categoria', 'id'), COALESCE((SELECT MAX(id) FROM categoria), 1));
SELECT setval(pg_get_serial_sequence('usuario', 'id'), COALESCE((SELECT MAX(id) FROM usuario), 1));
SELECT setval(pg_get_serial_sequence('projeto', 'id'), COALESCE((SELECT MAX(id) FROM projeto), 1));
SELECT setval(pg_get_serial_sequence('recurso', 'id'), COALESCE((SELECT MAX(id) FROM recurso), 1));
SELECT setval(pg_get_serial_sequence('fornecedor', 'id'), COALESCE((SELECT MAX(id) FROM fornecedor), 1));
SELECT setval(pg_get_serial_sequence('despesa', 'id'), COALESCE((SELECT MAX(id) FROM despesa), 1));
SELECT setval(pg_get_serial_sequence('documento', 'id'), COALESCE((SELECT MAX(id) FROM documento), 1));
SELECT setval(pg_get_serial_sequence('comentario', 'id'), COALESCE((SELECT MAX(id) FROM comentario), 1));
SELECT setval(pg_get_serial_sequence('manifestacao_anexo', 'id_anexo'), COALESCE((SELECT MAX(id_anexo) FROM manifestacao_anexo), 1));

COMMIT;

-- Consultas rapidas para validar as Views (atributos derivados):
SELECT * FROM vw_projeto_resumo;
SELECT * FROM vw_manifestacao_status;
