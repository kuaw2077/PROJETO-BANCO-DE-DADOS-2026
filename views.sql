--  MOSTRA OS JOGOS EM PROMOÇÃO
CREATE OR REPLACE VIEW view_vitrine_promocoes AS
SELECT 
    j.id AS "ID do jogo",
    j.nome AS "Jogo",
    j.classificacao_ind AS "Classificacao",
    j.valor_reais AS "Preço original",
    jp.desconto_porcentagem AS "Desconto (%)",
    ROUND(j.valor_reais - (j.valor_reais * jp.desconto_porcentagem / 100.0), 2) AS "Preço com desconto"
FROM jogos j
JOIN jogos_promocao jp ON j.id = jp.jogos_id_fk
ORDER BY j.nome;

SELECT * FROM view_vitrine_promocoes;