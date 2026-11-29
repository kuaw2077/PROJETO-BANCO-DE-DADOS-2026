-- INSERIDO DEPOIS DAS TABELAS 
-- Trigger 1: Envia automaticamente a compra para a Biblioteca
CREATE OR REPLACE FUNCTION fn_enviar_para_biblioteca()
RETURNS TRIGGER AS $$
BEGIN
INSERT INTO biblioteca (jogos_id_fk, jogador_id_fk, data_compra)
VALUES 
  (NEW.jogos_id_fk,
  NEW.recebedor_id,
  DATE(NEW.data_compra)
  )
ON CONFLICT DO NOTHING; 
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_compra_para_biblioteca
AFTER INSERT ON transacao
FOR EACH ROW
EXECUTE FUNCTION fn_enviar_para_biblioteca();


-- Trigger 2: Valida a Classificação Indicativa antes de aprovar a compra
CREATE OR REPLACE FUNCTION fn_validar_idade_compra()
RETURNS TRIGGER AS $$
DECLARE
    verifica_idade_jogador INT;
    verifica_classificacao INT;
BEGIN
    SELECT EXTRACT(YEAR FROM AGE(CURRENT_DATE, data_nasc))
    INTO verifica_idade_jogador
    FROM jogador
    WHERE id = NEW.recebedor_id;

    SELECT classificacao_ind
    INTO verifica_classificacao
    FROM jogos
    WHERE id = NEW.jogos_id_fk;

    IF verifica_idade_jogador < verifica_classificacao
    THEN
    RAISE EXCEPTION 'Compra bloqueada: o jogador tem % anos e o jogo exige classificação de % anos.', 
    verifica_idade_jogador, verifica_classificacao;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_classificacao_indicativa
BEFORE INSERT ON transacao
FOR EACH ROW
EXECUTE FUNCTION fn_validar_idade_compra();