import os

# Ambiente ativo: troca para "homolog" ou "prod" quando precisar
AMBIENTE = os.getenv("QA_AMBIENTE", "dev")

# URLs base por ambiente
URLS = {
    "dev":     "http://localhost:8080",
    "homolog": "http://homolog.suaempresa.com.br",
    "prod":    "http://app.suaempresa.com.br",
}

BASE_URL = URLS[AMBIENTE]

# Endpoints principais
ENDPOINTS = {
    "login":          "/api/auth/login",
    "profissionais":  "/api/profissionais",
    "agendamentos":   "/api/agendamentos",
    "fila":           "/api/fila",
    "pericia":        "/api/pericia",
    "empresas":       "/api/empresas",
}

# Credenciais de teste (nunca usar prod aqui)
USUARIO_TESTE = os.getenv("QA_USUARIO", "qa_user")
SENHA_TESTE   = os.getenv("QA_SENHA",   "qa_senha123")

# Timeouts
TIMEOUT_PADRAO   = 10   # segundos
TIMEOUT_CARREGA  = 30

# Caminhos de saída
PASTA_RELATORIOS = "relatorio/output"
PASTA_EVIDENCIAS = "relatorio/evidencias"
