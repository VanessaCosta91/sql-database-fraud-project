USE fraude_projeto;
-- Alimenta tabelas

-- insere clientes
INSERT INTO clientes(tipo_pessoa, data_nascimento, score_credito, renda, status_cliente) VALUES
('PF', '1988-05-12', 720.50, 5500.00, 'ativo'),
('PF', '1995-09-03', 680.00, 4200.00, 'ativo'),
('PF', '1979-11-20', 810.00, 12000.00, 'ativo'),
('PJ', '2005-01-01', NULL, 45000.00, 'ativo'),
('PF', '1992-07-18', 640.00, 3800.00, 'em_investigacao'),
('PF', '1985-03-30', 590.00, 3200.00, 'suspenso'),
('PJ', '2010-01-01', NULL, 80000.00, 'ativo'),
('PF', '2000-12-10', 710.00, NULL, 'ativo'),
('PF', '1998-04-22', 660.00, 4800.00, 'bloqueado'),
('PF', '1975-08-15', 830.00, 15000.00, 'ativo');

-- insere contas
INSERT INTO contas(id_cliente, tipo_conta, limite_credito, status_conta) VALUES
(1, 'conta_corrente', 5000.00, 'ativa'),
(2, 'conta_virtual', 3000.00, 'ativa'),
(3, 'cartao_credito', 15000.00, 'ativa'),
(4, 'conta_empresarial', 50000.00, 'ativa'),
(5, 'conta_corrente', 4000.00, 'ativa'),
(6, 'conta_corrente', 2500.00, 'suspensa'),
(7, 'conta_empresarial', 100000.00, 'ativa'),
(8, 'conta_virtual', 3500.00, 'ativa'),
(9, 'cartao_credito', 6000.00, 'bloqueada'),
(10, 'conta_corrente', 8000.00, 'ativa');

-- insere transações
INSERT INTO transacoes (id_conta, valor, tipo_transacao, canal, localizacao, status_transacao) VALUES
(1, 250.00, 'pix', 'online', 'SP', 'concluida'),
(1, 4200.00, 'cartao_debito', 'fisico', 'SP', 'concluida'),
(2, 120.00, 'pix', 'online', 'RJ', 'concluida'),
(3, 8900.00, 'cartao_credito', 'online', 'SP', 'pendente'),
(3, 300.00, 'boleto', 'online', NULL, 'concluida'),
(4, 25000.00, 'boleto', 'online', 'SP', 'concluida'),
(5, 3800.00, 'pix', 'online', 'MG', 'pendente'),
(5, 150.00, 'pix', 'online', 'MG', 'concluida'),
(6, 900.00, 'cartao_debito', 'fisico', 'SP', 'rejeitada'),
(7, 45000.00, 'boleto', 'online', 'SP', 'concluida'),
(8, 200.00, 'pix', 'online', NULL, 'concluida'),
(8, 180.00, 'pix', 'online', NULL, 'concluida'),
(9, 5200.00, 'cartao_credito', 'online', 'RJ', 'estornada'),
(10, 600.00, 'pix', 'online', 'PR', 'concluida');


-- Insere alerta de fraude
INSERT INTO alerta_fraude(id_transacao, tipo_alerta, score_risco, status_alerta) VALUES
(2, 'valor_atipico', 78.50, 'investigado'),
(4, 'frequencia_elevada', 65.00, 'aberto'),
(7, 'horario_atipico', 82.30, 'investigado'),
(13, 'localizacao_incomum', 90.00, 'confirmado');

-- insere investigações
INSERT INTO investigacoes(id_alerta, analista_responsavel, resultado, data_fechamento) VALUES 
(1, 'Ana Souza', 'falso_positivo', '2024-01-15'),
(3, 'Carlos Lima', 'fraude', '2024-01-18'),
(4, 'Marina Alves', 'fraude', '2024-01-20');

  
-- insere regras de risco
INSERT INTO regras_risco(descricao, valor_limite, tipo_regra, ativo, nivel_risco) VALUES
('Transação acima de R$ 5.000', 5000.00, 'valor', 'ativo', 'alto'),
('Múltiplas transações em curto período', NULL, 'frequencia', 'ativo', 'medio'),
('Transação fora do horário padrão', NULL, 'horario', 'ativo', 'medio'),
('Localização diferente do padrão do cliente', NULL, 'localizacao', 'ativo', 'alto');

-- insere relaciionamento investigaçoes x risco
INSERT INTO investigacoes_regras (id_investigacao, id_regra) VALUES
(2, 1),
(2, 3),
(3, 1),
(3, 4);