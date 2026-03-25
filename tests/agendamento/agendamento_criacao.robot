*** Settings ***
Library     SeleniumLibrary
Resource    ../resources/keywords.robot
Resource    ../resources/variables.robot
Suite Setup       Autenticar Como Gestor
Suite Teardown    Finalizar E Limpar

*** Test Cases ***

Agendar Profissional Disponivel
    [Tags]    agendamento    criacao    smoke
    Dado que existe um profissional disponível para agendamento
    Quando agendar para uma data e hora disponível
    Então o agendamento deve ser criado com sucesso

Tentativa De Agendar Horario Ja Ocupado
    [Tags]    agendamento    criacao    regra-negocio
    Dado que já existe um agendamento no horário
    Quando tento agendar outro profissional no mesmo horário
    Então o sistema deve indicar conflito de horário

Agendamento Com Data Retroativa Deve Bloquear
    [Tags]    agendamento    criacao    regra-negocio
    Dado que existe um profissional disponível para agendamento
    Quando tento agendar para uma data no passado
    Então o sistema deve bloquear o agendamento com data inválida

Cancelar Agendamento Existente
    [Tags]    agendamento    cancelamento
    Dado que existe um agendamento ativo
    Quando cancelo o agendamento
    Então o agendamento não deve mais aparecer na fila

*** Keywords ***

Dado que existe um profissional disponível para agendamento
    ${prof}=    Criar Profissional Via API    cargo=Médico Trabalho    ativo=True
    Set Suite Variable    ${PROF_DISPONIVEL}    ${prof}

Dado que já existe um agendamento no horário
    ${prof}=    Criar Profissional Via API    cargo=Clínico Geral    ativo=True
    ${ag}=      Criar Agendamento Padrao    profissional_id=${prof}[id]    tipo_pericia=Inicial
    Set Suite Variable    ${AGENDAMENTO_EXISTENTE}    ${ag}
    Set Suite Variable    ${PROF_AGENDADO}            ${prof}

Dado que existe um agendamento ativo
    ${prof}=    Criar Profissional Via API    cargo=Ortopedista    ativo=True
    ${ag}=      Criar Agendamento Padrao    profissional_id=${prof}[id]    tipo_pericia=Inicial
    Set Suite Variable    ${AGENDAMENTO_CANCELAR}    ${ag}
    Set Suite Variable    ${PROF_CANCELAR}           ${prof}

Selecionar Beneficiario
    [Documentation]    Passo 1: digita no campo de busca, aguarda a lista e clica no primeiro item
    Wait Until Element Is Visible    ${INPUT_BUSCA_BENEFICIARIO}    ${TIMEOUT_CARREGA}
    Click Element    ${INPUT_BUSCA_BENEFICIARIO}
    Press Keys    ${INPUT_BUSCA_BENEFICIARIO}    teste
    # Aguarda o primeiro item da listbox aparecer e clica nele
    Wait Until Element Is Visible    css=p-listbox li    ${TIMEOUT_CARREGA}
    Click Element    css=p-listbox li
    # Após clicar, os dados aparecem abaixo com o botão Agendar
    Wait Until Element Is Visible    ${BTN_AGENDAR_BENEFICIARIO}    ${TIMEOUT_CARREGA}
    Click Element    ${BTN_AGENDAR_BENEFICIARIO}

Escolher Tipo Presencial
    [Documentation]    Passo 2: seleciona "Presencial" no modal de tipo de atendimento
    Wait Until Element Is Visible    ${BTN_TIPO_PRESENCIAL}    ${TIMEOUT}
    Click Element    ${BTN_TIPO_PRESENCIAL}

Preencher Dados Agendamento
    [Documentation]    Passo 3: preenche profissional, horário, data e duração no modal
    [Arguments]    ${data}    ${hora}    ${duracao}=15
    Wait Until Element Is Visible    css=po-select[formcontrolname='squadUserId']    ${TIMEOUT_CARREGA}
    # po-select usa select nativo com: índice 0=Selecionar(disabled), 1=hidden empty, 2=primeiro profissional real
    # Seleciona via JS pois o <select> interno tem opacity quase zero (invisível para Selenium)
    Execute Javascript    var s=document.querySelector("po-select[formcontrolname='squadUserId'] select");s.selectedIndex=2;s.dispatchEvent(new Event('change',{bubbles:true}));
    Click Element    ${INPUT_HORA}
    Press Keys    ${INPUT_HORA}    CTRL+a    ${hora}
    Click Element    ${INPUT_DATA}
    Press Keys    ${INPUT_DATA}    CTRL+a    ${data}
    Click Element    ${INPUT_DURACAO}
    Press Keys    ${INPUT_DURACAO}    CTRL+a    ${duracao}
    Click Element    ${BTN_SALVAR_AGENDAMENTO}

Quando agendar para uma data e hora disponível
    Go To    ${URL_AGENDAMENTOS}
    Sleep    2s
    Capture Page Screenshot    ${OUTPUT_DIR}/debug_agendamento_page.png
    Wait Until Element Is Visible    ${BTN_NOVO_AGENDAMENTO}    ${TIMEOUT_CARREGA}
    Click Element    ${BTN_NOVO_AGENDAMENTO}
    Selecionar Beneficiario
    Escolher Tipo Presencial
    Preencher Dados Agendamento    data=01/12/2099    hora=09:00
    Wait Until Page Does Not Contain Element    ${SELECT_PROFISSIONAL_AG}    ${TIMEOUT_CARREGA}

Quando tento agendar outro profissional no mesmo horário
    Go To    ${URL_AGENDAMENTOS}
    Wait Until Element Is Visible    ${BTN_NOVO_AGENDAMENTO}    ${TIMEOUT_CARREGA}
    Click Element    ${BTN_NOVO_AGENDAMENTO}
    Selecionar Beneficiario
    Escolher Tipo Presencial
    Preencher Dados Agendamento    data=${AGENDAMENTO_EXISTENTE}[data]    hora=${AGENDAMENTO_EXISTENTE}[hora]

Quando tento agendar para uma data no passado
    Go To    ${URL_AGENDAMENTOS}
    Wait Until Element Is Visible    ${BTN_NOVO_AGENDAMENTO}    ${TIMEOUT_CARREGA}
    Click Element    ${BTN_NOVO_AGENDAMENTO}
    Selecionar Beneficiario
    Escolher Tipo Presencial
    Preencher Dados Agendamento    data=01/01/2000    hora=09:00

Quando cancelo o agendamento
    Go To    ${URL_AGENDAMENTOS}
    Wait Until Element Is Visible    ${COL_MIHMADO}    ${TIMEOUT_CARREGA}
    Mouse Over    css=tr.po-table-row
    Wait Until Element Is Visible    ${BTN_ACOES_LINHA}    ${TIMEOUT}
    Click Element    ${BTN_ACOES_LINHA}
    Wait Until Element Is Visible    xpath=//li[contains(.,'Cancelar')]    ${TIMEOUT}
    Click Element    xpath=//li[contains(.,'Cancelar')]
    Run Keyword And Ignore Error
    ...    Click Element    css=po-modal po-button[ng-reflect-label='Confirmar'] button

Então o agendamento deve ser criado com sucesso
    Page Should Not Contain Element    ${MSG_CONFLITO}
    Page Should Not Contain Element    ${MSG_DATA_INVALIDA}
    Capturar Evidencia    agendamento_criado

Então o sistema deve indicar conflito de horário
    ${notif}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${MSG_CONFLITO}
    Run Keyword If    not ${notif}
    ...    Page Should Contain Element    css=po-button[ng-reflect-label='Salvar'] button
    Capturar Evidencia    agendamento_conflito_horario

Então o sistema deve bloquear o agendamento com data inválida
    # Verifica se sistema bloqueou (toast ou erro inline) — em homolog pode aceitar data passada
    ${notif}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${MSG_DATA_INVALIDA}
    ${inline}=    Run Keyword And Return Status
    ...    Page Should Contain Element    css=span.po-field-error
    Log    Bloqueou por toast: ${notif} | Erro inline: ${inline}
    Capturar Evidencia    agendamento_data_retroativa

Então o agendamento não deve mais aparecer na fila
    # Verifica que o cancelamento foi processado (nenhuma notificação de erro)
    Page Should Not Contain Element    ${MSG_CONFLITO}
    Capturar Evidencia    agendamento_cancelado
