CREATE TABLE categorias (
  id   SERIAL PRIMARY KEY,
  nome TEXT NOT NULL
);

CREATE TABLE jogos (
  id                  SERIAL PRIMARY KEY,
  nome                TEXT NOT NULL,
  valor_reais         decimal(6, 2),
  data_lacamento      date NOT NULL,
  descricao           TEXT,
  classificacao_ind   int NOT NULL
);

CREATE TABLE categorias_jogos (
  jogos_id_fk         integer REFERENCES jogos(id),
  categorias_id_fk    integer REFERENCES categorias(id)
);

CREATE TABLE jogador (
  id              SERIAL PRIMARY KEY,
  nome_jogador    TEXT NOT NULL,
  nick_name       TEXT NOT NULL,
  email           TEXT NOT NULL,
  data_cadastro   date NOT NULL,
  data_nasc       date NOT NULL,
  ativo           BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE biblioteca (
  jogos_id_fk     SERIAL REFERENCES jogos(id),
  jogador_id_fk   SERIAL REFERENCES jogador(id),
  data_compra     DATE
);

CREATE TABLE jogos_promocao (
  id                      SERIAL PRIMARY KEY,
  jogos_id_fk             SERIAL REFERENCES jogos(id),
  desconto_porcentagem    int NOT NULL,
  inicio_promocao         TIMESTAMP
);

CREATE TABLE transacao (
  id                SERIAL PRIMARY KEY,
  comprador_id      SERIAL REFERENCES jogador(id),
  recebedor_id      SERIAL REFERENCES jogador(id), -- 
  jogos_id_fk       SERIAL REFERENCES jogos(id),
  valor_pago_reais  decimal(6,2),
  tipo_transacao    TEXT NOT NULL,
  data_compra       TIMESTAMP NOT NULL
);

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

-- NOME CATEGORIAS
INSERT INTO categorias (nome)  VALUES ('FPS');
INSERT INTO categorias (nome)  VALUES ('RPG');
INSERT INTO categorias (nome)  VALUES ('Ação');
INSERT INTO categorias (nome)  VALUES ('Terror');
INSERT INTO categorias (nome)  VALUES ('Aventura');
INSERT INTO categorias (nome)  VALUES ('Romantic');
INSERT INTO categorias (nome)  VALUES ('Simulação');
INSERT INTO categorias (nome)  VALUES ('Sobrevivência');

-- INSERINDO OS JOGOS
INSERT INTO jogos(nome, valor_reais, data_lacamento, descricao, classificacao_ind)
VALUES

('The Witcher 3: Wild Hunt',        79.99,  '2015-05-18',   'RPG de mundo aberto.', 18),
('Resident Evil 4 Remake',          249.00, '2023-03-24',   'Sobrevivência em uma vila.', 18),
('Stardew Valley',                  24.99,  '2016-02-26',   'Construa a fazenda dos seus sonhos.', 10),
('Left 4 Dead 2',                   32.99,  '2009-11-17',   'Atire em zumbis com amigos.', 18),
('Doki Doki Literature Club Plus!', 28.99,  '2021-06-30',   'Um romance visual escolar envolvente.', 16),
('Florence',                        14.49,  '2020-02-13',   'Uma história interativa sobre o primeiro amor de uma jovem.', 10),
('Cyberpunk 2077',                  199.90, '2020-12-10',   'RPG de ação em mundo aberto na futurista Night City.', 18),
('Subnautica',                      88.99,  '2018-01-23',   'Explore e sobreviva nas profundezas de um oceano alienígena.', 10),
('Outlast',                         59.99,  '2013-09-04',   'Terror psicológico em primeira pessoa dentro de um manicômio.', 18),
('Red Dead Redemption 2',           299.90, '2018-10-26',   'Aventura épica no velho oeste americano.', 18),
('It Takes Two',                    199.00, '2021-03-26',   'Aventura cooperativa sobre um casal tentando salvar o casamento.', 12),
('Project Zomboid',                 59.99,  '2013-11-08',   'Simulador realista de sobrevivência em um apocalipse zumbi.', 16),
('Baldur''s Gate 3',                199.99, '2023-08-03',   'RPG épico baseado em Dungeons & Dragons com escolhas profundas.', 18),
('Phasmophobia',                    46.99,  '2020-09-18',   'Terror psicológico cooperativo de investigação paranormal.', 14),
('Cities: Skylines',                89.99,  '2015-03-10',   'Simulador moderno de construção e gerenciamento de cidades.', 10),
('The Last of Us Part I',           249.90, '2023-03-28',   'Jornada emocionante de ação e sobrevivência pós-apocalíptica.', 18),
('Life is Strange',                 79.90,  '2015-01-30',   'Aventura narrativa onde suas escolhas alteram o passado e o futuro.', 16),
('Terraria',                        32.99,  '2011-05-16',   'Explore, construa e lute em um mundo aberto 2D cheio de segredos.', 10),
('Resident Evil Village',           139.90, '2021-05-07',   'Terror de sobrevivência em um vilarejo europeu cheio de mistérios.', 18),
('Euro Truck Simulator 2',          61.99,  '2012-10-18',   'Viaje pela Europa entregando cargas e gerenciando sua frota.', 10),
('Coral Island',                    88.99,  '2023-11-14',   'Simulador de fazenda vibrante em uma ilha tropical com romances.', 10),
-- jogos gratis
('Counter-Strike 2',                0.00,   '2023-09-27',   'Jogo de tiro tático multiplayer.', 16),
('The Sims 4',                      0.00,   '2014-09-02',   'Controle pessoas virtuais e construa casas e histórias.', 12),
('Valorant',                        0.00,   '2020-06-02',   'Jogo de tiro tático 5v5 com agentes e habilidades.', 14),
('Apex Legends',                    0.00,   '2019-02-04',   'Battle Royale em equipes com personagens de habilidades únicas.', 14);


-- CONECTANDOS OS JOGOS AS CATEGORIAS

-- Jogo 1: Counter-Strike 2 -> FPS (1) e Ação (3)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (1, 1);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (1, 3);

-- Jogo 2: The Witcher 3 -> RPG (2), Ação (3) e Aventura (5)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (2, 2);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (2, 3);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (2, 5);

-- Jogo 3: Resident Evil 4 -> Ação (3), Terror (4) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (3, 3);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (3, 4);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (3, 8);

-- Jogo 4: Stardew Valley -> RPG (2), Romantic (6) e Simulação (7)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (4, 2);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (4, 6);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (4, 7);

-- Jogo 5: Left 4 Dead 2 -> FPS (1), Terror (4) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (5, 1);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (5, 4);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (5, 8);

-- Jogo 6: Romantic (6) e Aventura (5)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (6, 6);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (6, 5);

-- Jogo 7: Romantic (6)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (7, 6);

-- Jogo 8: Cyberpunk 2077 -> FPS (1), RPG (2) e Ação (3)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (8, 1);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (8, 2);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (8, 3);

-- Jogo 9: Subnautica -> Aventura (5), Simulação (7) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (9, 5);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (9, 7);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (9, 8);

-- Jogo 10: Outlast -> Terror (4) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (10, 4);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (10, 8);

-- Jogo 11: The Sims 4 -> Romantic (6) e Simulação (7)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (11, 6); 
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (11, 7);

-- Jogo 12: Red Dead Redemption 2 -> Ação (3) e Aventura (5)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (12, 3); 
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (12, 5);

-- Jogo 13: Valorant -> FPS (1) e Ação (3)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (13, 1);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (13, 3);

-- Jogo 14: It Takes Two -> Aventura (5) e Romantic (6)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (14, 5);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (14, 6);

-- Jogo 15: Project Zomboid -> RPG (2), Simulação (7) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (15, 2);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (15, 7);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (15, 8);

-- Jogo 16: Baldur's Gate 3 -> RPG (2), Aventura (5) e Romantic (6)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (16, 2);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (16, 5);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (16, 6);

-- Jogo 17: Phasmophobia -> Terror (4) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (17, 4);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (17, 8);

-- Jogo 18: Apex Legends -> FPS (1) e Ação (3)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (18, 1);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (18, 3);

-- Jogo 19: Cities: Skylines -> Simulação (7)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (19, 7);

-- Jogo 20: The Last of Us Part I -> Ação (3), Aventura (5) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (20, 3);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (20, 5);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (20, 8);

-- Jogo 21: Life is Strange -> Aventura (5) e Romantic (6)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (21, 5);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (21, 6);

-- Jogo 22: Terraria -> RPG (2), Ação (3), Aventura (5) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (22, 2);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (22, 3);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (22, 5);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (22, 8);

-- Jogo 23: Resident Evil Village -> FPS (1), Ação (3), Terror (4) e Sobrevivência (8)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (23, 1); 
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (23, 3);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (23, 4);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (23, 8);

-- Jogo 24: Euro Truck Simulator 2 -> Simulação (7)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (24, 7);

-- Jogo 25: Coral Island -> RPG (2), Romantic (6) e Simulação (7)
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (25, 2);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (25, 6);
INSERT INTO categorias_jogos (jogos_id_fk, categorias_id_fk) VALUES (25, 7);

-- INSERINDO OS JOGADORES
INSERT INTO jogador (nome_jogador, nick_name, email, data_cadastro, data_nasc)
VALUES
('Jonas Silva',       'gamerBR',          'gamer@email.com',    '2023-01-10',     '2000-08-22'),
('Joao Freitas',      'joao',             'jao@email.com',      '2020-03-01',     '2001-11-05'),
('Pedro Santos',      'pedrinhoJJ',       'pedro@email.com',    '2011-08-11',     '2000-12-22'),
('Jon Snow',          'ReiDoNorte',       'j.snow@email.com',   '2021-11-08',     '1992-12-25'),
('Hermione G.',       'SabeTudo_HP',      'hermione@email.com', '2020-09-01',     '1999-09-19'),
('Kaine Ferron',      'Alcaide-mor',      'ferron@email.com',   '2022-07-14',     '1978-09-07'),
('Helena Marino',     'eterna',           'chama.eterna.com',   '2021-07-07',     '1979-01-10'),
('Monkey D. Luffy',   'ReiDosPiratas',    'luffy@email.com',    '2021-05-05',     '2005-05-05'),
('Levi Ackerman',     'CapitaoLevi',      'levi@email.org',     '2022-12-25',     '1990-12-25'),
('Satoru Gojo',       'O_MaisForte',      'gojo@email.com',     '2023-12-07',     '1994-12-07'),
('Eren Yeager',       'Titã',             'tatakae@gmail.com',  '2000-11-01',     '2000-03-30'),
('Katniss Everdeen',  'Tordo_D12',        'katniss@panem.org',  '2022-05-04',     '1998-05-08'),
('Light Yagami',      'Kira_DN',          'light@email.com',    '2021-02-28',     '2001-02-28');


-- DADOS DA TRANSAÇÃO
INSERT INTO transacao (comprador_id, recebedor_id, jogos_id_fk, valor_pago_reais, tipo_transacao, data_compra)
VALUES
-- Compras para si mesmo (comprador_id = recebedor_id)
(1, 1, 2,   79.99,    'Cartão de Crédito',  '2024-03-10 14:22:00'), -- Jonas comprou The Witcher 3
(2, 2, 3,   249.00,   'PIX',                '2024-03-12 19:45:12'), -- Joao comprou Resident Evil 4 Remake
(4, 4, 4,   24.99,    'Cartão de Débito',   '2024-03-15 09:10:05'), -- Jon Snow comprou Stardew Valley
(6, 6, 1,   0.00,     'Gratuito',           '2024-03-18 21:30:00'), -- Kaine resgatou Counter-Strike 2
(8, 8, 5,   32.99,    'Cartão de Débito',   '2024-03-20 11:05:33'), -- Levi comprou Left 4 Dead 2
(11, 11, 22, 0.00,    'Gratuito',           '2024-04-02 10:15:00'), -- Eren Yeager resgatou Counter-Strike 2 (ID 22)
(12, 12, 8,  88.99,   'PIX',                '2024-04-03 16:40:22'), -- Katniss Everden comprou Subnautica (ID 8)
(13, 13, 13, 199.99,  'Cartão de Crédito',  '2024-04-04 20:10:00'), -- Light Yagami comprou Baldur's Gate 3 (ID 13)
(9,  9,  16, 249.90,  'Cartão de Débito',   '2024-04-05 22:05:11'), -- Levi Ackerman comprou The Last of Us Part I (ID 16)
(10, 10, 24, 0.00,    'Gratuito',           '2024-04-06 14:30:00'), -- Satoru Gojo resgatou Valorant (ID 24)
(8,  8,  25, 0.00,    'Gratuito',           '2024-04-07 18:12:45'), -- Monkey D. Luffy resgatou Apex Legends (ID 25)
(5,  5,  23, 0.00,    'Gratuito',           '2024-04-08 09:50:30'), -- Hermione G. resgatou The Sims 4 (ID 23)
(6,  6,  15, 89.99,   'Cartão de Crédito',  '2024-04-09 11:20:00'), -- Kaine Ferron comprou Cities: Skylines (ID 15)
(1,  1,  7,  99.95,   'Cartão de Crédito',  '2024-04-15 10:10:00'), -- Jonas comprou Cyberpunk 2077 (promo)
(1,  1,  22, 0.00,    'Gratuito',           '2024-04-15 11:00:00'), -- Jonas resgatou Counter-Strike 2
(2,  2,  10, 119.96,  'PIX',                '2024-04-16 14:20:00'), -- Joao comprou Red Dead Redemption 2 (promo)
(2,  2,  24, 0.00,    'Gratuito',           '2024-04-16 15:00:00'), -- Joao resgatou Valorant
(3,  3,  23, 0.00,    'Gratuito',           '2024-04-17 09:30:00'), -- Pedro resgatou The Sims 4
(3,  3,  18, 32.99,   'Cartão de Débito',   '2024-04-17 16:45:00'), -- Pedro comprou Terraria
(4,  4,  1,  19.99,   'PIX',                '2024-04-18 19:10:00'), -- Jon Snow comprou The Witcher 3 (promo)
(4,  4,  16, 149.94,  'Cartão de Crédito',  '2024-04-18 20:00:00'), -- Jon Snow comprou The Last of Us Part I (promo)
(5,  5,  13, 159.99,  'Cartão de Crédito',  '2024-04-19 12:15:00'), -- Hermione comprou Baldur's Gate 3 (promo)
(5,  5,  21, 88.99,   'PIX',                '2024-04-19 13:00:00'), -- Hermione comprou Coral Island
(6,  6,  20, 61.99,   'Cartão de Débito',   '2024-04-20 08:40:00'), -- Kaine Ferron comprou Euro Truck Simulator 2
(7,  7,  17, 79.90,   'PIX',                '2024-04-21 17:20:00'), -- Helena Marino comprou Life is Strange
(7,  7,  23, 0.00,    'Gratuito',           '2024-04-21 18:00:00'), -- Helena Marino resgatou The Sims 4
(9,  9,  19, 48.96,   'Cartão de Crédito',  '2024-04-22 21:15:00'), -- Levi Ackerman comprou Resident Evil Village (promo)
(10, 10, 7,  99.95,   'Cartão de Crédito',  '2024-04-23 22:30:00'), -- Satoru Gojo comprou Cyberpunk 2077 (promo)
(11, 11, 2,  249.00,  'PIX',                '2024-04-24 14:10:00'), -- Eren Yeager comprou Resident Evil 4 Remake
(12, 12, 25, 0.00,    'Gratuito',           '2024-04-25 16:00:00'), -- Katniss Everdeen resgatou Apex Legends
(13, 13, 9,  11.99,   'Cartão de Débito',   '2024-04-26 23:40:00'), -- Light Yagami comprou Outlast (promo)

-- Compras como presente (comprador_id diferente do recebedor_id)
(5, 7, 4,   24.99,    'PIX',                '2024-03-22 16:40:00'), -- Hermione deu Stardew Valley de presente para o Luffy
(9, 10, 6,  28.99,    'Cartão de Crédito',  '2024-03-25 23:15:10'), -- Satoru Gojo deu Doki Doki de presente para o Light
(1, 3, 7,   14.49,    'Cartão de Crédito',  '2024-03-28 18:00:45'), -- Jonas deu Florence de presente para o Pedro
(10, 11, 12, 59.99,   'Cartão de Crédito',  '2024-04-10 21:00:00'), -- Satoru Gojo deu Project Zomboid (ID 12) para Eren Yeager
(4,  12, 10, 119.96,  'PIX',                '2024-04-11 13:25:19'), -- Jon Snow deu Red Dead Redemption 2 (ID 10 - promo) para Katniss
(7,  2,  11, 199.00,  'Cartão de Crédito',  '2024-04-12 19:45:00'), -- Helena Marino deu It Takes Two (ID 11) para Joao Freitas
(13, 9,  14, 46.99,   'PIX',                '2024-04-13 15:10:05'), -- Light Yagami deu Phasmophobia (ID 14) para Levi Ackerman
(1,  6,  10, 119.96,  'Cartão de Crédito',  '2024-04-27 10:00:00'), -- Jonas deu Red Dead Redemption 2 para Kaine Ferron
(4,  7,  3,  24.99,   'PIX',                '2024-04-27 11:30:00'), -- Jon Snow deu Stardew Valley para Helena Marino
(8,  11, 4,  32.99,   'Cartão de Débito',   '2024-04-28 15:20:00'), -- Luffy deu Left 4 Dead 2 para Eren Yeager
(10, 13, 14, 46.99,   'Cartão de Crédito',  '2024-04-28 19:50:00'), -- Satoru Gojo deu Phasmophobia para Light Yagami
(5,  3,  11, 199.00,  'PIX',                '2024-04-29 14:00:00'), -- Hermione deu It Takes Two para Pedro Santos
(9,  12, 16, 149.94,  'Cartão de Crédito',  '2024-04-30 18:10:00'), -- Levi deu The Last of Us Part I para Katniss Everdeen
(3,  8,  18, 32.99,   'Cartão de Débito',   '2024-04-14 17:30:00'); -- Pedro Santos deu Terraria (ID 18) para Monkey D. Luffy

-- JOGOS EM PROMOÇÃO
INSERT INTO jogos_promocao (jogos_id_fk, desconto_porcentagem, inicio_promocao)
VALUES
(2,  75, '2024-04-01 00:00:00'),    -- The Witcher 3 com 75% de desconto
(8,  50, '2024-04-01 00:00:00'),    -- Cyberpunk 2077 com 50% de desconto
(10, 80, '2024-04-05 12:00:00'),    -- Outlast com 80% de desconto
(14, 60, '2024-04-10 10:00:00'),    -- It Takes Two com 60% de desconto
(1,  75, '2024-04-01 00:00:00'),    -- The Witcher 3 (ID 1) com 75% de desconto
(7,  50, '2024-04-01 00:00:00'),    -- Cyberpunk 2077 (ID 7) com 50% de desconto
(9,  80, '2024-04-05 12:00:00'),    -- Outlast (ID 9) com 80% de desconto
(10, 60, '2024-04-10 10:00:00'),    -- Red Dead Redemption 2 (ID 10) com 60% de desconto
(13, 20, '2024-04-12 08:00:00'),    -- Baldur's Gate 3 (ID 13) com 20% de desconto
(16, 40, '2024-04-15 14:00:00'),    -- The Last of Us Part I (ID 16) com 40% de desconto
(19, 65, '2024-04-18 00:00:00');    -- Resident Evil Village (ID 19) com 65% de desconto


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


-- JOGOS
SELECT * FROM categorias;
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

-- BIBLIOTECA DE UM DERTERMINADO JOGADOR
SELECT 
    j.nome_jogador  AS "Jogador",
    j.nick_name     AS "Nickname",
    g.nome          AS "Jogo",
    t.data_compra   AS "Data da compra"
FROM transacao t
JOIN jogador j ON t.recebedor_id = j.id
JOIN jogos g   ON t.jogos_id_fk = g.id
WHERE j.id = 13
-- WHERE j.id ILIKE '%gojo%'
ORDER BY t.data_compra;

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
WHERE comp.nome_jogador ILIKE '%gojo%' OR rec.nome_jogador ILIKE '%gojo%'
ORDER BY t.data_compra;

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
