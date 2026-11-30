SELECT * FROM categorias;
-- JOGOS
SELECT
j.nome              AS "Nome do jogo",
j.valor_reais       AS "Valor R$",
j.data_lacamento    AS "Data de lançamento",
j.descricao         AS "Descrição do jogo",
j.classificacao_ind AS "Classificação do jogo"
FROM jogos j;

-- CATEGORIAS E JOGOS
SELECT
j.nome              AS "Jogos", 
c.nome              AS "Categoria" 
FROM categorias_jogos cj 
JOIN jogos j        ON cj.jogos_id_fk = j.id
JOIN categorias c   ON cj.categorias_id_fk = c.id
ORDER BY j.nome;

-- JOGADORES
SELECT
j.nome_jogador  AS "Jogador",
j.nick_name     AS  "Nome no jogo",
j.email         AS "e-mail",
j.data_cadastro AS "Data de cadastro",
j.data_nasc     AS "Data de nascimento"
FROM jogador j;

-- JOGOS EM PROMOÇÃO
SELECT
j.nome                  AS "Jogos",
p.desconto_porcentagem  AS "Desconto (%)",
p.inicio_promocao       AS "Inicio da promoção"
FROM jogos_promocao p
JOIN jogos j            ON p.jogos_id_fk = j.id;

-- TRANSAÇÕES DOS JOGADORES
SELECT
  comp.nome_jogador   AS "Quem comprou",
  CASE WHEN comp.ativo THEN 'Ativa' ELSE 'Inativa' END AS "Status Comprador",
  rec.nome_jogador    AS "Quem recebeu",
  CASE WHEN rec.ativo THEN 'Ativa' ELSE 'Inativa' END  AS "Status Recebedor",
  g.nome              AS "Jogo",
  t.valor_pago_reais  AS "Valor pago R$",
  t.tipo_transacao    AS "Tipo de Transação",
  t.data_compra       AS "Data da compra"
FROM transacao t
JOIN jogos g          ON t.jogos_id_fk = g.id
JOIN jogador comp     ON t.comprador_id = comp.id
JOIN jogador rec      ON t.recebedor_id = rec.id
-- WHERE comp.nome_jogador ILIKE '%Pedro%' OR rec.nome_jogador ILIKE '%Pedro%'
ORDER BY t.data_compra;

-- BIBLIOTECA DE UM DERTERMINADO JOGADOR
SELECT 
    j.nome_jogador  AS "Jogador",
    j.nick_name     AS "Nickname",
    g.nome          AS "Jogo",
    t.data_compra   AS "Data da compra"
FROM transacao t
JOIN jogador j ON t.recebedor_id = j.id
JOIN jogos g   ON t.jogos_id_fk = g.id
WHERE j.nome_jogador ILIKE '%gojo%'
ORDER BY t.data_compra;
