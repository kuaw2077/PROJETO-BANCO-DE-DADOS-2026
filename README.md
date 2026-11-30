# PROJETO-BANCO-DE-DADOS-2026
[readme_do_projeto.md](https://github.com/user-attachments/files/35586898/readme_do_projeto.md)
# Plataforma de Distribuição Digital de Jogos (Modelo Steam)

Projeto acadêmico de modelagem e implementação de um banco de dados relacional em **PostgreSQL**, inspirado em plataformas de distribuição digital como a **Steam**. O sistema gerencia o catálogo de jogos, categorias, ofertas promocionais, cadastro de jogadores, transações financeiras (compras próprias e presentes) e a biblioteca pessoal de cada usuário.

## Diagrama Entidade-Relacionamento (DER)

```mermaid
erDiagram
    CATEGORIAS {
        int id PK
        string nome
    }
    
    JOGOS {
        int id PK
        string nome
        decimal valor_reais
        date data_lacamento
        string descricao
        int classificacao_ind
    }
    
    CATEGORIAS_JOGOS {
        int jogos_id_fk FK
        int categorias_id_fk FK
    }
    
    JOGADOR {
        int id PK
        string nome_jogador
        string nick_name
        string email
        date data_cadastro
        date data_nasc
    }
    
    BIBLIOTECA {
        int jogos_id_fk PK, FK
        int jogador_id_fk PK, FK
        date data_compra
    }
    
    JOGOS_PROMOCAO {
        int id PK
        int jogos_id_fk FK
        int desconto_porcentagem
        timestamp inicio_promocao
    }
    
    TRANSACAO {
        int id PK
        int comprador_id FK
        int recebedor_id FK
        int jogos_id_fk FK
        decimal valor_pago_reais
        string tipo_transacao
        timestamp data_compra
    }

    JOGOS ||--o{ CATEGORIAS_JOGOS : "possui"
    CATEGORIAS ||--o{ CATEGORIAS_JOGOS : "classifica"
    
    JOGADOR ||--o{ BIBLIOTECA : "possui"
    JOGOS ||--o{ BIBLIOTECA : "está na"
    
    JOGOS ||--o{ JOGOS_PROMOCAO : "entra em"
    
    JOGADOR ||--o{ TRANSACAO : "realiza (comprador)"
    JOGADOR ||--o{ TRANSACAO : "recebe (recebedor)"
    JOGOS ||--o{ TRANSACAO : "contém"
```

## Estrutura das Tabelas (`tabelas.sql`)

O banco de dados é composto por **7 tabelas** inter-relacionadas:

* **`categorias`**: Armazena os gêneros dos jogos (*FPS, RPG, Ação, Terror, Aventura, Romantic, Simulação, Sobrevivência*).
* **`jogos`**: Catálogo de títulos com preço base (`valor_reais`), data de lançamento, descrição e classificação indicativa (`classificacao_ind`).
* **`categorias_jogos`**: Tabela associativa (*N:N*) que vincula múltiplos gêneros a cada jogo.
* **`jogador`**: Cadastro dos usuários da plataforma (`nome_jogador`, `nick_name`, `email`, `data_cadastro` e `data_nasc`).
* **`jogos_promocao`**: Controla os percentuais de desconto (`desconto_porcentagem`) e a data de início das ofertas.
* **`transacao`**: Histórico financeiro das aquisições, diferenciando compras para a própria conta (`comprador_id = recebedor_id`) e envios de presentes entre usuários, além da forma de pagamento (*PIX, Cartão de Crédito, Cartão de Débito, Gratuito*).
* **`biblioteca`**: Inventário pessoal de jogos adquiridos e disponíveis na conta de cada jogador.

## Regras de Negócio e Automação (PL/pgSQL)

Além das operações fundamentais de **DDL**, **DML** (`INSERT`, `UPDATE`, `DELETE`) e **DQL** (`SELECT`, `JOIN`, `ORDER BY`), o projeto conta com objetos avançados no PostgreSQL:

### Triggers (`trigger.sql`)

* **`trg_validar_classificacao_indicativa` (`BEFORE INSERT` em `transacao`)**: Executa a função `fn_validar_idade_compra()`, que calcula a idade atual do jogador recebedor (`recebedor_id`) a partir de sua `data_nasc` e bloqueia a operação com `RAISE EXCEPTION` caso ele seja menor que a `classificacao_ind` do jogo.
* **`trg_compra_para_biblioteca` (`AFTER INSERT` em `transacao`)**: Executa a função `fn_enviar_para_biblioteca()`, inserindo automaticamente o jogo adquirido e a data da compra na tabela `biblioteca` do recebedor (`ON CONFLICT DO NOTHING` evita duplicidades).

### Functions & Stored Procedures (`funcoes.sql`)

* **`fn_preco_final_jogo(p_jogo_id)`**: Verifica se o título possui desconto ativo em `jogos_promocao` e retorna o preço final calculado (ou o valor original, caso não esteja em oferta).
* **`fn_total_jogos_jogador(p_jogador_id)`**: Retorna a quantidade total de jogos presentes na biblioteca de um determinado usuário.
* **`realizar_compra(...)`**: *Procedure* (`CALL`) que utiliza `fn_preco_final_jogo` para calcular automaticamente o valor promocional e registra a compra na tabela `transacao`, acionando em cadeia as *Triggers* de validação etária e entrega na biblioteca.

### Views (`views.sql`), Consultas (`select_join_order_by.sql`) e Índices (`indices.md`)

* **Views (`views.sql`)**: Camadas de visualização virtuais (`vw_vitrine_promocoes`, `vw_jogos_categorias`, `vw_biblioteca_jogadores`, `vw_historico_transacoes`) para simplificar consultas recorrentes.
* **Consultas (`select_join_order_by.sql`)**: Scripts DQL utilizando `SELECT`, múltiplos `JOIN`, filtros (`WHERE` / `ILIKE`) e ordenações (`ORDER BY`) para extração de relatórios.
* **Índices (`indices.md`)**: Criados sobre chaves estrangeiras (`jogos_id_fk`, `categorias_id_fk`, `comprador_id`, `recebedor_id`) e colunas de pesquisa frequente (`nome`, `nick_name`, `email`, `data_compra`) para otimizar o desempenho das junções e filtros.

## Organização do Repositório

```text
├── tabelas.sql                # 1. Criação das tabelas, PKs e FKs (DDL)
├── tabelas.erd                # Diagrama Entidade-Relacionamento (ERD Editor)
├── trigger.sql                # 2. Triggers e funções de automação
├── funcoes.sql                # 3. Functions e Procedures armazenadas
├── insert.sql                 # 4. Carga inicial de dados (DML)
├── views.sql                  # 5. Criação das Views (consultas virtuais)
├── select_join_order_by.sql   # 6. Consultas, junções e relatórios (DQL)
├── indices.md                 # Documentação e scripts de indexação
└── README.md                  # Documentação principal do projeto
```

## Tecnologias Utilizadas

* **SGBD:** PostgreSQL
* **Linguagens:** SQL & PL/pgSQL
* **Modelagem:** ERD Editor & Mermaid.js

## Como Executar

Para que as regras automáticas (validação de idade e preenchimento da biblioteca) funcionem durante a carga inicial, siga rigorosamente esta ordem:

1. Crie um banco de dados vazio no **PostgreSQL**.
2. Execute `tabelas.sql` para criar a estrutura física das tabelas.
3. Execute `trigger.sql` para ativar os gatilhos de validação etária e entrega automática na biblioteca antes das inserções.
4. Execute `funcoes.sql` para registrar as *Functions* e a *Procedure* de vendas.
5. Execute `insert.sql` para popular o banco; as transações registradas acionarão automaticamente as *Triggers* e preencherão a tabela `biblioteca`.
6. Execute `views.sql` para criar as visões virtuais do banco.
7. Execute `select_join_order_by.sql` para realizar as consultas e gerar os relatórios.
