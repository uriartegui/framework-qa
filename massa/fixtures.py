# Dados fixos reutilizáveis em todos os testes

# Cargos reais cadastrados no sistema miXmo
CARGOS = [
    "Clínico Geral",
    "Médico Trabalho",
    "Médico Generalista",
    "Médico de Família",
    "Médico",
    "Ortopedista",
    "Psiquiatra",
    "Psicólogo",
    "Psicoterapeuta",
    "Nutricionista",
    "Enfermeira (o)",
    "Assistente Social",
    "Assistente Abandono",
    "Administrador",
    "Cliente RH",
    "Clinica",
    "Monitoramento",
    "Coach em Saúde",
    "Profissional de Educação Física",
    "Medico de Trabalho PMV",
]

# Empresas reais cadastradas no sistema miXmo
EMPRESAS = [
    "Total Life - cliente",
    "Postal Saúde",
    "Total Life - Prefeitura PV",
    "INNÉ Inteligência em Negócios Ltda",
    "Neo Tempus Serv. Temporários",
    "Prefeitura de Florianópolis",
    "Faculdade",
    "Alesc - Assembleia Legislativa Do Estado De Santa Catarina",
    "Pericial Sul (Matriz)",
    "Mihmo",
    "Cordenonci",
    "Prefeitura de Vitória (PMV)",
]

TIPOS_PERICIA = ["Inicial", "Retorno", "Complementar", "Urgência"]

# Profissional padrão para testes rápidos
PROFISSIONAL_PADRAO = {
    "nome":  "Dr. Teste QA",
    "cargo": "Médico Trabalho",
    "ativo": True,
}

# Empresa padrão para testes rápidos
EMPRESA_PADRAO = {
    "nome":  "Mihmo",
    "ativa": True,
}

# Regras de perícia padrão
REGRAS_ATIVAS = [
    {"tipo": "Inicial",      "prazo_dias": 0,  "obrigatorio": True},
    {"tipo": "Retorno",      "prazo_dias": 30, "obrigatorio": True},
    {"tipo": "Complementar", "prazo_dias": 15, "obrigatorio": False},
]
