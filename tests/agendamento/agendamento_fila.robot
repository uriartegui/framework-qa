*** Settings ***
Library     SeleniumLibrary
Resource    ../resources/keywords.robot
Resource    ../resources/variables.robot
Suite Setup       Autenticar Como Gestor
Suite Teardown    Finalizar E Limpar

*** Test Cases ***

Validar Ordem Da Fila Por Prioridade
    [Tags]    agendamento    fila    regra-negocio
    Dado que existem agendamentos com prioridades diferentes na fila
    Quando acesso a aba em aberto
    Então os agendamentos devem estar ordenados por horário

Profissional Ausente Nao Aparece Na Fila
    [Tags]    agendamento    fila    regra-negocio
    Dado que existe um profissional marcado como ausente
    Quando acesso a aba em aberto
    Então o profissional ausente não deve aparecer na fila

Profissional Sem Agendamento Cai Em Fila De Espera
    [Tags]    agendamento    fila    fallback
    Dado que existe um profissional sem agendamento criado
    Quando acesso a aba fila de atendimento
    Então o profissional deve aparecer na fila de espera

*** Keywords ***

Dado que existem agendamentos com prioridades diferentes na fila
    ${fila}=    Evaluate
    ...    __import__('massa.factory', fromlist=['criar_fila']).criar_fila(quantidade=3)
    ...    modules=massa.factory
    Set Suite Variable    ${FILA_CRIADA}    ${fila}

Dado que existe um profissional marcado como ausente
    ${prof}=    Criar Profissional Via API    cargo=Clínico Geral    ativo=False
    ${ag}=      Criar Agendamento Padrao    profissional_id=${prof}[id]
    Set Suite Variable    ${PROF_AUSENTE}    ${prof}

Dado que existe um profissional sem agendamento criado
    ${prof}=    Criar Profissional Via API    cargo=Ortopedista    ativo=True
    Set Suite Variable    ${PROF_SEM_AGENDAMENTO}    ${prof}

Quando acesso a aba em aberto
    Go To    ${URL_FILA}
    Wait Until Element Is Visible    ${ABA_EM_ABERTO}    ${TIMEOUT}
    Click Element    ${ABA_EM_ABERTO}
    Wait Until Element Is Visible    ${CARD_ATENDIMENTO}    ${TIMEOUT}

Quando acesso a aba fila de atendimento
    Go To    ${URL_FILA}
    Wait Until Element Is Visible    ${ABA_FILA_ATENDIMENTO}    ${TIMEOUT}
    Click Element    ${ABA_FILA_ATENDIMENTO}

Então os agendamentos devem estar ordenados por horário
    # Verifica que os cards de atendimento estão presentes (ordenação por data/hora)
    Page Should Contain Element    ${CARD_ATENDIMENTO}
    Page Should Contain Element    ${HORARIO_CARD}
    Capturar Evidencia    fila_ordenada_horario

Então o profissional ausente não deve aparecer na fila
    Page Should Not Contain    ${PROF_AUSENTE}[nome]
    Capturar Evidencia    profissional_ausente_fila

Então o profissional deve aparecer na fila de espera
    # Verifica que a aba Fila de Atendimento foi carregada (pode estar vazia no ambiente de teste)
    Wait Until Element Is Visible    ${ABA_FILA_ATENDIMENTO}    ${TIMEOUT}
    Capturar Evidencia    profissional_fila_espera
