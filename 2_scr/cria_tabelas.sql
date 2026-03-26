CREATE DATABASE IF NOT EXISTS fraude_projeto; -- Cria base de dados
USE fraude_projeto; -- Escolhe base de dados

-- Cria tabelas:

CREATE TABLE clientes (
	id INT PRIMARY KEY AUTO_INCREMENT,
    tipo_pessoa ENUM('PF', 'PJ') NOT NULL,
    data_nascimento  DATE NOT NULL,
    score_credito DECIMAL(10,2),
    renda DECIMAL(10,2),
    status_cliente ENUM('ativo', 'suspenso', 'bloqueado', 'em_investigacao', 'encerrado') NOT NULL    
);

CREATE  TABLE contas (
	id INT PRIMARY KEY AUTO_INCREMENT,
    id_cliente INT NOT NULL,
    tipo_conta ENUM('conta_corrente', 'conta_popanca', 'conta_virtual', 'conta_empresarial', 'cartao_credito') NOT NULL,
    data_abertura DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    limite_credito DECIMAL(10,2) NOT NULL,
    status_conta ENUM('ativa', 'inativa', 'bloqueada', 'suspensa', 'encerrada', 'aguardando_aprovacao') NOT NULL DEFAULT 'aguardando_aprovacao',
    FOREIGN KEY (id_cliente) REFERENCES clientes(id)
);

CREATE TABLE transacoes (
	id INT PRIMARY KEY AUTO_INCREMENT,
    id_conta INT NOT NULL,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor DECIMAL(10,2) NOT NULL,
    tipo_transacao ENUM('pix', 'cartao_debito', 'cartao_credito', 'boleto', 'dinheiro') NOT NULL,
    canal ENUM('online', 'fisico') NOT NULL,
    localizacao VARCHAR(60),
    status_transacao ENUM('pendente', 'concluida', 'rejeitada', 'estornada') NOT NULL,
    FOREIGN KEY (id_conta) REFERENCES contas(id)    
);

CREATE TABLE alerta_fraude (
	id INT PRIMARY KEY AUTO_INCREMENT,
    id_transacao INT NOT NULL,
    tipo_alerta ENUM(
    'valor_atipico',
    'frequencia_elevada',
    'horario_atipico',
    'localizacao_incomum',
    'dispositivo_nao_cadastrado',
    'multiplas_tentativas',
    'regra_combinada') NOT NULL,
    score_risco DECIMAL(5,2) NOT NULL,
    data_alerta DATETIME DEFAULT CURRENT_TIMESTAMP,
    status_alerta ENUM('aberto', 'investigado', 'confirmado') NOT NULL,
    FOREIGN KEY (id_transacao) REFERENCES transacoes(id)
);

CREATE TABLE investigacoes (
	id INT PRIMARY KEY AUTO_INCREMENT,
    id_alerta INT NOT NULL,
    analista_responsavel VARCHAR(60) NOT NULL,
    resultado ENUM('fraude', 'falso_positivo') NOT NULL,
    data_fechamento DATETIME,
    FOREIGN KEY (id_alerta) REFERENCES alerta_fraude(id)
);

CREATE TABLE regras_risco (
	id INT PRIMARY KEY AUTO_INCREMENT,
    descricao VARCHAR(255) NOT NULL,
    valor_limite DECIMAL(10,2),
    tipo_regra ENUM('valor', 'frequencia', 'horario', 'localizacao', 'dispositivo', 'tentativas', 'combinada') NOT NULL,
    ativo ENUM('ativo', 'inativo') NOT NULL,
    nivel_risco ENUM('baixo', 'medio', 'alto') NOT NULL
);

CREATE TABLE investigacoes_regras (
    id_investigacao INT NOT NULL,
    id_regra INT NOT NULL,
    PRIMARY KEY (id_investigacao, id_regra),
    FOREIGN KEY (id_investigacao) REFERENCES investigacoes(id),
    FOREIGN KEY (id_regra) REFERENCES regras_risco(id)
);


-- Cria índices para melhorar a perfomace nas consultas

CREATE INDEX idx_conta_clientes ON contas(id_cliente);
CREATE INDEX idx_transacoes_conta ON transacoes(id_conta);
CREATE INDEX idx_alerta_transacoes ON alerta_fraude(id_transacao);
CREATE INDEX idx_investigacoes_alerta ON investigacoes(id_alerta);
CREATE INDEX idx_regras_invest_regras ON investigacoes_regras(id_regra);