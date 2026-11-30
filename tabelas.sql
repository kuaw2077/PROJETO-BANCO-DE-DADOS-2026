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
