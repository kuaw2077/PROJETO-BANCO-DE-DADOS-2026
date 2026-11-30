-- PROCEDURE - REGISTRA VENDA APLICANDO DESCONTO
CREATE OR REPLACE PROCEDURE realizar_compra(
  p_comprador_id INT,
  p_recebedor_id INT,
  p_jogo_id INT,
  p_tipo_transacao TEXT
  )
LANGUAGE plpgsql AS $$
DECLARE
  valor_cobrado DECIMAL(6,2);
BEGIN
  valor_cobrado := fn_preco_final_jogo(p_jogo_id);

  INSERT INTO transacao (comprador_id, recebedor_id, jogos_id_fk, valor_pago_reais, tipo_transacao, data_compra)
  VALUES (p_comprador_id, p_recebedor_id, p_jogo_id, valor_cobrado, p_tipo_transacao, NOW());
END;
$$;

-- DESATIVAR (EXCLUIR) USUARIO
CREATE OR REPLACE PROCEDURE desativar_conta_jogador(p_jogador_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    -- 1. Marca a conta como inativa (Soft Delete)
    UPDATE jogador
    SET ativo = FALSE
    WHERE id = p_jogador_id;

    -- 2. (Opcional) Remove o acesso aos jogos da biblioteca atual
    DELETE FROM biblioteca
    WHERE jogador_id_fk = p_jogador_id;
END;
$$;
-- Exemplo de uso para desativar o jogador de ID 3 (Pedro Santos):
-- CALL desativar_conta_jogador(3);
