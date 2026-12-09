-- =============================================================================
-- Projeto FBD (UFC 2026.2) - Prof.a Livia Almada
-- Aplicacao: Portal de Transparencia e Participacao Cidada
-- Equipe: Moaci Costa (RF01-RF10) e Ariel Andrade (RF11-RF20)
-- Banco de Dados: PostgreSQL
-- =============================================================================

-- =============================================================================
-- 1. ESTRUTURA INSTITUCIONAL E LOCALIDADES (RF01, RF02, RF05)
-- =============================================================================

CREATE TABLE localidade (
    id                    SERIAL PRIMARY KEY,
    nome                  VARCHAR(120) NOT NULL,
    tipo                  VARCHAR(20)  NOT NULL
                          CHECK (tipo IN ('bairro', 'municipio', 'regiao')),
    municipio_referencia  VARCHAR(120) NOT NULL DEFAULT '',
    estado_referencia     CHAR(2)      NOT NULL DEFAULT 'CE',
    CONSTRAINT uq_localidade_nome_tipo_mun UNIQUE (nome, tipo, municipio_referencia)
);

CREATE TABLE orgao (
    id      SERIAL PRIMARY KEY,
    nome    VARCHAR(150) NOT NULL,
    sigla   VARCHAR(20)  NOT NULL,
    esfera  VARCHAR(20)  NOT NULL
            CHECK (esfera IN ('municipal', 'estadual', 'federal')),
    cnpj    VARCHAR(18)  NOT NULL UNIQUE,
    email   VARCHAR(150) NOT NULL,
    site    VARCHAR(200)
);

CREATE TABLE categoria (
    id         SERIAL PRIMARY KEY,
    nome       VARCHAR(100) NOT NULL UNIQUE,
    descricao  TEXT
);

-- =============================================================================
-- 2. USUARIOS E HERANCA (RF11, RF19, RN13, RN24, RN25)
-- =============================================================================

CREATE TABLE usuario (
    id     SERIAL PRIMARY KEY,
    nome   VARCHAR(150) NOT NULL,
    email  VARCHAR(150) NOT NULL UNIQUE,
    senha  VARCHAR(255) NOT NULL CHECK (char_length(senha) >= 8)
);

CREATE TABLE cidadao (
    id_usuario       INT PRIMARY KEY
                     REFERENCES usuario (id) ON DELETE CASCADE ON UPDATE CASCADE,
    cpf              VARCHAR(14) NOT NULL UNIQUE,
    data_nascimento  DATE,
    id_localidade    INT
                     REFERENCES localidade (id) ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE usuario_interno (
    id_usuario  INT PRIMARY KEY
                REFERENCES usuario (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    matricula   VARCHAR(30) NOT NULL UNIQUE,
    situacao    VARCHAR(10) NOT NULL DEFAULT 'ativo'
                CHECK (situacao IN ('ativo', 'inativo')),
    perfil      VARCHAR(20) NOT NULL
                CHECK (perfil IN ('servidor', 'moderador', 'administrador'))
);

CREATE TABLE servidor (
    id_usuario  INT PRIMARY KEY
                REFERENCES usuario_interno (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    id_orgao    INT NOT NULL
                REFERENCES orgao (id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE moderador (
    id_usuario  INT PRIMARY KEY
                REFERENCES usuario_interno (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE administrador (
    id_usuario  INT PRIMARY KEY
                REFERENCES usuario_interno (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- =============================================================================
-- 3. PROJETOS, LOCALIDADES ATENDIDAS E HISTORICO (RF03, RF04, RF05, RN01-RN06)
-- =============================================================================

CREATE TABLE projeto (
    id                     SERIAL PRIMARY KEY,
    titulo                 VARCHAR(200)   NOT NULL,
    descricao              TEXT           NOT NULL,
    objetivo               TEXT,
    data_inicio            DATE           NOT NULL,
    data_termino_prevista  DATE,
    orcamento_previsto     NUMERIC(15, 2) NOT NULL CHECK (orcamento_previsto > 0),
    situacao               VARCHAR(20)    NOT NULL DEFAULT 'planejado'
                           CHECK (situacao IN ('planejado', 'em andamento', 'concluido', 'suspenso')),
    id_orgao               INT            NOT NULL
                           REFERENCES orgao (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    id_categoria           INT            NOT NULL
                           REFERENCES categoria (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_projeto_datas CHECK (
        data_termino_prevista IS NULL OR data_termino_prevista >= data_inicio
    )
);

CREATE TABLE projeto_localidade (
    id_projeto     INT NOT NULL REFERENCES projeto (id) ON DELETE CASCADE ON UPDATE CASCADE,
    id_localidade  INT NOT NULL REFERENCES localidade (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    PRIMARY KEY (id_projeto, id_localidade)
);

-- Entidade fraca: historico preservado (RF04, RN06)
CREATE TABLE atualizacao_andamento (
    id_projeto        INT           NOT NULL
                      REFERENCES projeto (id) ON DELETE CASCADE ON UPDATE CASCADE,
    n_sequencial      INT           NOT NULL CHECK (n_sequencial > 0),
    data_atualizacao  DATE          NOT NULL DEFAULT CURRENT_DATE,
    nova_situacao     VARCHAR(20)   NOT NULL
                      CHECK (nova_situacao IN ('planejado', 'em andamento', 'concluido', 'suspenso')),
    percentual        NUMERIC(5, 2) NOT NULL CHECK (percentual >= 0 AND percentual <= 100),
    texto             TEXT,
    id_servidor       INT           NOT NULL
                      REFERENCES servidor (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    PRIMARY KEY (id_projeto, n_sequencial),
    CONSTRAINT chk_andamento_concluido CHECK (
        nova_situacao <> 'concluido' OR percentual = 100
    )
);

-- =============================================================================
-- 4. MODULO FINANCEIRO, FORNECEDORES, CONTRATOS E DOCUMENTOS (RF06-RF09, RF20)
-- =============================================================================

CREATE TABLE recurso (
    id                  SERIAL PRIMARY KEY,
    id_projeto          INT            NOT NULL
                        REFERENCES projeto (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    valor               NUMERIC(15, 2) NOT NULL CHECK (valor > 0),
    data_repasse        DATE           NOT NULL,
    fonte               VARCHAR(20)    NOT NULL
                        CHECK (fonte IN ('federal', 'estadual', 'municipal', 'convenio', 'outra')),
    n_documento_origem  VARCHAR(80)    NOT NULL,
    observacoes         TEXT,
    CONSTRAINT uq_recurso_fonte_doc UNIQUE (fonte, n_documento_origem)
);

CREATE TABLE fornecedor (
    id                 SERIAL PRIMARY KEY,
    nome_razao_social  VARCHAR(180) NOT NULL,
    cpf_cnpj           VARCHAR(18)  NOT NULL UNIQUE,
    tipo_pessoa        VARCHAR(10)  NOT NULL CHECK (tipo_pessoa IN ('fisica', 'juridica')),
    municipio          VARCHAR(120),
    email              VARCHAR(150)
);

-- Atributo multivalorado: telefone (RF08)
CREATE TABLE fornecedor_telefone (
    id_fornecedor  INT         NOT NULL
                   REFERENCES fornecedor (id) ON DELETE CASCADE ON UPDATE CASCADE,
    telefone       VARCHAR(25) NOT NULL,
    PRIMARY KEY (id_fornecedor, telefone)
);

CREATE TABLE contrato (
    n_contrato        VARCHAR(60)    PRIMARY KEY,
    id_projeto        INT            NOT NULL
                      REFERENCES projeto (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    id_fornecedor     INT            NOT NULL
                      REFERENCES fornecedor (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    objeto            TEXT           NOT NULL,
    valor_contratado  NUMERIC(15, 2) NOT NULL CHECK (valor_contratado > 0),
    data_assinatura   DATE           NOT NULL,
    vigencia_final    DATE           NOT NULL,
    modalidade        VARCHAR(25)    NOT NULL
                      CHECK (modalidade IN ('pregao', 'concorrencia', 'tomada de precos', 'dispensa', 'inexigibilidade')),
    CONSTRAINT chk_contrato_vigencia CHECK (vigencia_final > data_assinatura)
);

CREATE TABLE despesa (
    id                 SERIAL PRIMARY KEY,
    id_projeto         INT            NOT NULL
                       REFERENCES projeto (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    id_fornecedor      INT            NOT NULL
                       REFERENCES fornecedor (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    descricao          TEXT           NOT NULL,
    valor              NUMERIC(15, 2) NOT NULL CHECK (valor > 0),
    data_pagamento     DATE           NOT NULL CHECK (data_pagamento <= CURRENT_DATE),
    n_empenho          VARCHAR(60)    NOT NULL,
    categoria_despesa  VARCHAR(20)
                       CHECK (categoria_despesa IS NULL OR categoria_despesa IN ('pessoal', 'material', 'obra', 'servico'))
);

CREATE TABLE documento (
    id               SERIAL PRIMARY KEY,
    id_projeto       INT          NOT NULL
                     REFERENCES projeto (id) ON DELETE CASCADE ON UPDATE CASCADE,
    id_servidor      INT          NOT NULL
                     REFERENCES servidor (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    titulo           VARCHAR(200) NOT NULL,
    tipo             VARCHAR(20)  NOT NULL
                     CHECK (tipo IN ('edital', 'contrato', 'relatorio', 'ata', 'foto', 'outro')),
    arquivo          VARCHAR(300) NOT NULL,
    data_documento   DATE,
    data_publicacao  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =============================================================================
-- 5. PARTICIPACAO CIDADA, MODERACAO E MANIFESTACOES (RF13-RF18)
-- =============================================================================

CREATE TABLE acompanhamento (
    id_cidadao      INT     NOT NULL
                    REFERENCES cidadao (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
    id_projeto      INT     NOT NULL
                    REFERENCES projeto (id) ON DELETE CASCADE ON UPDATE CASCADE,
    data_inicio     DATE    NOT NULL DEFAULT CURRENT_DATE,
    notifica_email  BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id_cidadao, id_projeto)
);

CREATE TABLE avaliacao (
    id_cidadao      INT  NOT NULL
                    REFERENCES cidadao (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
    id_projeto      INT  NOT NULL
                    REFERENCES projeto (id) ON DELETE CASCADE ON UPDATE CASCADE,
    nota            INT  NOT NULL CHECK (nota BETWEEN 1 AND 5),
    justificativa   TEXT,
    data_avaliacao  DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (id_cidadao, id_projeto)
);

-- Participacao parcial de Cidadao para manter comentarios ao excluir conta (RF11)
CREATE TABLE comentario (
    id                    SERIAL PRIMARY KEY,
    id_cidadao            INT
                          REFERENCES cidadao (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    id_projeto            INT           NOT NULL
                          REFERENCES projeto (id) ON DELETE CASCADE ON UPDATE CASCADE,
    id_comentario_origem  INT
                          REFERENCES comentario (id) ON DELETE CASCADE ON UPDATE CASCADE,
    texto                 VARCHAR(1000) NOT NULL,
    data_hora             TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    situacao              VARCHAR(15)   NOT NULL DEFAULT 'visivel'
                          CHECK (situacao IN ('visivel', 'oculto'))
);

CREATE TABLE denuncia_comentario (
    id_cidadao     INT         NOT NULL
                   REFERENCES cidadao (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
    id_comentario  INT         NOT NULL
                   REFERENCES comentario (id) ON DELETE CASCADE ON UPDATE CASCADE,
    motivo         VARCHAR(25) NOT NULL
                   CHECK (motivo IN ('ofensa', 'spam', 'informacao falsa', 'outro')),
    data_denuncia  TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_moderador   INT
                   REFERENCES moderador (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    decisao        VARCHAR(15)
                   CHECK (decisao IS NULL OR decisao IN ('manter', 'ocultar')),
    justificativa  TEXT,
    data_decisao   TIMESTAMP,
    PRIMARY KEY (id_cidadao, id_comentario),
    CONSTRAINT chk_denuncia_ocultar_just CHECK (
        decisao IS DISTINCT FROM 'ocultar'
        OR (justificativa IS NOT NULL AND char_length(trim(justificativa)) > 0)
    )
);

-- Manifestacao anonima nao guarda identificacao do cidadao (RF16, RN21)
CREATE TABLE manifestacao (
    protocolo      VARCHAR(40)  PRIMARY KEY,
    id_cidadao     INT
                   REFERENCES cidadao (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    id_projeto     INT          NOT NULL
                   REFERENCES projeto (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    tipo           VARCHAR(20)  NOT NULL
                   CHECK (tipo IN ('denuncia', 'sugestao', 'reclamacao', 'elogio')),
    assunto        VARCHAR(180) NOT NULL,
    descricao      TEXT         NOT NULL,
    data_registro  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    anonima        BOOLEAN      NOT NULL DEFAULT FALSE,
    situacao       VARCHAR(20)  NOT NULL DEFAULT 'aberta'
                   CHECK (situacao IN ('aberta', 'em analise', 'respondida', 'arquivada')),
    CONSTRAINT chk_manifestacao_anonima CHECK (
        NOT anonima OR id_cidadao IS NULL
    )
);

-- Atributo multivalorado: anexos (RF16) - Passo 6: chave composta (PK do dono + atributo)
CREATE TABLE manifestacao_anexo (
    protocolo_manifestacao  VARCHAR(40)  NOT NULL
                            REFERENCES manifestacao (protocolo) ON DELETE CASCADE ON UPDATE CASCADE,
    arquivo                 VARCHAR(300) NOT NULL,
    PRIMARY KEY (protocolo_manifestacao, arquivo)
);

-- Entidade fraca: historico de tramitacao (RF17)
CREATE TABLE tramitacao (
    protocolo_manifestacao  VARCHAR(40) NOT NULL
                            REFERENCES manifestacao (protocolo) ON DELETE CASCADE ON UPDATE CASCADE,
    n_sequencial            INT         NOT NULL CHECK (n_sequencial > 0),
    id_servidor             INT         NOT NULL
                            REFERENCES servidor (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    data_tramitacao         TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    texto_resposta          TEXT,
    nova_situacao           VARCHAR(20) NOT NULL
                            CHECK (nova_situacao IN ('aberta', 'em analise', 'respondida', 'arquivada')),
    PRIMARY KEY (protocolo_manifestacao, n_sequencial),
    CONSTRAINT chk_tramitacao_resposta CHECK (
        nova_situacao <> 'respondida'
        OR (texto_resposta IS NOT NULL AND char_length(trim(texto_resposta)) > 0)
    )
);

-- =============================================================================
-- 6. VIEWS PARA ATRIBUTOS DERIVADOS (RF03, RF10, RF15, RF17, RN22)
-- =============================================================================

CREATE OR REPLACE VIEW vw_projeto_resumo AS
SELECT
    p.id,
    p.titulo,
    p.situacao,
    p.orcamento_previsto,
    COALESCE(r.total_recebido, 0)::NUMERIC(15, 2) AS total_recebido,
    COALESCE(d.total_gasto, 0)::NUMERIC(15, 2)    AS total_gasto,
    (COALESCE(r.total_recebido, 0) - COALESCE(d.total_gasto, 0))::NUMERIC(15, 2) AS saldo,
    COALESCE(a.percentual, 0)::NUMERIC(5, 2)      AS percentual_execucao,
    ROUND(av.media_avaliacoes, 2)                 AS media_avaliacoes
FROM projeto p
LEFT JOIN (
    SELECT id_projeto, SUM(valor) AS total_recebido
    FROM recurso
    GROUP BY id_projeto
) r ON r.id_projeto = p.id
LEFT JOIN (
    SELECT id_projeto, SUM(valor) AS total_gasto
    FROM despesa
    GROUP BY id_projeto
) d ON d.id_projeto = p.id
LEFT JOIN LATERAL (
    SELECT percentual
    FROM atualizacao_andamento aa
    WHERE aa.id_projeto = p.id
    ORDER BY aa.n_sequencial DESC
    LIMIT 1
) a ON TRUE
LEFT JOIN (
    SELECT id_projeto, AVG(nota)::NUMERIC AS media_avaliacoes
    FROM avaliacao
    GROUP BY id_projeto
) av ON av.id_projeto = p.id;

CREATE OR REPLACE VIEW vw_manifestacao_status AS
SELECT
    m.*,
    CASE
        WHEN m.situacao IN ('aberta', 'em analise')
             AND CURRENT_TIMESTAMP > (m.data_registro + INTERVAL '30 days')
        THEN TRUE
        ELSE FALSE
    END AS atrasada
FROM manifestacao m;
