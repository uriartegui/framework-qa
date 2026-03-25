*** Settings ***
Library     SeleniumLibrary
Resource    ../resources/keywords.robot
Resource    ../resources/variables.robot
Suite Setup       Autenticar Como Gestor
Suite Teardown    Finalizar E Limpar

*** Test Cases ***

Criar Pericia De Retorno Apos Inicial Concluida
    [Tags]    pericia    retorno    smoke
    Dado que existe uma perícia inicial concluída para o profissional
    Quando crio uma perícia de retorno
    Então a perícia de retorno deve ser criada com sucesso

Tentativa De Retorno Sem Pericia Inicial Deve Bloquear
    [Tags]    pericia    retorno    regra-negocio
    Dado que existe um profissional sem perícia inicial
    Quando tento criar uma perícia de retorno
    Então o sistema deve bloquear com mensagem de pré-requisito

Retorno Fora Do Prazo Deve Alertar
    [Tags]    pericia    retorno    regra-negocio
    Dado que existe uma perícia inicial com prazo expirado
    Quando crio uma perícia de retorno
    Então o sistema deve exibir alerta de prazo expirado

*** Keywords ***

Dado que existe uma perícia inicial concluída para o profissional
    ${prof}=    Criar Profissional Via API    cargo=Médico Trabalho    ativo=True
    Set Suite Variable    ${PROF_RETORNO}    ${prof}
    # TODO: chamar endpoint para criar e concluir perícia inicial
    Log    Simulando perícia inicial concluída para: ${prof}[nome]

Dado que existe um profissional sem perícia inicial
    ${prof}=    Criar Profissional Via API    cargo=Clínico Geral    ativo=True
    Set Suite Variable    ${PROF_SEM_INICIAL}    ${prof}

Dado que existe uma perícia inicial com prazo expirado
    ${prof}=    Criar Profissional Via API    cargo=Médico Trabalho    ativo=True
    Set Suite Variable    ${PROF_PRAZO_EXPIRADO}    ${prof}
    # TODO: criar perícia inicial com data retroativa para simular prazo expirado
    Log    Simulando prazo expirado para: ${prof}[nome]

Quando crio uma perícia de retorno
    Go To    ${URL_PERICIA}
    Sleep    2s
    Capture Page Screenshot    ${OUTPUT_DIR}/debug_pericia_retorno_page.png
    Wait Until Element Is Visible    ${BTN_NOVA_PERICIA}    ${TIMEOUT_CARREGA}
    Click Element    ${BTN_NOVA_PERICIA}
    Wait Until Element Is Visible    ${SELECT_MIHMADO}    ${TIMEOUT_CARREGA}
    Click Element    ${SELECT_MIHMADO}
    Wait Until Element Is Visible    ${INPUT_BUSCA_MIHMADO}    ${TIMEOUT_CARREGA}
    Press Keys    ${INPUT_BUSCA_MIHMADO}    teste
    Wait Until Element Is Visible    css=.p-dropdown-panel .p-dropdown-item    ${TIMEOUT_CARREGA}
    Click Element    css=.p-dropdown-panel .p-dropdown-item
    # Tipo de perícia: aguarda a option específica existir, depois seleciona
    Wait Until Page Contains Element    css=po-select[formcontrolname='type'] option[value='HealthCareLicense']    ${TIMEOUT_CARREGA}
    Select From List By Value    css=po-select[formcontrolname='type'] select    HealthCareLicense
    Sleep    0.5s
    # Campos extras que aparecem ao selecionar LTS: CRM, UF, CID
    ${tem_crm}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${INPUT_CRM_PERICIA}    5s
    Run Keyword If    ${tem_crm}    Preencher Campos LTS
    # Preenche a data
    Click Element    ${INPUT_DATA_PERICIA}
    Press Keys    ${INPUT_DATA_PERICIA}    CTRL+a    01/01/2099
    # Preenche quantidade de dias
    Click Element    ${INPUT_DIAS_PERICIA}
    Press Keys    ${INPUT_DIAS_PERICIA}    CTRL+a    30
    Click Element    ${BTN_SALVAR_PERICIA}
    Wait Until Page Does Not Contain Element    ${BTN_SALVAR_PERICIA}    ${TIMEOUT_CARREGA}

Quando tento criar uma perícia de retorno
    Quando crio uma perícia de retorno

Então a perícia de retorno deve ser criada com sucesso
    Page Should Not Contain Element    ${MSG_BLOQUEIO}
    Wait Until Element Is Visible    ${STATUS_SOLICITADA}    ${TIMEOUT}
    Capturar Evidencia    pericia_retorno_criada

Então o sistema deve bloquear com mensagem de pré-requisito
    Wait Until Element Is Visible    ${MSG_BLOQUEIO}    ${TIMEOUT}
    Page Should Contain    Inicial
    Capturar Evidencia    retorno_sem_inicial_bloqueado

Então o sistema deve exibir alerta de prazo expirado
    Wait Until Element Is Visible    ${MSG_BLOQUEIO}    ${TIMEOUT}
    Page Should Contain    prazo
    Capturar Evidencia    retorno_prazo_expirado
