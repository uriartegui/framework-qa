*** Variables ***

# ─── URLs ───────────────────────────────
${BASE_URL}             https://homolog.mihmo.com.br
${URL_LOGIN}            ${BASE_URL}/login
${URL_PROFISSIONAIS}    ${BASE_URL}/user
${URL_AGENDAMENTOS}     ${BASE_URL}/cadastral-update
${URL_FILA}             ${BASE_URL}/attendance-clinic
${URL_PERICIA}          ${BASE_URL}/medical-expertise
${URL_EMPRESAS}         ${BASE_URL}/empresas

# ─── Credenciais de teste ────────────────
${USUARIO}              adm.castela@mihmo.com.br
${SENHA}                sua_senha_aqui
# Conta gestor (suites de fila/clínica)
${USUARIO_GESTOR}       gestormihmo@mihmo.com.br
${SENHA_GESTOR}         mihmo123

# ─── Timeouts ────────────────────────────
${TIMEOUT}              10s
${TIMEOUT_CARREGA}      60s

# ─── Browser ─────────────────────────────
${BROWSER}              chrome
${HEADLESS}             False

# ─── Seletores de Login ───────────────────
${INPUT_USUARIO}        name=username
${INPUT_SENHA}          name=password
${BTN_ENTRAR}           xpath=//span[@class='po-button-label'][text()='Entrar']/ancestor::button
${MSG_BOAS_VINDAS}      xpath=//span[contains(@class,'title') and contains(text(),'Seja bem-vindo')]

# ─── Seletores de Profissionais ───────────
${LISTA_PROFISSIONAIS}      css=table.po-table
${ITEM_PROFISSIONAL}        css=tr.po-table-row
${INPUT_PESQUISA}           xpath=//input[contains(@class,'po-input') and @placeholder='Pesquisar']
${BTN_PESQUISA}             xpath=//input[contains(@class,'po-input') and @placeholder='Pesquisar']/following-sibling::div//button
${BTN_BUSCA_AVANCADA}       css=a.po-text-link.text-decoration-underline
${BTN_CARREGAR_MAIS}        xpath=//span[@class='po-button-label'][text()='Carregar mais resultados']/ancestor::button
${BTN_ACOES_LINHA}          css=span.po-icon-more.po-clickable
${COL_NOME}                 css=th[data-po-table-column-name='nome do usuário']
${COL_CARGO}                css=th[data-po-table-column-name='cargo']
${COL_EMPRESA}              css=th[data-po-table-column-name='empresas']
${LABEL_EMPRESA}            css=span.po-table-column-label
# Filtros da busca avançada (modal) — ng-reflect-name estável
${FILTRO_EMPRESA}           css=po-select[ng-reflect-name='companyId'] select
${FILTRO_CARGO}             css=po-select[ng-reflect-name='roleId'] select
${BTN_BUSCAR_MODAL}         css=po-modal po-button[p-kind='primary'] button
${BTN_LIMPAR_MODAL}         css=po-modal po-button[p-kind='secondary'] button
# TODO: mapear seletor real da aba "Em Aberto" quando disponível
${STATUS_EM_ABERTO}         xpath=//span[contains(text(),'Em Aberto')]

# ─── Formulário de edição do profissional ─
# formcontrolname é estável — definido no código Angular, não dinâmico
${FORM_NOME}                css=po-input[formcontrolname='name'] input
${FORM_EMAIL}               css=po-email[formcontrolname='email'] input
${FORM_CELULAR}             css=po-input[formcontrolname='cellphone'] input
${FORM_CARGO}               css=po-select[formcontrolname='roleId'] select
${FORM_CRM}                 css=po-number[formcontrolname='crm'] input
${FORM_UF}                  css=po-select[formcontrolname='uf'] select
${FORM_ATIVO}               css=po-switch[formcontrolname='active'] .po-switch-container
${FORM_ATEND_EXTERNO}       css=po-switch[formcontrolname='canAttendExternalAttendance'] .po-switch-container
${FORM_TEM_AGENDA}          css=po-switch[formcontrolname='hasScheduleConfig'] .po-switch-container
${FORM_EMPRESAS}            css=po-multiselect[formcontrolname='companies']
${FORM_SENHA}               css=po-password[formcontrolname='password'] input
${FORM_SENHA_CONFIRM}       css=po-password[formcontrolname='passwordConfirm'] input
${BTN_SALVAR_FORM}          css=po-button[ng-reflect-label='Salvar'] button
${BTN_CANCELAR_FORM}        css=po-button[ng-reflect-label='Cancelar'] button

# ─── Seletores de Perícia ────────────────
${BTN_NOVA_PERICIA}             css=po-button[ng-reflect-label*='Perícia'] button
# Tabelas da página de perícia
${TABELA_EM_PROCESSAMENTO}      xpath=//span[contains(text(),'Solicitações em processamento')]/ancestor::po-table
${TABELA_PROCESSADAS}           xpath=//span[contains(text(),'Solicitações processadas')]/ancestor::po-table
# Colunas da tabela de perícia
${COL_BENEFICIARIO}             css=th[data-po-table-column-name='nome do beneficiario']
${COL_CPF}                      css=th[data-po-table-column-name='cpf']
${COL_EMPRESA_PERICIA}          css=th[data-po-table-column-name='empresa']
${COL_TIPO_PERICIA}             css=th[data-po-table-column-name='tipo de perícia']
${COL_DATA_SOLICITACAO}         css=th[data-po-table-column-name='data da solicitação']
${COL_NUMERO}                   css=th[data-po-table-column-name='número']
${COL_HOMOLOGACAO}              css=th[data-po-table-column-name='homologação']
# Status badges (container-status-medical-expert + classe de status)
${STATUS_EM_PROCESSAMENTO}      css=div.container-status-medical-expert.Queue
${STATUS_ERRO_PROCESSAMENTO}    css=div.container-status-medical-expert.Pending
${STATUS_CANCELADO}             css=div.container-status-medical-expert.Canceled
${STATUS_SOLICITADA}            css=div.container-status-medical-expert.Scheduled
# ─── Formulário de Solicitação de Perícia (página inteira, não modal) ─────────
# Seleção do paciente (PrimeNG p-dropdown)
${SELECT_MIHMADO}               css=p-dropdown[formcontrolname='customerId'] .p-dropdown
${INPUT_BUSCA_MIHMADO}          css=.p-dropdown-panel input.p-dropdown-filter
# Tipo de perícia (po-select que abre overlay customizado — clica no container, não no native select)
${SELECT_TIPO_PERICIA}          css=po-select[formcontrolname='type']
# Opções do dropdown de tipo — xpath por texto visível
${ITEM_TIPO_LTS}                xpath=(//li[contains(.,'Licença para Tratamento de Saúde (LTS)') and not(contains(.,'INSS')) and not(.//li)])[1]
# Campos de data e quantidade
${INPUT_DATA_PERICIA}           css=po-datepicker[formcontrolname='startDate'] input.po-datepicker
${INPUT_DIAS_PERICIA}           css=po-number[formcontrolname='days'] input
# Campos extras que aparecem para LTS (CRM, UF, CID)
${INPUT_CRM_PERICIA}            css=po-input[formcontrolname='crm'] input
${SELECT_UF_PERICIA}            css=po-select[formcontrolname='uf'] select
${DROPDOWN_CID_PERICIA}         css=p-dropdown[formcontrolname='cid']
# Celular e e-mail do miHmado (preenchidos automaticamente após seleção)
${INPUT_CELULAR_MIHMADO}        css=po-input[formcontrolname='cellphone'] input
${INPUT_EMAIL_MIHMADO}          css=po-email[formcontrolname='email'] input
# Upload de documentos
${INPUT_UPLOAD_PERICIA}         css=po-upload input[type='file']
# Botão Salvar (fora do form, no rodapé da página)
${BTN_SALVAR_PERICIA}           css=div.po-pull-right po-button button
# Notificações / toasts (PO UI usa po-notification para alertas)
${MSG_PERICIA_DUPLICADA}        css=po-notification .po-notification-container
${MSG_BLOQUEIO}                 css=po-notification .po-notification-container

# ─── Seletores de Agendamento ────────────
${BTN_NOVO_AGENDAMENTO}         css=po-button[ng-reflect-label*='Agendamento'] button
# Abas Ativos / Finalizados
${ABA_ATIVOS}                   xpath=//ni-pills//a[normalize-space(text())='Ativos']
${ABA_FINALIZADOS}              xpath=//ni-pills//a[normalize-space(text())='Finalizados']
${ABA_ATIVA}                    css=ni-pills a.active
# Colunas da tabela de agendamento
${COL_MIHMADO}                  css=th[data-po-table-column-name='mihmado']
${COL_CPF_AGENDAMENTO}          css=th[data-po-table-column-name='cpf']
${COL_TIPO_AGENDAMENTO}         css=th[data-po-table-column-name='tipo']
${COL_IDADE}                    css=th[data-po-table-column-name='idade']
${COL_ATENDIMENTO}              css=th[data-po-table-column-name='atendimento']
${COL_PROFISSIONAL_AGENDAMENTO}    css=th[data-po-table-column-name='profissional']
${COL_DATA_AGENDAMENTO}         css=th[data-po-table-column-name='data do agendamento']
# Modal de exclusão
${MODAL_EXCLUIR}                css=po-modal[ng-reflect-title='Excluir']
# ─── Formulário de Novo Agendamento (fluxo 3 passos) ─────────────────────────
# Passo 1 — Seleção de titular/dependente (p-listbox)
${INPUT_BUSCA_BENEFICIARIO}     css=input.po-input
${LISTBOX_BENEFICIARIO}         css=p-listbox[formcontrolname='id']
${ITEM_BENEFICIARIO}            css=p-listbox[formcontrolname='id'] li
${BTN_FECHAR_AGENDAMENTO}       css=po-button[ng-reflect-label='Fechar'] button
# Campos de exibição do beneficiário selecionado (readonly)
${CAMPO_NOME_BENEFICIARIO}      css=po-input[formcontrolname='name'] input
${CAMPO_STATUS_AGENDAMENTO}     css=div.list-container span.po-md-2
${CAMPO_DADOS_AGENDAMENTO}      css=div.list-container span.po-md-4
# Botão "Agendar" na linha do beneficiário
${BTN_AGENDAR_BENEFICIARIO}     css=po-button[ng-reflect-label='Agendar'] button
# Passo 2 — Modal: tipo de atendimento
${BTN_TIPO_PRESENCIAL}          css=po-button[ng-reflect-label='Presencial'] button
# Passo 3 — Modal: profissional, horário, data e duração
${SELECT_PROFISSIONAL_AG}       css=po-select[formcontrolname='squadUserId'] select
${INPUT_HORA}                   css=input[formcontrolname='dateDuration']
${INPUT_DATA}                   css=po-datepicker[formcontrolname='date'] input.po-datepicker
${INPUT_DURACAO}                css=po-number[formcontrolname='duration'] input
${BTN_SALVAR_AGENDAMENTO}       css=po-button[ng-reflect-label='Salvar'] button
# Notificações de erro (TODO: confirmar seletores reais)
${MSG_CONFLITO}                 css=po-notification .po-notification-container
${MSG_DATA_INVALIDA}            css=po-notification .po-notification-container

# ─── Seletores de Clínica - Atendimentos (Fila) ──
# Abas
${ABA_EM_ABERTO}                xpath=//ni-pills//a[normalize-space(text())='Em Aberto']
${ABA_FILA_ATENDIMENTO}         xpath=//ni-pills//a[normalize-space(text())='Fila de Atendimento']
${ABA_EM_ATENDIMENTO}           xpath=//ni-pills//a[normalize-space(text())='Em Atendimento']
${ABA_FINALIZADOS}              xpath=//ni-pills//a[normalize-space(text())='Finalizados']
# Busca avançada
${BTN_BUSCA_AVANCADA_FILA}      xpath=//a[contains(.,'Busca avançada')]
# Cards de atendimento
${GRUPO_DATA}                   css=div.font-title-bold h3
${CARD_ATENDIMENTO}             css=div.po-container.no-padding
${HORARIO_CARD}                 css=h4.po-md-2
${NOME_PACIENTE_LINK}           css=div.reason-container-2 span.po-text-link
${EMPRESA_PACIENTE}             css=div.reason-container-2 h4.reason-text span:not(.po-text-link)
${TIPO_PERICIA_CARD}            css=div.reason-container h4.reason-text
${TIPO_ATENDIMENTO}             css=h4.options-attendance
# Badges / flags
${BADGE_JUNTA_MEDICA}           css=mihmo-attendance-flag-type-circle span
# Botões de ação dentro do card
${BTN_DEFINIR_PROFISSIONAIS}    css=po-button[ng-reflect-label='Definir Profissionais'] button
${BTN_DEFINIR_PROFISSIONAL}     css=po-button[ng-reflect-label='Definir profissional'] button
${BTN_MANDAR_PARA_FILA}         css=po-button[ng-reflect-label='Mandar para fila'] button
${BTN_ACOES_CARD}               css=span.po-icon-more.po-text-link
# Ações do popover (menu de contexto)
${ACAO_CRIAR_ENCAIXE}           xpath=//div[@class='action-card-list']//span[contains(text(),'Criar encaixe')]
${ACAO_NO_SHOW}                 xpath=//div[@class='action-card-list']//span[contains(text(),'No Show')]
${ACAO_CANCELAR}                xpath=//div[@class='action-card-list']//span[contains(text(),'Cancelar')]
${ACAO_DEFINIR_PROFISSIONAL}    xpath=//div[@class='action-card-list']//span[contains(text(),'Definir profissional')]
# Carregar mais
${BTN_CARREGAR_MAIS_FILA}       xpath=//span[@class='po-button-label'][text()='Carregar mais']/ancestor::button
# Modais
${MODAL_DEFINIR_JUNTA}          css=po-modal[ng-reflect-title='Definir profissionais da junta']
${MODAL_DEFINIR_PROFISSIONAL}   css=po-modal[ng-reflect-title='Definir profissional para aten']
${MODAL_ATEND_ANTERIORES}       css=po-modal[ng-reflect-title='Atendimentos prévios desta per']
${MODAL_ENCAIXE}                css=po-modal[ng-reflect-title='Encaixe de atendimento presenc']
${MODAL_CONFIRMACAO}            css=mihmo-confirmation-action-modal po-modal

# ─── Pastas de saída ─────────────────────
${PASTA_EVIDENCIAS}         relatorio/evidencias
${PASTA_OUTPUT}             relatorio/output
