-- Criação de views
USE fraude_projeto; 

-- View de transações com risco de fraude
CREATE VIEW vw_transacoes_risco AS
SELECT
    t.id AS id_transacao,
    t.id_conta,
    t.valor,
    t.tipo_transacao,
    t.canal,
    t.localizacao,
    t.data_hora,
    af.tipo_alerta,
    af.score_risco,
    af.status_alerta
FROM transacoes t
LEFT JOIN alerta_fraude af ON t.id = af.id_transacao;

-- View de fila de investigação
CREATE VIEW vw_alertas_abertos AS
SELECT
    af.id AS id_alerta,
    af.id_transacao,
    af.tipo_alerta,
    af.score_risco,
    t.valor,
    t.tipo_transacao,
    t.canal,
    t.localizacao,
    t.data_hora
FROM alerta_fraude af
JOIN transacoes t ON af.id_transacao = t.id
WHERE af.status_alerta = 'aberto';

-- View de perfil financeiro do cliente
CREATE VIEW vw_perfil_cliente AS
SELECT
    cl.id AS id_cliente,
    cl.tipo_pessoa,
    cl.score_credito,
    cl.renda,
    cl.status_cliente,
    ct.id AS id_conta,
    ct.tipo_conta,
    ct.limite_credito
FROM clientes cl
LEFT JOIN contas ct ON cl.id = ct.id_cliente;

-- View de ranking de clientes por risco
CREATE VIEW vw_ranking_risco_clientes AS
SELECT
    cl.id AS id_cliente,
    cl.tipo_pessoa,
    COUNT(af.id) AS qtd_alertas,
    ROUND(AVG(af.score_risco),2) AS score_medio_risco
FROM clientes cl
JOIN contas ct ON cl.id = ct.id_cliente
JOIN transacoes t ON ct.id = t.id_conta
JOIN alerta_fraude af ON t.id = af.id_transacao
GROUP BY cl.id, cl.tipo_pessoa;

-- View de efetividade das regras de fraude
CREATE VIEW vw_efetividade_regras AS
SELECT
    r.tipo_regra,
    COUNT(ir.id_regra) AS qtd_ocorrencias
FROM regras_risco r
JOIN investigacoes_regras ir ON r.id = ir.id_regra
JOIN investigacoes i ON ir.id_investigacao = i.id
WHERE i.resultado = 'fraude'
GROUP BY r.tipo_regra;