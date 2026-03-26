USE fraude_projeto;

DROP PROCEDURE inserirAlertaFraude;

DELIMITER //
DELIMITER //

CREATE PROCEDURE inserirTransacao(
	IN p_id_conta INT,
	IN p_valor DECIMAL(10,2),
	IN p_tipo_transacao ENUM('pix','cartao_debito','cartao_credito','boleto','dinheiro'),
	IN p_canal ENUM('online','fisico'),
	IN p_localizacao VARCHAR(60),
	IN p_status_transacao ENUM('pendente','concluida','rejeitada','estornada')
)
BEGIN
	IF NOT EXISTS (SELECT 1 FROM contas WHERE id = p_id_conta) THEN
		SELECT 'Conta não encontrada' AS mensagem;
	
	ELSEIF p_valor <= 0 THEN
		SELECT 'Valor inválido' AS mensagem;

	ELSE
		INSERT INTO transacoes
		(id_conta, valor, tipo_transacao, canal, localizacao, status_transacao)
		VALUES
		(p_id_conta, p_valor, p_tipo_transacao, p_canal, p_localizacao, p_status_transacao);

		SELECT 'Transação registrada com sucesso' AS mensagem;
	END IF;

END //

DELIMITER ; 

DELIMITER //

CREATE PROCEDURE inserirAlertaFraude(
	IN p_id_transacao INT,
	IN p_tipo_alerta ENUM(
		'valor_atipico','frequencia_elevada','horario_atipico',
		'localizacao_incomum','dispositivo_nao_cadastrado',
		'multiplas_tentativas','regra_combinada'
	),
	IN p_score_risco DECIMAL(5,2),
	IN p_status_alerta ENUM('aberto','investigado','confirmado')
)
BEGIN
	IF NOT EXISTS (SELECT 1 FROM transacoes WHERE id = p_id_transacao) THEN
		SELECT 'Transação não encontrada' AS mensagem;
	ELSEIF p_score_risco < 0 OR p_score_risco > 100 THEN
		SELECT 'Score inválido' AS mensagem;
	ELSE
		INSERT INTO alerta_fraude
		(id_transacao, tipo_alerta, score_risco, status_alerta)
		VALUES
		(p_id_transacao, p_tipo_alerta, p_score_risco, p_status_alerta);

		SELECT 'Alerta registrado com sucesso' AS mensagem;
	END IF;

END //

DELIMITER ;

CREATE PROCEDURE registrarInvestigacao(
	IN p_id_alerta INT,
	IN p_analista VARCHAR(60)
)
BEGIN
	INSERT INTO investigacoes (id_alerta, analista_responsavel)
	VALUES (p_id_alerta, p_analista);

	UPDATE alerta_fraude
	SET status_alerta = 'investigado'
	WHERE id = p_id_alerta;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE confirmarFraude(
	IN p_id_investigacao INT
)
BEGIN
	DECLARE v_id_alerta INT;
	DECLARE v_id_transacao INT;
	DECLARE v_id_conta INT;
	DECLARE v_id_cliente INT;

	-- pega alerta
	SELECT id_alerta INTO v_id_alerta
	FROM investigacoes
	WHERE id = p_id_investigacao;

	-- pega transação
	SELECT id_transacao INTO v_id_transacao
	FROM alerta_fraude
	WHERE id = v_id_alerta;

	-- pega conta
	SELECT id_conta INTO v_id_conta
	FROM transacoes
	WHERE id = v_id_transacao;

	-- pega cliente
	SELECT id_cliente INTO v_id_cliente
	FROM contas
	WHERE id = v_id_conta;

	-- atualiza investigação
	UPDATE investigacoes
	SET resultado = 'fraude',
	    data_fechamento = NOW()
	WHERE id = p_id_investigacao;

	-- atualiza alerta
	UPDATE alerta_fraude
	SET status_alerta = 'confirmado'
	WHERE id = v_id_alerta;

	-- bloqueia cliente
	UPDATE clientes
	SET status_cliente = 'bloqueado'
	WHERE id = v_id_cliente;

	-- reduz limite da conta
	UPDATE contas
	SET limite_credito = limite_credito * 0.5
	WHERE id = v_id_conta;

END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE marcarFalsoPositivo(
	IN p_id_investigacao INT
)
BEGIN
	UPDATE investigacoes
	SET resultado = 'falso_positivo',
	    data_fechamento = NOW()
	WHERE id = p_id_investigacao;

	UPDATE alerta_fraude af
	JOIN investigacoes i ON af.id = i.id_alerta
	SET af.status_alerta = 'confirmado'
	WHERE i.id = p_id_investigacao;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE vincularRegraInvestigacao(
	IN p_id_investigacao INT,
	IN p_id_regra INT
)
BEGIN
	INSERT INTO investigacoes_regras
	(id_investigacao, id_regra)
	VALUES (p_id_investigacao, p_id_regra);
END //

DELIMITER ;	

call confirmarFraude(5);

