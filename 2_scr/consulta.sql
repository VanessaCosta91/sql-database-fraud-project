USE fraude_projeto;

-- # Perfil Clientes
SELECT 
  ROUND(AVG(TIMESTAMPDIFF(YEAR, cl.data_nascimento, CURDATE())),0)  AS idade_media,
  ROUND(AVG(cl.renda), 2) AS renda_media,
  ROUND(AVG(cl.score_credito), 2) AS score_credito_media,
  SUM(CASE WHEN cl.tipo_pessoa = 'PF' THEN 1 ELSE 0 END) AS qtde_pf,
  SUM(CASE WHEN cl.tipo_pessoa = 'PJ' THEN 1 ELSE 0 END) AS qtde_pj,
  AVG(ct.limite_credito) AS limite_medio
FROM clientes cl
LEFT JOIN contas ct ON cl.id = ct.id_cliente;

-- # Perfil por tipo de clientes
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

-- A base é composta marjoritariamente po pessoas físicas, com idade média de 36 anos e score de crédito em torno de 705, com renda média de R$ 6928,57 e limite médio de disponível de R$ 5875,00;
-- Já as pessoas júridisca pssuem renda média de R$ 62500 e limite médio de disponível de R$ 75000,00;

-- # Clientes com mais de um conta
SELECT
	id_cliente,
	COUNT(ID) AS qtde_conta
FROM contas
GROUP BY id_cliente
HAVING COUNT(ID) > 1;

-- Neste conjunto de dados, cada cliente possui apenas uma conta, o que simplifica a análise de comportamento.

-- # clientes com maiores quantides de movimentação
SELECT 
	ct.id_cliente AS cod_cliente,
    COUNT(t.id) AS qtde_transacoes
FROM contas ct 
JOIN transacoes t ON ct.id = t.id_conta
GROUP BY id_cliente
ORDER BY COUNT(t.id) DESC;

-- # clientes com maiores valores de movimentação
SELECT 
	ct.id_cliente AS cod_cliente,
    SUM(t.valor) AS valor_transacoes
FROM contas ct 
JOIN transacoes t ON ct.id = t.id_conta
GROUP BY id_cliente
ORDER BY SUM(t.valor) DESC;

-- Clientes com maior volume de transações não são necessariamente os que apresentam maior risco financeiro. Clientes com menor frequência, mas valores elevados, concentram maior impacto financeiro.

-- # Ticket médio por cliente
SELECT 
	ct.id_cliente AS cod_cliente,
    ROUND(AVG(t.valor),2) AS ticket_medio
FROM contas ct 
JOIN transacoes t ON ct.id = t.id_conta
GROUP BY id_cliente
ORDER BY AVG(t.valor) DESC;

-- # Ticket médio por tipo de pessoa
SELECT 
	cl.tipo_pessoa,
    ROUND(AVG(t.valor),2) AS ticket_medio
FROM clientes cl 
JOIN contas ct ON ct.id_cliente = cl.id
JOIN transacoes t ON t.id_conta = ct.id
GROUP BY cl.tipo_pessoa
ORDER BY AVG(t.valor) DESC;

-- Apesar de representarem uma parcela menor da base, clientes pessoa jurídica possuem ticket médio maior do que pessoas físicas, indicando maior impacto financeiro por transação e maior exposição ao risco.

-- # Transaçoes por canal
SELECT 
	canal AS cod_cliente,
    COUNT(*) AS qtde_transacoes
FROM transacoes
GROUP BY canal
ORDER BY COUNT(*) DESC;

-- O predomínio de transações online indica maior exposição a riscos digitais, o que justifica o foco em regras de fraude para esse canal.

-- # Alerta por tipo
SELECT 
	tipo_alerta,
    COUNT(*) AS qtde_alertas,
    ROUND(AVG(score_risco),2) AS score_medio
FROM alerta_fraude
GROUP BY tipo_alerta
ORDER BY AVG(score_risco) DESC;

-- Alertas relacionados a localização incomum e horário atípico apresentam os maiores scores médios de risco, indicando maior probabilidade de fraude.

-- # Percentual de alerta confirmados como fraudes
SELECT 
	ROUND((SELECT COUNT(*) FROM investigacoes WHERE resultado = 'fraude')/COUNT(*)*100,0)AS pcte_fraude 
FROM alerta_fraude;

-- Nesta base (simulada), aproximadamente 50% dos alertas resultaram em fraude confirmada, o que permite exercitar análises de efetividade das regras.

-- Regras mais frequentes nas investigações
SELECT
  r.tipo_regra,
  COUNT(*) AS qtd_ocorrencias
FROM investigacoes_regras ir
JOIN regras_risco r ON ir.id_regra = r.id
GROUP BY r.tipo_regra;

-- As regras relacionadas a valor são as mais frequentes nas investigações, indicando que limites financeiros continuam sendo um dos principais gatilhos de risco.










