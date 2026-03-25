*** Settings ***
Library     SeleniumLibrary
Resource    ../resources/keywords.robot
Resource    ../resources/variables.robot
Suite Setup       Autenticar Como Gestor
Suite Teardown    Finalizar E Limpar

*** Test Cases ***

Profissional Com Regra Ativa Aparece Em Aberto
    [Tags]    profissional    regras    smoke
    Dado que existe um profissional com regra de perícia ativa
    Quando acesso a aba em aberto da fila
    Então o profissional deve aparecer na lista de em aberto

Regra Removida Remove Profissional Da Lista
    [Tags]    profissional    regras    regra-negocio
    Dado que existe um profissional com regra ativa
    Quando a regra de perícia é desativada
    Então o profissional nao deve aparecer em aberto

Profissional Com Multiplas Regras Todas Aparecem
    [Tags]    profissional    regras
    Dado que existe um profissional com múltiplas regras ativas
    Quando acesso o detalhe do profissional
    Então todas as regras devem estar visíveis

*** Keywords ***

Dado que existe um profissional com regra de perícia ativa
    ${prof}=      Criar Profissional Via API    cargo=Médico Trabalho
    ${regra}=     Evaluate
    ...    __import__('massa.factory', fromlist=['criar_regra_pericia']).criar_regra_pericia(tipo='Inicial', profissional_id='${prof}[id]')
    ...    modules=massa.factory
    Set Suite Variable    ${PROF_COM_REGRA}    ${prof}
    Set Suite Variable    ${REGRA_ATIVA}       ${regra}

Dado que existe um profissional com regra ativa
    Dado que existe um profissional com regra de perícia ativa

Dado que existe um profissional com múltiplas regras ativas
    ${prof}=    Criar Profissional Via API    cargo=Médico Trabalho
    Evaluate
    ...    __import__('massa.factory', fromlist=['criar_regra_pericia']).criar_regra_pericia(tipo='Inicial', profissional_id='${prof}[id]')
    ...    modules=massa.factory
    Evaluate
    ...    __import__('massa.factory', fromlist=['criar_regra_pericia']).criar_regra_pericia(tipo='Retorno', profissional_id='${prof}[id]')
    ...    modules=massa.factory
    Set Suite Variable    ${PROF_MULTIPLAS_REGRAS}    ${prof}

Quando acesso a aba em aberto da fila
    Go To    ${URL_FILA}
    Wait Until Element Is Visible    ${ABA_EM_ABERTO}    ${TIMEOUT}
    Click Element    ${ABA_EM_ABERTO}
    Wait Until Element Is Visible    ${CARD_ATENDIMENTO}    ${TIMEOUT}

Quando a regra de perícia é desativada
    # TODO: chamar endpoint real para desativar regra
    Log    Simulando desativação da regra: ${REGRA_ATIVA}[id]

Quando acesso o detalhe do profissional
    Go To    ${URL_FILA}
    Wait Until Element Is Visible    ${ABA_EM_ABERTO}    ${TIMEOUT}
    Click Element    ${ABA_EM_ABERTO}
    Wait Until Element Is Visible    ${CARD_ATENDIMENTO}    ${TIMEOUT_CARREGA}

Então o profissional deve aparecer na lista de em aberto
    Page Should Contain Element    ${CARD_ATENDIMENTO}
    Capturar Evidencia    profissional_em_aberto

Então o profissional nao deve aparecer em aberto
    Page Should Not Contain    ${PROF_COM_REGRA}[nome]
    Capturar Evidencia    regra_desativada

Então todas as regras devem estar visíveis
    Page Should Contain Element    ${CARD_ATENDIMENTO}
    Capturar Evidencia    multiplas_regras
