# CRUD de Equipamentos

Tela gráfica para **adicionar, editar e excluir** registros da tabela `equipamentos`
do banco `equipamentosMedicos` (SQL Server), feita em **Python + Streamlit + pyodbc**.

O Streamlit gera a tela no navegador e o próprio script Python conecta direto no
SQL Server — não existe API separada.

## Pré-requisitos

- Python 3.10+
- Driver ODBC do SQL Server. O `crud.py` escolhe sozinho o melhor instalado
  (ODBC Driver 18, depois 17, depois o driver `SQL Server` que já vem com o
  Windows) e mostra na barra lateral qual está usando.
- Banco criado com `Modelo_fisico/ddl_aluguel_equipamentos_medicosV2.txt` e populado

## Como executar

```bash
cd Crud
python -m venv .venv
.venv\Scripts\activate          # Windows
pip install -r requirements.txt
streamlit run crud.py
```

Abre em `http://localhost:8501`. Na barra lateral escolha o servidor: a lista
traz as instâncias do SQL Server instaladas no PC (`localhost` para a instância
padrão, `localhost\SQLEXPRESS` para o Express etc.), e também aceita digitar
outro (ex.: `192.168.0.10,1433`). Escolha autenticação do Windows ou
usuário/senha do SQL Server; o campo Banco lista os bancos daquela instância.
Clique em **Conectar** (se o banco não tiver as tabelas, a tela avisa para rodar
o DDL e o DML).

## Operações

| Aba | Comando SQL |
|---|---|
| 📋 Listar | `SELECT ... FROM equipamentos JOIN fornecedores` |
| ➕ Adicionar | `INSERT INTO equipamentos ... VALUES (?, ?, ...)` |
| ✏️ Editar | `UPDATE equipamentos SET ... WHERE cod_equipamento = ?` |
| 🗑️ Excluir | `DELETE FROM equipamentos WHERE cod_equipamento = ?` |

Todas as queries são **parametrizadas** (`?`), o que evita SQL Injection.
As regras de negócio (`CHECK`, `UNIQUE`, `FOREIGN KEY`) ficam no banco; a tela
captura o erro do SQL Server e mostra uma mensagem amigável.
