## Projeto Sistema de Aluguel de Equipamentos Médicos

Trabalho final da disciplina de **Banco de Dados II** – Engenharia de Software, Centro Universitário UNISATC (Prof. Jorge Luiz da Silva).

Este projeto consiste na criação do modelo físico de um banco de dados para uma empresa que **aluga equipamentos médicos** (ventiladores, monitores, bombas de infusão etc.) para clientes pessoa física e jurídica. O banco controla os equipamentos e seus fornecedores, os contratos de locação, o financeiro, as manutenções, a calibração, os chamados técnicos e a logística de entrega e recolha.

Foi desenvolvido também um CRUD em **Python + Streamlit** para o cadastro de equipamentos. A aplicação conecta direto no SQL Server pela biblioteca **pyodbc** e realiza operações de adição, atualização e exclusão dos dados, usando os conceitos e as práticas de SQL vistos em aula.

### Integrantes
Eliseu Mateus Corrêa - [eliseumcorrea](https://github.com/eliseumcorrea)<br>
João Vítor - [JoaoCardoso18](https://github.com/JoaoCardoso18)<br>
Jônata Rodrigues - [jonatarodrigues](https://github.com/jonatarodrigues)<br>
Luiz Henrique Warmling - [PandaWarmling](https://github.com/PandaWarmling)<br>

### Modelo Físico
Utilizamos a ferramenta de modelagem de dados [dbdiagram.io](https://dbdiagram.io/) para a criação do modelo físico do banco de dados e posterior exportação dos scripts DDL das tabelas e relacionamentos.<br>
O modelo tem **15 tabelas**: `equipamentos`, `fornecedores`, `clientes`, `clientes_pf`, `clientes_pj`, `contratos`, `itens_contrato`, `valores_locacao`, `financeiro`, `funcionarios`, `funcoes`, `manutencoes`, `orcamentos`, `chamados` e `logistica`.

![Modelo físico](Modelo_fisico/modeloFisico_V2.png)

A análise de normalização (1FN, 2FN e 3FN), com as quebras encontradas e as justificativas, está em [Modelo_fisico/Normalizacao.md](Modelo_fisico/Normalizacao.md).

### Dicionário de Dados
As informações sobre as tabelas e os índices foram documentadas na planilha [dicionario_modelo_fisico-3.xlsx](Dicionario_Dados/dicionario_modelo_fisico-3.xlsx).

### Scripts SQL
Para este projeto foi utilizado o banco de dados [Microsoft SQL Server](https://www.microsoft.com/pt-br/sql-server/sql-server-downloads) (edição Express), administrado pelo [SQL Server Management Studio (SSMS)](https://learn.microsoft.com/pt-br/ssms/download-sql-server-management-studio-ssms).

Abaixo, os scripts SQL separados por tipo:
+ [DDL – criação do banco e das tabelas](Modelo_fisico/ddl_aluguel_equipamentos_medicosV2.txt) (com `CHECK`, `DEFAULT`, `UNIQUE` e chaves estrangeiras)
+ [DML – carga de dados de exemplo](Script/DML.sql)
+ [Perguntas de negócio – índices, stored procedures, função e consultas](Perguntas_Negocio/)

### Perguntas de Negócio
Cada pergunta tem seu próprio script, com a criação dos índices que a consulta utiliza. O plano de execução de cada uma pode ser evidenciado no SSMS ativando **Incluir Plano de Execução Real** (`Ctrl+M`) antes de executar o script.

| # | Pergunta | Estruturas utilizadas | Índices | Script |
|---|---|---|---|---|
| 1 | Quais equipamentos mais geraram receita de locação nos últimos 12 meses, qual a posição de cada um dentro do seu fabricante e quanto representam do faturamento total? | CTE, JOIN, funções de janela (`DENSE_RANK`, `SUM OVER`) | `idx_contratos_data_inicio` | [pergunta_01.sql](Perguntas_Negocio/pergunta_01.sql) |
| 2 | Quais clientes estão inadimplentes e qual o valor total em atraso de cada um (com filtro opcional por UF)? | Stored procedure com parâmetros, JOIN, índice filtrado | `idx_financeiro_em_aberto` | [pergunta_02.sql](Perguntas_Negocio/pergunta_02.sql) |
| 3 | Quais equipamentos que estão hoje com clientes têm a calibração vencida ou vencendo nos próximos 30 dias, e com quem estão? | JOIN, subconsulta | `idx_equipamentos_prox_calibracao`, `idx_itens_contrato_equipamento` | [pergunta_03.sql](Perguntas_Negocio/pergunta_03.sql) |
| 4 | Quais equipamentos custaram mais em manutenção do que renderam em locação no ano (candidatos a descarte ou substituição)? | Stored procedure com parâmetros, CTE, JOIN e LEFT JOIN | `ix_manutencoes_data_entrada` | [pergunta_04.sql](Perguntas_Negocio/pergunta_04.sql) |
| 5 | Qual a taxa de ocupação da frota por fabricante (locados, em manutenção e disponíveis)? | Função escalar, trigger, subconsulta, função de janela (`SUM OVER`), agregação condicional | `ix_equipamentos_fabricante` | [pergunta_05.sql](Perguntas_Negocio/pergunta_05.sql) |
| 6 | Quais equipamentos tiveram chamados de suporte reincidentes (um novo chamado em até 30 dias após o anterior) nos últimos 12 meses, quantos foram urgentes e qual o tempo médio de resolução desses chamados? | CTE, subconsulta correlacionada, JOIN, agregação condicional (`SUM` com `CASE`), HAVING | `idx_chamados_equip_abertura` | [pergunta_06.sql](Perguntas_Negocio/pergunta_06.sql) |

### Objetos do Banco de Dados
Objetos obrigatórios do trabalho (1 função, 1 trigger, 1 stored procedure e N índices) e a justificativa de cada escolha:

| Tipo | Objeto | Justificativa |
|---|---|---|
| Stored procedure | `sp_clientes_inadimplentes` (P2) | Relatório usado com frequência pelo financeiro, com parâmetros (data de referência e UF). A procedure fica compilada no servidor e é reaproveitada sem reescrever a consulta. |
| Stored procedure | `pr_candidatos_descarte` (P4) | Recebe o período (`@inicio`, `@fim`) e devolve os equipamentos que deram prejuízo, encapsulando uma regra de negócio que envolve várias tabelas. |
| Função | `fn_percentual` (P5) | Cálculo de percentual reaproveitável em qualquer consulta (ocupação, participação no faturamento etc.), centralizando a fórmula e o tratamento de casas decimais. |
| Trigger | `trg_devolucao_contrato` (P5) | `AFTER UPDATE` em `contratos`: quando a data de devolução é preenchida, volta os equipamentos do contrato para `disponivel` e encerra o contrato. Mantém correto o `equipamentos.status` (desnormalização intencional, ver [Normalizacao.md](Modelo_fisico/Normalizacao.md)) sem depender de nenhuma aplicação lembrar de atualizá-lo. |
| Índices | um ou mais por pergunta (tabela acima) | Cada consulta tem um índice nas colunas do filtro ou da junção, permitindo **Index Seek** no lugar de varrer a tabela inteira (Table/Index Scan). Alguns usam `INCLUDE` (índice de cobertura) e filtro (`WHERE data_pagamento IS NULL`). |

### Código Fonte do CRUD
O CRUD é uma tela de **adição, edição e exclusão** da tabela `equipamentos`, com a lista de fornecedores carregada do banco.

- Linguagem de programação **Python 3.10+**
- Framework **[Streamlit](https://streamlit.io/)**, que gera a tela no navegador direto do script Python, sem API separada
- Biblioteca **[pyodbc](https://github.com/mkleehammer/pyodbc)** para conexão com o SQL Server
- Biblioteca **[pandas](https://pandas.pydata.org/)** para exibir as consultas em tabela
- Driver ODBC do SQL Server, detectado automaticamente (18, 17 ou o driver `SQL Server` que já vem com o Windows)

Todas as operações usam **queries parametrizadas** (`?`), o que evita SQL Injection. As regras de negócio (`CHECK`, `UNIQUE`, `FOREIGN KEY`) ficam no banco, e a tela captura o erro do SQL Server e mostra uma mensagem para o usuário.

### Passos para execução do CRUD

1. Criar o banco executando no SSMS o script [DDL](Modelo_fisico/ddl_aluguel_equipamentos_medicosV2.txt) e depois o [DML](Script/DML.sql).

1. Clonar o repositório e entrar na pasta do CRUD.
```
git clone https://github.com/jonatarodrigues/bd2-work.git
cd bd2-work/Crud
```
1. Criar o ambiente virtual e instalar as dependências.
```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```
1. Executar a aplicação. Ela abre no navegador em `http://localhost:8501`.
```
python -m streamlit run crud.py
```
1. Na barra lateral, escolher o servidor (a lista traz as instâncias do SQL Server instaladas no PC: `localhost` para a instância padrão, `localhost\SQLEXPRESS` para o Express; também dá para digitar outro), escolher autenticação do Windows ou usuário/senha do SQL Server, selecionar o banco (`equipamentosMedicos`) e clicar em **Conectar**.

[Código Fonte](Crud/)

### Relatório Final
O relatório final está disponível em [PDF](Relatorio_Final/Relatorio.pdf) e em [Word](Relatorio_Final/Relatorio.docx).

### Referências Bibliográficas

- SILVA, Jorge Luiz da. **Projeto final BD2 – modelo de repositório**. Disponível em: <https://github.com/jlsilva01/projeto-bd2-satc>.
- MICROSOFT. **CREATE INDEX (Transact-SQL)**. Disponível em: <https://learn.microsoft.com/pt-br/sql/t-sql/statements/create-index-transact-sql>.
- MICROSOFT. **Criar índices filtrados**. Disponível em: <https://learn.microsoft.com/pt-br/sql/relational-databases/indexes/create-filtered-indexes>.
- MICROSOFT. **WITH common_table_expression (Transact-SQL)**. Disponível em: <https://learn.microsoft.com/pt-br/sql/t-sql/queries/with-common-table-expression-transact-sql>.
- MICROSOFT. **Cláusula OVER (Transact-SQL)**. Disponível em: <https://learn.microsoft.com/pt-br/sql/t-sql/queries/select-over-clause-transact-sql>.
- MICROSOFT. **CREATE PROCEDURE (Transact-SQL)**. Disponível em: <https://learn.microsoft.com/pt-br/sql/t-sql/statements/create-procedure-transact-sql>.
- MICROSOFT. **CREATE FUNCTION (Transact-SQL)**. Disponível em: <https://learn.microsoft.com/pt-br/sql/t-sql/statements/create-function-transact-sql>.
- MICROSOFT. **CREATE TRIGGER (Transact-SQL)**. Disponível em: <https://learn.microsoft.com/pt-br/sql/t-sql/statements/create-trigger-transact-sql>.
- MICROSOFT. **Exibir um plano de execução real**. Disponível em: <https://learn.microsoft.com/pt-br/sql/relational-databases/performance/display-an-actual-execution-plan>.
- MICROSOFT. **Download do ODBC Driver for SQL Server**. Disponível em: <https://learn.microsoft.com/pt-br/sql/connect/odbc/download-odbc-driver-for-sql-server>.
- STREAMLIT. **Streamlit documentation**. Disponível em: <https://docs.streamlit.io/>.
- KLEEHAMMER, Michael. **pyodbc wiki**. Disponível em: <https://github.com/mkleehammer/pyodbc/wiki>.
- DBDIAGRAM. **dbdiagram.io – Database relationship diagrams design tool**. Disponível em: <https://dbdiagram.io/>.
