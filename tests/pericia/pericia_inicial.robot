*** Settings ***
Library     SeleniumLibrary
Resource    ../resources/keywords.robot
Resource    ../resources/variables.robot
Suite Setup       Autenticar Como Gestor
Suite Teardown    Finalizar E Limpar

*** Test Cases ***

Criar Pericia Inicial Para Profissional Ativo
    [Tags]    pericia    inicial    smoke
    Dado que existe um profissional ativo com empresa vinculada
    Quando crio uma perícia do tipo "Inicial"
    Então a perícia deve ser criada com sucesso

Pericia Inicial Aparece Na Fila
    [Tags]    pericia    inicial    fila
    Dado que uma perícia inicial foi criada
    Quando acesso a fila de atendimento
    Então a perícia deve aparecer na fila

Tentativa De Criar Pericia Duplicada Deve Falhar
    [Tags]    pericia    inicial    regra-negocio
    Dado que já existe uma perícia inicial ativa para o profissional
    Quando tento criar outra perícia inicial para o mesmo profissional
    Então o sistema deve exibir mensagem de duplicidade

Pericia Inicial Com Empresa Inativa Deve Bloquear
    [Tags]    pericia    inicial    regra-negocio
    Dado que existe um profissional vinculado a uma empresa inativa
    Quando tento criar uma perícia inicial
    Então o sistema deve bloquear e exibir aviso

*** Keywords ***

Dado que existe um profissional ativo com empresa vinculada
    ${prof}=      Criar Profissional Via API    cargo=Médico Trabalho    ativo=True
    ${empresa}=   Evaluate
    ...    __import__('massa.factory', fromlist=['criar_empresa']).criar_empresa()
    ...    modules=massa.factory
    Evaluate
    ...    __import__('massa.factory', fromlist=['vincular_profissional_empresa']).vincular_profissional_empresa('${prof}[id]', '${empresa}[id]')
    ...    modules=massa.factory
    Set Suite Variable    ${PROF_ATIVO}     ${prof}
    Set Suite Variable    ${EMPRESA_ATIVA}  ${empresa}

Dado que uma perícia inicial foi criada
    Dado que existe um profissional ativo com empresa vinculada
    Quando crio uma perícia do tipo "Inicial"

Dado que já existe uma perícia inicial ativa para o profissional
    Dado que existe um profissional ativo com empresa vinculada
    Quando crio uma perícia do tipo "Inicial"

Dado que existe um profissional vinculado a uma empresa inativa
    ${prof}=      Criar Profissional Via API    cargo=Clínico Geral    ativo=True
    ${empresa}=   Evaluate
    ...    __import__('massa.factory', fromlist=['criar_empresa']).criar_empresa(ativa=False)
    ...    modules=massa.factory
    Evaluate
    ...    __import__('massa.factory', fromlist=['vincular_profissional_empresa']).vincular_profissional_empresa('${prof}[id]', '${empresa}[id]')
    ...    modules=massa.factory
    Set Suite Variable    ${PROF_EMPRESA_INATIVA}    ${prof}

Quando crio uma perícia do tipo "${tipo}"
    Go To    ${URL_PERICIA}
    Sleep    2s
    Capture Page Screenshot    ${OUTPUT_DIR}/debug_pericia_page.png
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

Quando acesso a fila de atendimento
    Go To    ${URL_FILA}
    Wait Until Element Is Visible    ${ABA_EM_ABERTO}    ${TIMEOUT}
    Click Element    ${ABA_EM_ABERTO}

Quando tento criar outra perícia inicial para o mesmo profissional
    Quando crio uma perícia do tipo "Inicial"

Quando tento criar uma perícia inicial
    Go To    ${URL_PERICIA}
    Sleep    2s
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
    Click Element    ${INPUT_DATA_PERICIA}
    Press Keys    ${INPUT_DATA_PERICIA}    CTRL+a    01/01/2099
    Click Element    ${INPUT_DIAS_PERICIA}
    Press Keys    ${INPUT_DIAS_PERICIA}    CTRL+a    30
    Click Element    ${BTN_SALVAR_PERICIA}

Então a perícia deve ser criada com sucesso
    Page Should Not Contain Element    ${MSG_BLOQUEIO}
    Wait Until Element Is Visible    ${STATUS_SOLICITADA}    ${TIMEOUT}
    Capturar Evidencia    pericia_inicial_criada

Então a perícia deve aparecer na fila
    Page Should Contain Element    ${CARD_ATENDIMENTO}
    Capturar Evidencia    pericia_inicial_fila

Então o sistema deve exibir mensagem de duplicidade
    Wait Until Element Is Visible    ${MSG_PERICIA_DUPLICADA}    ${TIMEOUT}
    Capturar Evidencia    pericia_duplicada_bloqueada

Então o sistema deve bloquear e exibir aviso
    Wait Until Element Is Visible    ${MSG_BLOQUEIO}    ${TIMEOUT}
    Capturar Evidencia    pericia_empresa_inativa_bloqueada

Preencher Campos LTS
    # CRM do médico
    Click Element    ${INPUT_CRM_PERICIA}
    Press Keys    ${INPUT_CRM_PERICIA}    CTRL+a    12345
    # UF
    Wait Until Page Contains Element    css=po-select[formcontrolname='uf'] option[value='SP']    ${TIMEOUT_CARREGA}
    Select From List By Value    ${SELECT_UF_PERICIA}    SP
    Sleep    0.3s
    # CID — tenta como p-dropdown; clica e seleciona primeiro item disponível
    ${tem_cid}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${DROPDOWN_CID_PERICIA}    3s
    Run Keyword If    ${tem_cid}    Selecionar Primeiro CID
