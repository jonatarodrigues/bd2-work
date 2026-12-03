"""
CRUD de Equipamentos - Sistema de Aluguel de Equipamentos Médicos (BD2)

Tela gráfica feita com Streamlit que conecta direto no SQL Server via pyodbc.
Não há API separada: o próprio Streamlit serve a tela no navegador.

Executar:  streamlit run crud.py
"""
import re
from datetime import date

try:
    import winreg  # só existe no Windows; usado para achar as instâncias locais
except ImportError:
    winreg = None

import pandas as pd
import pyodbc
import streamlit as st

st.set_page_config(page_title="CRUD Equipamentos", page_icon="🩺", layout="wide")

STATUS = ["disponivel", "locado", "manutencao"]  # mesmo CHECK do DDL


# ---------------------------------------------------------------------------
# Conexão
# ---------------------------------------------------------------------------
# Ordem de preferência. "SQL Server" é o driver antigo que já vem com o Windows,
# então sempre existe pelo menos uma opção, mesmo sem instalar nada.
DRIVERS_PREFERIDOS = [
    "ODBC Driver 18 for SQL Server",
    "ODBC Driver 17 for SQL Server",
    "SQL Server",
]


def escolher_driver():
    """Devolve o melhor driver ODBC instalado neste PC (ou None se nenhum)."""
    instalados = pyodbc.drivers()
    return next((d for d in DRIVERS_PREFERIDOS if d in instalados), None)


def odbc(valor):
    """Protege um valor digitado na tela: entre chaves, um ';' ou '=' dentro
    da senha (por exemplo) não vira um novo parâmetro da conexão."""
    return "{" + str(valor).replace("}", "}}") + "}"


def montar_conn_str(servidor, banco, windows_auth, usuario, senha):
    # TrustServerCertificate só faz diferença no Driver 18 (que criptografa por
    # padrão e recusa o certificado autoassinado do SQL Express); os outros ignoram.
    base = (
        f"DRIVER={odbc(escolher_driver())};"
        f"SERVER={odbc(servidor)};DATABASE={odbc(banco)};TrustServerCertificate=yes;"
    )
    if windows_auth:
        return base + "Trusted_Connection=yes;"
    return base + f"UID={odbc(usuario)};PWD={odbc(senha)};"


def listar_instancias():
    """Instâncias do SQL Server instaladas neste PC, lidas do registro do Windows.

    A instância padrão (MSSQLSERVER, comum no Developer/Standard) responde só pelo
    nome da máquina -> "localhost". As nomeadas (ex.: SQLEXPRESS) -> "localhost\\NOME".
    """
    if winreg is None:
        return []
    nomes = []
    chave = r"SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL"
    # lê a visão 64 e 32 bits do registro (instalações 32 bits ficam no WOW6432Node)
    for visao in (winreg.KEY_WOW64_64KEY, winreg.KEY_WOW64_32KEY):
        try:
            with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, chave, 0,
                                winreg.KEY_READ | visao) as k:
                i = 0
                while True:
                    try:
                        nomes.append(winreg.EnumValue(k, i)[0])
                    except OSError:
                        break
                    i += 1
        except OSError:
            continue
    servidores = ["localhost" if n.upper() == "MSSQLSERVER" else f"localhost\\{n}"
                  for n in dict.fromkeys(nomes)]
    return sorted(servidores, key=lambda s: s != "localhost")  # padrão primeiro


@st.cache_data(ttl=30, show_spinner=False)
def listar_bancos(servidor, windows_auth, usuario, senha):
    """Bancos de usuário da instância, ou [] se não conseguir conectar."""
    try:
        conn_str = montar_conn_str(servidor, "master", windows_auth, usuario, senha)
        with pyodbc.connect(conn_str, timeout=3) as conn:
            linhas = conn.execute(
                "SELECT name FROM sys.databases WHERE database_id > 4 ORDER BY name"
            ).fetchall()
        return [l.name for l in linhas]
    except pyodbc.Error:
        return []


def conectar():
    """Abre uma conexão nova a cada operação (conexões pyodbc não devem ser
    compartilhadas entre as threads que o Streamlit usa a cada interação)."""
    return pyodbc.connect(st.session_state["conn_str"], timeout=5)


def consultar(sql, params=()):
    with conectar() as conn:
        cur = conn.cursor()
        cur.execute(sql, params)
        colunas = [c[0] for c in cur.description]
        return pd.DataFrame.from_records(cur.fetchall(), columns=colunas)


def executar(sql, params=()):
    """Executa INSERT/UPDATE/DELETE e devolve o número de linhas afetadas."""
    with conectar() as conn:
        cur = conn.cursor()
        cur.execute(sql, params)
        conn.commit()
        return cur.rowcount


def sucesso(msg):
    st.session_state["mensagem"] = msg
    st.rerun()


# ---------------------------------------------------------------------------
# Tratamento de erros do banco
# ---------------------------------------------------------------------------
def numero_erro_sql(e: pyodbc.Error) -> int | None:
    """Extrai o número nativo do erro do SQL Server, ex.: '... (547) ...' -> 547."""
    achado = re.search(r"\((\d{3,5})\)", str(e))
    return int(achado.group(1)) if achado else None


def traduzir_erro(e: pyodbc.Error) -> str:
    """Converte o erro do SQL Server numa mensagem amigável para o usuário."""
    numero = numero_erro_sql(e)
    texto = str(e)

    # TODO(você): mapear os erros que as constraints do DDL podem gerar.
    #   - 2627 / 2601 -> violação de UNIQUE (ex.: numero_serie repetido)
    #   - 547 com "FOREIGN KEY" no texto -> equipamento usado em contrato,
    #     manutenção, chamado... (acontece no DELETE)
    #   - 547 com "CHECK" no texto -> valor fora da regra (status, peso,
    #     datas de calibração...). Dica: o nome da constraint aparece no texto.
    #   - 515 -> campo obrigatório (NOT NULL) vazio

    return f"Erro do banco ({numero}): {texto}"


# ---------------------------------------------------------------------------
# Barra lateral: tela de conexão
# ---------------------------------------------------------------------------
with st.sidebar:
    st.header("🔌 Conexão")
    driver = escolher_driver()
    if driver is None:
        st.error("Nenhum driver ODBC do SQL Server encontrado neste PC.")
        st.stop()
    st.caption(f"Driver: {driver}")
    # Servidor: instâncias achadas neste PC; dá para digitar outro (ex.: IP,porta)
    instancias = listar_instancias()
    if instancias:
        servidor = st.selectbox(
            "Servidor", instancias, accept_new_options=True,
            help="Instâncias encontradas neste PC. Para outra máquina, digite "
                 "o nome ou IP (ex.: 192.168.0.10,1433).",
        )
    else:
        servidor = st.text_input("Servidor", r"localhost\SQLEXPRESS")

    windows_auth = st.checkbox("Autenticação do Windows", value=True)
    usuario = st.text_input("Usuário", "sa", disabled=windows_auth)
    senha = st.text_input("Senha", type="password", disabled=windows_auth)

    # Banco: lista os bancos da instância escolhida (precisa das credenciais acima)
    bancos = listar_bancos(servidor, windows_auth, usuario, senha) if servidor else []
    if bancos:
        padrao = bancos.index("equipamentosMedicos") if "equipamentosMedicos" in bancos else 0
        banco = st.selectbox("Banco", bancos, index=padrao, accept_new_options=True)
    else:
        banco = st.text_input("Banco", "equipamentosMedicos")
        if servidor:
            st.caption("⚠️ Não consegui listar os bancos desta instância "
                       "(servidor desligado ou credenciais erradas?).")

    if st.button("Conectar", type="primary", width="stretch"):
        conn_str = montar_conn_str(servidor, banco, windows_auth, usuario, senha)
        try:
            with pyodbc.connect(conn_str, timeout=5) as conn:
                tem_tabela = conn.execute(
                    "SELECT OBJECT_ID('dbo.equipamentos')").fetchone()[0] is not None
            if tem_tabela:
                st.session_state["conn_str"] = conn_str
                st.success("Conectado!")
            else:
                st.session_state.pop("conn_str", None)
                st.error(f"O banco **{banco}** existe, mas não tem a tabela "
                         "`equipamentos`. Rode o DDL e o DML do projeto nele.")
        except pyodbc.Error as e:
            st.session_state.pop("conn_str", None)
            st.error(f"Falha ao conectar: {e}")

    if "conn_str" in st.session_state and st.button("Desconectar", width="stretch"):
        st.session_state.pop("conn_str")
        st.rerun()

st.title("🩺 Cadastro de Equipamentos")

# Mensagem de sucesso guardada antes do st.rerun() (senão ela some na recarga)
if "mensagem" in st.session_state:
    st.success(st.session_state.pop("mensagem"))

if "conn_str" not in st.session_state:
    st.info("Informe os dados de conexão na barra lateral e clique em **Conectar**.")
    st.stop()


# ---------------------------------------------------------------------------
# Dados auxiliares
# ---------------------------------------------------------------------------
fornecedores = consultar("SELECT cod_fornecedor, nome FROM fornecedores ORDER BY nome")
mapa_fornecedores = dict(zip(fornecedores.cod_fornecedor, fornecedores.nome))

equipamentos = consultar(
    """
    SELECT e.cod_equipamento, e.nome, e.modelo, e.fabricante, e.numero_serie,
           e.peso_kg, e.data_aquisicao, e.valor_aquisicao,
           e.data_ultima_calibracao, e.data_proxima_calibracao,
           e.status, e.cod_fornecedor, f.nome AS fornecedor
    FROM equipamentos e
    JOIN fornecedores f ON f.cod_fornecedor = e.cod_fornecedor
    ORDER BY e.cod_equipamento
    """
)


def formulario(prefixo, atual=None):
    """Desenha os campos do formulário. `atual` = linha existente (edição)."""
    a = atual if atual is not None else {}
    c1, c2, c3 = st.columns(3)
    nome = c1.text_input("Nome *", a.get("nome", ""), max_chars=50, key=f"{prefixo}_nome")
    modelo = c2.text_input("Modelo", a.get("modelo") or "", max_chars=50, key=f"{prefixo}_modelo")
    fabricante = c3.text_input("Fabricante", a.get("fabricante") or "", max_chars=50, key=f"{prefixo}_fab")

    c1, c2, c3 = st.columns(3)
    numero_serie = c1.text_input("Nº de série *", a.get("numero_serie", ""), max_chars=30, key=f"{prefixo}_ns")
    peso = c2.number_input("Peso (kg)", min_value=0.0, max_value=999.99, step=0.5,
                           value=float(a["peso_kg"]) if a.get("peso_kg") is not None else None,
                           key=f"{prefixo}_peso")
    valor = c3.number_input("Valor de aquisição (R$) *", min_value=0.0, step=100.0,
                            value=float(a.get("valor_aquisicao") or 0), key=f"{prefixo}_valor")

    c1, c2, c3 = st.columns(3)
    data_aq = c1.date_input("Data de aquisição *", a.get("data_aquisicao") or date.today(),
                            format="DD/MM/YYYY", key=f"{prefixo}_daq")
    ult_cal = c2.date_input("Última calibração", a.get("data_ultima_calibracao"),
                            format="DD/MM/YYYY", key=f"{prefixo}_ucal")
    prox_cal = c3.date_input("Próxima calibração", a.get("data_proxima_calibracao"),
                             format="DD/MM/YYYY", key=f"{prefixo}_pcal")

    c1, c2 = st.columns(2)
    status = c1.selectbox("Status *", STATUS,
                          index=STATUS.index(a["status"]) if a.get("status") in STATUS else 0,
                          key=f"{prefixo}_status")
    codigos = list(mapa_fornecedores)
    cod_forn = c2.selectbox("Fornecedor *", codigos, format_func=mapa_fornecedores.get,
                            index=codigos.index(a["cod_fornecedor"]) if a.get("cod_fornecedor") in codigos else 0,
                            key=f"{prefixo}_forn")

    return (
        nome.strip(), modelo.strip() or None, fabricante.strip() or None,
        numero_serie.strip(), peso or None, data_aq, valor,
        ult_cal, prox_cal, status, int(cod_forn),
    )


def valida(campos):
    nome, _, _, numero_serie, *_ = campos
    if not nome or not numero_serie:
        st.warning("Preencha os campos obrigatórios (*).")
        return False
    return True


# ---------------------------------------------------------------------------
# Abas do CRUD
# ---------------------------------------------------------------------------
# segmented_control guarda a aba escolhida no session_state (key="aba"), então
# ela não "pula" de volta para a primeira quando a página recarrega.
LISTAR, ADICIONAR, EDITAR, EXCLUIR = "📋 Listar", "➕ Adicionar", "✏️ Editar", "🗑️ Excluir"
aba = st.segmented_control("Operação", [LISTAR, ADICIONAR, EDITAR, EXCLUIR],
                           default=LISTAR, key="aba", label_visibility="collapsed") or LISTAR

if aba == LISTAR:
    filtro = st.text_input("Buscar por nome, modelo ou nº de série")
    df = equipamentos
    if filtro:
        f = filtro.lower()
        df = df[df.apply(lambda r: f in f"{r.nome} {r.modelo} {r.numero_serie}".lower(), axis=1)]
    st.caption(f"{len(df)} equipamento(s)")
    st.dataframe(df.drop(columns="cod_fornecedor"), hide_index=True, width="stretch")

if aba == ADICIONAR:
    with st.form("form_add", clear_on_submit=True):
        campos = formulario("add")
        if st.form_submit_button("Adicionar", type="primary") and valida(campos):
            try:
                executar(
                    """INSERT INTO equipamentos (nome, modelo, fabricante, numero_serie, peso_kg,
                           data_aquisicao, valor_aquisicao, data_ultima_calibracao,
                           data_proxima_calibracao, status, cod_fornecedor)
                       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
                    campos,
                )
                sucesso("Equipamento adicionado!")
            except pyodbc.Error as e:
                st.error(traduzir_erro(e))


def escolher_equipamento(chave):
    if equipamentos.empty:
        st.info("Nenhum equipamento cadastrado.")
        return None
    cod = st.selectbox(
        "Equipamento", equipamentos.cod_equipamento,
        format_func=lambda c: (lambda r: f"#{c} - {r.nome} ({r.numero_serie})")(
            equipamentos.set_index("cod_equipamento").loc[c]),
        key=chave,
    )
    return equipamentos.set_index("cod_equipamento").loc[cod].to_dict() | {"cod_equipamento": cod}


if aba == EDITAR:
    atual = escolher_equipamento("sel_edit")
    if atual:
        with st.form("form_edit"):
            campos = formulario(f"edit_{atual['cod_equipamento']}", atual)
            if st.form_submit_button("Salvar alterações", type="primary") and valida(campos):
                try:
                    executar(
                        """UPDATE equipamentos SET nome = ?, modelo = ?, fabricante = ?,
                               numero_serie = ?, peso_kg = ?, data_aquisicao = ?,
                               valor_aquisicao = ?, data_ultima_calibracao = ?,
                               data_proxima_calibracao = ?, status = ?, cod_fornecedor = ?
                           WHERE cod_equipamento = ?""",
                        (*campos, int(atual["cod_equipamento"])),
                    )
                    sucesso("Equipamento atualizado!")
                except pyodbc.Error as e:
                    st.error(traduzir_erro(e))

if aba == EXCLUIR:
    alvo = escolher_equipamento("sel_del")
    if alvo:
        st.warning(f"Excluir **#{alvo['cod_equipamento']} - {alvo['nome']}** "
                   f"(nº série {alvo['numero_serie']})? Essa ação não pode ser desfeita.")
        if st.checkbox("Confirmo a exclusão", key=f"conf_{alvo['cod_equipamento']}") and \
                st.button("Excluir", type="primary"):
            try:
                executar("DELETE FROM equipamentos WHERE cod_equipamento = ?",
                         (int(alvo["cod_equipamento"]),))
                sucesso("Equipamento excluído!")
            except pyodbc.Error as e:
                st.error(traduzir_erro(e))
