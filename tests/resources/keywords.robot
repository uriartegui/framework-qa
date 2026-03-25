*** Settings ***
Library     SeleniumLibrary
Library     OperatingSystem
Library     DateTime
Resource    variables.robot

*** Keywords ***

Autenticar No Sistema
    [Documentation]    Abre o browser e faz login com usuário de teste
    Open Browser        ${URL_LOGIN}    ${BROWSER}
    Maximize Browser Window
    Wait Until Element Is Visible    ${INPUT_USUARIO}    ${TIMEOUT}
    Click Element       ${INPUT_USUARIO}
    Press Keys          ${INPUT_USUARIO}    ${USUARIO}
    Click Element       ${INPUT_SENHA}
    Press Keys          ${INPUT_SENHA}      ${SENHA}
    Click Element       ${BTN_ENTRAR}
    Wait Until Element Is Visible    ${MSG_BOAS_VINDAS}    ${TIMEOUT_CARREGA}

Autenticar Como Gestor
    [Documentation]    Login com a conta do gestor (acesso à fila/clínica)
    Open Browser        ${URL_LOGIN}    ${BROWSER}
    Maximize Browser Window
    Wait Until Element Is Visible    ${INPUT_USUARIO}    ${TIMEOUT}
    Click Element       ${INPUT_USUARIO}
    Press Keys          ${INPUT_USUARIO}    ${USUARIO_GESTOR}
    Click Element       ${INPUT_SENHA}
    Press Keys          ${INPUT_SENHA}      ${SENHA_GESTOR}
    Click Element       ${BTN_ENTRAR}
    Wait Until Element Is Visible    ${MSG_BOAS_VINDAS}    ${TIMEOUT_CARREGA}

Criar Profissional Via API
    [Documentation]    Cria profissional usando a factory Python
    [Arguments]    ${cargo}=${EMPTY}    ${especialidade}=${EMPTY}    ${ativo}=True
    ${resultado}=    Evaluate
    ...    __import__('massa.factory', fromlist=['criar_profissional']).criar_profissional(cargo='${cargo}', ativo=${ativo})
    ...    modules=massa.factory
    Log    Profissional criado: ${resultado}
    RETURN    ${resultado}

Validar Profissional Na Lista
    [Documentation]    Verifica se o profissional aparece na listagem da tela
    [Arguments]    ${nome_profissional}
    Go To    ${URL_PROFISSIONAIS}
    Wait Until Element Is Visible    ${LISTA_PROFISSIONAIS}    ${TIMEOUT}
    Page Should Contain    ${nome_profissional}

Verificar Regra De Pericia Ativa
    [Documentation]    Valida que a regra de perícia está ativa para o profissional
    [Arguments]    ${profissional_id}    ${tipo_pericia}
    Go To    ${URL_PERICIA}
    Wait Until Element Is Visible    ${TABELA_EM_PROCESSAMENTO}    ${TIMEOUT}
    Page Should Contain    ${tipo_pericia}

Criar Agendamento Padrao
    [Documentation]    Cria um agendamento via factory e retorna os dados
    [Arguments]    ${profissional_id}=${EMPTY}    ${tipo_pericia}=Inicial
    ${resultado}=    Evaluate
    ...    __import__('massa.factory', fromlist=['criar_agendamento']).criar_agendamento(profissional_id='${profissional_id}', tipo_pericia='${tipo_pericia}')
    ...    modules=massa.factory
    Log    Agendamento criado: ${resultado}
    RETURN    ${resultado}

Validar Agendamento Na Fila
    [Documentation]    Verifica se o agendamento aparece na fila de atendimento
    [Arguments]    ${profissional_id}
    Go To    ${URL_FILA}
    Wait Until Element Is Visible    ${ABA_EM_ABERTO}    ${TIMEOUT}
    Click Element    ${ABA_EM_ABERTO}
    Page Should Contain Element    ${CARD_ATENDIMENTO}

Capturar Evidencia
    [Documentation]    Tira screenshot com timestamp para evidência de teste
    [Arguments]    ${nome_cenario}
    ${timestamp}=    Get Current Date    result_format=%Y%m%d_%H%M%S
    ${arquivo}=      Set Variable    ${OUTPUT_DIR}/${nome_cenario}_${timestamp}.png
    Capture Page Screenshot    ${arquivo}
    Log    Evidência salva: ${arquivo}

Selecionar Primeiro CID
    [Documentation]    Clica no p-dropdown de CID e seleciona o primeiro item disponível
    Click Element    ${DROPDOWN_CID_PERICIA}
    Wait Until Element Is Visible    css=.p-dropdown-panel .p-dropdown-item    ${TIMEOUT_CARREGA}
    Click Element    css=.p-dropdown-panel .p-dropdown-item

Finalizar E Limpar
    [Documentation]    Executa limpeza da massa ao final da suite
    Evaluate    __import__('massa.cleaner', fromlist=['limpar_massa_teste']).limpar_massa_teste()    modules=massa.cleaner
    Close All Browsers
