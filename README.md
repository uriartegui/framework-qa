# Framework QA — Perícia, Agendamento e Fila

Framework de testes automatizados com Robot Framework + Python
para validação de regras de negócio de sistemas de perícia médica.

---

## Estrutura do projeto

```
framework-qa/
├── requirements.txt
├── run_tests.bat           # roda todos os testes + gera relatório
├── run_suite.bat           # roda uma suite específica
│
├── config/
│   ├── settings.py         # URLs, credenciais, timeouts
│   └── environments.yaml   # ambientes: dev, homolog, prod
│
├── massa/
│   ├── factory.py          # criação de dados de teste
│   ├── fixtures.py         # dados fixos reutilizáveis
│   └── cleaner.py          # limpeza após os testes
│
├── tests/
│   ├── resources/
│   │   ├── keywords.robot  # keywords reutilizáveis
│   │   └── variables.robot # variáveis e seletores globais
│   ├── pericia/
│   │   ├── pericia_inicial.robot
│   │   └── pericia_retorno.robot
│   ├── agendamento/
│   │   ├── agendamento_criacao.robot
│   │   └── agendamento_fila.robot
│   └── profissional/
│       ├── profissional_listagem.robot
│       └── profissional_regras.robot
│
└── relatorio/
    ├── parser.py           # lê o output.xml do Robot
    └── generator.py        # gera Excel, JSON e Markdown
```

---

## Instalação

```bash
pip install -r requirements.txt
```

---

## Configuração

Edite `config/settings.py` e ajuste:
- `BASE_URL` para o endereço do sistema
- Credenciais em `config/environments.yaml`

Para trocar de ambiente:
```bash
set QA_AMBIENTE=homolog
```

---

## Criando massa de dados

```python
from massa.factory import criar_profissional, criar_agendamento, criar_regra_pericia

# Criar profissional
prof = criar_profissional(cargo="Perito Médico", ativo=True)

# Criar agendamento
ag = criar_agendamento(profissional_id=prof["id"], tipo_pericia="Inicial")

# Criar regra de perícia
regra = criar_regra_pericia(tipo="Retorno", profissional_id=prof["id"])
```

---

## Rodando os testes

**Todos os testes:**
```bash
run_tests.bat
```

**Suite específica:**
```bash
run_suite.bat pericia
run_suite.bat agendamento
run_suite.bat profissional
```

**Por tag:**
```bash
robot --include smoke --outputdir relatorio/output tests/
robot --include regra-negocio --outputdir relatorio/output tests/
```

**Comando completo manual:**
```bash
robot --outputdir relatorio/output tests/
```

---

## Gerando relatório manualmente

```bash
python relatorio/generator.py relatorio/output/output.xml
```

Arquivos gerados em `relatorio/output/`:

| Arquivo | Conteúdo |
|---------|----------|
| `relatorio.xlsx` | Resumo, detalhes e falhas formatados |
| `relatorio.json` | Dados estruturados para integração |
| `relatorio.md` | Card pronto para colar no GitHub Issues |

---

## Tags disponíveis

| Tag | O que roda |
|-----|------------|
| `smoke` | Fluxo principal, testes mais importantes |
| `regra-negocio` | Validações de regra de negócio |
| `filtro` | Testes de filtro de listagem |
| `fila` | Testes de fila de atendimento |
| `fallback` | Cenários de fallback e fila de espera |
| `cancelamento` | Testes de cancelamento |

---

## Suites disponíveis

| Suite | Cenários |
|-------|----------|
| `pericia/pericia_inicial` | Criar perícia, duplicidade, empresa inativa |
| `pericia/pericia_retorno` | Retorno após inicial, sem inicial, fora do prazo |
| `agendamento/agendamento_criacao` | Agendar, conflito, data retroativa, cancelar |
| `agendamento/agendamento_fila` | Ordem por prioridade, ausente, fila de espera |
| `profissional/profissional_listagem` | Ativo/inativo, filtro por cargo e empresa |
| `profissional/profissional_regras` | Em aberto, regra removida, múltiplas regras |

---

## Próximos passos

- [ ] Substituir chamadas mockadas da `factory.py` pela API real
- [ ] Ajustar seletores em `variables.robot` conforme o sistema
- [ ] Configurar `environments.yaml` com URLs e credenciais reais
- [ ] Adicionar testes de API com `robotframework-requests`
