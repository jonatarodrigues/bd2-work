# Normalização do modelo físico (Issue #9)

Análise do modelo frente à 1ª, 2ª e 3ª formas normais, feita durante a construção do diagrama do modelo físico.

- **Versão analisada:** DDL V2 ([Script/ScriptCriarTabelas](../Script/ScriptCriarTabelas), 15 tabelas).
- **Histórico:** a primeira análise foi feita sobre o modelo V1 ([Database.sql](Database.sql), 12 tabelas). As quebras encontradas foram corrigidas no V2, e as que ficaram são desnormalizações intencionais, justificadas abaixo.

> **O que é normalização:** é o processo de organizar as tabelas para evitar dados repetidos e anomalias (ex.: ter que alterar a mesma informação em várias linhas). Ela é feita em etapas, as formas normais, e cada uma depende da anterior. O resultado aparece no próprio DDL (tabelas separadas, chaves e restrições); este documento registra a análise e as justificativas.

## Resumo

| Forma normal | Situação no V2 | Observação |
|---|---|---|
| 1FN | Atende | Exceção intencional: `logistica.endereco` (item 12) |
| 2FN | Atende | As tabelas com PK composta (`itens_contrato`) têm atributos que dependem da chave inteira |
| 3FN | Atende, com desnormalizações intencionais | Corrigidas: `funcoes` e `clientes_pf`/`clientes_pj`. Mantidas e justificadas: itens 5 a 12 |

---

## Corrigido do V1 para o V2

> **Explicação:** a primeira versão do modelo foi analisada e os problemas encontrados foram corrigidos na versão 2. A tabela mostra cada problema, a regra que ele quebrava e o que foi feito.

| # | Problema no V1 | Forma normal | Correção no V2 |
|---|---|---|---|
| C1 | `funcionarios.funcao → descricao_funcao`: a descrição dependia da função, não do funcionário, e se repetia em cada linha | 3FN (dependência transitiva) | Nova tabela **`funcoes`** (`cod_funcao`, `nome_funcao`, `descricao_funcao`); `funcionarios` passou a ter só `cod_funcao` (FK) |
| C2 | `clientes` guardava CPF, CNPJ, inscrição estadual e data de nascimento juntos; metade das colunas ficava sempre nula, dependendo do tipo de pessoa | Generalização sem especialização | Especialização em **`clientes_pf`** (`cpf`, `data_nascimento`) e **`clientes_pj`** (`cnpj`, `inscricao_estadual`), ligadas 1 para 1 a `clientes` pela mesma chave (`cod_cliente` é PK e FK) |
| C3 | Domínios só em comentários; nenhuma coluna obrigatória | Integridade | **CHECK** em todos os status, tipos e valores, **DEFAULT** nas datas e status iniciais e **NOT NULL** nas colunas obrigatórias. Status sem acento (`disponivel`, `manutencao`) para evitar divergência de digitação |
| C4 | `chamados` exigia contrato, mas um chamado pode ser aberto sem contrato (ex.: dúvida antes de alugar) | Modelagem | `cod_contrato` e `cod_equipamento` passaram a aceitar nulo; `cod_cliente` continua obrigatório |
| C5 | `clientes.senha varchar(30)` em texto puro | Segurança | `senha_hash varchar(255)` |
| C6 | Tipos superdimensionados ou inadequados | Otimização de tipos | `ranking tinyint` com CHECK de 1 a 5; `peso_kg numeric(5,2)`; `funcao char(20)` virou `nome_funcao varchar(50)` |

---

## 1ª Forma Normal: valores atômicos, sem grupos repetidos

> **Explicação:** cada coluna guarda um único valor (atômico) e não existem grupos repetidos. Exemplo do que não pode: uma coluna `equipamentos` no contrato com o valor "1, 2, 3".

- Todas as tabelas têm chave primária e nenhuma coluna guarda listas de valores.
- O endereço do cliente é decomposto (`cep`, `logradouro`, `numero`, `complemento`, `bairro`, `cidade`, `uf`).
- O relacionamento **N x N** entre contratos e equipamentos (um contrato tem vários equipamentos, e um equipamento passa por vários contratos ao longo do tempo) é resolvido pela tabela associativa **`itens_contrato`**, com PK composta `(cod_contrato, cod_equipamento)`.

## 2ª Forma Normal: nenhum atributo depende de parte da chave

> **Explicação:** só faz diferença em tabelas com chave composta (mais de uma coluna). Todo atributo precisa depender da chave inteira, e não só de uma parte dela. Exemplo: em `itens_contrato` não poderia existir o nome do equipamento, porque ele depende só de `cod_equipamento`, e não do contrato.

- Em `itens_contrato`, o único atributo não chave, `valor_acordado`, depende das duas colunas da chave juntas: o mesmo equipamento tem preços diferentes em contratos diferentes.
- `valor_acordado` não é redundante com `valores_locacao.valor_mensal`. A tabela de preços guarda o preço de lista com vigência; o valor acordado é o preço negociado (com desconto) e congelado no contrato. Se a tabela de preços mudar, o contrato antigo não pode mudar junto.

## 3ª Forma Normal: nenhum atributo depende de outro atributo não chave

> **Explicação:** um atributo não pode depender de outro atributo que não é chave (dependência transitiva). Exemplo do V1: `funcionarios` tinha `funcao` e `descricao_funcao`. A descrição depende da função, não do funcionário, então se a descrição de "Motorista" mudasse seria preciso alterar todos os motoristas. Por isso virou a tabela `funcoes`.

Com as correções C1 e C2, as dependências transitivas que exigiam tabelas novas foram eliminadas. Os pontos abaixo continuam no modelo de propósito.

### Mantidos com justificativa

> **Explicação:** são pontos que tecnicamente poderiam ser separados, mas o grupo decidiu manter. Para cada um está o motivo.

**5. `equipamentos`: `modelo → fabricante, peso_kg`**
Quando há várias unidades do mesmo modelo, fabricante e peso se repetem (no DML, 2 modelos têm 2 unidades cada). Uma tabela `modelos_equipamento` resolveria, mas a frota é pequena e quase todo modelo tem uma unidade só. Separar exigiria mais um JOIN em todas as consultas de equipamento para um ganho mínimo. Fica registrada como evolução natural caso a frota cresça.

**6. `chamados`: `cod_contrato → cod_cliente`**
Quando o chamado tem contrato, o cliente já é conhecido por ele. `cod_cliente` fica porque o contrato é opcional (correção C4): sem ele não haveria como saber quem abriu um chamado sem contrato.

**7. `orcamentos`: sem ligação com o contrato**
Convenção adotada: `valor_previsto` = preço de tabela; `valor_orcamento` = valor proposto ao cliente; `valor_total_gasto` = valor efetivado (0 = orçamento não convertido, pelo DEFAULT do V2). Uma FK opcional para `contratos` deixaria esse vínculo explícito; fica como sugestão.

### Desnormalizações intencionais

> **Explicação:** desnormalizar é guardar de propósito um dado que poderia ser calculado, para a consulta ficar mais rápida. O custo é ter que manter esse dado atualizado, e por isso cada item abaixo diz como ele fica correto.

Colunas que poderiam ser calculadas a partir de outras tabelas, mantidas por desempenho. É a dica #1 da aula de otimização ("desnormalize sempre que tiver oportunidade") somada à #2 ("evite múltiplos JOINs"): cada coluna abaixo poupa JOINs nas consultas mais frequentes, ao custo de precisar ser mantida atualizada.

| # | Coluna | Poderia ser calculada a partir de | Por que manter e como fica correta |
|---|---|---|---|
| 8 | `equipamentos.status` | `itens_contrato` + `contratos.data_devolucao` + `manutencoes.data_saida` | É a informação mais consultada (disponibilidade e taxa de ocupação). Calcular exigiria 2 JOINs em toda consulta. A **trigger `trg_devolucao_contrato`** ([pergunta 05](../Perguntas_Negocio/pergunta_05.sql)) mantém o valor correto: ao registrar a devolução, os equipamentos voltam para `disponivel` |
| 9 | `equipamentos.data_ultima_calibracao` / `data_proxima_calibracao` | Última manutenção do tipo `calibracao` | Permite saber quais equipamentos estão com calibração vencida sem percorrer o histórico de manutenções ([pergunta 03](../Perguntas_Negocio/pergunta_03.sql)). O CHECK `ck_equipamentos_calibracao` garante que a próxima não seja anterior à última |
| 10 | `contratos.status`, `financeiro.status` | Datas (`data_fim_prevista`, `data_devolucao`, `data_vencimento`, `data_pagamento`) | Leitura direta pelo CRUD. Como "atrasado" muda com o passar dos dias sem nenhum UPDATE, as consultas sobre atraso usam as datas, e não o status (ex.: [pergunta 02](../Perguntas_Negocio/pergunta_02.sql) filtra `data_pagamento IS NULL` e vencimento anterior à data de referência) |
| 11 | `clientes.cidade/uf` e `logistica.cidade/uf` | `cep` (o CEP determina cidade e UF) | Dependência transitiva aceita por convenção: manter a base de CEPs do Brasil não se justifica para este sistema |
| 12 | `logistica.endereco varchar(200)` | Endereço do cliente | Retrato do endereço no momento da entrega, que pode ser diferente do cadastro (ex.: casa do paciente). Não é usado em filtros, só impresso na ordem de entrega; `cep`, `cidade` e `uf` ficam separados para as consultas |

## Generalização x Especialização

> **Explicação:** generalização é a tabela com os dados comuns a todos (ex.: todo cliente tem nome, e-mail e endereço). Especialização são as tabelas com os dados que só um tipo tem (ex.: só pessoa física tem CPF e data de nascimento). As especializações usam a mesma chave da generalização, numa relação 1 para 1.

- **`clientes` → `clientes_pf` / `clientes_pj`** (implementado no V2): os dados comuns ficam na generalização e os exclusivos de cada tipo na especialização. Cada cliente aparece em `clientes` e em exatamente uma das especializações, conforme `tipo_pessoa` (CHECK `'F'` ou `'J'`).
- **`manutencoes` (interna x terceirizada):** a mesma tabela atende os dois casos. `cod_funcionario` indica o técnico interno e `cod_fornecedor` é preenchido quando o serviço é terceirizado. As duas especializações teriam exatamente os mesmos atributos, então separar em tabelas não traria ganho. Sugestão: `CHECK (cod_funcionario IS NOT NULL OR cod_fornecedor IS NOT NULL)`, para garantir que toda manutenção tenha um responsável.
