USE fraude_projeto;

-- Cria tabela para armazenas clientes excluidos
CREATE TABLE clientes_excluidos (
    id INT,
    tipo_pessoa VARCHAR(10),
    data_nascimento DATETIME,
    score_credito DECIMAL(10,2),
    renda DECIMAL(10,2),
    status_cliente VARCHAR(20),
    data_exclusao DATETIME	
);

-- Trigger para fazer backp de cliente toda vez que houver exclusção
DELIMITER //

CREATE TRIGGER trg_backup_cliente
BEFORE DELETE ON clientes
FOR EACH ROW
BEGIN
    INSERT INTO clientes_excluidos
    VALUES (
        OLD.id,
        OLD.tipo_pessoa,
        OLD.data_nascimento,
        OLD.score_credito,
        OLD.renda,
        OLD.status_cliente,
        NOW()
    );
END //

DELIMITER ;

-- Cria tabela com historico de status do cliente
CREATE TABLE log_status_cliente (
    id_cliente INT,
    status_antigo VARCHAR(20),
    status_novo VARCHAR(20),
    data_alteracao DATETIME
);

-- Trigger que Atualiza automatico a tabela de historico de clientes
DELIMITER //

CREATE TRIGGER trg_log_status_cliente
BEFORE UPDATE ON clientes
FOR EACH ROW
BEGIN
    IF OLD.status_cliente <> NEW.status_cliente THEN
        INSERT INTO log_status_cliente
        VALUES (
            OLD.id,
            OLD.status_cliente,
            NEW.status_cliente,
            NOW()
        );
    END IF;
END //

DELIMITER ;

-- Cria tabela com historico de status das contas
CREATE TABLE log_status_conta (
    id_conta INT,
    status_antigo VARCHAR(20),
    status_novo VARCHAR(20),
    data_alteracao DATETIME
);

-- Trigger que Atualiza automatico a tabela de historico de das contas
DELIMITER //

CREATE TRIGGER trg_log_status_conta
BEFORE UPDATE ON contas
FOR EACH ROW
BEGIN
    IF OLD.status_conta <> NEW.status_conta THEN
        INSERT INTO log_status_conta
        VALUES (
            OLD.id,
            OLD.status_conta,
            NEW.status_conta,
            NOW()
        );
    END IF;
END //

DELIMITER ;

-- Cria tabela com historico de status de alerta de fraudes
CREATE TABLE log_alerta (
    id_alerta INT,
    status_antigo VARCHAR(20),
    status_novo VARCHAR(20),
    data_alteracao DATETIME
);

-- Trigger que Atualiza automatico a tabela de historico de aleta de fraude
DELIMITER //

CREATE TRIGGER trg_log_alerta
BEFORE UPDATE ON alerta_fraude
FOR EACH ROW
BEGIN
    IF OLD.status_alerta <> NEW.status_alerta THEN
        INSERT INTO log_alerta
        VALUES (
            OLD.id,
            OLD.status_alerta,
            NEW.status_alerta,
            NOW()
        );
    END IF;
END //

DELIMITER ;