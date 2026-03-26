USE fraude_projeto;

-- # Perfil por tipo de clientes
-- motivo: consulta frequentemente usada, pois em análise de fraude é essencial traçar um perfil do cliente para identificar padrões
SELECT
  cl.tipo_pessoa,
  ROUND(AVG(TIMESTAMPDIFF(YEAR, cl.data_nascimento, CURDATE())),0)  AS idade_media,
  ROUND(AVG(cl.renda), 2) AS renda_media,
  ROUND(AVG(cl.score_credito), 2) AS score_credito_media,
  SUM(CASE WHEN cl.tipo_pessoa = 'PF' THEN 1 ELSE 0 END) AS qtde_pf,
  SUM(CASE WHEN cl.tipo_pessoa = 'PJ' THEN 1 ELSE 0 END) AS qtde_pj,
  AVG(ct.limite_credito) AS limite_medio
FROM clientes cl
LEFT JOIN contas ct ON cl.id = ct.id_cliente
GROUP BY cl.tipo_pessoa;

-- # Clientes com mais de um conta
-- motivo: consulta frequentemente usada, transações separadas em várias contas, pode camuflar o real perfil do cliente, sendo necessário consolidá-las
SELECT
	id_cliente,
	COUNT(ID) AS qtde_conta
FROM contas
GROUP BY id_cliente
HAVING COUNT(ID) > 1;

-- # clientes com maiores quantidades de movimentação
-- motivo: muito utilizada para estabelecer padrões dos clientes
SELECT 
	ct.id_cliente AS cod_cliente,
    COUNT(t.id) AS qtde_transacoes
FROM contas ct 
JOIN transacoes t ON ct.id = t.id_conta
GROUP BY id_cliente
ORDER BY COUNT(t.id) DESC;

-- # clientes com maiores valores de movimentação
-- motivo: muito utilizada para estabelecer padrões dos clientes
SELECT 
	ct.id_cliente AS cod_cliente,
    SUM(t.valor) AS valor_transacoes
FROM contas ct 
JOIN transacoes t ON ct.id = t.id_conta
GROUP BY id_cliente
ORDER BY SUM(t.valor) DESC;

-- # Ticket médio por cliente
-- motivo: muito utilizada para estabelecer padrões dos clientes
SELECT 
	ct.id_cliente AS cod_cliente,
    ROUND(AVG(t.valor),2) AS ticket_medio
FROM contas ct 
JOIN transacoes t ON ct.id = t.id_conta
GROUP BY id_cliente
ORDER BY AVG(t.valor) DESC;

-- # Ticket médio por tipo de pessoa
-- motivo: muito utilizada para estabelecer padrões dos clientes
SELECT 
	cl.tipo_pessoa,
    ROUND(AVG(t.valor),2) AS ticket_medio
FROM clientes cl 
JOIN contas ct ON ct.id_cliente = cl.id
JOIN transacoes t ON t.id_conta = ct.id
GROUP BY cl.tipo_pessoa
ORDER BY AVG(t.valor) DESC;

-- # Transaçoes por canal
-- motivo: muito utilizada para identificar canais mais utilizados e com maior exposição a risco
SELECT 
	canal,
    COUNT(*) AS qtde_transacoes
FROM transacoes
GROUP BY canal
ORDER BY COUNT(*) DESC;

-- # Alerta por tipo
-- motivo: muito utilizado nas analises iniciais para identificar prioridades
SELECT 
	tipo_alerta,
    COUNT(*) AS qtde_alertas,
    ROUND(AVG(score_risco),2) AS score_medio
FROM alerta_fraude
GROUP BY tipo_alerta
ORDER BY AVG(score_risco) DESC;

-- # Percentual de alerta confirmados como fraudes
-- motivo: muito utilizado para avaliar a efetividade dos alertas e o nível de risco da base analisada.
SELECT 
	ROUND((SELECT COUNT(*) FROM investigacoes WHERE resultado = 'fraude')/COUNT(*)*100,0) AS pcte_fraude 
FROM alerta_fraude;

-- Regras mais frequentes nas investigações
-- motivo: muito utilizado nas analises iniciais para identificar prioridades
SELECT
  r.tipo_regra,
  COUNT(*) AS qtd_ocorrencias
FROM investigacoes_regras ir
JOIN regras_risco r ON ir.id_regra = r.id
GROUP BY r.tipo_regra;

-- Índices estruturais (joins principais)
CREATE INDEX idx_contas_id_cliente ON contas(id_cliente);
CREATE INDEX idx_transacoes_id_conta ON transacoes(id_conta);
CREATE INDEX idx_alerta_id_transacao ON alerta_fraude(id_transacao);
CREATE INDEX idx_ir_id_regra ON investigacoes_regras(id_regra);

-- Índices analíticos (consultas frequentes)
CREATE INDEX idx_clientes_tipo_pessoa ON clientes(tipo_pessoa);
CREATE INDEX idx_alerta_tipo_score ON alerta_fraude(tipo_alerta, score_risco);
CREATE INDEX idx_regras_tipo_regra ON regras_risco(tipo_regra);
CREATE INDEX idx_investigacoes_resultado ON investigacoes(resultado);
