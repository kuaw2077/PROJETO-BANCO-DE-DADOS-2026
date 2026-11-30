-- FUNCTION - CALCULA PREÇO FINAL COM DESCONTO
CREATE OR REPLACE FUNCTION fn_preco_final_jogo(p_jogo_id INT)
RETURNS DECIMAL(6,2) AS $$
DECLARE
  valor_original DECIMAL(6,2);
  desconto INT;
  preco_final DECIMAL(6,2);
BEGIN
SELECT valor_reais INTO valor_original
FROM jogos
WHERE id = p_jogo_id;

SELECT desconto_porcentagem INTO desconto
FROM jogos_promocao
WHERE jogos_id_fk = p_jogo_id;

IF desconto IS NOT NULL THEN
  preco_final := ROUND(valor_original - (valor_original * desconto / 100.0), 2);
ELSE
  preco_final := valor_original;
END IF;

RETURN preco_final;
END;
$$ LANGUAGE plpgsql;

SELECT 
  j.id,
  j.nome AS "Jogo",
  j.valor_reais AS "Preço Original (R$)",
  fn_preco_final_jogo(j.id) AS "Preço com Desconto (R$)"
FROM jogos j;


-- QUANTOS JOGOS UM DETERMINANDO JOGADOR TEM
CREATE OR REPLACE FUNCTION fn_total_jogos_jogador(p_jogador_id INT)
RETURNS INT AS $$
DECLARE
    v_total INT;
BEGIN
    SELECT COUNT(*) INTO v_total
    FROM biblioteca
    WHERE jogador_id_fk = p_jogador_id;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

SELECT 
    nome_jogador AS "Nome do Jogador", 
    nick_name AS "Nickname", 
    fn_total_jogos_jogador(id) AS "Quantidade de Jogos"
FROM jogador;
