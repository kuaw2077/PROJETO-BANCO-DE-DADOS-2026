[readme_do_projeto (2).md](https://github.com/user-attachments/files/35646913/readme_do_projeto.2.md)
# Plataforma de Distribuicao de Jogos Digitais — Banco de Dados (PostgreSQL)

Projeto de modelagem e implementacao de um banco de dados relacional em **PostgreSQL** para uma loja e biblioteca de jogos digitais (inspirada na Steam), contemplando controle de catalogo, promocoes dinamicas, vendas proprias, envio de presentes entre usuarios, validacao automatica de classificacao indicativa, exclusao logica de contas (*Soft Delete*) e views analiticas.

---

## Organizacao do Repositorio

```text
.
├── README.md                  # Documentacao geral do projeto
├── tabelas.erd                # Diagrama Entidade-Relacionamento (ERD)
├── tabelas.sql                # 1. DDL: Criacao das 7 tabelas e chaves
├── trigger.sql                # 2. PL/pgSQL: Triggers de idade e biblioteca
├── funcoes.sql                # 3. PL/pgSQL: Functions e Procedures (venda e Soft Delete)
├── insert.sql                 # 4. DML: Carga inicial de dados
├── views.sql                  # 5. DQL: Criacao das 7 Views analiticas
└── select_join_order_by.sql   # 6. DQL: Consultas especificas, JOINs e relatorios
```

---

## Arquitetura e Modelagem Relacional

O banco de dados foi estruturado em **7 tabelas normalizadas**, garantindo integridade referencial, historico financeiro auditavel e suporte a relacionamentos Muitos-para-Muitos (N:N).

```mermaid
erDiagram
    CATEGORIAS ||--o{ CATEGORIAS_JOGOS : classifica
    JOGOS ||--o{ CATEGORIAS_JOGOS : pertence
    JOGOS ||--o{ JOGOS_PROMOCAO : possui
    JOGOS ||--o{ BIBLIOTECA : compoe
    JOGOS ||--o{ TRANSACAO : objeto_da_venda
    JOGADOR ||--o{ BIBLIOTECA : detem
    JOGADOR ||--o{ TRANSACAO : "comprador_id (paga)"
    JOGADOR ||--o{ TRANSACAO : "recebedor_id (recebe)"

    CATEGORIAS {
        serial id PK
        text nome
    }

    JOGOS {
        serial id PK
        text nome
        decimal valor_reais
        date data_lacamento
        text descricao
        int classificacao_ind
    }

    CATEGORIAS_JOGOS {
        int jogos_id_fk FK
        int categorias_id_fk FK
    }

    JOGADOR {
        serial id PK
        text nome_jogador
        text nick_name
        text email
        date data_cadastro
        date data_nasc
        boolean ativo
    }

    BIBLIOTECA {
        int jogos_id_fk FK
        int jogador_id_fk FK
        date data_compra
    }

    JOGOS_PROMOCAO {
        serial id PK
        int jogos_id_fk FK
        int desconto_porcentagem
        timestamp inicio_promocao
    }

    TRANSACAO {
        serial id PK
        int comprador_id FK
        int recebedor_id FK
        int jogos_id_fk FK
        decimal valor_pago_reais
        text tipo_transacao
        timestamp data_compra
    }
```

### Descricao das Tabelas

* **`categorias`**: Armazena os 8 generos principais da plataforma (*FPS, RPG, Acao, Terror, Aventura, Romantic, Simulacao* e *Sobrevivencia*).
* **`jogos`**: Registra o catalogo de 25 titulos (pagos e gratuitos), contendo preco base (`valor_reais`), data de lancamento, descricao e classificacao indicativa.
* **`categorias_jogos`**: Tabela associativa que resolve a cardinalidade N:N entre jogos e categorias.
* **`jogador`**: Cadastro de usuarios com nome, nickname, e-mail, data de cadastro, data de nascimento e a flag booleana `ativo` (`DEFAULT TRUE`) para controle de *Soft Delete*.
* **`biblioteca`**: Registra os jogos disponiveis na conta ativa de cada jogador.
* **`jogos_promocao`**: Controla os percentuais de desconto e data de inicio das ofertas sem sobrescrever o preco original na tabela `jogos`.
* **`transacao`**: Historico imutavel de aquisicoes e presentes, utilizando duplo relacionamento com `jogador` (`comprador_id` e `recebedor_id`), valor pago, forma de pagamento (*PIX, Cartao de Credito, Cartao de Debito, Gratuito*) e data/hora da operacao.

---

## Regras de Negocio e Automacoes (PL/pgSQL)

Toda a logica critica de negocio e validada diretamente na camada do SGBD por meio de **Triggers**, **Functions** e **Stored Procedures**:

### Triggers (`trigger.sql`)

1. **`trg_validar_classificacao_indicativa` (`BEFORE INSERT ON transacao`)**
   * Invoca `fn_validar_idade_compra()`.
   * Calcula a idade exata do recebedor (`AGE(CURRENT_DATE, data_nasc)`) antes de efetivar a transacao e compara com `classificacao_ind` do jogo. Caso o jogador seja menor que a idade exigida, lanca uma `EXCEPTION` e aborta a compra.
2. **`trg_compra_para_biblioteca` (`AFTER INSERT ON transacao`)**
   * Invoca `fn_enviar_para_biblioteca()`.
   * Insere automaticamente o jogo adquirido na tabela `biblioteca` do `recebedor_id` logo apos a aprovacao da compra.

### Functions (`funcoes.sql`)

* **`fn_preco_final_jogo(p_jogo_id INT)`**: Verifica se o jogo possui desconto ativo em `jogos_promocao` e retorna o preco final calculado com duas casas decimais (ou o preco original caso nao esteja em oferta).
* **`fn_total_jogos_jogador(p_jogador_id INT)`**: Retorna a quantidade total de jogos presentes na biblioteca de um jogador especifico.

### Stored Procedures (`funcoes.sql`)

* **`realizar_compra(p_comprador_id, p_recebedor_id, p_jogo_id, p_tipo_transacao)`**: Orquestra todo o fluxo de venda, calculando o preco promocional via `fn_preco_final_jogo`, gravando o recibo em `transacao` e acionando em cadeia as validacoes de idade e a entrega na biblioteca.
* **`desativar_conta_jogador(p_jogador_id)`**: Implementa o padrao de **Soft Delete (Exclusao Logica)**. Atualiza `ativo = FALSE` na tabela `jogador` e remove os titulos da `biblioteca` atual, preservando integralmente o historico financeiro na tabela `transacao`.

---

## Views Analiticas (`views.sql`)

Para simplificar o consumo dos dados pela camada de aplicacao e encapsular `JOINs` e expressoes condicionais (`CASE WHEN`), o projeto disponibiliza **7 Views**:

* **`view_categorias`**: Lista todos os generos cadastrados.
* **`view_catalogo_jogos`**: Exibe o catalogo completo de jogos com colunas formatadas.
* **`view_categorias_jogos`**: Consolida os jogos vinculados as suas respectivas categorias em ordem alfabetica.
* **`view_jogadores`**: Lista os usuarios cadastrados exibindo o status legivel (`Ativa` ou `Inativa`).
* **`view_biblioteca_jogadores`**: Relaciona cada jogador aos jogos adquiridos e suas datas de compra.
* **`view_transacoes_jogadores`**: Apresenta o historico completo de compras e presentes, identificando comprador, recebedor, status de ambas as contas, jogo, valor pago e metodo de pagamento.
* **`view_vitrine_promocoes`**: Exibe os jogos em promocao com o preco original, percentual de desconto e valor final calculado.

---

## Como Executar

Para que as regras automaticas (validacao de idade e preenchimento da biblioteca) funcionem durante a carga inicial, siga rigorosamente esta ordem:

1. Crie um banco de dados vazio no **PostgreSQL**:
   ```sql
   CREATE DATABASE steam;
   \c steam
   ```
2. Execute `tabelas.sql` para criar a estrutura fisica das tabelas.
3. Execute `trigger.sql` para ativar os gatilhos de validacao etaria e entrega automatica na biblioteca antes das insercoes.
4. Execute `funcoes.sql` para registrar as *Functions* e as *Procedures* de venda e exclusao logica.
5. Execute `insert.sql` para popular o banco; as transacoes registradas acionarao automaticamente as *Triggers* e preencherao a tabela `biblioteca`.
6. Execute `views.sql` para criar as 7 visoes virtuais do banco.
7. Execute `select_join_order_by.sql` para realizar as consultas especificas e gerar os relatorios.

### Exemplos de Testes Rapidos

```sql
-- Simular uma compra com desconto automatico e entrega na biblioteca:
CALL realizar_compra(1, 4, 7, 'PIX');

-- Desativar uma conta mantendo o historico financeiro (Soft Delete):
CALL desativar_conta_jogador(3);

-- Consultar a vitrine de ofertas:
SELECT * FROM view_vitrine_promocoes;

-- Consultar o historico de transacoes de um jogador especifico:
SELECT * FROM view_transacoes_jogadores
WHERE "Quem comprou" ILIKE '%gojo%' OR "Quem recebeu" ILIKE '%gojo%';
```
