// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get chatThinkingMessage => 'Pensando…';

  @override
  String get preparingSelectedPhotos => 'Preparando fotos…';

  @override
  String get selectedPhotosPreparationFailed =>
      'Não foi possível preparar algumas fotos. Tente novamente ou remova as fotos marcadas.';

  @override
  String get timesLabel => 'Vezes';

  @override
  String modelSetAsDefault(Object modelId) {
    return 'Definir $modelId como modelo padrão';
  }

  @override
  String get retry => 'Tentar novamente';

  @override
  String get unknownModel => 'Modelo desconhecido';

  @override
  String get notSet => 'Não definido';

  @override
  String get confirmClear => 'Confirmar limpeza';

  @override
  String get confirmClearTokenMessage =>
      'Limpar o usuário atual? Você precisará inserir o ID de usuário novamente.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get tokenCleared => 'Usuário limpo';

  @override
  String clearTokenFailed(Object error) {
    return 'Falha ao limpar usuário: $error';
  }

  @override
  String get selectDateRangeOptional =>
      'Selecionar intervalo de datas (opcional):';

  @override
  String get startDate => 'Data inicial';

  @override
  String get endDate => 'Data final';

  @override
  String get select => 'Selecionar';

  @override
  String get processLimitOptional => 'Limite de processamento (opcional)';

  @override
  String get leaveEmptyForAll => 'Deixe vazio para processar tudo';

  @override
  String get startProcessing => 'Iniciar processamento';

  @override
  String get userIdNotFound => 'ID de usuário não encontrado';

  @override
  String createTaskFailed(Object error) {
    return 'Falha ao criar tarefa: $error';
  }

  @override
  String get reprocessCards => 'Reprocessar cartões';

  @override
  String get reprocessCardsTaskCreated =>
      'Pedido de reprocessamento enfileirado no Super Agent';

  @override
  String get reprocessCardsDownstreamMode => 'Escopo';

  @override
  String get reprocessCardsCardOnly => 'Somente cartões';

  @override
  String get reprocessCardsCardOnlyDesc =>
      'Peça ao Super Agent para revisar e regenerar os cartões de timeline selecionados.';

  @override
  String get reprocessCardsRerunDownstream =>
      'Cartões e acompanhamentos relacionados';

  @override
  String get reprocessCardsRerunDownstreamDesc =>
      'Peça ao Super Agent para também considerar atualizações relacionadas de PKM e insights quando necessário.';

  @override
  String get reanalyzeMediaAssets => 'Reler anexos de mídia';

  @override
  String get reanalyzeMediaAssetsDesc =>
      'Peça ao Super Agent para inspecionar novamente as mídias anexadas ao regenerar cartões.';

  @override
  String get regenerateComments => 'Regenerar comentários';

  @override
  String get regenerateCommentsTaskCreated =>
      'Tarefa de regeneração de comentários criada, rodando em segundo plano';

  @override
  String get rebuildSearchIndex => 'Reconstruir índice de busca';

  @override
  String get rebuildSearchIndexSuccess =>
      'Índice de busca reconstruído com sucesso';

  @override
  String get rebuildSearchIndexFailed => 'Falha ao reconstruir índice de busca';

  @override
  String get clearData => 'Limpar dados';

  @override
  String get confirmClearDataMessage => 'Limpar dados?';

  @override
  String get confirmClearDataDeletesWorkspaceMessage =>
      'Todos os dados locais do workspace do usuário atual serão excluídos, incluindo cartões, mídia, arquivos de conhecimento, insights, memória, histórico de chat e estado do sistema.\n\nEsta ação não pode ser desfeita!';

  @override
  String get clearFailedAgentContexts =>
      'Limpar contexto de conversa com falha';

  @override
  String get confirmClearFailedAgentContextsMessage =>
      'Limpar o contexto de conversa salvo dos agentes Insight e Schedule? Isso é útil depois de trocar modelos quando mensagens antigas dos agentes deixam de ser compatíveis. Fatos, cartões, conhecimento, memórias e configurações de modelo não serão excluídos.';

  @override
  String failedAgentContextsCleared(Object count) {
    return '$count contexto(s) de conversa salvo(s) foram limpos';
  }

  @override
  String clearFailedAgentContextsFailed(Object error) {
    return 'Falha ao limpar contexto de conversa: $error';
  }

  @override
  String get cloneToTestUser => 'Clonar para usuário de teste';

  @override
  String get confirmCloneToTestUserMessage =>
      'Copiar o workspace atual para um novo usuário local de teste e alternar para ele. O estado de runtime dos agentes não será copiado. Seus dados atuais não serão modificados.';

  @override
  String get testUserIdLabel => 'ID do usuário de teste';

  @override
  String get testUserIdHelper => 'Use letras, números, hífen ou sublinhado.';

  @override
  String get testUserIdInvalid =>
      'Use apenas letras, números, hífen ou sublinhado.';

  @override
  String get overwriteExistingTestUser =>
      'Substituir usuário de teste existente com o mesmo ID';

  @override
  String testUserCloneSuccess(Object userId) {
    return 'Alternado para o usuário de teste $userId';
  }

  @override
  String testUserCloneFailed(Object error) {
    return 'Falha ao clonar usuário de teste: $error';
  }

  @override
  String get dataClearedSuccess => 'Dados limpos com sucesso';

  @override
  String clearDataFailed(Object error) {
    return 'Falha ao limpar dados: $error';
  }

  @override
  String get personalCenter => 'Central pessoal';

  @override
  String get personalSignature => 'Assinatura pessoal';

  @override
  String get personalSignaturePlaceholder =>
      'Toque para adicionar uma assinatura pessoal';

  @override
  String get personalSignatureHint => 'Escreva uma frase curta sobre você';

  @override
  String get viewLogs => 'Ver logs';

  @override
  String get systemAuthorization => 'Autorização do sistema';

  @override
  String get aiCharacterConfig => 'Configuração de personagem AI';

  @override
  String get modelConfig => 'Configuração de modelo';

  @override
  String get agentConfig => 'Configuração de agente';

  @override
  String get experimentalLab => 'Laboratório';

  @override
  String get experimentalLabDescription =>
      'Recursos experimentais que podem mudar ou ser movidos depois.';

  @override
  String get modelUsageStats => 'Estatísticas de uso de modelo';

  @override
  String get asyncTaskList => 'Lista de tarefas assíncronas';

  @override
  String get clearLocalToken => 'Limpar usuário';

  @override
  String get insightCardTemplates => 'Modelos de cartões de insight';

  @override
  String get timelineCardTemplates => 'Modelos de cartões de timeline';

  @override
  String get logViewer => 'Visualizador de logs';

  @override
  String get autoRefresh => 'Atualização automática';

  @override
  String get lineCount => 'Contagem de linhas: ';

  @override
  String get all => 'Todos';

  @override
  String get schedule => 'Agenda';

  @override
  String get appLockConfig => 'Configuração de bloqueio do app';

  @override
  String loadStatsFailed(Object error) {
    return 'Falha ao carregar estatísticas: $error';
  }

  @override
  String get overview => 'Visão geral';

  @override
  String get daily => 'Diário';

  @override
  String get modelStatsByAgent => 'Por agente';

  @override
  String get detail => 'Detalhe';

  @override
  String get date => 'Data';

  @override
  String get agent => 'Agente';

  @override
  String get noData => 'Sem dados';

  @override
  String get totalCalls => 'Chamadas totais';

  @override
  String get calls => 'Chamadas';

  @override
  String callsCount(Object count) {
    return '$count chamadas';
  }

  @override
  String get selectDateRange => 'Selecionar intervalo de datas';

  @override
  String get totalTokens => 'Total de tokens';

  @override
  String get cacheRate => 'Taxa de cache';

  @override
  String get promptTokens => 'Tokens de prompt';

  @override
  String get completionTokens => 'Tokens de completion';

  @override
  String get cachedTokens => 'Tokens em cache';

  @override
  String get thoughtTokens => 'Tokens de pensamento';

  @override
  String get prompt => 'Prompt';

  @override
  String get completion => 'Completion';

  @override
  String get cached => 'Cached';

  @override
  String get thought => 'Thought';

  @override
  String get model => 'Modelo';

  @override
  String get scene => 'Cena';

  @override
  String get sceneId => 'ID da cena';

  @override
  String get tokenUsage => 'Uso de tokens';

  @override
  String get handler => 'Handler';

  @override
  String get modelBreakdown => 'Distribuição por modelo';

  @override
  String get callDetails => 'Detalhes da chamada';

  @override
  String recordDetailsTitle(Object scene) {
    return 'Detalhes do registro: $scene';
  }

  @override
  String saveLlmConfigFailed(Object error) {
    return 'Falha ao salvar configuração LLM: $error';
  }

  @override
  String get webHtmlPreviewUnavailable =>
      'A prévia HTML não está disponível na web. Veja no celular.';

  @override
  String saveUserInfoFailed(Object error) {
    return 'Falha ao salvar informações do usuário: $error';
  }

  @override
  String get totalEstimatedCost => 'Custo estimado total';

  @override
  String get close => 'Fechar';

  @override
  String get totalTokenConsumption => 'Consumo total de tokens';

  @override
  String get dataLoadFailedRetry =>
      'Falha ao carregar dados, tente novamente mais tarde.';

  @override
  String get timelineLoadFailedRetry =>
      'Falha ao carregar timeline, tente novamente mais tarde.';

  @override
  String get newPerspective => 'Nova perspectiva';

  @override
  String get startPoint => 'Início';

  @override
  String get endPoint => 'Fim';

  @override
  String get originalInput => 'Entrada original';

  @override
  String get referenceContent => 'Conteúdo de referência';

  @override
  String referenceWithTitle(Object title) {
    return 'Referência: $title';
  }

  @override
  String get actionCenterTitle => 'Ações pendentes';

  @override
  String get noPendingActions => 'Nenhuma ação pendente';

  @override
  String get clarificationNeeded => 'C.O.L.O.R. quer confirmar';

  @override
  String get clarificationTextHint => 'Digite uma resposta curta';

  @override
  String get clarificationTextRequired =>
      'Adicione uma resposta curta primeiro';

  @override
  String get clarificationAnswered => 'Respondido';

  @override
  String clarificationAnswerPrefix(Object answer) {
    return 'Resposta: $answer';
  }

  @override
  String get answerSaved => 'Resposta salva';

  @override
  String get clarificationOtherAnswer => 'Entrada manual';

  @override
  String get clarificationNotSure => 'Não tenho certeza / prefiro não dizer';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get footprintMap => 'Mapa de pegadas';

  @override
  String get waypointPlaces => 'Locais de passagem';

  @override
  String get unknownPlace => 'Local desconhecido';

  @override
  String get selectFromAlbum => 'Selecionar do álbum';

  @override
  String get tellAiWhatHappened => 'Conte ao AI o que aconteceu...';

  @override
  String recordingWithDuration(Object duration) {
    return 'Gravando: $duration';
  }

  @override
  String get playing => 'Reproduzindo...';

  @override
  String get sendLabel => 'Enviar';

  @override
  String attachedImagesMessage(Object count) {
    return '$count imagem(ns) enviada(s)';
  }

  @override
  String get noTaskData => 'Sem dados da tarefa';

  @override
  String createdAtDate(Object date) {
    return 'Criado: $date';
  }

  @override
  String updatedAtDate(Object date) {
    return 'Atualizado: $date';
  }

  @override
  String durationLabel(Object duration) {
    return 'Duração: $duration';
  }

  @override
  String retryCount(Object count) {
    return 'Tentativa: $count';
  }

  @override
  String get loadDetailFailedRetry =>
      'Falha ao carregar detalhes, tente novamente mais tarde.';

  @override
  String get loadFailed => 'Falha ao carregar';

  @override
  String loadHistoryFailed(Object error) {
    return 'Falha ao carregar o histórico: $error';
  }

  @override
  String get reload => 'Recarregar';

  @override
  String get aiInsightDetail => 'Detalhe do insight';

  @override
  String relatedRecordsCount(Object count) {
    return 'Registros relacionados ($count)';
  }

  @override
  String get noRelatedRecords => 'Sem registros relacionados';

  @override
  String get useFingerprintToUnlock =>
      'Use a impressão digital para desbloquear';

  @override
  String get locked => 'Bloqueado';

  @override
  String get wrongPassword => 'Senha incorreta';

  @override
  String get enterPassword => 'Digite a senha';

  @override
  String get colorLocked => 'C.O.L.O.R. está bloqueado';

  @override
  String get calendarShortSun => 'Dom';

  @override
  String get calendarShortMon => 'Seg';

  @override
  String get calendarShortTue => 'Ter';

  @override
  String get calendarShortWed => 'Qua';

  @override
  String get calendarShortThu => 'Qui';

  @override
  String get calendarShortFri => 'Sex';

  @override
  String get calendarShortSat => 'Sáb';

  @override
  String noRecordsOnDate(Object date) {
    return 'Sem registros em $date';
  }

  @override
  String get footprintPath => 'Caminho de pegadas';

  @override
  String get lifeCompositionTable => 'Composição da vida';

  @override
  String get emotionReframe => 'Reenquadramento emocional';

  @override
  String get chronicleOfThings => 'Crônica das coisas';

  @override
  String get goalProgress => 'Progresso da meta';

  @override
  String get trendChart => 'Gráfico de tendência';

  @override
  String get comparisonChart => 'Gráfico de comparação';

  @override
  String get todayTimeFlow => 'Fluxo de tempo de hoje';

  @override
  String get aiInputHint => 'Seja memória ou presente, estou aqui...';

  @override
  String get refreshSuperAgentStateTooltip =>
      'Limpar contexto do C.O.L.O.R. Agent';

  @override
  String get refreshSuperAgentStateTitle =>
      'Limpar contexto histórico do C.O.L.O.R. Agent?';

  @override
  String get refreshSuperAgentStateMessage =>
      'O histórico visível do chat permanecerá, mas o contexto histórico de runtime do C.O.L.O.R. Agent será limpo e as respostas futuras começarão com um contexto novo. Memória persistente, arquivos da base de conhecimento, cartões e outros dados salvos não serão afetados. Use isto quando o C.O.L.O.R. Agent continuar se comportando de forma anormal. Continuar?';

  @override
  String get refreshSuperAgentStateActiveRunMessage =>
      'Aguarde a mensagem atual do C.O.L.O.R. Agent terminar antes de limpar o contexto.';

  @override
  String get refreshSuperAgentStateSuccess =>
      'Contexto do C.O.L.O.R. Agent limpo';

  @override
  String refreshSuperAgentStateFailed(Object error) {
    return 'Falha ao limpar contexto do C.O.L.O.R. Agent: $error';
  }

  @override
  String get nothingHere => 'Ainda não há nada aqui';

  @override
  String get nothingHereHint =>
      'Toque no botão abaixo para criar seu primeiro cartão';

  @override
  String get activityDetail => 'Detalhe da atividade';

  @override
  String get noAgentActivityYet => 'Ainda não há atividade de agente';

  @override
  String get processingEllipsis => 'Processando...';

  @override
  String get agentBackgroundTitle => 'C.O.L.O.R. Agent';

  @override
  String get agentBackgroundPausedTitle => 'C.O.L.O.R. Agent pausado';

  @override
  String get agentBackgroundNeedsAttentionTitle =>
      'C.O.L.O.R. Agent precisa de atenção';

  @override
  String get agentBackgroundStageIdle => 'Ocioso';

  @override
  String get agentBackgroundStageProcessing => 'Processando';

  @override
  String get agentBackgroundStageQueued => 'Na fila';

  @override
  String get agentBackgroundStageRetrying => 'Aguardando nova tentativa';

  @override
  String get agentBackgroundStagePaused => 'Pausado';

  @override
  String get agentBackgroundStageCompleted => 'Concluído';

  @override
  String get agentBackgroundStageNeedsAttention => 'Precisa de atenção';

  @override
  String get agentBackgroundStageAnalyzingMedia => 'Analisando mídia';

  @override
  String get agentBackgroundStageGeneratingCard => 'Gerando cartão';

  @override
  String get agentBackgroundStageUpdatingKnowledge =>
      'Atualizando conhecimento';

  @override
  String get agentBackgroundStagePreparingComment => 'Preparando comentário';

  @override
  String get agentBackgroundStageRoutingFollowUps => 'Roteando acompanhamentos';

  @override
  String agentBackgroundTaskSummary(
      Object running, Object pending, Object retrying) {
    return 'Executando $running, pendentes $pending, nova tentativa $retrying';
  }

  @override
  String agentBackgroundTaskDetail(Object count) {
    return 'Processando $count tarefa(s) na fila.';
  }

  @override
  String get agentBackgroundNoTasks => 'Nenhuma tarefa em segundo plano.';

  @override
  String get agentBackgroundStarting => 'O processamento está começando.';

  @override
  String get agentBackgroundCompletedDetail =>
      'Todas as tarefas em segundo plano terminaram.';

  @override
  String get agentBackgroundFailedDetail => 'O processamento parou com erro.';

  @override
  String get agentBackgroundPausedDetail =>
      'O processamento está pausado e continuará depois.';

  @override
  String get agentBackgroundQueuedDetail =>
      'Aguardando a próxima etapa de processamento.';

  @override
  String get agentBackgroundRetryingDetail =>
      'A etapa atual será tentada novamente automaticamente.';

  @override
  String get agentBackgroundAnalyzeMediaDetail =>
      'Lendo anexos e contexto local.';

  @override
  String get agentBackgroundGeneratingCardDetail =>
      'Transformando o registro em um cartão de timeline.';

  @override
  String get agentBackgroundUpdatingKnowledgeDetail =>
      'Atualizando conhecimento e memória locais.';

  @override
  String get agentBackgroundPreparingCommentDetail =>
      'Preparando um acompanhamento do assistente.';

  @override
  String get agentBackgroundRoutingFollowUpsDetail =>
      'Verificando ações de acompanhamento para este cartão.';

  @override
  String agentBackgroundPausedStatus(Object summary) {
    return 'Pausado - $summary';
  }

  @override
  String agentBackgroundNeedsAttentionStatus(Object summary) {
    return 'Precisa de atenção - $summary';
  }

  @override
  String get settings => 'Configurações';

  @override
  String get languageSettings => 'Idioma';

  @override
  String get languageSettingsDesc => 'Alterar o idioma de exibição do app';

  @override
  String get noPendingActionsToast => 'Nenhuma ação pendente';

  @override
  String get knowledgeNewDiscovery => 'Nova descoberta de conhecimento';

  @override
  String discoveredNewInsightsCount(Object count) {
    return '$count novo(s) insight(s) descoberto(s)';
  }

  @override
  String updatedExistingInsightsCount(Object count) {
    return '$count insight(s) existente(s) atualizado(s)';
  }

  @override
  String get sectionNewInsights => 'Novos insights';

  @override
  String get sectionUpdatedInsights => 'Insights atualizados';

  @override
  String get unnamedInsight => 'Insight sem nome';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get copy => 'Copiar';

  @override
  String get selectedLocation => 'Local selecionado';

  @override
  String get confirmLocationName => 'Confirmar nome do local';

  @override
  String get confirmLocationNameHint =>
      'Você pode editar o nome (as coordenadas ficam iguais)';

  @override
  String get nameLabel => 'Nome';

  @override
  String get inputPlaceNameHint => 'Digite o nome do local...';

  @override
  String currentCoordinates(Object lat, Object lng) {
    return 'Coordenadas: $lat, $lng';
  }

  @override
  String get confirmLocation => 'Confirmar local';

  @override
  String get welcomeToColor => 'Boas-vindas ao C.O.L.O.R.';

  @override
  String get createUserIdToStart => 'Crie seu perfil';

  @override
  String get userIdLabel => 'Seu nome / apelido';

  @override
  String get userIdHint => 'Digite seu nome ou apelido';

  @override
  String get pleaseEnterUserId => 'Digite seu nome';

  @override
  String get userIdMaxLength => 'O nome não deve exceder 50 caracteres';

  @override
  String get startUsing => 'Continuar';

  @override
  String get userIdTip => 'Isso será usado para personalizar sua experiência.';

  @override
  String get setupModelConfigTitle => 'Configurar um modelo AI';

  @override
  String get setupModelConfigSubtitle =>
      'C.O.L.O.R. precisa de um modelo AI de fronteira para organizar registros, analisar imagens e gerar insights. Escolha um método de conexão.';

  @override
  String get setupModelConfigComplete => 'Concluir e seguir';

  @override
  String get aiService => 'Serviço de modelos C.O.L.O.R.';

  @override
  String get aiModelHubTitle => 'Modelos e serviços AI';

  @override
  String get aiModelHubSubtitle =>
      'Escolha o serviço oficial do C.O.L.O.R. ou traga seu próprio provedor. O roteamento avançado de modelos fica disponível quando você precisar.';

  @override
  String get aiSetupCurrentStatusTitle => 'Configuração atual';

  @override
  String get aiSetupStatusNotConfiguredTitle => 'Serviço AI não configurado';

  @override
  String get aiSetupStatusNotConfiguredDescription =>
      'Escolha um método de conexão para ativar a organização AI de registros, mídia e insights.';

  @override
  String get aiSetupStatusColorTitle => 'Usando o serviço oficial C.O.L.O.R.';

  @override
  String get aiSetupStatusColorDescription =>
      'C.O.L.O.R. usará a conexão oficial e credenciais de API gerenciadas pela sua conta C.O.L.O.R..';

  @override
  String get aiSetupStatusCustomTitle =>
      'Usando configurações de provedor personalizado';

  @override
  String get aiSetupStatusCustomDescription =>
      'C.O.L.O.R. usará suas credenciais de provedor configuradas e seleções de papéis de modelo.';

  @override
  String get aiSetupChooseConnectionTitle => 'Escolha um método de conexão';

  @override
  String get aiSetupChooseConnectionDescription =>
      'Comece pelo caminho que combina com a forma como você quer que C.O.L.O.R. acesse modelos AI.';

  @override
  String get aiSetupOfficialRouteDescription =>
      'Entre no C.O.L.O.R. para usar o serviço oficial de IA.';

  @override
  String get aiSetupCustomRouteDescription =>
      'Adicione seu próprio provedor e sua chave de API.';

  @override
  String get aiSetupCustomPageTitle => 'Serviço AI personalizado';

  @override
  String get aiSetupCustomPageSubtitle =>
      'Configure credenciais do provedor primeiro, depois escolha o modelo que C.O.L.O.R. deve usar.';

  @override
  String get aiSetupProviderCredentialsTitle => 'Provedor e chaves API';

  @override
  String get aiSetupProviderCredentialsDescription =>
      'Adicione ou edite OpenAI, Anthropic, DeepSeek, Gemini, OpenRouter, Ollama ou outro provedor compatível.';

  @override
  String get modelRolesTitle => 'Escolha o modelo principal';

  @override
  String get modelRolesDescription =>
      'Super Agent usa um modelo para entradas de texto e imagem. Overrides avançados por agente ficam disponíveis abaixo.';

  @override
  String get textModelRoleTitle => 'Modelo principal';

  @override
  String get textModelRoleDescription =>
      'Usado pelo Super Agent para texto, imagens, cartões, conhecimento, insights, chat, comentários e memória.';

  @override
  String get modelConnectionsTitle => 'Provedores de modelo e chaves API';

  @override
  String get modelConnectionsDescription =>
      'Conecte o serviço oficial do C.O.L.O.R. ou adicione suas próprias credenciais de provedor.';

  @override
  String get relatedAiCapabilitiesTitle =>
      'Capacidades avançadas e relacionadas';

  @override
  String get relatedAiCapabilitiesDescription =>
      'Ajuste atribuições de agentes, provedor de localização e comportamento de speech transcription.';

  @override
  String get aiSetupServiceCapabilitiesTitle => 'Capacidades do serviço';

  @override
  String get aiSetupServiceCapabilitiesDescription =>
      'Escolha os provedores que C.O.L.O.R. usa para capacidades AI adjacentes, como speech e reverse geocoding.';

  @override
  String get aiSetupAdvancedCustomizationTitle =>
      'Roteamento avançado de modelos';

  @override
  String get aiSetupAdvancedCustomizationDescription =>
      'Para usuários avançados que querem que agentes individuais usem provedores ou configurações de modelo diferentes.';

  @override
  String get locationProviderSettings => 'Provedor de localização';

  @override
  String get speechProviderSettings => 'Transcrição de fala';

  @override
  String get advancedAgentModelAssignments =>
      'Atribuições de modelo por agente';

  @override
  String get openAdvancedAgentModelAssignments =>
      'Substituir agentes individuais';

  @override
  String get noConfiguredModelOptions =>
      'Adicione um provedor ou chave API antes de escolher papéis de modelo.';

  @override
  String get modelSlotUpdated => 'Papel do modelo atualizado';

  @override
  String get aiServiceColorRouteTitle => 'Conectar pelo C.O.L.O.R.';

  @override
  String get aiServiceLongDescription =>
      'C.O.L.O.R. usa um sistema multiagente para organizar registros de vida, notas de conhecimento e contexto social, descobrir insights mais profundos e oferecer companhia AI com memória persistente. Seus dados são armazenados como Markdown em texto puro, preservando liberdade e portabilidade dos dados.';

  @override
  String get aiServiceCustomApiRouteTitle => 'Tenho uma chave API';

  @override
  String get aiServiceCustomModelDescription =>
      'Escolha isto primeiro se você já tem uma chave API da OpenAI, Anthropic, DeepSeek, Gemini ou outro provedor.';

  @override
  String get enableAiService => 'Conectar com C.O.L.O.R.';

  @override
  String get aiServiceReadyToast => 'Organização AI ativada';

  @override
  String get aiServiceSettingsDescription =>
      'Se você não tem uma chave API, use uma conta C.O.L.O.R. para conectar a serviços de modelos populares.';

  @override
  String get advancedModelConfiguration => 'Configurar chave API';

  @override
  String get skipForNow => 'Pular por enquanto';

  @override
  String get clearAuth => 'Limpar autorização';

  @override
  String get authorizing => 'Autorizando...';

  @override
  String authFailed(Object error) {
    return 'Falha na autorização: $error';
  }

  @override
  String get authorized => 'Autorizado';

  @override
  String authorizedAs(Object email) {
    return 'Autorizado como $email';
  }

  @override
  String get authorizedSuccessfully => 'Autorizado com sucesso';

  @override
  String get reAuthorize => 'Reautorizar';

  @override
  String get authorizeWithOpenAi => 'Autorizar com OpenAI';

  @override
  String get authorizeWithGoogle => 'Autorizar com Google';

  @override
  String get config => 'Configuração';

  @override
  String get calendar => 'Calendário';

  @override
  String get reminders => 'Lembretes';

  @override
  String get writeToSystemFailed => 'Falha ao escrever no sistema';

  @override
  String permissionRequired(Object name) {
    return 'Permissão de $name necessária';
  }

  @override
  String permissionRationale(Object name) {
    return 'Permita que o app acesse $name em Configurações para que possamos criar isso para você.';
  }

  @override
  String get goToSettings => 'Ir para Configurações';

  @override
  String get unknownAction => 'Ação desconhecida';

  @override
  String get discoveredCalendarEvent => 'Evento de calendário encontrado';

  @override
  String get discoveredReminder => 'Lembrete encontrado';

  @override
  String get addToCalendar => 'Adicionar ao calendário';

  @override
  String get addToReminders => 'Adicionar aos lembretes';

  @override
  String get systemActionPendingExplanation =>
      'Ainda não foi adicionado. Toque abaixo para solicitar permissão e adicioná-lo ao dispositivo.';

  @override
  String addedToSuccess(Object target) {
    return 'Adicionado a $target com sucesso';
  }

  @override
  String get ignore => 'Ignorar';

  @override
  String get confirmDelete => 'Confirmar exclusão';

  @override
  String get confirmDeleteSessionMessage =>
      'Excluir esta conversa? Isso não pode ser desfeito.';

  @override
  String get delete => 'Excluir';

  @override
  String get deleteSuccess => 'Excluído com sucesso';

  @override
  String deleteFailed(Object error) {
    return 'Falha ao excluir: $error';
  }

  @override
  String daysAgo(Object count) {
    return '$count dias atrás';
  }

  @override
  String get chatHistory => 'Histórico de chat';

  @override
  String get enterFullScreenTooltip => 'Entrar em tela cheia';

  @override
  String get exitFullScreenTooltip => 'Sair da tela cheia';

  @override
  String get noConversations => 'Sem conversas';

  @override
  String loadSessionListFailed(Object error) {
    return 'Falha ao carregar lista de sessões: $error';
  }

  @override
  String yesterdayAt(Object time) {
    return 'Ontem $time';
  }

  @override
  String get newChat => 'Novo chat';

  @override
  String messageCount(Object count) {
    return '$count mensagens';
  }

  @override
  String get organize => 'Organizar';

  @override
  String get pkmCategoryProject => 'Project (projeto)';

  @override
  String get pkmCategoryProjectSubtitle => 'Curto prazo · Metas · Prazos';

  @override
  String get pkmCategoryArea => 'Area (área)';

  @override
  String get pkmCategoryAreaSubtitle =>
      'Longo prazo · Responsabilidade · Padrões';

  @override
  String get pkmCategoryResource => 'Resource (recurso)';

  @override
  String get pkmCategoryResourceSubtitle => 'Interesses · Inspiração · Reserva';

  @override
  String get pkmCategoryArchive => 'Archive (arquivo)';

  @override
  String get pkmCategoryArchiveSubtitle => 'Concluído · Dormente · Referência';

  @override
  String get recentChanges => 'Mudanças recentes';

  @override
  String get noRecentChangesInThreeDays => 'Sem mudanças nos últimos 3 dias';

  @override
  String get unpinned => 'Desafixado';

  @override
  String get pinnedStyle => 'Estilo fixado';

  @override
  String operationFailed(Object error) {
    return 'Operação falhou: $error';
  }

  @override
  String get refreshingInsightData =>
      'Atualizando dados de insight, isso pode levar um momento...';

  @override
  String refreshFailed(Object error) {
    return 'Falha ao atualizar: $error';
  }

  @override
  String get sortUpdated => 'Ordem de classificação atualizada';

  @override
  String sortSaveFailed(Object error) {
    return 'Falha ao salvar classificação: $error';
  }

  @override
  String get insightCardDeleted => 'Cartão de insight excluído';

  @override
  String deleteFailedShort(Object error) {
    return 'Falha ao excluir: $error';
  }

  @override
  String get knowledgeInsight => 'Insight de conhecimento';

  @override
  String get completeSort => 'Concluir classificação';

  @override
  String get noKnowledgeInsight => 'Sem insight de conhecimento';

  @override
  String insightProcessingBacklogMessage(Object count) {
    return '$count tarefas em segundo plano ainda estão processando.';
  }

  @override
  String get insightUnavailableMessage =>
      'Este insight ainda está sendo gerado ou foi atualizado. Atualize os insights e tente novamente depois.';

  @override
  String get artifactOpen => 'Abrir';

  @override
  String get updating => 'Atualizando...';

  @override
  String get update => 'Atualizar';

  @override
  String get enabled => 'Ativado';

  @override
  String get disabled => 'Desativado';

  @override
  String appLockCooldown(Object seconds) {
    return 'Muitas tentativas. Tente novamente em $seconds s';
  }

  @override
  String get appLockOn => 'Bloqueio do app ativado';

  @override
  String get appLockOff => 'Bloqueio do app desativado';

  @override
  String get enableAppLockFirst => 'Ative o bloqueio do app primeiro';

  @override
  String get enterFourDigitPassword => 'Digite uma senha de 4 dígitos';

  @override
  String get passwordSetAndLockOn => 'Senha definida e bloqueio do app ativado';

  @override
  String get appLockSettings => 'Configurações de bloqueio do app';

  @override
  String get enableAppLock => 'Ativar bloqueio do app';

  @override
  String get enableAppLockSubtitle => 'Senha necessária ao iniciar o app';

  @override
  String get enableBiometrics => 'Ativar biometria';

  @override
  String get biometricsSubtitle => 'Use Face ID ou Touch ID para desbloquear';

  @override
  String get changePassword => 'Alterar senha';

  @override
  String get setFourDigitPassword => 'Definir senha de 4 dígitos';

  @override
  String get reenterPasswordToConfirm =>
      'Digite a senha novamente para confirmar';

  @override
  String get passwordMismatch => 'As senhas não coincidem. Tente novamente.';

  @override
  String confirmDeleteCharacter(Object name) {
    return 'Excluir personagem \"$name\"? Isso não pode ser desfeito.';
  }

  @override
  String get configureAiCharacter => 'Configurar personagem AI';

  @override
  String get addCharacter => 'Adicionar personagem';

  @override
  String get addCharacterSubtitle =>
      'Escolha personagens AI para entrar no seu time de insights. Eles analisarão seus dados de vida por diferentes ângulos.';

  @override
  String get noCharacters => 'Sem personagens';

  @override
  String loadCharacterFailed(Object error) {
    return 'Falha ao carregar personagens: $error';
  }

  @override
  String get noTags => 'Sem tags';

  @override
  String get createSuccess => 'Criado com sucesso';

  @override
  String get updateSuccess => 'Atualizado com sucesso';

  @override
  String saveFailed(Object error) {
    return 'Falha ao salvar: $error';
  }

  @override
  String get newCharacter => 'Novo personagem';

  @override
  String get editCharacter => 'Editar personagem';

  @override
  String get save => 'Salvar';

  @override
  String get characterName => 'Nome do personagem';

  @override
  String get characterNameHint => 'Dê um nome ao seu personagem';

  @override
  String get pleaseEnterCharacterName => 'Insira o nome do personagem';

  @override
  String get tagsLabel => 'Tags / etiquetas';

  @override
  String get tagsHint =>
      'ex.: wisdom, recognition, macro\nSepare várias tags com vírgulas';

  @override
  String get characterPersonaLabel => 'Persona do personagem';

  @override
  String get characterPersonaHint =>
      'Inclua persona, guia de estilo, diálogo exemplo, filtros de conhecimento etc.\nUse ## para títulos de seção.';

  @override
  String get pleaseEnterCharacterPersona => 'Insira a persona do personagem';

  @override
  String permissionRequestError(Object error) {
    return 'Erro ao solicitar permissão: $error';
  }

  @override
  String get permissionRequiredTitle => 'Permissão necessária';

  @override
  String get permissionPermanentlyDeniedMessage =>
      'Você negou esta permissão permanentemente ou o sistema a exige. Ative-a nas configurações do sistema.';

  @override
  String get getting => 'Obtendo...';

  @override
  String get unauthorized => 'Não autorizado';

  @override
  String get authorizedGoToSettings =>
      'Autorizado. Vá às configurações do sistema para alterar.';

  @override
  String get location => 'Localização';

  @override
  String get locationPermissionReason =>
      'Para registrar lugares e recursos relacionados à localização';

  @override
  String get photos => 'Fotos';

  @override
  String get photosPermissionReason =>
      'Para selecionar fotos, salvar imagens geradas etc.';

  @override
  String get camera => 'Câmera';

  @override
  String get cameraPermissionReason => 'Para tirar fotos e vídeos';

  @override
  String get microphone => 'Microfone';

  @override
  String get microphonePermissionReason =>
      'Para reconhecimento de voz, gravação etc.';

  @override
  String get calendarPermissionReason =>
      'Para registrar agenda e ler eventos do calendário';

  @override
  String get remindersPermissionReason => 'Para registrar e ler seus lembretes';

  @override
  String get fitnessAndMotion => 'Fitness e movimento';

  @override
  String get fitnessPermissionReason =>
      'Para registrar dados de saúde e movimento';

  @override
  String get notification => 'Notificação';

  @override
  String get notificationPermissionReason =>
      'Para enviar agenda e lembretes importantes';

  @override
  String get colorAgentNotificationPermissionTitle =>
      'Manter o C.O.L.O.R. Agent em segundo plano';

  @override
  String get colorAgentNotificationPermissionMessage =>
      'O C.O.L.O.R. Agent roda localmente no seu dispositivo. Com notificações, o C.O.L.O.R. pode mostrar o progresso e continuar processando depois que você sai do app ou desliga a tela. Se as notificações estiverem desativadas, mantenha o C.O.L.O.R. aberto em primeiro plano até a tarefa terminar.';

  @override
  String get loadDetailFailedRetryShort =>
      'Falha ao carregar detalhes, tente novamente mais tarde.';

  @override
  String get total => 'Total geral';

  @override
  String get estimatedCost => 'Custo estimado';

  @override
  String get byAgent => 'Por agente';

  @override
  String get timeUpdated => 'Hora atualizada';

  @override
  String updateFailed(Object error) {
    return 'Falha ao atualizar: $error';
  }

  @override
  String get locationUpdated => 'Localização atualizada';

  @override
  String get confirmDeleteCardMessage =>
      'Excluir este cartão? Isso não pode ser desfeito.';

  @override
  String get cardDetailNotFound => 'Detalhe do cartão não encontrado';

  @override
  String get saySomething => 'Diga algo...';

  @override
  String get relatedMemories => 'Memórias relacionadas';

  @override
  String get viewMore => 'Ver mais';

  @override
  String get relatedRecords => 'Registros relacionados';

  @override
  String get reply => 'Responder';

  @override
  String get replySent => 'Resposta enviada';

  @override
  String get insightTemplateGalleryTitle => 'Modelos de cartões de insight';

  @override
  String get timelineTemplateGalleryTitle => 'Modelos de cartões de timeline';

  @override
  String get categoryTextual => 'Categoria textual';

  @override
  String get timelineFilterAll => 'TODOS';

  @override
  String get insights => 'Insights gerados';

  @override
  String get memoryTitle => 'Memória';

  @override
  String get longTermProfile => 'Perfil de longo prazo';

  @override
  String get recentBuffer => 'Buffer recente';

  @override
  String errorLoadingMemory(Object error) {
    return 'Erro ao carregar memória: $error';
  }

  @override
  String get agentConfiguration => 'Configuração de agente';

  @override
  String get resetToDefaults => 'Restaurar padrões';

  @override
  String get resetAllAgentConfigurationsTitle =>
      'Restaurar todas as configurações de agentes';

  @override
  String get resetAllAgentConfigurationsMessage =>
      'Tem certeza de que deseja restaurar todas as configurações de agentes para os valores padrão? Esta ação não pode ser desfeita.';

  @override
  String get resetButton => 'Restaurar';

  @override
  String loadDataFailed(Object error) {
    return 'Falha ao carregar dados: $error';
  }

  @override
  String saveConfigFailed(Object error) {
    return 'Falha ao salvar configuração: $error';
  }

  @override
  String get selectLlmClient => 'Selecione o LLM Client:';

  @override
  String get agentConfigurationsReset => 'Configurações de agentes restauradas';

  @override
  String resetFailed(Object error) {
    return 'Falha ao restaurar: $error';
  }

  @override
  String get modelConfiguration => 'Configuração de modelo';

  @override
  String get resetAllConfigurationsTitle => 'Restaurar todas as configurações';

  @override
  String get resetAllModelConfigurationsMessage =>
      'Tem certeza de que deseja restaurar todas as configurações de modelo para os valores padrão? Esta ação não pode ser desfeita.';

  @override
  String get modelConfigurationsReset => 'Configurações de modelo restauradas';

  @override
  String get cannotDeleteDefaultConfiguration =>
      'Não é possível excluir a configuração padrão';

  @override
  String get cannotDeleteConfigurationTitle =>
      'Não é possível excluir configuração';

  @override
  String configUsedByAgentsMessage(Object agentList) {
    return 'Esta configuração está sendo usada pelos seguintes agentes:\n\n$agentList\n\nReatribua esses agentes antes de excluir.';
  }

  @override
  String get ok => 'OK';

  @override
  String get deleteConfigurationTitle => 'Excluir configuração';

  @override
  String confirmDeleteConfigMessage(Object key) {
    return 'Tem certeza de que deseja excluir \"$key\"?';
  }

  @override
  String get defaultLabel => 'Padrão';

  @override
  String get setAsDefault => 'Definir como padrão';

  @override
  String get invalidJsonInExtraField => 'JSON inválido no campo Extra';

  @override
  String get keyAlreadyExists => 'A chave já existe';

  @override
  String get resetConfigurationTitle => 'Restaurar configuração';

  @override
  String get resetConfigurationMessage =>
      'Restaurar esta configuração para os valores padrão iniciais? As mudanças atuais serão perdidas.';

  @override
  String get configurationResetPressSave =>
      'Configuração restaurada. Pressione Salvar para aplicar.';

  @override
  String get addConfiguration => 'Adicionar configuração';

  @override
  String get editConfiguration => 'Editar configuração';

  @override
  String get duplicateConfiguration => 'Duplicar configuração';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get keyIdLabel => 'ID da configuração';

  @override
  String get keyIdHelper =>
      'Nomeie esta configuração, como deepseek ou work-gpt.';

  @override
  String get required => 'Obrigatório';

  @override
  String get clientLabel => 'Provedor de modelo';

  @override
  String get providerGroupOpenAi => 'OpenAI';

  @override
  String get providerGroupAnthropic => 'Anthropic';

  @override
  String get providerGroupGoogle => 'Google';

  @override
  String get providerGroupOthers => 'Populares';

  @override
  String get providerOpenAiApiKey => 'API Key';

  @override
  String get providerOpenAiResponses => 'API Key (modo Responses)';

  @override
  String get providerChatGptOauth => 'Conta ChatGPT Pro/Plus';

  @override
  String get providerClaudeApiKey => 'API Key';

  @override
  String get providerBedrockSecret => 'Bedrock Secret key';

  @override
  String get providerGemini => 'Gemini';

  @override
  String get providerGeminiOauth => 'Gemini via Google OAuth';

  @override
  String get providerKimi => 'Kimi da Moonshot';

  @override
  String get providerQwen => 'Provedor Aliyun';

  @override
  String get providerSeed => 'Provedor Volcengine';

  @override
  String get providerZhipu => 'Provedor Zhipu GLM';

  @override
  String get providerDeepSeek => 'DeepSeek';

  @override
  String get providerMinimax => 'MiniMax';

  @override
  String get providerOpenRouter => 'OpenRouter';

  @override
  String get providerOllama => 'Ollama local';

  @override
  String get providerMimo => 'Provedor Xiaomi MIMO';

  @override
  String get providerColor => 'Serviço proxy C.O.L.O.R.';

  @override
  String get providerCustom => 'Custom Model API';

  @override
  String get providerGroupCustom => 'Custom';

  @override
  String get customProviderBaseUrlHelper =>
      'OpenAI-compatible API endpoint, e.g. https://api.example.com/v1';

  @override
  String get customProviderBaseUrlInvalid => 'Enter a valid http(s) URL';

  @override
  String get colorSignIn => 'Entrar';

  @override
  String get colorCreateAccount => 'Criar conta';

  @override
  String get colorUsername => 'Nome de usuário';

  @override
  String get colorPassword => 'Senha';

  @override
  String get colorCreateAccountLink => 'Criar conta';

  @override
  String get colorSignInLink => 'Entrar em vez disso';

  @override
  String get colorTopUp =>
      'Adicione créditos para começar a usar C.O.L.O.R. AI';

  @override
  String get colorTopUpSuccess => 'Crédito adicionado com sucesso!';

  @override
  String get colorFillAllFields => 'Preencha todos os campos';

  @override
  String get colorUsernameTooShort =>
      'O nome de usuário deve ter pelo menos 6 caracteres';

  @override
  String get colorAuthFailed => 'Falha de autenticação';

  @override
  String get colorPaymentFailed => 'Falha ao criar pagamento';

  @override
  String get colorLogout => 'Sair';

  @override
  String get colorTopUpButton => 'Adicionar créditos';

  @override
  String get colorTopUpChooseAmount => 'Escolha um valor';

  @override
  String colorTopUpEstimatedRecords(Object range) {
    return 'Cerca de $range registros';
  }

  @override
  String get colorTopUpPlanStarter => 'Plano Starter';

  @override
  String get colorTopUpPlanEveryday => 'Plano Everyday';

  @override
  String get colorTopUpPlanHighVolume => 'Plano High volume';

  @override
  String get colorTopUpPlanCustom => 'Créditos personalizados';

  @override
  String get colorTopUpPlanStarterSubtitle => 'Bom para testar C.O.L.O.R. AI';

  @override
  String get colorTopUpPlanEverydaySubtitle => 'Bom para organização regular';

  @override
  String get colorTopUpPlanHighVolumeSubtitle => 'Bom para lotes maiores';

  @override
  String get colorTopUpPlanCustomSubtitle => 'Digite USD 1-10.000';

  @override
  String get colorTopUpCustomEstimate => 'Estimativa baseada no valor inserido';

  @override
  String get colorCustomAmount => 'Valor personalizado';

  @override
  String get colorViewHistory => 'Ver histórico de uso';

  @override
  String colorBalanceLabel(Object amount) {
    return 'Saldo: $amount';
  }

  @override
  String get colorConfirmPassword => 'Confirmar senha';

  @override
  String get colorPasswordMismatch => 'As senhas não coincidem';

  @override
  String colorPayAmount(Object amount) {
    return 'Adicionar $amount';
  }

  @override
  String get modelIdLabel => 'Modelo';

  @override
  String get modelIdHelper => 'ex.: gemini-3.1-pro-preview, gpt-4o';

  @override
  String get fetchingModels => 'Buscando modelos...';

  @override
  String get fetchModelsButton => 'Buscar modelos';

  @override
  String get enterApiKeyFirst =>
      'Digite a API Key primeiro para buscar modelos';

  @override
  String get apiKeyLabel => 'API Key';

  @override
  String get baseUrlLabel => 'Endpoint API';

  @override
  String get advancedSettings => 'Configurações avançadas';

  @override
  String get testConnectionSuccess => 'Conexão bem-sucedida';

  @override
  String get testConnectionFailed => 'Conexão falhou';

  @override
  String get testTypeText => 'Texto';

  @override
  String get testTypeVision => 'Visão';

  @override
  String get testButton => 'Testar';

  @override
  String get testing => 'Testando...';

  @override
  String get proxyUrlOptional => 'Proxy URL (opcional)';

  @override
  String get proxyUrlHelper => 'ex.: http://127.0.0.1:7890';

  @override
  String get temperatureLabel => 'Valor de Temperature';

  @override
  String get topPLabel => 'Valor de Top P';

  @override
  String get maxTokensLabel => 'Máx. tokens';

  @override
  String get extraParamsJson => 'Parâmetros extras (JSON)';

  @override
  String get invalidJson => 'JSON inválido';

  @override
  String get warning => 'Configuração incompleta';

  @override
  String get invalidConfigurationWarning =>
      'A configuração ainda não está completa (por exemplo, falta API Key ou Model ID). Você ainda pode salvar e configurar depois. Continuar?';

  @override
  String invalidModelConfigDetailed(Object agentId, Object configKey) {
    return 'AI Agent \"$agentId\" precisa de uma configuração de modelo válida (key: \"$configKey\") para operar. Verifique as configurações de modelo.';
  }

  @override
  String get invalidModelConfigPlain =>
      'Você pode continuar registrando sem IA. Ative a IA quando quiser que ela organize e resuma o que você salva.';

  @override
  String get keepRecording => 'Continuar registrando';

  @override
  String get turnOnAi => 'Ativar IA';

  @override
  String get discardChangesTitle => 'Sair desta página?';

  @override
  String get discardChangesMessage =>
      'Se você fez alterações, salve antes de sair.';

  @override
  String get discardButton => 'Descartar';

  @override
  String get chooseLanguage => 'Escolher idioma';

  @override
  String get chooseAvatar => 'Escolher avatar';

  @override
  String get configureNow => 'Configurar agora';

  @override
  String get modelNotConfiguredBanner =>
      'Modelo AI ainda não configurado. Configure para liberar todos os recursos.';

  @override
  String get modelNotConfiguredSubmitHint =>
      'Configure um modelo AI antes de publicar';

  @override
  String get processingStatus => 'Processando';

  @override
  String get waitingForNetworkStatus => 'Aguardando rede';

  @override
  String get failedStatus => 'Falhou';

  @override
  String get failureReason => 'Motivo da falha';

  @override
  String get unknownError => 'Ocorreu um erro desconhecido';

  @override
  String get enableFitness => 'Ativar Fitness';

  @override
  String get fitnessBannerMessage =>
      'Permita acesso ao fitness para acompanhar dados de saúde e atividade.';

  @override
  String get fitnessDismissTitle => 'Pular acesso ao Fitness?';

  @override
  String get fitnessDismissMessage =>
      'Sem permissão de fitness, o app não poderá coletar automaticamente seus dados de saúde para insights e auto-registro.';

  @override
  String get skipAnyway => 'Pular mesmo assim';

  @override
  String get proModelHint =>
      'Este modelo exige uma assinatura ChatGPT Pro/Plus.';

  @override
  String get searchKnowledgeBase => 'Buscar na base de conhecimento...';

  @override
  String get searchKnowledgeHint =>
      'Digite uma palavra-chave para buscar nomes de arquivos ou conteúdo';

  @override
  String noSearchResults(Object query) {
    return 'Nenhum resultado encontrado para \"$query\"';
  }

  @override
  String get onlyMarkdownPreview => 'Somente prévia Markdown é suportada';

  @override
  String get backupAndRestore => 'Backup e restauração';

  @override
  String get createBackup => 'Criar backup';

  @override
  String get restoreBackup => 'Restaurar backup';

  @override
  String get backupDescription =>
      'Empacote todos os seus dados (cartões, base de conhecimento, insights, configurações) em um arquivo .color. Salve no iCloud Drive, Google Drive ou qualquer local pelo share sheet.';

  @override
  String get restoreDescription =>
      'Selecione um arquivo de backup .color para restaurar todos os dados. Isso substituirá os dados atuais.';

  @override
  String get selectBackupFile => 'Selecionar arquivo de backup';

  @override
  String get estimatedSize => 'Tamanho estimado';

  @override
  String get backupComplete => 'Backup criado';

  @override
  String backupFailed(Object error) {
    return 'Backup falhou: $error';
  }

  @override
  String get confirmRestore => 'Confirmar restauração';

  @override
  String get confirmRestoreMessage =>
      'A restauração substituirá todos os dados atuais, incluindo cartões, base de conhecimento, insights e configurações. Isso não pode ser desfeito. Continuar?';

  @override
  String get restoreComplete => 'Restauração concluída';

  @override
  String get restoreAppliedHint => 'Dados restaurados e recarregados.';

  @override
  String get restoreRestartHint =>
      'Os dados foram restaurados. Reinicie o app para que todas as mudanças tenham efeito.';

  @override
  String restoreFailed(Object error) {
    return 'Restauração falhou: $error';
  }

  @override
  String get invalidBackupFile =>
      'Arquivo de backup inválido. Selecione um arquivo .color.';

  @override
  String get automaticBackup => 'Backup automático';

  @override
  String get autoBackupDescription =>
      'Quando ativado, C.O.L.O.R. cria no máximo um snapshot local por dia depois da inicialização ou ao voltar ao foreground.';

  @override
  String get backupSensitiveSettingsHint =>
      'Chaves de API, tokens de login e bloqueio do app não são incluídos por padrão.';

  @override
  String get backupIncludeAiConfigTitle =>
      'Incluir configuração de IA nos backups';

  @override
  String get backupIncludeAiConfigSubtitle =>
      'Quando ativado, configurações de modelos e chaves de API são gravadas em texto simples no backup e restauradas com ele. Guarde os backups em um lugar confiável.';

  @override
  String get backupLocation => 'Local';

  @override
  String get backupLocationDetails => 'Detalhes do local';

  @override
  String get backupLocationSummary => 'Mostrado no app';

  @override
  String get backupLocationFullPath => 'Caminho completo';

  @override
  String get backupLocationUri => 'URI de acesso à pasta';

  @override
  String get copyBackupLocationPath => 'Copiar caminho';

  @override
  String get backupLocationCopied => 'Local do backup copiado';

  @override
  String androidBackupLocationSelected(Object folderName) {
    return 'Pasta selecionada: $folderName';
  }

  @override
  String get iosICloudBackupLocation => 'iCloud Drive > C.O.L.O.R. > Backups';

  @override
  String get iosAppDocumentsBackupLocation =>
      'Files > On My iPhone > C.O.L.O.R. > Backups folder';

  @override
  String get autoBackupStatus => 'Status do backup';

  @override
  String get noAutoBackupYet => 'Ainda não há backup automático';

  @override
  String lastBackupAt(Object time) {
    return 'Último backup: $time';
  }

  @override
  String get autoBackupRetention => 'Retenção';

  @override
  String autoBackupRetentionDays(Object days) {
    return '$days dias';
  }

  @override
  String get autoBackupRetentionForever => 'Manter para sempre';

  @override
  String get autoBackupMaxSize => 'Limite de armazenamento';

  @override
  String autoBackupRetentionLimitHint(Object size) {
    return 'A limpeza automática mantém snapshots automáticos abaixo de $size. Snapshots de segurança e exports manuais são mantidos separadamente.';
  }

  @override
  String get createSnapshotNow => 'Fazer backup agora';

  @override
  String get backupLocationMenu => 'Alterar local';

  @override
  String get defaultBackupLocation => 'Pasta padrão de backup';

  @override
  String get defaultBackupLocationAndroidDesc =>
      'Use a pasta de arquivos externos específica do C.O.L.O.R.. Não é necessária permissão de armazenamento.';

  @override
  String get chooseBackupLocation => 'Escolher pasta de backup';

  @override
  String get chooseBackupLocationAndroidDesc =>
      'Escolha uma pasta pelo seletor do Android e conceda acesso persistente ao C.O.L.O.R..';

  @override
  String get storedBackups => 'Backups armazenados';

  @override
  String get noStoredBackups =>
      'Backups automáticos aparecerão aqui depois do primeiro snapshot.';

  @override
  String get backupTypeAutoSnapshot => 'Snapshot automático';

  @override
  String get backupTypeSafetySnapshot => 'Snapshot de segurança';

  @override
  String get backupTypeManualBackup => 'Backup manual';

  @override
  String get refresh => 'Atualizar';

  @override
  String get restoreThisBackup => 'Restaurar este backup';

  @override
  String get deleteThisBackup => 'Excluir este backup';

  @override
  String get confirmDeleteBackup => 'Excluir backup?';

  @override
  String confirmDeleteBackupMessage(Object fileName) {
    return 'Excluir $fileName? Isso remove o arquivo de backup armazenado e não pode ser desfeito.';
  }

  @override
  String backupDeleted(Object fileName) {
    return 'Backup excluído: $fileName';
  }

  @override
  String backupDeleteFailed(Object error) {
    return 'Não foi possível excluir backup: $error';
  }

  @override
  String get creatingSafetySnapshot => 'Criando snapshot de segurança...';

  @override
  String autoBackupCreated(Object fileName) {
    return 'Snapshot criado: $fileName';
  }

  @override
  String backupLocationFailed(Object error) {
    return 'Não foi possível atualizar local do backup: $error';
  }

  @override
  String get backupImportCreatedAt => 'Criado';

  @override
  String get backupImportSourceVersion => 'Versão de origem';

  @override
  String get backupImportFlavor => 'Build';

  @override
  String get backupLegacyFormat => 'Backup legado (sem manifest)';

  @override
  String get restoreInProgress => 'Restaurando backup...';

  @override
  String get dataStorage => 'Armazenamento de dados';

  @override
  String get dataStorageDescriptionAndroid =>
      'Escolha uma pasta personalizada para armazenar seu workspace. Os dados permanecem quando você reinstala o app.';

  @override
  String get dataStorageDescriptionIOS =>
      'Ative o iCloud para sincronizar seu workspace entre dispositivos e manter os dados após reinstalar o app.';

  @override
  String get storageLocationApp => 'Armazenamento do app';

  @override
  String get storageLocationAppDesc =>
      'Os dados são armazenados dentro do app e serão removidos ao desinstalar.';

  @override
  String get storageLocationCustom =>
      'Armazenamento do dispositivo (pasta personalizada)';

  @override
  String get storageLocationCustomDesc =>
      'Armazene dados em uma pasta escolhida por você. Os dados persistem após reinstalação se a pasta permanecer.';

  @override
  String get storageLocationICloud => 'Armazenar no iCloud';

  @override
  String get storageLocationICloudDesc =>
      'Sincronize seu workspace entre dispositivos Apple. Os dados permanecem após reinstalar.';

  @override
  String storageLocationCurrent(Object location) {
    return 'Atual: $location';
  }

  @override
  String get icloudRequiresCapability =>
      'Entre no iCloud e ative o iCloud Drive para usar armazenamento iCloud.';

  @override
  String get loadingFromICloud => 'Restaurando dados do iCloud…';

  @override
  String get switchingToICloud => 'Alternando para armazenamento iCloud…';

  @override
  String get switchingStorage => 'Alternando armazenamento…';

  @override
  String get customFolderAccessDenied =>
      'Não é possível ler ou escrever nesta pasta. Conceda permissão de armazenamento ou escolha outro local.';

  @override
  String get configured => 'Configurado';

  @override
  String get apiKeyNotSet => 'API Key não definida — toque para configurar';

  @override
  String get bottomNavTimeline => 'Aba Timeline';

  @override
  String get bottomNavLibrary => 'Biblioteca';

  @override
  String get aiGeneratedLabel => 'Gerado por AI';

  @override
  String sourceTraceWithCount(Object count) {
    return 'RASTRO DE FONTE ($count)';
  }

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountDesc =>
      'Excluir permanentemente todos os dados locais e redefinir o app.';

  @override
  String get deleteAccountConfirmTitle => 'Excluir conta?';

  @override
  String get deleteAccountConfirmMessage =>
      'Isso excluirá permanentemente todos os seus dados, incluindo cartões de timeline, base de conhecimento, gravações e configurações. Esta ação não pode ser desfeita.';

  @override
  String deleteAccountTypeName(Object name) {
    return 'Digite \"$name\" para confirmar';
  }

  @override
  String get deleteAccountTypeHint =>
      'Digite seu nome de usuário para confirmar';

  @override
  String get llmConsentTitle => 'Consentimento de compartilhamento de dados';

  @override
  String llmConsentMessage(Object provider) {
    return 'Para ativar recursos AI, C.O.L.O.R. precisa enviar seus dados para $provider para processamento. Isso inclui:\n\n• Texto que você digita (notas, transcrições de voz)\n• Metadados de fotos e texto extraído (OCR)\n• Resumos de saúde e fitness\n• Conteúdo de cartões de timeline\n\nSeus dados são enviados diretamente do seu dispositivo para $provider. C.O.L.O.R. não armazena nem retransmite seus dados por qualquer outro servidor.\n\nRevise a política de privacidade de $provider para saber como eles lidam com seus dados.\n\nVocê concorda em enviar seus dados para $provider para processamento AI?';
  }

  @override
  String get llmConsentAgree => 'Concordo';

  @override
  String get llmConsentDecline => 'Recusar';

  @override
  String get customAgents => 'Agentes personalizados';

  @override
  String get noCustomAgents => 'Nenhum agente personalizado configurado.';

  @override
  String get deleteAgent => 'Excluir agente';

  @override
  String deleteAgentConfirm(Object name) {
    return 'Excluir agente personalizado \"$name\"?';
  }

  @override
  String get deleted => 'Excluído';

  @override
  String get saved => 'Salvo';

  @override
  String get newAgent => 'Novo agente';

  @override
  String get editAgent => 'Editar agente';

  @override
  String get agentName => 'Nome do agente';

  @override
  String get agentNameHint => 'my-custom-agent';

  @override
  String get agentNameRequired => 'Obrigatório';

  @override
  String get agentNameInvalid => 'Somente letras, dígitos e hifens';

  @override
  String get agentNameExists => 'Nome já existe';

  @override
  String get hostAgentType => 'Tipo de agente host';

  @override
  String get skillDirectory => 'Diretório de skill';

  @override
  String get skillDirInvalid =>
      'Deve ser um caminho relativo (sem / inicial ou ..)';

  @override
  String get workingDirectory => 'Diretório de trabalho (opcional)';

  @override
  String get workingDirectoryHint => 'Deixe vazio para o padrão do workspace';

  @override
  String get llmConfig => 'Configuração LLM';

  @override
  String get eventType => 'Tipo de evento';

  @override
  String get executionMode => 'Modo de execução';

  @override
  String get executionModeAsync => 'Assíncrono';

  @override
  String get executionModeSync => 'Síncrono';

  @override
  String get dependsOn => 'Depende de';

  @override
  String get dependsOnHint => 'Selecione dependências';

  @override
  String get priority => 'Prioridade';

  @override
  String get maxRetries => 'Máx. tentativas';

  @override
  String get systemPromptLabel => 'System Prompt (opcional)';

  @override
  String get systemPromptHint =>
      'Instruções adicionais anexadas ao prompt do agente host';

  @override
  String get eventSerializer => 'Serializador de evento';

  @override
  String get eventSerializerDefault => 'Padrão (XML)';

  @override
  String get enabledLabel => 'Ativado';

  @override
  String get skillsManagement => 'Gerenciamento de skills';

  @override
  String get skillsManagementEmpty => 'Ainda não há skills';

  @override
  String get downloadSkill => 'Baixar skill';

  @override
  String get downloadFile => 'Baixar arquivo';

  @override
  String get downloading => 'Baixando...';

  @override
  String get downloadSuccess => 'Skill baixada com sucesso';

  @override
  String downloadFailed(Object error) {
    return 'Download falhou: $error';
  }

  @override
  String get deleteConfirm => 'Confirmar exclusão';

  @override
  String deleteConfirmMessage(String name) {
    return 'Tem certeza de que deseja excluir \"$name\"?';
  }

  @override
  String get invalidUrl => 'Digite uma URL válida';

  @override
  String get urlHint => 'https://example.com/skill.zip';

  @override
  String get newFolder => 'Nova pasta';

  @override
  String get newFile => 'Novo arquivo';

  @override
  String get folderName => 'Nome da pasta';

  @override
  String get fileName => 'Nome do arquivo';

  @override
  String get nameRequired => 'Nome é obrigatório';

  @override
  String get nameInvalid => 'Nome não pode conter / ou ..';

  @override
  String createFailed(Object error) {
    return 'Criação falhou: $error';
  }

  @override
  String get fileContent => 'Conteúdo do arquivo';

  @override
  String get saveSuccess => 'Salvo com sucesso';

  @override
  String downloadToCurrentDir(String dir) {
    return 'O zip será extraído para o diretório atual: $dir';
  }

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyPolicyDesc => 'Como C.O.L.O.R. lida com seus dados';

  @override
  String get llmAuthError =>
      'Falha na autenticação API. Verifique sua configuração LLM em Configurações.';

  @override
  String get llmBadRequestError =>
      'A solicitação foi rejeitada pelo provedor LLM. O formato da entrada pode não ser suportado pelo modelo atual.';

  @override
  String get llmRateLimitError =>
      'Limite de taxa da API excedido. Tente novamente mais tarde.';

  @override
  String get llmServerError =>
      'Serviço LLM temporariamente indisponível. Tente novamente mais tarde.';

  @override
  String get llmNetworkError =>
      'Falha na conexão de rede. Verifique sua conexão com a internet.';

  @override
  String get llmUnknownError =>
      'Ocorreu um erro inesperado ao processar seu conteúdo.';

  @override
  String get llmErrorDialogTitle => 'Processamento falhou';

  @override
  String get goToModelConfig => 'Ir para Configurações';

  @override
  String get speechModelDownloadTitle => 'Baixar modelo de fala';

  @override
  String speechModelDownloadDesc(Object sizeMB) {
    return 'É necessário baixar o modelo uma vez (~${sizeMB}MB).\n\nDepois de baixado, a transcrição roda inteiramente no dispositivo.';
  }

  @override
  String get speechModelStartDownload => 'Iniciar download';

  @override
  String get speechModelChooseSource => 'Escolha a fonte de download:';

  @override
  String get speechModelChinaMirror => '🇨🇳 China Mirror (mais rápido na CN)';

  @override
  String get speechModelGithub => '🌐 GitHub (fonte global)';

  @override
  String get speechModelDownloading => 'Baixando modelo...';

  @override
  String get speechModelConnecting => 'Conectando...';

  @override
  String get deleteSpeechModel => 'Excluir modelo de fala';

  @override
  String get confirmDeleteSpeechModelMessage =>
      'Excluir os arquivos do modelo local de reconhecimento de fala baixado? Eles serão baixados novamente na próxima vez que local speech-to-text for usado.';

  @override
  String get speechModelDeletedSuccess =>
      'Arquivos do modelo de fala excluídos';

  @override
  String get speechModelNotDownloaded =>
      'Nenhum arquivo de modelo de fala baixado encontrado';

  @override
  String speechModelDeleteFailed(Object error) {
    return 'Falha ao excluir arquivos do modelo de fala: $error';
  }

  @override
  String get speechNoResult => 'Nenhuma fala detectada';

  @override
  String get useLocalSpeechToTextTitle => 'Usar speech to text local';

  @override
  String get useLocalSpeechToTextDesc =>
      'Quando ativado, o áudio é transcrito no dispositivo antes do envio — útil para modelos que não suportam entrada de áudio. Quando desativado, o áudio original é enviado diretamente ao modelo.';

  @override
  String get localSpeechModelTitle => 'Modelo de fala';

  @override
  String get localSpeechModelSenseVoice => 'SenseVoice';

  @override
  String get localSpeechModelWhisper => 'Multilíngue';

  @override
  String get localSpeechLanguageTitle => 'Idioma falado';

  @override
  String get localSpeechLanguageAuto => 'Auto';

  @override
  String get localSpeechLanguageUnsupported =>
      'Este modelo no dispositivo não cobre esse idioma. Multilíngue inclui alemão e outras línguas europeias. SenseVoice cobre chinês, inglês, japonês, coreano e cantonês.';

  @override
  String get analyzeVocalToneTitle => 'Analisar o tom da voz';

  @override
  String get analyzeVocalToneDesc =>
      'Desligado por padrão. Quando ligado, uma nota curta sobre humor e energia entra no rascunho de voz antes do envio. Um modelo no dispositivo fica no dispositivo. O áudio vai para o modelo configurado só quando esse modelo no dispositivo não tem uma marca de tom.';

  @override
  String vocalToneLine(String mood, String energy) {
    return 'Tom de voz: $mood, $energy.';
  }

  @override
  String get vocalToneMoodHappy => 'feliz';

  @override
  String get vocalToneMoodSad => 'triste';

  @override
  String get vocalToneMoodAngry => 'irritado';

  @override
  String get vocalToneMoodCalm => 'calmo';

  @override
  String get vocalToneMoodTense => 'tenso';

  @override
  String get vocalToneMoodDispleased => 'descontente';

  @override
  String get vocalToneMoodSurprised => 'surpreso';

  @override
  String get vocalToneMoodLaughter => 'riso';

  @override
  String get vocalToneMoodCrying => 'choro';

  @override
  String get vocalToneEnergyLow => 'energia baixa';

  @override
  String get vocalToneEnergySteady => 'energia estável';

  @override
  String get vocalToneEnergyHigh => 'energia alta';

  @override
  String get pendingAiProcessingHint => 'Configure o modelo AI para processar';

  @override
  String get visionBadge => 'Visão';

  @override
  String get notMultimodalHint =>
      'C.O.L.O.R. depende de capacidades multimodais de modelo para análise de mídia. Se seus registros contêm imagens, confirme que o modelo configurado suporta entrada de imagem.';

  @override
  String get defaultModelPrefix => 'Padrão';

  @override
  String get recommendedBadge => 'Recomendado';

  @override
  String get readOnlyBadge => 'CHAT';

  @override
  String get switchCompanion => 'Trocar companheiro';

  @override
  String get personaChatInputHint => 'Digite uma mensagem...';

  @override
  String get today => 'Hoje';

  @override
  String get tomorrow => 'Amanhã';

  @override
  String get yesterday => 'Ontem';

  @override
  String get showInsightTextTitle =>
      'Mostrar comentário de insight do C.O.L.O.R.';

  @override
  String get showInsightTextDesc =>
      'Se deve mostrar o insight do C.O.L.O.R. como comentário fixado na seção de comentários do detalhe do cartão.';

  @override
  String get enableCharacterAutonomyTitle => 'Percepção e contato proativo';

  @override
  String get enableCharacterAutonomyDesc =>
      'Permita que seu companheiro se lembre de novos registros em segundo plano e decida quando enviar uma mensagem.';

  @override
  String get enableCharacterCommentTitle =>
      'Comentário automático de personagem';

  @override
  String get enableCharacterCommentDesc =>
      'Personagens comentam automaticamente em novos registros.';

  @override
  String get maxCommentCharactersTitle => 'Máximo de personagens comentando';

  @override
  String get maxCommentCharactersDesc =>
      'Quantos personagens podem comentar em cada registro.';

  @override
  String replyTo(String name) {
    return 'Responder a $name';
  }

  @override
  String get cdnSignalsComments => 'Nova resposta recebida';

  @override
  String get cdnSignalsInsight => 'Novo insight gerado';

  @override
  String get cdnSignalsBoth => 'Nova resposta e insight';

  @override
  String get untitledCard => 'Cartão sem título';

  @override
  String get locationContextTitle => 'Contexto de localização';

  @override
  String get locationContextDescription =>
      'Contexto da cidade e bairro atuais para chat com agente';

  @override
  String get locationContextAttachTitle => 'Anexar localização atual ao chat';

  @override
  String get locationContextAttachDesc =>
      'Usa GPS do dispositivo e reverse geocoding para fornecer cidade, distrito e bairro ao agente.';

  @override
  String get reverseGeocodingProvider => 'Provedor de reverse geocoding';

  @override
  String get amapProviderName => 'Amap';

  @override
  String get amapApiKey => 'Valor Amap API Key';

  @override
  String get amapGcj02Note =>
      'Amap usa coordenadas GCJ-02. O GPS do dispositivo é convertido antes do reverse geocoding.';

  @override
  String get contextGranularity => 'Granularidade do contexto';

  @override
  String get granularityCity => 'Cidade';

  @override
  String get granularityDistrict => 'Distrito';

  @override
  String get granularityNeighborhood => 'Bairro';

  @override
  String get granularityStreet => 'Rua';

  @override
  String get granularityFullAddress => 'Candidato de endereço completo';

  @override
  String get locationFreshness => 'Atualidade da localização';

  @override
  String minutesShort(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get oneHour => '1 hora';

  @override
  String get testCurrentLocation => 'Testar localização atual';

  @override
  String locationTestFailed(String error) {
    return 'Falhou: $error';
  }

  @override
  String get locationDebugGps => 'GPS';

  @override
  String get locationDebugReverseGeocode => 'Etapa reverse geocode';

  @override
  String get locationDebugProvider => 'Provedor';

  @override
  String get locationDebugAgentContext => 'Contexto do agente';

  @override
  String get locationDebugSource => 'Fonte';

  @override
  String get locationDebugAddressSummary => 'Resumo do endereço';

  @override
  String get locationDebugFullAddress => 'Endereço completo';

  @override
  String get locationDebugCoordinates => 'Coordenadas';

  @override
  String get locationDebugAccuracy => 'Precisão';

  @override
  String get locationDebugReason => 'Motivo';

  @override
  String get locationDebugOk => 'OK';

  @override
  String get locationDebugUnavailable => 'indisponível';

  @override
  String get locationDebugInjected => 'injetado';

  @override
  String get locationDebugNotInjected => 'não injetado';

  @override
  String get locationStatusUpdatedAt => 'Atualizado';

  @override
  String get locationStatusSuccessTitle => 'Localização atual pronta';

  @override
  String get locationStatusSuccessBody =>
      'C.O.L.O.R. pode anexar este resumo de localização quando o contexto for relevante.';

  @override
  String get locationStatusApproximateTitle => 'Apenas localização aproximada';

  @override
  String get locationStatusApproximateBody =>
      'A precisão parece estar em nível de cidade ou área. Você pode continuar usando, ou ativar Precise Location nas configurações do sistema para um contexto mais estreito.';

  @override
  String get locationStatusServiceDisabledTitle =>
      'Localização do sistema desligada';

  @override
  String get locationStatusServiceDisabledBody =>
      'C.O.L.O.R. usa apenas o GPS do dispositivo e não inferirá localização por rede ou IP. No Android, abra Location settings; no iOS, ative Settings > Privacy & Security > Location Services.';

  @override
  String get locationStatusPermissionDeniedTitle =>
      'Permissão de localização necessária';

  @override
  String get locationStatusPermissionDeniedBody =>
      'Permita que C.O.L.O.R. use localização durante testes ou quando o contexto de localização for necessário. Always access não é solicitado.';

  @override
  String get locationStatusPermissionForeverTitle =>
      'Permissão de localização bloqueada';

  @override
  String get locationStatusPermissionForeverBody =>
      'Abra as configurações do app e permita localização para C.O.L.O.R.. No iOS, While Using the App é suficiente.';

  @override
  String get locationStatusDisabledTitle => 'Contexto de localização desligado';

  @override
  String get locationStatusDisabledBody =>
      'Ative o switch acima e salve quando quiser que C.O.L.O.R. anexe a localização do dispositivo ao contexto do agente.';

  @override
  String get locationStatusGeocodeUnavailableTitle =>
      'GPS funciona, mas a busca de endereço falhou';

  @override
  String get locationStatusGeocodeUnavailableBody =>
      'C.O.L.O.R. tem coordenadas, mas não injetará contexto apenas de GPS no agente. Verifique o provedor de reverse geocoding e tente novamente.';

  @override
  String get locationStatusUnavailableTitle => 'Localização indisponível';

  @override
  String get locationStatusUnavailableBody =>
      'Verifique serviços de localização do sistema e permissão do app, depois teste novamente.';

  @override
  String get allowLocationPermissionButton => 'Permitir localização';

  @override
  String get openAppSettingsButton => 'Abrir configurações do app';

  @override
  String get openLocationSettingsButton => 'Abrir configurações de localização';

  @override
  String get locationSettingsOpenFailed =>
      'Não foi possível abrir configurações do sistema.';

  @override
  String locationActionFailed(String error) {
    return 'Ação de localização falhou: $error';
  }

  @override
  String get settingsSearchPlaceholder => 'Buscar configurações...';

  @override
  String get settingsSearchEmpty =>
      'Nenhuma configuração correspondente encontrada';

  @override
  String get importCharacterCard => 'Importar personagem / habilidade';

  @override
  String get firstMessageLabel => 'Primeira mensagem';

  @override
  String get firstMessageHint =>
      'Saudação enviada na primeira conversa (opcional)';

  @override
  String get systemPromptOverrideLabel => 'Override de System Prompt';

  @override
  String get systemPromptOverrideHint =>
      'Substituir system prompt padrão (avançado, opcional)';

  @override
  String get postHistoryInstructionsLabel => 'Instruções pós-histórico';

  @override
  String get postHistoryInstructionsHint =>
      'Instruções injetadas depois do histórico de chat e antes da resposta (opcional)';

  @override
  String get mesExampleLabel => 'Exemplos de mensagens';

  @override
  String get mesExampleHint =>
      'Diálogos exemplo mostrando estilo do personagem (opcional)';

  @override
  String get worldBookTitle => 'World Book';

  @override
  String get worldBookSubtitle =>
      'Conhecimento de fundo injetado quando palavras-chave são acionadas';

  @override
  String get characterMemoryTitle => 'Memória do personagem';

  @override
  String get characterMemorySubtitle =>
      'Dinâmicas de relacionamento e memórias de interação entre personagem e usuário';

  @override
  String get addTooltip => 'Adicionar';

  @override
  String get constantBadge => 'Constante';

  @override
  String worldEntryFallbackName(Object index) {
    return 'Entrada $index';
  }

  @override
  String keywordsPrefix(Object keys) {
    return 'Palavras-chave: $keys';
  }

  @override
  String memoryFallbackName(Object index) {
    return 'Memória $index';
  }

  @override
  String get addWorldEntry => 'Adicionar entrada do World Book';

  @override
  String get editWorldEntry => 'Editar entrada do World Book';

  @override
  String get commentTitleLabel => 'Comentário / título';

  @override
  String get entryDescriptionHint => 'Descrição da entrada (opcional)';

  @override
  String get triggerKeywordsLabel => 'Palavras-chave de acionamento';

  @override
  String get triggerKeywordsHint => 'Separadas por vírgula, ex.: magic, spell';

  @override
  String get contentLabel => 'Conteúdo';

  @override
  String get worldEntryContentHint =>
      'Conhecimento de fundo injetado quando palavras-chave acionam';

  @override
  String get enabledCheckbox => 'Ativado';

  @override
  String get addMemory => 'Adicionar memória';

  @override
  String get editMemory => 'Editar memória';

  @override
  String get memoryLabelField => 'Rótulo';

  @override
  String get memoryLabelHint => 'Identificador único, ex.: preferência de nome';

  @override
  String get memoryContentHint => 'Conteúdo da memória';

  @override
  String get salienceLabel => 'Saliência: ';

  @override
  String get labelCannotBeEmpty => 'O rótulo não pode ficar vazio';

  @override
  String importSuccess(Object name) {
    return '$name importado com sucesso';
  }

  @override
  String importFailed(Object error) {
    return 'Importação falhou: $error';
  }

  @override
  String get skillDescriptionLabel => 'Resumo da habilidade';

  @override
  String skillReferencesCount(Object count) {
    return '$count arquivos de referência (salvos no espaço de trabalho do personagem após a importação e lidos quando necessário)';
  }

  @override
  String get supportedFormats => 'Formatos suportados';

  @override
  String get tavernImportDescription =>
      '• Cartões de personagem SillyTavern V2 (.json)\n• Imagens PNG com cartões embutidos (.png)\n\nCampos como persona, world book etc. serão mapeados automaticamente para o formato de personagem do C.O.L.O.R..\n• Habilidades de personalidade (.md / .zip com SKILL.md)\n\nCampos como persona e world book são mapeados automaticamente para o formato do C.O.L.O.R.; arquivos de habilidade viram um personagem e suas referências ficam no espaço de trabalho dele.';

  @override
  String get pickCharacterFile => 'Escolher arquivo de personagem';

  @override
  String get repickFile => 'Escolher outro arquivo';

  @override
  String get personaSettingSection => 'Persona';

  @override
  String get systemPromptSection => 'System Prompt';

  @override
  String worldEntriesCount(Object count) {
    return 'World Book: $count entradas';
  }

  @override
  String fileLabel(Object filename) {
    return 'Arquivo: $filename';
  }

  @override
  String conflictWarning(Object names) {
    return 'Já existe personagem com o mesmo nome: $names. A importação criará um novo personagem sem sobrescrever os existentes.';
  }

  @override
  String get setPrimaryCompanionTitle => 'Definir como companheiro principal';

  @override
  String get setPrimaryCompanionSubtitle =>
      'Definir automaticamente como seu companheiro principal após importar';

  @override
  String get confirmImport => 'Confirmar importação';

  @override
  String get chatBackground => 'Fundo do chat';

  @override
  String get chooseChatBackgroundImage => 'Escolher imagem de fundo';

  @override
  String get earlyUpdateSettingsTitle => 'Atualizações Early access';

  @override
  String get earlyUpdateSettingsDesc =>
      'Verifique os pre-releases do GitHub para o Early APK correspondente, baixe-o e entregue ao instalador do Android.';

  @override
  String get earlyUpdateUnsupported =>
      'Atualizações Early só estão disponíveis no Android Early build.';

  @override
  String get earlyUpdateAutoCheckTitle =>
      'Verificar atualizações automaticamente';

  @override
  String get earlyUpdateAutoCheckDesc =>
      'Verificar na inicialização no máximo uma vez a cada 12 horas.';

  @override
  String get earlyUpdateWifiOnlyTitle => 'Baixar somente no Wi-Fi';

  @override
  String get earlyUpdateWifiOnlyDesc =>
      'Pular downloads de atualização usando dados móveis.';

  @override
  String get earlyUpdateAutoInstallTitle => 'Baixar e instalar automaticamente';

  @override
  String get earlyUpdateAutoInstallDesc =>
      'Quando uma nova build for encontrada, baixe-a e abra automaticamente o instalador do Android.';

  @override
  String get earlyUpdateCheckNow => 'Verificar agora';

  @override
  String get earlyUpdateChecking => 'Verificando GitHub pre-releases...';

  @override
  String get earlyUpdateSkippedMobile =>
      'Ignorado porque downloads somente por Wi-Fi estão ativados.';

  @override
  String get earlyUpdateNoUpdate => 'Você já está na última Early build.';

  @override
  String earlyUpdateFound(Object version, Object build) {
    return 'Early build $version+$build está disponível.';
  }

  @override
  String get earlyUpdateDownloadAndInstall => 'Baixar e instalar';

  @override
  String get earlyUpdateDownloadInProgress => 'Baixando atualização...';

  @override
  String earlyUpdateDownloadingPercent(Object percent) {
    return 'Baixando atualização: $percent%';
  }

  @override
  String get earlyUpdateDownloadReadyToInstall =>
      'Pacote de atualização baixado. Pronto para instalar.';

  @override
  String get earlyUpdateInstallDownloadedPackage => 'Instalar pacote baixado';

  @override
  String get earlyUpdateClearDownloadedPackage => 'Limpar pacote baixado';

  @override
  String get earlyUpdateClearDownloadedPackageSuccess =>
      'Pacote de atualização baixado limpo.';

  @override
  String get earlyUpdateInstallStarted => 'Instalador Android aberto.';

  @override
  String get earlyUpdateInstallPermissionRequired =>
      'Permita que C.O.L.O.R. instale apps desconhecidos, depois toque em baixar e instalar novamente.';

  @override
  String earlyUpdateLastChecked(Object time) {
    return 'Última verificação: $time';
  }

  @override
  String earlyUpdateCheckFailed(Object error) {
    return 'Falha ao verificar atualização: $error';
  }

  @override
  String get earlyUpdateDialogTitle => 'Atualização Early disponível';

  @override
  String get earlyUpdateReleaseNotes => 'Notas da versão';

  @override
  String get dismissAllNotifications => 'Limpar tudo';

  @override
  String get dismissByType => 'Limpar por tipo';

  @override
  String get dismissTypeSystemAction => 'Lembretes e eventos';

  @override
  String get dismissTypeClarification => 'Esclarecimentos';

  @override
  String get dismissTypeCardUpdate => 'Atualizações de cartões';

  @override
  String dismissedCount(Object count) {
    return '$count limpos';
  }

  @override
  String get dataImportTitle => 'Importar arquivos';

  @override
  String get dataImportSettingsDescription =>
      'Traga arquivos antigos para o C.O.L.O.R. e depois decida se quer organizá-los.';

  @override
  String get dataImportDescription =>
      'Escolha anotações antigas, registros exportados, documentos ou arquivos ZIP. O C.O.L.O.R. salva uma cópia primeiro e não altera os arquivos originais. Depois você decide se quer ajuda do C.O.L.O.R. para organizar tudo.';

  @override
  String get dataImportSelectFiles => 'Escolher arquivos para importar';

  @override
  String get dataImportImporting => 'Salvando arquivos...';

  @override
  String get dataImportSuccess => 'Arquivos salvos no C.O.L.O.R.';

  @override
  String get dataImportOnlyStored =>
      'Arquivos salvos. Nenhuma organização iniciada.';

  @override
  String get dataImportQueued =>
      'O C.O.L.O.R. organizará esta importação em segundo plano.';

  @override
  String get dataImportResultTitle => 'Importação concluída';

  @override
  String dataImportResultSummary(Object count) {
    return '$count arquivos foram salvos. Você pode organizá-los agora ou mantê-los como material original.';
  }

  @override
  String dataImportRenamedConflicts(Object count) {
    return '$count itens tinham o mesmo nome e foram renomeados para evitar sobrescrever qualquer coisa.';
  }

  @override
  String dataImportSkippedUnsafeEntries(Object count) {
    return '$count itens incomuns do arquivo compactado foram ignorados; o restante foi importado normalmente.';
  }

  @override
  String get dataImportChooseProcessing => 'Organizar estes arquivos';

  @override
  String get dataImportProcessTitle => 'Organizar esta importação?';

  @override
  String dataImportProcessPrompt(Object count) {
    return 'Você importou $count arquivos. Escolha se o C.O.L.O.R. deve organizá-los agora ou apenas manter os originais.';
  }

  @override
  String get dataImportProcessKnowledgeBase =>
      'Organizar na base de conhecimento';

  @override
  String get dataImportProcessKnowledgeBaseDesc =>
      'Ideal para documentos, notas, material de projetos e referências. O C.O.L.O.R. extrairá informações úteis e as agrupará para uso futuro.';

  @override
  String get dataImportProcessTimelineCards =>
      'Criar registros da linha do tempo';

  @override
  String get dataImportProcessTimelineCardsDesc =>
      'Ideal para diários, conversas, histórico de atividades e exportações antigas. O C.O.L.O.R. transformará conteúdo com data em registros quando fizer sentido.';

  @override
  String get dataImportImpactNone =>
      'O C.O.L.O.R. manterá apenas estes arquivos originais. Nenhuma organização por IA será iniciada.';

  @override
  String get dataImportImpactKnowledgeBase =>
      'O C.O.L.O.R. lerá estes arquivos e organizará informações úteis de longo prazo na base de conhecimento. Ele não criará registros da linha do tempo de forma proativa.';

  @override
  String get dataImportImpactTimelineCards =>
      'O C.O.L.O.R. lerá estes arquivos e criará registros da linha do tempo para eventos ou históricos com data quando apropriado. Ele não organizará a base de conhecimento de forma proativa.';

  @override
  String get dataImportImpactBoth =>
      'O C.O.L.O.R. tentará criar registros da linha do tempo e organizar informações reutilizáveis na base de conhecimento. É a melhor opção para um arquivo pessoal completo.';

  @override
  String get dataImportFinish => 'Apenas salvar';

  @override
  String get noImages => 'Sem imagens';

  @override
  String get noMessages => 'Sem mensagens';

  @override
  String get sketchContent => 'Conteúdo do esboço';

  @override
  String get emptyFolder => 'Pasta vazia';

  @override
  String get usernameAlreadyTaken => 'Nome de usuário já em uso';

  @override
  String get registrationFailed => 'Falha no cadastro';

  @override
  String get loginFailed => 'Falha no login';

  @override
  String get paymentCreationFailed => 'Não foi possível iniciar o pagamento';

  @override
  String get completePayment => 'Concluir pagamento';

  @override
  String get commentReplyToYou => 'Você';

  @override
  String get commentAuthorUser => 'Usuário';

  @override
  String get commentAuthorAi => 'IA';

  @override
  String get authorizationCancelled => 'Autorização cancelada';

  @override
  String timelineWeekNumberLabel(Object week) {
    return 'Semana $week';
  }

  @override
  String get timelineWeekLabel => 'Semana';

  @override
  String get eventCardDefaultTitle => 'Evento';

  @override
  String get memoryNoLongTermYet => 'Ainda não há memórias de longo prazo.';

  @override
  String get memoryNoRecentBuffer => 'Não há memórias recentes no buffer.';

  @override
  String get memoryGeneralSubject => 'Geral';

  @override
  String get debugging => 'Depuração';

  @override
  String get agentStates => 'Estados do agente';

  @override
  String get logLevel => 'Nível: ';

  @override
  String taskIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String taskBizIdLabel(Object bizId) {
    return 'BizID: $bizId';
  }

  @override
  String taskStatusLabel(Object status) {
    return 'Status: $status';
  }

  @override
  String taskScheduledLabel(Object date) {
    return 'Agendado: $date';
  }

  @override
  String taskCompletedLabel(Object date) {
    return 'Concluído: $date';
  }

  @override
  String get oauthCouldNotLaunchBrowser =>
      'Não foi possível abrir o navegador para OAuth';

  @override
  String get authorizationTimedOut => 'Autorização expirada';

  @override
  String get libraryImportant => 'Documentos importantes';

  @override
  String get libraryTopics => 'Explorar por tema';

  @override
  String get libraryOriginals => 'Documentos originais';

  @override
  String get libraryImport => 'Importar';

  @override
  String get libraryPin => 'Fixar no início';

  @override
  String get libraryUnpin => 'Desafixar';

  @override
  String get libraryHide => 'Ocultar do início';

  @override
  String get libraryShow => 'Mostrar no início';

  @override
  String get libraryOpen => 'Abrir documento';

  @override
  String get libraryOrganize => 'Organizar documento';

  @override
  String get libraryOrganizeDraft =>
      'Ajude-me a organizar este arquivo. Pergunte o que desejo alterar e mostre a proposta para confirmação.';

  @override
  String libraryDocCount(int count) {
    return '$count arquivos Markdown';
  }

  @override
  String libraryTaskProgress(int done, int total) {
    return '$done de $total concluídos';
  }

  @override
  String libraryTopicCount(int count) {
    return '$count documentos';
  }

  @override
  String get libraryMove => 'Mover ou renomear';

  @override
  String get hourlyCheckInNotificationTitle => 'What did you do this hour?';

  @override
  String get hourlyCheckInNotificationBody =>
      'Tap and jot it down — a few words is enough.';

  @override
  String get dailyReviewNotificationTitle => 'Time to review today';

  @override
  String get dailyReviewNotificationBody => 'See where your hours went today.';

  @override
  String get recordModeTitle => 'How should this record be saved?';

  @override
  String get recordModeDescription =>
      'Save it directly as a plain card, or let AI organize it. Both still run automatic classification.';

  @override
  String get recordModeDirectCard => 'Direct card';

  @override
  String get recordModeAiOrganize => 'AI organize';

  @override
  String get directRecordSaved => 'Saved as a card.';

  @override
  String get libraryManageCategories => 'Manage categories';

  @override
  String get libraryAddCategory => 'Add category';

  @override
  String get libraryDeleteCategory => 'Delete category';

  @override
  String get libraryCategoryName => 'Category name';

  @override
  String libraryDeleteCategoryConfirm(String name) {
    return 'Delete category \"$name\"?';
  }

  @override
  String get pkmCategoryBuiltIn => 'Built-in';

  @override
  String get libraryDeleteOrganizedCard => 'Delete organized card';

  @override
  String get libraryDeleteOrganizedCardConfirm =>
      'Delete this organized card? Your original records are kept.';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String get shareAttachment => 'Share attachment';

  @override
  String get scheduledSummaryTitle => 'Scheduled summaries';

  @override
  String get scheduledSummaryIntro =>
      'At the scheduled time AI reads your records from that period and creates an editable summary card.';

  @override
  String get scheduledSummaryCostNote =>
      'Generating a summary calls your configured AI model, uses tokens, and needs a network connection.';

  @override
  String get scheduledSummaryPlatformNote =>
      'Android generates summaries in the background at the scheduled time; iOS catches up when the app is opened.';

  @override
  String get scheduledSummaryModelHint =>
      'AI model is not configured yet. Scheduled summaries will fail until you configure one.';

  @override
  String get scheduledSummaryAddCustom => 'Add custom summary';

  @override
  String get scheduledSummarySave => 'Save settings';

  @override
  String get scheduledSummarySaving => 'Saving…';

  @override
  String get scheduledSummarySaved =>
      'Saved. Scheduled summaries will use the new settings.';

  @override
  String scheduledSummarySaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get scheduledSummaryTime => 'Time';

  @override
  String get scheduledSummaryWeekday => 'Weekday';

  @override
  String get scheduledSummaryMonthDay => 'Day of month';

  @override
  String get scheduledSummaryLastDay => 'Last day of month';

  @override
  String get scheduledSummaryInterval => 'Interval';

  @override
  String get scheduledSummaryUnit => 'Period';

  @override
  String get scheduledSummaryCustomTitle => 'Custom summary';

  @override
  String get scheduledSummaryNameLabel => 'Name';

  @override
  String get scheduledSummaryNameHint => 'e.g. Quarterly review';

  @override
  String get scheduledSummaryDelete => 'Delete';

  @override
  String get scheduledSummaryDeleteConfirm => 'Delete this custom summary?';

  @override
  String get scheduledSummaryCancel => 'Cancel';

  @override
  String get scheduledSummaryConfirm => 'OK';

  @override
  String get scheduledSummaryDay => 'day(s)';

  @override
  String get scheduledSummaryWeek => 'week(s)';

  @override
  String get scheduledSummaryMonth => 'month(s)';

  @override
  String scheduledSummaryEvery(int count, String unit) {
    return 'Every $count $unit';
  }

  @override
  String get scheduledSummaryDaily => 'Daily summary';

  @override
  String get scheduledSummaryWeekly => 'Weekly summary';

  @override
  String get scheduledSummaryMonthly => 'Monthly summary';

  @override
  String scheduledSummaryTagNote(String tag) {
    return 'Generated cards use the #$tag tag.';
  }

  @override
  String scheduledSummaryAtDaily(String time) {
    return 'Every day at $time';
  }

  @override
  String scheduledSummaryAtWeekly(String weekday, String time) {
    return 'Every $weekday at $time';
  }

  @override
  String scheduledSummaryAtMonthly(String day, String time) {
    return 'Every month on $day at $time';
  }

  @override
  String scheduledSummaryAtInterval(int count, String unit, String time) {
    return 'Every $count $unit at $time';
  }

  @override
  String get bottomNavSummary => 'Summary';

  @override
  String get bottomNavAi => 'AI';

  @override
  String get quickNoteDraftRestored => 'Rascunho não salvo restaurado';

  @override
  String get recordImageTitle => 'Nota com imagem';

  @override
  String get recordDefaultTitle => 'Nota';

  @override
  String get quickNoteTitle => 'Quick note';

  @override
  String get quickNoteHint => 'Jot down whatever comes to mind…';

  @override
  String get quickNotePolish => 'AI polish';

  @override
  String get quickNotePolishing => 'Polishing…';

  @override
  String get quickNotePolishNoText => 'Write something before polishing';

  @override
  String quickNotePolishFailed(Object error) {
    return 'Polish failed: $error';
  }

  @override
  String get quickNoteEmpty => 'Write something, or add a photo or video';

  @override
  String get quickNoteAddAttachment => 'Add';

  @override
  String get quickNoteChooseSource => 'Choose source';

  @override
  String get quickNoteCamera => 'Camera';

  @override
  String get quickNoteGallery => 'Gallery';

  @override
  String get quickNoteFile => 'File';

  @override
  String get summaryTabEmpty =>
      'Your daily, weekly and monthly summaries will appear here';

  @override
  String get summaryTabSettings => 'Scheduled summary settings';

  @override
  String get undo => 'Undo';

  @override
  String quickNoteMediaLimit(int count) {
    return 'At most $count photos or videos per note';
  }

  @override
  String get quickNoteVideoTooLarge => 'Video is too large (max 100 MB)';

  @override
  String get quickNoteAddImage => 'Add image';

  @override
  String get quickNoteAddVideo => 'Add video';

  @override
  String get summarySearchHint => 'Search summaries…';

  @override
  String get summaryFilterAll => 'All';

  @override
  String get summaryEmptySearch => 'No matching summaries';

  @override
  String get summaryDetailTitle => 'Summary details';

  @override
  String get summaryEdit => 'Edit summary';

  @override
  String get summaryEditHint => 'Edit summary content…';

  @override
  String get summaryEmptyContent => 'Summary content cannot be empty';

  @override
  String get summarySaved => 'Saved';

  @override
  String get summaryRegenerate => 'Regenerate';

  @override
  String get summaryRegenerateConfirm =>
      'Regenerate from this period\'s records? Manual edits will be replaced.';

  @override
  String get summaryRegenerated => 'Regenerated';

  @override
  String get summaryGenerating => 'Generating…';

  @override
  String summaryGenerateFailed(String error) {
    return 'Generation failed: $error';
  }

  @override
  String get summaryDeleteConfirm =>
      'Delete this summary? This cannot be undone.';

  @override
  String get summaryRuleDeleted =>
      'The summary rule was deleted, so it cannot be regenerated.';

  @override
  String get summaryNoRecords => 'No records in this period to summarize';

  @override
  String get scheduledSummaryStorageNote =>
      'Summaries are stored on the Summary tab and are no longer added as card tags.';

  @override
  String get scheduledSummaryDuplicateName =>
      'A summary rule with this name already exists';

  @override
  String get summarySaveFailed => 'Save failed. Please try again.';

  @override
  String get cardEditTitle => 'Edit card';

  @override
  String get cardEditTitleHint => 'Title';

  @override
  String get cardEditContentHint => 'Write content… (Markdown supported)';

  @override
  String get cardEditAddTag => 'Add tag';

  @override
  String get cardEditTagHint => 'Tag name';

  @override
  String get cardEditAddMedia => 'Add image or video';

  @override
  String get cardEditReplaceMedia => 'Replace';

  @override
  String get cardEditSaved => 'Saved automatically';

  @override
  String get cardEditSaving => 'Saving…';

  @override
  String get cardEditSaveFailed => 'Save failed, please try again';

  @override
  String get cardEditTitleEmpty => 'Title cannot be empty';

  @override
  String get cardEditRedo => 'Redo';

  @override
  String get cardEditDone => 'Done';

  @override
  String get cardEditHeading => 'Heading';

  @override
  String get cardEditBold => 'Bold';

  @override
  String get cardEditItalic => 'Italic';

  @override
  String get cardEditStrike => 'Strikethrough';

  @override
  String get cardEditBulletList => 'Bullet list';

  @override
  String get cardEditNumberedList => 'Numbered list';

  @override
  String get cardEditChecklist => 'Checklist';

  @override
  String get cardEditQuote => 'Quote';

  @override
  String get cardEditIndent => 'Indent';

  @override
  String get cardEditOutdent => 'Outdent';

  @override
  String get cardEditUndo => 'Undo';

  @override
  String get allowSelfSignedCert => 'Allow self-signed certificate';

  @override
  String get allowSelfSignedCertHint =>
      'Skip HTTPS certificate validation. Only enable for local or self-hosted services you trust.';

  @override
  String get aiPromptsTitle => 'AI Prompts';

  @override
  String get aiPromptsDescription => 'View and edit all built-in AI prompts';

  @override
  String get promptEditorHint =>
      'Changes take effect on the next call. Keep any placeholder syntax shown by the app. Be careful with prompts that control tool calls or output format.';

  @override
  String get promptDynamicNotice =>
      'This prompt receives runtime context. The content shown is the most recently captured default.';

  @override
  String get promptResetDone => 'Prompt reset to default';

  @override
  String get promptSaved => 'Prompt saved';

  @override
  String get promptCustomized => 'Customized';

  @override
  String get promptSearchHint => 'Search prompts...';

  @override
  String get promptNoResults => 'No matching prompts';

  @override
  String get skinSectionTitle => 'Tema';

  @override
  String get skinDefaultName => 'Padrão';

  @override
  String get skinEyeCareName => 'Conforto visual';

  @override
  String get skinNightName => 'Noite';

  @override
  String get tagManagementTitle => 'Gerenciar tags';

  @override
  String get tagManagementNameRequired => 'Digite um nome de tag';

  @override
  String get tagManagementDuplicate => 'Esta tag já existe';

  @override
  String tagManagementAddFailed(Object error) {
    return 'Não foi possível adicionar a tag: $error';
  }

  @override
  String tagManagementDeleteTitle(Object tag) {
    return 'Excluir a tag $tag';
  }

  @override
  String get tagManagementDeleteMessage =>
      'Apenas a definição da tag é removida. Os cards existentes mantêm esta tag.';

  @override
  String tagManagementDeleteFailed(Object error) {
    return 'Não foi possível excluir a tag: $error';
  }

  @override
  String get tagManagementHint => 'Digite uma nova tag, ex.: Resumo diário';

  @override
  String get tagManagementAdd => 'Adicionar';

  @override
  String get tagManagementEmpty =>
      'Ainda não há tags. Digite uma acima para adicionar.';

  @override
  String get settingsWriteFailed =>
      'Não foi possível salvar as configurações neste dispositivo';

  @override
  String hourlyCheckInSaveFailed(Object error) {
    return 'Não foi possível salvar: $error';
  }

  @override
  String hourlyCheckInApplyFailed(Object error) {
    return 'Configurações salvas, mas não foi possível agendar os lembretes: $error';
  }

  @override
  String get hourlyCheckInUnsupported =>
      'Salvo, mas lembretes agendados não são compatíveis com esta plataforma';

  @override
  String get hourlyCheckInPermissionWarning =>
      'Salvo, mas as notificações estão desativadas. Os lembretes podem não aparecer — permita notificações nas configurações do sistema.';

  @override
  String get hourlyCheckInExactAlarmWarning =>
      'Salvo, mas alarmes exatos estão desativados. Os lembretes podem atrasar.';

  @override
  String get hourlyCheckInSaved =>
      'Salvo. Os lembretes seguirão o novo horário.';

  @override
  String get hourlyCheckInEnableTitle => 'Ativar lembretes agendados';

  @override
  String get hourlyCheckInEnableSubtitle =>
      'Lembra-me de anotar o que acabei de fazer';

  @override
  String get hourlyCheckInIntervalTitle => 'Frequência dos lembretes';

  @override
  String get hourlyCheckInEveryHour => 'A cada hora';

  @override
  String hourlyCheckInEveryNHours(int hours) {
    return 'A cada $hours horas';
  }

  @override
  String get hourlyCheckInWindowTitle => 'Horário ativo';

  @override
  String get hourlyCheckInFrom => 'Das';

  @override
  String get hourlyCheckInTo => 'Até';

  @override
  String hourlyCheckInActiveTimes(Object times) {
    return 'Horários dos lembretes: $times';
  }

  @override
  String get hourlyCheckInTimeSeparator => ', ';

  @override
  String get hourlyCheckInReviewTitle => 'Lembrete de revisão noturna';

  @override
  String get hourlyCheckInReviewSubtitle =>
      'Um lembrete diário em horário fixo para revisar';

  @override
  String get hourlyCheckInReviewTime => 'Horário da revisão';

  @override
  String get hourlyCheckInSaving => 'Salvando…';

  @override
  String get hourlyCheckInSave => 'Salvar configurações';

  @override
  String get cardStillProcessing =>
      'Este cartão ainda está sendo processado. Edite-o depois que for concluído.';

  @override
  String get richNoteUnderline => 'Sublinhado';

  @override
  String get richNoteInlineCode => 'Código em linha';

  @override
  String get richNoteTextColor => 'Cor do texto';

  @override
  String get richNoteHighlight => 'Destacar';

  @override
  String get richNoteLink => 'Link';

  @override
  String get richNoteClearFormatting => 'Limpar formatação';

  @override
  String get richNoteCodeBlock => 'Bloco de código';

  @override
  String get richNoteParagraphNormal => 'Normal';

  @override
  String get richNoteAlign => 'Alinhar';

  @override
  String get richNoteAlignLeft => 'Esquerda';

  @override
  String get richNoteAlignCenter => 'Centro';

  @override
  String get richNoteAlignRight => 'Direita';

  @override
  String get richNoteLinkTextLabel => 'Texto';

  @override
  String personaEmojiMessage(Object emoji) {
    return 'Mensagem com emoji: $emoji';
  }

  @override
  String get personaSendMessage => 'Enviar mensagem';

  @override
  String get agentStateEmptyHint =>
      'Ainda não há arquivos de estado do agente. Execute um agente uma vez e atualize.';

  @override
  String get agentStateScrollToTop => 'Topo';

  @override
  String get agentStateScrollToBottom => 'Base';

  @override
  String get agentStateFilterHint => 'Filtrar neste estado...';

  @override
  String get logViewerSearchHint => 'Pesquisar registros...';

  @override
  String get modelConfigRegionLabel => 'Região';

  @override
  String get modelConfigAccessKeyIdLabel => 'ID da chave de acesso';

  @override
  String get modelConfigSecretAccessKeyLabel => 'Chave de acesso secreta';

  @override
  String get asyncTaskFailedHint =>
      'Falha no processamento (toque para ver detalhes)';

  @override
  String get asyncTaskPayloadLabel => 'Carga útil:';

  @override
  String get asyncTaskLastErrorLabel => 'Último erro:';

  @override
  String get asyncTaskResultLabel => 'Resultado:';

  @override
  String asyncTaskDetailsTitle(Object type) {
    return 'Detalhes de $type';
  }

  @override
  String get relatedTimelines => 'Linhas do tempo relacionadas';

  @override
  String get cardTotalLabel => 'TOTAL';

  @override
  String get cardCurrentStreakLabel => 'SEQUÊNCIA ATUAL';

  @override
  String get cardDaysLabel => 'DIAS';

  @override
  String get cardSnapshotLabel => 'INSTANTÂNEO';

  @override
  String get videoDefaultTitle => 'Vídeo';

  @override
  String get richNoteHideKeyboard => 'Ocultar teclado';

  @override
  String get richNoteMoreFormats => 'Mais formatação';

  @override
  String get richNoteList => 'Lista';

  @override
  String get appTimePickerTitle => 'Choose time';

  @override
  String get appTimePickerWheelMode => 'Wheels';

  @override
  String get appTimePickerKeyboardMode => 'Keyboard';

  @override
  String get appTimePickerManualHint => 'HH:mm';

  @override
  String get appTimePickerInvalidTime => 'Enter a time between 00:00 and 23:59';

  @override
  String get dayStartSettingTitle => 'Day starts at';

  @override
  String get dayStartSettingSubtitle =>
      'Earlier times still count as the previous day. Defaults to 1:00 AM.';

  @override
  String get dayStartExplanation =>
      'For example, at 01:00, 00:30 still belongs to the previous day. Timeline, summaries, hourly stats and todos all use this boundary.';

  @override
  String get dayStartUpdated => 'Day start updated';

  @override
  String get bottomNavTodo => 'To-dos';

  @override
  String get quickNoteButtonTooltip => 'Quick note';

  @override
  String get todoSegmentDaily => 'Daily';

  @override
  String get todoSegmentWeekly => 'Weekly';

  @override
  String get todoSegmentGoals => 'Goals';

  @override
  String get todoAddItem => 'New todo';

  @override
  String get todoAddGoal => 'New goal';

  @override
  String get todoEditItem => 'Edit todo';

  @override
  String get todoEditGoal => 'Edit goal';

  @override
  String get todoEmptyDaily => 'No todos for this day. Tap + to add one.';

  @override
  String get todoEmptyWeekly => 'No todos for this week. Tap + to add one.';

  @override
  String get todoEmptyGoals => 'No long-term goals. Tap + to add one.';

  @override
  String get todoTitleLabel => 'Title';

  @override
  String get todoNoteLabel => 'Note (optional)';

  @override
  String get todoKindLabel => 'Type';

  @override
  String get todoKindDaily => 'Daily todo';

  @override
  String get todoKindWeekly => 'Weekly todo';

  @override
  String get todoKindOnce => 'One-off';

  @override
  String get todoOnceWhenLabel => 'Date & time';

  @override
  String get todoReminderSection => 'Reminder';

  @override
  String get todoReminderEnable => 'Enable reminder';

  @override
  String get todoReminderModeDaily => 'Daily';

  @override
  String get todoReminderModeWeekly => 'Weekly';

  @override
  String get todoReminderModeInterval => 'Interval';

  @override
  String get todoReminderTimeLabel => 'Reminder time';

  @override
  String get todoReminderWeekdaysLabel => 'Days';

  @override
  String get todoIntervalEvery => 'Every';

  @override
  String get todoIntervalUnitMinutes => 'minutes';

  @override
  String get todoIntervalUnitHours => 'hours';

  @override
  String get todoActiveWindowLabel => 'Active hours';

  @override
  String get todoActiveWindowHint => 'Only remind within this window';

  @override
  String get todoReminderAtDue => 'Remind at due time';

  @override
  String get todoReminderPermissionOff =>
      'Notifications are disabled. Reminders may not appear.';

  @override
  String get todoDecrease => 'Decrease';

  @override
  String get todoIncrease => 'Increase';

  @override
  String get todoValidationTitleRequired => 'Enter a title';

  @override
  String get todoValidationOnceTime => 'Choose a date and time';

  @override
  String get todoDeleteItemTitle => 'Delete todo?';

  @override
  String get todoDeleteItemMessage =>
      'Its completion history and reminders will be removed too.';

  @override
  String get todoDeleteGoalTitle => 'Delete goal?';

  @override
  String get todoDeleteGoalMessage =>
      'Its follow-up cards will be deleted as well. This cannot be undone.';

  @override
  String get todoDeleteFollowUpTitle => 'Delete this follow-up?';

  @override
  String get todoDeleteFollowUpMessage => 'This cannot be undone.';

  @override
  String get todoOverdueSection => 'Overdue';

  @override
  String get todoCompletedSection => 'Completed';

  @override
  String get todoHistoryReadOnly => 'History is read-only';

  @override
  String get todoThisWeek => 'This week';

  @override
  String get todoNoReminder => 'No reminder';

  @override
  String todoReminderSummaryDaily(Object time) {
    return 'Daily at $time';
  }

  @override
  String todoReminderSummaryWeekly(Object weekdays, Object time) {
    return 'Every $weekdays at $time';
  }

  @override
  String todoReminderSummaryIntervalMinutes(
      Object minutes, Object start, Object end) {
    return 'Every $minutes min · $start–$end';
  }

  @override
  String todoReminderSummaryIntervalHours(
      Object hours, Object start, Object end) {
    return 'Every $hours h · $start–$end';
  }

  @override
  String get todoGoalStatusActive => 'In progress';

  @override
  String get todoGoalStatusAchieved => 'Achieved';

  @override
  String get todoGoalStatusArchived => 'Archived';

  @override
  String get todoGoalTarget => 'Target date';

  @override
  String get todoGoalTargetNone => 'No target date';

  @override
  String get todoGoalMarkAchieved => 'Mark achieved';

  @override
  String get todoGoalReopen => 'Reopen';

  @override
  String get todoGoalArchive => 'Archive';

  @override
  String get todoGoalRestore => 'Restore';

  @override
  String get todoGoalLogProgress => 'Log progress';

  @override
  String get todoGoalDetailTitle => 'Goal details';

  @override
  String get todoGoalFollowUpHint => 'Write down where this goal stands…';

  @override
  String get todoGoalFollowUpSaved => 'Progress saved';

  @override
  String get todoGoalFollowUpEmpty =>
      'No follow-up cards yet. Log the first step.';

  @override
  String todoGoalFollowUpsCount(Object count) {
    return '$count updates';
  }

  @override
  String get todoFollowUpSection => 'Follow-ups';

  @override
  String get todoReminderNotificationBody =>
      'Open C.O.L.O.R. to check off this todo';

  @override
  String get goalReminderNotificationBody =>
      'Take a moment to log progress on your goal';

  @override
  String get todoNotificationComplete => 'Complete';

  @override
  String get todoNotificationSnooze => 'Snooze 10 min';

  @override
  String get todoCalendarPrevMonth => 'Previous month';

  @override
  String get todoCalendarNextMonth => 'Next month';

  @override
  String get todoCalendarBackToToday => 'Back to today';

  @override
  String todoItemDoneToast(Object title) {
    return 'Done: $title';
  }

  @override
  String get todoOpenGoalFailed => 'Could not open that goal';

  @override
  String get todoOpenItemFailed => 'This todo no longer exists';

  @override
  String get todoDescriptionLabel => 'Description';

  @override
  String get todoLongTermLabel => 'Long-term';

  @override
  String get todoLongTermHint =>
      'Long-term repeats each cycle; off appears only once';

  @override
  String get todoDateLabel => 'Date';

  @override
  String get todoStartDateLabel => 'Start date';

  @override
  String get todoFutureNoComplete => 'Future — can\'t complete early';

  @override
  String get todoListAddForDay => 'Add a todo for this day';

  @override
  String get todoListAddForWeek => 'Add a todo for this week';

  @override
  String todoWeeklyEveryLabel(Object weekday) {
    return 'Every $weekday';
  }

  @override
  String get todoCalendarPickTitle => 'Jump to year & month';

  @override
  String get todoCalendarYearView => 'Year view';

  @override
  String get todoCalendarPrevYear => 'Previous year';

  @override
  String get todoCalendarNextYear => 'Next year';

  @override
  String get todoCalendarBackToMonth => 'Back to month view';

  @override
  String hourlyCheckInNextDayTime(Object time) {
    return 'Next day $time';
  }

  @override
  String get sidePanelMenuTooltip => 'Abrir menu';

  @override
  String get moodDiary => 'Diário de humor';

  @override
  String get sidePanelAddTag => 'Adicionar etiqueta';

  @override
  String get tagListEmpty => 'Nenhuma etiqueta ainda';

  @override
  String get tagRenameTitle => 'Renomear etiqueta';

  @override
  String get tagRenameHint => 'Digite o novo nome da etiqueta';

  @override
  String tagRenameFailed(String error) {
    return 'Falha ao renomear: $error';
  }

  @override
  String tagDeleteTitle(String tag) {
    return 'Excluir etiqueta $tag';
  }

  @override
  String get tagDeleteMessage =>
      'Remove esta etiqueta de todos os cartões; os cartões permanecem.';

  @override
  String get moodAdd => 'Adicionar humor';

  @override
  String get moodPickerTitle => 'Como você se sente agora?';

  @override
  String get moodCustomTitle => 'Humor personalizado';

  @override
  String get moodCustomNameHint => 'Dê um nome a este humor';

  @override
  String get moodCustomNameRequired => 'Primeiro dê um nome ao humor';

  @override
  String get moodCustomExisting => 'Meus humores personalizados';

  @override
  String get moodCustomEmpty => 'Nenhum humor personalizado ainda';

  @override
  String moodCustomDeleteTitle(String name) {
    return 'Excluir humor personalizado $name';
  }

  @override
  String get moodCustomDeleteMessage =>
      'Os humores já registrados não são afetados.';

  @override
  String get moodCustomEmojiLabel => 'Escolha um emoji';

  @override
  String get moodCustomCategoryLabel => 'A qual grupo pertence?';

  @override
  String get moodContentHint => 'Escreva algo (opcional)';

  @override
  String get moodSubmit => 'Salvar';

  @override
  String get moodEditTitle => 'Editar humor';

  @override
  String get moodDayEmptyHint =>
      'Nenhum registro ainda. Toque em «Adicionar humor» abaixo.';

  @override
  String moodMonthSummary(int days, String mood) {
    return '$days dias neste mês · Mais frequente: $mood';
  }

  @override
  String get moodMonthSummaryNoMood => 'Nenhum registro neste mês';

  @override
  String get moodDeleteTitle => 'Excluir este registro de humor?';

  @override
  String moodDayHeader(int month, int day, String weekday) {
    return '$weekday, $day/$month';
  }

  @override
  String get moodCategoryHappy => 'Alegria';

  @override
  String get moodCategoryCalm => 'Calma';

  @override
  String get moodCategorySad => 'Tristeza';

  @override
  String get moodCategoryAngry => 'Raiva';

  @override
  String get moodCategoryFear => 'Medo';

  @override
  String get moodCategoryTired => 'Cansaço';

  @override
  String get moodDefaultHappy => 'Feliz,Empolgado,Satisfeito,Comovido';

  @override
  String get moodDefaultCalm => 'Calmo,Relaxado,Sereno,Esperançoso';

  @override
  String get moodDefaultSad => 'Triste,Abatido,Magoado,Solitário';

  @override
  String get moodDefaultAngry => 'Irritado,Agitado,Contrariado,Com ciúmes';

  @override
  String get moodDefaultFear => 'Assustado,Ansioso,Nervoso,Inquieto';

  @override
  String get moodDefaultTired => 'Cansado,Sonolento,Entediado,Distraído';

  @override
  String get sidePanelAllCards => 'Cartões';

  @override
  String get sidePanelFriend => 'Seu amigo';

  @override
  String get timelineSearchHint => 'Pesquisar cartões…';

  @override
  String get timelineEmptyFilter => 'Nenhum cartão correspondente';

  @override
  String get calendarNoRecords => 'Nenhum registro nesse dia';

  @override
  String get calendarClearDate => 'Limpar filtro de data';

  @override
  String get widgetEditorTitle => 'Cartão da tela inicial';

  @override
  String get widgetTypeNote => 'Nota';

  @override
  String get widgetTypeTodo => 'Lista de tarefas';

  @override
  String get widgetTypeGoal => 'Progresso da meta';

  @override
  String get widgetTapToEdit => 'Toque para editar';

  @override
  String get widgetEmptyTodo => 'Sem tarefas hoje';

  @override
  String get widgetEmptyGoal => 'Nenhuma meta selecionada';

  @override
  String get widgetProgressLabel => 'Progresso';

  @override
  String get widgetNoteHint => 'Escreva algo…';

  @override
  String get widgetNoteSavedHint =>
      'Salvo como um cartão na sua linha do tempo';

  @override
  String get widgetSaveAndNew => 'Escrever outro';

  @override
  String get widgetClearContent => 'Limpar conteúdo';

  @override
  String get widgetClearContentConfirm =>
      'O cartão vinculado ficará vazio. Limpar o conteúdo?';

  @override
  String get widgetGoalSelectTitle => 'Escolher uma meta';

  @override
  String get widgetNoActiveGoals => 'Nenhuma meta ativa';

  @override
  String get widgetTodoReadOnlyHint =>
      'Mostra apenas as tarefas de hoje. Toque em um item para abri-lo no app.';

  @override
  String get widgetGoalReadOnlyHint =>
      'Mostra o progresso da meta escolhida. Toque na meta para abrir os detalhes.';

  @override
  String get widgetSavedToast => 'Salvo';

  @override
  String get widgetSaveEmptyNote => 'Escreva algo primeiro';

  @override
  String widgetGoalProgressText(Object count, Object target) {
    return '$count acompanhamentos · meta $target';
  }

  @override
  String widgetGoalProgressNoTarget(Object count) {
    return '$count acompanhamentos';
  }

  @override
  String widgetEditorLoadFailed(Object error) {
    return 'Não foi possível salvar: $error';
  }

  @override
  String get widgetNoteCardMissing =>
      'O cartão vinculado não existe mais. Escreva algo para salvar um novo.';

  @override
  String get featureNotAvailableYet => 'Ainda não disponível';

  @override
  String get checkForUpdates => 'Verificar atualizações';

  @override
  String get checkForUpdatesDesc => 'Verificar se há uma versão mais recente';

  @override
  String get quickNoteTimeNow => 'Agora';

  @override
  String get quickNoteAiOrganize => 'Organizar com IA';

  @override
  String get quickNoteEnrichTemplate => 'Enriquecer modelo com IA';

  @override
  String get quickNoteTemplate => 'Modelo de cartão';

  @override
  String get quickNoteTemplateAiOnlyHint =>
      'Requer o enriquecimento com IA ativado';

  @override
  String get goalProgressTitle => 'Progresso da meta';

  @override
  String goalProgressLabel(int percent) {
    return '$percent%';
  }

  @override
  String get goalProgressAuto => 'Automático';

  @override
  String get goalProgressEdit => 'Ajustar progresso';

  @override
  String get goalProgressReset => 'Usar automático';

  @override
  String get goalMilestonesTitle => 'Marcos';

  @override
  String get goalMilestoneAdd => 'Adicionar marco';

  @override
  String get goalMilestoneEmpty =>
      'Ainda sem marcos. Divida a meta em pequenos passos.';

  @override
  String get goalMilestoneHint => 'Nome do marco';

  @override
  String get todoArchive => 'Arquivar';

  @override
  String get todoUnarchive => 'Desarquivar';

  @override
  String get todoArchiveView => 'Arquivados';

  @override
  String get todoArchiveEmpty => 'Ainda sem itens arquivados.';

  @override
  String get todoSearchHint => 'Pesquisar tarefas…';

  @override
  String get todoFilterAll => 'Todas';

  @override
  String get todoFilterPending => 'Abertas';

  @override
  String get todoFilterDone => 'Concluídas';

  @override
  String get todoSearchEmpty => 'Nenhuma tarefa encontrada';

  @override
  String get moodSearchHint => 'Pesquisar humores ou notas…';

  @override
  String get moodSearchEmpty => 'Nenhum registro encontrado';

  @override
  String get moodTrendTitle => 'Tendência de humor';

  @override
  String get moodTrendMonth => 'Últimos 30 dias';

  @override
  String get moodTrendYear => 'Últimos 12 meses';

  @override
  String get moodDistributionTitle => 'Distribuição de humor';

  @override
  String moodTrendTotal(int count) {
    return '$count registros';
  }

  @override
  String get moodTrendEmpty => 'Nenhum registro neste período';

  @override
  String get summaryManualGenerate => 'Gerar resumo';

  @override
  String get summaryManualToday => 'Resumo de hoje';

  @override
  String get summaryManualWeek => 'Resumo desta semana';

  @override
  String get summaryManualCustom => 'Período personalizado';

  @override
  String get summaryManualPickStart => 'Escolher data de início';

  @override
  String get summaryManualPickEnd => 'Escolher data de fim';

  @override
  String get summaryManualDone => 'Resumo gerado';

  @override
  String get personaChatCopy => 'Copiar';

  @override
  String get personaChatQuote => 'Citar';

  @override
  String get personaChatCopied => 'Copiado';

  @override
  String get personaChatSearch => 'Pesquisar no chat';

  @override
  String get personaChatSearchHint => 'Pesquisar mensagens…';

  @override
  String get personaChatSearchEmpty => 'Nenhuma mensagem encontrada';

  @override
  String personaChatSearchCount(int count) {
    return '$count resultados';
  }

  @override
  String get personaChatMenu => 'Mais';

  @override
  String get personaChatCharacterSettings => 'Configurações do personagem';

  @override
  String get personaChatManageCharacters => 'Gerenciar personagens';

  @override
  String get personaChatSendImage => 'Enviar imagem';

  @override
  String get personaChatImageFailed => 'Não foi possível enviar a imagem';

  @override
  String get skillFilesTitle => 'Arquivos de habilidade';

  @override
  String get skillFilesSubtitle =>
      'SKILL.md e referências importados. Remova ou adicione arquivos.';

  @override
  String get skillFilesEmpty =>
      'Ainda sem arquivos de habilidade. Adicione um pacote .md ou .zip.';

  @override
  String get skillFilesAdd => 'Adicionar arquivo';

  @override
  String skillFileDeleteConfirm(String name) {
    return 'Remover \"$name\" do espaço do personagem?';
  }

  @override
  String skillFilesImportFailed(String error) {
    return 'Falha na operação: $error';
  }

  @override
  String get skillFilesAdded => 'Arquivo adicionado';

  @override
  String get skillFileDeleted => 'Arquivo removido';

  @override
  String get skinFollowSystemName => 'Seguir o sistema';

  @override
  String get welcomeEmptySubtitle =>
      'Escreva sua primeira nota ou configure a IA para organizar por você.';

  @override
  String get welcomeUseLocal => 'Usar localmente';

  @override
  String get welcomeSetupAi => 'Configurar IA';

  @override
  String get welcomeFirstRecord => 'Escrever primeira nota';

  @override
  String get exportDataTitle => 'Exportar dados';

  @override
  String get exportDataSubtitle =>
      'Exportar Markdown legível, imagens e CSV de tarefas / humor';

  @override
  String get exportRangeWeek => 'Últimos 7 dias';

  @override
  String get exportRangeMonth => 'Últimos 30 dias';

  @override
  String get exportRangeCustom => 'Intervalo personalizado';

  @override
  String get exportPickStart => 'Escolher data inicial';

  @override
  String get exportPickEnd => 'Escolher data final';

  @override
  String get exportDone => 'Exportação concluída';

  @override
  String exportFailed(String error) {
    return 'Falha na exportação: $error';
  }

  @override
  String get friendsTabChats => 'Chats';

  @override
  String get friendsTabContacts => 'Contacts';

  @override
  String get friendsSearchHint => 'Search friends or messages';

  @override
  String get friendsPinChat => 'Pin chat';

  @override
  String get friendsUnpinChat => 'Unpin chat';

  @override
  String get friendsMuteChat => 'Mute notifications';

  @override
  String get friendsUnmuteChat => 'Unmute notifications';

  @override
  String get friendsClearChat => 'Clear chat history';

  @override
  String get friendsClearChatConfirmTitle => 'Clear chat history?';

  @override
  String get friendsClearChatConfirmBody =>
      'Remove all messages with this friend? This cannot be undone.';

  @override
  String get friendsChatCleared => 'Chat history cleared';

  @override
  String get friendsNoMessagesYet => 'Tap to start chatting';

  @override
  String get friendsImageMessagePreview => '[Image]';

  @override
  String get friendsDisabledSection => 'Disabled';

  @override
  String get friendsPrimaryBadge => 'Primary';
}
