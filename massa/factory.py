from faker import Faker
from datetime import datetime, timedelta
import random
from massa.fixtures import CARGOS, TIPOS_PERICIA

fake = Faker("pt_BR")

# ─────────────────────────────────────────
# PROFISSIONAL
# ─────────────────────────────────────────

def criar_profissional(cargo=None, especialidade=None, ativo=True):
    """
    Cria um profissional com dados realistas.
    TODO: substituir o return por uma chamada real à API:
        response = requests.post(f"{BASE_URL}/api/profissionais", json=dados)
        return response.json()
    """
    dados = {
        "id":           fake.uuid4(),
        "nome":         fake.name_nonbinary(),
        "cpf":          fake.cpf(),
        "crm":          f"{random.randint(10000, 99999)}-SP",
        "cargo":        cargo or random.choice(CARGOS),
        "especialidade": especialidade or "",
        "email":        fake.email(),
        "telefone":     fake.phone_number(),
        "ativo":        ativo,
        "teste":        True,  # flag para limpeza posterior
        "criado_em":    datetime.now().isoformat(),
    }
    print(f"[FACTORY] Profissional criado: {dados['nome']} | {dados['cargo']}")
    return dados


# ─────────────────────────────────────────
# EMPRESA
# ─────────────────────────────────────────

def criar_empresa(nome=None, cnpj=None, ativa=True):
    """
    Cria uma empresa com dados realistas.
    TODO: substituir o return por chamada real à API.
    """
    dados = {
        "id":       fake.uuid4(),
        "nome":     nome or fake.company(),
        "cnpj":     cnpj or fake.cnpj(),
        "email":    fake.company_email(),
        "telefone": fake.phone_number(),
        "ativa":    ativa,
        "teste":    True,
    }
    print(f"[FACTORY] Empresa criada: {dados['nome']} | CNPJ: {dados['cnpj']}")
    return dados


# ─────────────────────────────────────────
# VÍNCULO PROFISSIONAL ↔ EMPRESA
# ─────────────────────────────────────────

def vincular_profissional_empresa(profissional_id, empresa_id):
    """
    Vincula um profissional a uma empresa.
    TODO: chamar endpoint real:
        requests.post(f"{BASE_URL}/api/vinculos", json={...})
    """
    vinculo = {
        "profissional_id": profissional_id,
        "empresa_id":      empresa_id,
        "ativo":           True,
        "vinculado_em":    datetime.now().isoformat(),
    }
    print(f"[FACTORY] Vínculo criado: profissional {profissional_id} → empresa {empresa_id}")
    return vinculo


# ─────────────────────────────────────────
# REGRA DE PERÍCIA
# ─────────────────────────────────────────

def criar_regra_pericia(tipo=None, profissional_id=None, ativo=True):
    """
    Cria uma regra de perícia para um profissional.
    Tipos válidos: Inicial, Retorno, Complementar, Urgência
    TODO: chamar endpoint real de regras.
    """
    tipo = tipo or random.choice(TIPOS_PERICIA)

    prazos = {
        "Inicial":      0,
        "Retorno":      30,
        "Complementar": 15,
        "Urgência":     1,
    }

    regra = {
        "id":               fake.uuid4(),
        "profissional_id":  profissional_id or fake.uuid4(),
        "tipo":             tipo,
        "prazo_dias":       prazos.get(tipo, 0),
        "ativo":            ativo,
        "criado_em":        datetime.now().isoformat(),
        "teste":            True,
    }
    print(f"[FACTORY] Regra criada: {tipo} | prazo {regra['prazo_dias']} dias")
    return regra


# ─────────────────────────────────────────
# AGENDAMENTO
# ─────────────────────────────────────────

def criar_agendamento(profissional_id=None, data=None, hora=None, tipo_pericia=None):
    """
    Cria um agendamento de perícia.
    TODO: chamar endpoint real de agendamentos.
    """
    if data is None:
        # por padrão agenda para amanhã
        data = (datetime.now() + timedelta(days=1)).strftime("%d/%m/%Y")
    if hora is None:
        hora = f"{random.randint(8, 17):02d}:00"

    agendamento = {
        "id":               fake.uuid4(),
        "profissional_id":  profissional_id or fake.uuid4(),
        "data":             data,
        "hora":             hora,
        "tipo_pericia":     tipo_pericia or random.choice(TIPOS_PERICIA),
        "status":           "Agendado",
        "criado_em":        datetime.now().isoformat(),
        "teste":            True,
    }
    print(f"[FACTORY] Agendamento criado: {agendamento['data']} às {agendamento['hora']} | {agendamento['tipo_pericia']}")
    return agendamento


# ─────────────────────────────────────────
# FILA
# ─────────────────────────────────────────

def criar_fila(empresa_id=None, data=None, quantidade=3):
    """
    Cria uma fila de agendamentos para uma empresa.
    Retorna lista de agendamentos ordenados por hora.
    TODO: chamar endpoint real de fila.
    """
    if data is None:
        data = (datetime.now() + timedelta(days=1)).strftime("%d/%m/%Y")

    fila = []
    for i in range(quantidade):
        prof = criar_profissional()
        ag = criar_agendamento(
            profissional_id=prof["id"],
            data=data,
            hora=f"{8 + i}:00",
        )
        fila.append({
            "posicao":      i + 1,
            "profissional": prof,
            "agendamento":  ag,
            "empresa_id":   empresa_id or fake.uuid4(),
        })

    print(f"[FACTORY] Fila criada: {len(fila)} agendamentos para {data}")
    return fila
