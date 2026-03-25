from datetime import datetime

# Registro em memória da massa criada durante a sessão de testes
_massa_criada = {
    "profissionais": [],
    "empresas":      [],
    "agendamentos":  [],
    "regras":        [],
    "vinculos":      [],
}


def registrar(tipo, dados):
    """
    Registra um item criado para limpeza posterior.
    Chame isso sempre que criar massa via factory.

    Exemplo:
        prof = criar_profissional()
        registrar("profissionais", prof)
    """
    if tipo in _massa_criada:
        _massa_criada[tipo].append(dados)


def limpar_agendamentos(data):
    """
    Remove agendamentos de uma data específica.
    TODO: chamar endpoint real:
        requests.delete(f"{BASE_URL}/api/agendamentos?data={data}&teste=true")
    """
    removidos = [
        ag for ag in _massa_criada["agendamentos"]
        if ag.get("agendamento", {}).get("data") == data
        or ag.get("data") == data
    ]
    for item in removidos:
        _massa_criada["agendamentos"].remove(item)

    print(f"[CLEANER] {len(removidos)} agendamento(s) removido(s) da data {data}")
    return len(removidos)


def rollback_profissional(prof_id):
    """
    Desfaz a criação de um profissional específico.
    TODO: chamar endpoint real:
        requests.delete(f"{BASE_URL}/api/profissionais/{prof_id}")
    """
    antes = len(_massa_criada["profissionais"])
    _massa_criada["profissionais"] = [
        p for p in _massa_criada["profissionais"]
        if p.get("id") != prof_id
    ]
    removido = antes > len(_massa_criada["profissionais"])

    if removido:
        print(f"[CLEANER] Profissional {prof_id} removido com sucesso")
    else:
        print(f"[CLEANER] Profissional {prof_id} não encontrado no registro")

    return removido


def limpar_massa_teste():
    """
    Limpa toda a massa marcada com teste=True.
    Chame no Teardown Suite do Robot Framework.
    TODO: para cada tipo, chamar endpoint de deleção em lote:
        requests.delete(f"{BASE_URL}/api/massa-teste")
    """
    total = 0
    for tipo, itens in _massa_criada.items():
        quantidade = len(itens)
        if quantidade > 0:
            print(f"[CLEANER] Limpando {quantidade} {tipo}...")
            total += quantidade
        _massa_criada[tipo] = []

    print(f"[CLEANER] Limpeza concluída. Total removido: {total} itens")
    return total


def status_massa():
    """
    Mostra o resumo da massa criada na sessão atual.
    Útil para debug durante os testes.
    """
    print("\n[CLEANER] ── Status da massa criada ──")
    for tipo, itens in _massa_criada.items():
        print(f"  {tipo}: {len(itens)} item(s)")
    print()
    return _massa_criada
