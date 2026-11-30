-- 1. VIEW: CATEGORIAS
CREATE OR REPLACE VIEW view_categorias AS
SELECT * FROM categorias;

-- 2. VIEW: CATÁLOGO DE JOGOS
CREATE OR REPLACE VIEW view_catalogo_jogos AS
SELECT
  j.id                AS "ID",
  j.nome              AS "Nome do jogo",
  j.valor_reais       AS "Valor R$",
  j.data_lacamento    AS "Data de lançamento",
  j.descricao         AS "Descrição do jogo",
  j.classificacao_ind AS "Classificação do jogo"
FROM jogos j;

-- 3. VIEW: CATEGORIAS E JOGOS
CREATE OR REPLACE VIEW view_categorias_jogos AS
SELECT
  j.nome              AS "Jogos", 
  c.nome              AS "Categoria" 
FROM categorias_jogos cj 
JOIN jogos j        ON cj.jogos_id_fk = j.id
JOIN categorias c   ON cj.categorias_id_fk = c.id
ORDER BY j.nome;

-- 4. VIEW: JOGADORES
CREATE OR REPLACE VIEW view_jogadores AS
SELECT
  j.id            AS "ID",
  j.nome_jogador  AS "Jogador",
  j.nick_name     AS "Nome no jogo",
  j.email         AS "e-mail",
  j.data_cadastro AS "Data de cadastro",
  j.data_nasc     AS "Data de nascimento",
  CASE WHEN j.ativo THEN 'Ativa' ELSE 'Inativa' END AS "Status"
FROM jogador j;

-- 5. VIEW: BIBLIOTECA DOS JOGADORES (via transações recebidas)
CREATE OR REPLACE VIEW view_biblioteca_jogadores AS
SELECT 
    j.id            AS "ID Jogador",
    j.nome_jogador  AS "Jogador",
    j.nick_name     AS "Nickname",
    g.id            AS "ID Jogo",
    g.nome          AS "Jogo",
    t.data_compra   AS "Data da compra"
FROM transacao t
JOIN jogador j ON t.recebedor_id = j.id
JOIN jogos g   ON t.jogos_id_fk = g.id
ORDER BY t.data_compra;

-- 6. VIEW: TRANSAÇÕES DOS JOGADORES
CREATE OR REPLACE VIEW view_transacoes_jogadores AS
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
ORDER BY t.data_compra;

-- 7 MOSTRA OS JOGOS EM PROMOÇÃO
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
SELECT * FROM view_categorias;
SELECT * FROM view_catalogo_jogos;
SELECT * FROM view_categorias_jogos;
SELECT * FROM view_jogadores;
SELECT * FROM view_transacoes_jogadores;
SELECT * FROM view_biblioteca_jogadores;
