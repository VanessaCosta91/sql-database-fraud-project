USE fraude_projeto;

DELIMITER //

-- Cria procedure com fluxo alerta - investigação
CREATE PROCEDURE registrarAlertaInvestigacao (
	IN p_id_transacao INT,
	IN p_tipo_alerta ENUM(
		'valor_atipico','frequencia_elevada','horario_atipico',
		'localizacao_incomum','dispositivo_nao_cadastrado',
		'multiplas_tentativas','regra_combinada'
	),
	IN p_score_risco DECIMAL(5,2),
	IN p_status_alerta ENUM('aberto','investigado','confirmado'),
    IN p_analista VARCHAR(60)    
)

BEGIN

	DECLARE erro BOOLEAN DEFAULT FALSE;
    
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    SET erro = TRUE;
    
	START TRANSACTION;

	-- Cria Alerta de fraude
	INSERT INTO alerta_fraude (id_transacao, tipo_alerta, score_risco, status_alerta) 
							  VALUES(p_id_transacao, p_tipo_alerta, p_score_risco, p_status_alerta);
							  
	-- Cria investigação
	INSERT INTO investigacoes (id_alerta, analista_responsavel)
							  VALUES(LAST_INSERT_ID(), p_analista);
                              
	-- Lógica de decisão
    IF erro THEN
		ROLLBACK;
	ELSE
		COMMIT;
	END IF;

END //

DELIMITER ;



