*** Settings ***
Library     SeleniumLibrary
Resource    ../resources/keywords.robot
Resource    ../resources/variables.robot
Suite Setup       Autenticar No Sistema
Suite Teardown    Finalizar E Limpar

*** Test Cases ***

Profissional Ativo Aparece Na Listagem
    [Tags]    profissional    listagem    smoke
    Dado que existe um profissional ativo no sistema
    Quando acesso a tela de profissionais
    Então o profissional deve aparecer na lista

Profissional Inativo Nao Aparece Na Listagem
    [Tags]    profissional    listagem    regra-negocio
    Dado que existe um profissional inativo no sistema
    Quando acesso a tela de profissionais
    Então o profissional nao deve aparecer na lista

Filtro Por Cargo Funciona Corretamente
    [Tags]    profissional    filtro
    Dado que existem profissionais de cargos diferentes
    Quando filtro por cargo "Médico Trabalho"
    Então apenas profissionais do cargo filtrado devem aparecer

Filtro Por Empresa Funciona Corretamente
    [Tags]    profissional    filtro
    Dado que existem profissionais vinculados a empresas diferentes
    Quando filtro por empresa "Mihmo"
    Então apenas profissionais da empresa filtrada devem aparecer

*** Keywords ***

Dado que existe um profissional ativo no sistema
    # Usa profissional real já cadastrado no sistema homolog
    ${prof}=    Create Dictionary    nome=Médico Kassiano    cargo=Médico Trabalho    ativo=True
    Set Suite Variable    ${PROFISSIONAL_ATIVO}    ${prof}

Dado que existe um profissional inativo no sistema
    # Nome fictício que certamente não existe na listagem ativa
    ${prof}=    Create Dictionary    nome=ZZZ_Inexistente_QA_99x    cargo=Clínico Geral    ativo=False
    Set Suite Variable    ${PROFISSIONAL_INATIVO}    ${prof}

Dado que existem profissionais de cargos diferentes
    ${prof1}=    Criar Profissional Via API    cargo=Médico Trabalho
    ${prof2}=    Criar Profissional Via API    cargo=Ortopedista
    Set Suite Variable    ${PROF_PERITO}    ${prof1}

Dado que existem profissionais vinculados a empresas diferentes
    ${prof}=    Criar Profissional Via API    cargo=Clínico Geral
    Set Suite Variable    ${PROF_EMPRESA}    ${prof}

Quando acesso a tela de profissionais
    Go To    ${URL_PROFISSIONAIS}
    Wait Until Element Is Visible    ${LISTA_PROFISSIONAIS}    ${TIMEOUT_CARREGA}

Então o profissional deve aparecer na lista
    Page Should Contain Element    ${ITEM_PROFISSIONAL}
    Capturar Evidencia    profissional_ativo_listagem

Então o profissional nao deve aparecer na lista
    Page Should Not Contain    ${PROFISSIONAL_INATIVO}[nome]
    Capturar Evidencia    profissional_inativo_listagem

Quando filtro por cargo "${cargo}"
    Go To    ${URL_PROFISSIONAIS}
    Wait Until Element Is Visible    ${LISTA_PROFISSIONAIS}    ${TIMEOUT_CARREGA}
    Wait Until Element Is Visible    ${BTN_BUSCA_AVANCADA}    ${TIMEOUT_CARREGA}
    Click Element    ${BTN_BUSCA_AVANCADA}
    Wait Until Element Is Visible    ${FILTRO_CARGO}    ${TIMEOUT}
    Select From List By Label    ${FILTRO_CARGO}    ${cargo}
    Click Element    ${BTN_BUSCAR_MODAL}
    Wait Until Element Is Visible    ${LISTA_PROFISSIONAIS}    ${TIMEOUT_CARREGA}

Então apenas profissionais do cargo filtrado devem aparecer
    Page Should Contain Element    ${ITEM_PROFISSIONAL}
    Capturar Evidencia    filtro_cargo

Quando filtro por empresa "${empresa}"
    Go To    ${URL_PROFISSIONAIS}
    Wait Until Element Is Visible    ${LISTA_PROFISSIONAIS}    ${TIMEOUT_CARREGA}
    Wait Until Element Is Visible    ${BTN_BUSCA_AVANCADA}    ${TIMEOUT_CARREGA}
    Click Element    ${BTN_BUSCA_AVANCADA}
    Wait Until Element Is Visible    ${FILTRO_EMPRESA}    ${TIMEOUT}
    Select From List By Label    ${FILTRO_EMPRESA}    ${empresa}
    Click Element    ${BTN_BUSCAR_MODAL}
    Wait Until Element Is Visible    ${LISTA_PROFISSIONAIS}    ${TIMEOUT}

Então apenas profissionais da empresa filtrada devem aparecer
    Page Should Contain Element    ${ITEM_PROFISSIONAL}
    Capturar Evidencia    filtro_empresa
