// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get chatThinkingMessage => 'Pensando…';

  @override
  String get preparingSelectedPhotos => 'Preparando fotos…';

  @override
  String get selectedPhotosPreparationFailed =>
      'No se pudieron preparar algunas fotos. Vuelve a intentarlo o elimina las fotos marcadas.';

  @override
  String get timesLabel => 'Veces';

  @override
  String modelSetAsDefault(Object modelId) {
    return 'Establecer $modelId como modelo predeterminado';
  }

  @override
  String get retry => 'Reintentar';

  @override
  String get unknownModel => 'Modelo desconocido';

  @override
  String get notSet => 'Sin configurar';

  @override
  String get confirmClear => 'Confirmar limpieza';

  @override
  String get confirmClearTokenMessage =>
      '¿Borrar el usuario actual? Tendrás que ingresar el ID de usuario otra vez.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get tokenCleared => 'Usuario borrado';

  @override
  String clearTokenFailed(Object error) {
    return 'No se pudo borrar el usuario: $error';
  }

  @override
  String get selectDateRangeOptional =>
      'Seleccionar rango de fechas (opcional):';

  @override
  String get startDate => 'Fecha de inicio';

  @override
  String get endDate => 'Fecha de fin';

  @override
  String get select => 'Seleccionar';

  @override
  String get processLimitOptional => 'Límite de procesamiento (opcional)';

  @override
  String get leaveEmptyForAll => 'Déjalo vacío para procesar todo';

  @override
  String get startProcessing => 'Iniciar procesamiento';

  @override
  String get userIdNotFound => 'No se encontró el ID de usuario';

  @override
  String createTaskFailed(Object error) {
    return 'No se pudo crear la tarea: $error';
  }

  @override
  String get reprocessCards => 'Reprocesar tarjetas';

  @override
  String get reprocessCardsTaskCreated =>
      'Solicitud de reprocesamiento encolada en Super Agent';

  @override
  String get reprocessCardsDownstreamMode => 'Alcance';

  @override
  String get reprocessCardsCardOnly => 'Solo tarjetas';

  @override
  String get reprocessCardsCardOnlyDesc =>
      'Pedir a Super Agent que revise y regenere las tarjetas de línea de tiempo seleccionadas.';

  @override
  String get reprocessCardsRerunDownstream =>
      'Tarjetas y seguimientos relacionados';

  @override
  String get reprocessCardsRerunDownstreamDesc =>
      'Pedir a Super Agent que también considere actualizaciones relacionadas de PKM e insights cuando haga falta.';

  @override
  String get reanalyzeMediaAssets => 'Volver a leer adjuntos multimedia';

  @override
  String get reanalyzeMediaAssetsDesc =>
      'Pedir a Super Agent que inspeccione de nuevo los medios adjuntos al regenerar tarjetas.';

  @override
  String get regenerateComments => 'Regenerar comentarios';

  @override
  String get regenerateCommentsTaskCreated =>
      'Tarea de regeneración de comentarios creada; se ejecuta en segundo plano';

  @override
  String get rebuildSearchIndex => 'Reconstruir índice de búsqueda';

  @override
  String get rebuildSearchIndexSuccess =>
      'Índice de búsqueda reconstruido correctamente';

  @override
  String get rebuildSearchIndexFailed =>
      'No se pudo reconstruir el índice de búsqueda';

  @override
  String get clearData => 'Borrar datos';

  @override
  String get confirmClearDataMessage => '¿Borrar datos?';

  @override
  String get confirmClearDataDeletesWorkspaceMessage =>
      'Se eliminarán todos los datos locales del espacio de trabajo del usuario actual, incluidas tarjetas, medios, archivos de conocimiento, insights, memoria, historial de chat y estado del sistema.\n\n¡Esta acción no se puede deshacer!';

  @override
  String get clearFailedAgentContexts =>
      'Borrar contexto de conversación fallido';

  @override
  String get confirmClearFailedAgentContextsMessage =>
      '¿Borrar el contexto de conversación guardado de los agentes de Insights y Agenda? Esto es útil después de cambiar de modelo, cuando los mensajes anteriores del agente ya no son compatibles. No se eliminarán hechos, tarjetas, conocimiento, memorias ni configuración de modelos.';

  @override
  String failedAgentContextsCleared(Object count) {
    return 'Se borraron $count contexto(s) de conversación guardados';
  }

  @override
  String clearFailedAgentContextsFailed(Object error) {
    return 'No se pudo borrar el contexto de conversación: $error';
  }

  @override
  String get cloneToTestUser => 'Clonar a usuario de prueba';

  @override
  String get confirmCloneToTestUserMessage =>
      'Copiar el espacio de trabajo actual a un nuevo usuario local de prueba y cambiar a él. El estado de ejecución de los agentes no se copia. Los datos del usuario actual no se modificarán.';

  @override
  String get testUserIdLabel => 'ID de usuario de prueba';

  @override
  String get testUserIdHelper => 'Usa letras, números, guion o guion bajo.';

  @override
  String get testUserIdInvalid =>
      'Usa solo letras, números, guion o guion bajo.';

  @override
  String get overwriteExistingTestUser =>
      'Reemplazar usuario de prueba existente con el mismo ID';

  @override
  String testUserCloneSuccess(Object userId) {
    return 'Cambiado al usuario de prueba $userId';
  }

  @override
  String testUserCloneFailed(Object error) {
    return 'No se pudo clonar el usuario de prueba: $error';
  }

  @override
  String get dataClearedSuccess => 'Datos borrados correctamente';

  @override
  String clearDataFailed(Object error) {
    return 'No se pudieron borrar los datos: $error';
  }

  @override
  String get personalCenter => 'Centro personal';

  @override
  String get personalSignature => 'Firma personal';

  @override
  String get personalSignaturePlaceholder =>
      'Toca para añadir una firma personal';

  @override
  String get personalSignatureHint => 'Escribe una breve línea sobre ti';

  @override
  String get viewLogs => 'Ver registros';

  @override
  String get systemAuthorization => 'Autorización del sistema';

  @override
  String get aiCharacterConfig => 'Configuración de personajes de IA';

  @override
  String get modelConfig => 'Configuración de modelos';

  @override
  String get agentConfig => 'Configuración de Agent';

  @override
  String get experimentalLab => 'Laboratorio';

  @override
  String get experimentalLabDescription =>
      'Funciones experimentales que podrían cambiar o moverse más adelante.';

  @override
  String get modelUsageStats => 'Estadísticas de uso de modelos';

  @override
  String get asyncTaskList => 'Lista de tareas asíncronas';

  @override
  String get clearLocalToken => 'Borrar usuario';

  @override
  String get insightCardTemplates => 'Plantillas de tarjetas de insight';

  @override
  String get timelineCardTemplates =>
      'Plantillas de tarjetas de línea de tiempo';

  @override
  String get logViewer => 'Visor de registros';

  @override
  String get autoRefresh => 'Actualización automática';

  @override
  String get lineCount => 'Número de líneas: ';

  @override
  String get all => 'Todo';

  @override
  String get schedule => 'Agenda';

  @override
  String get appLockConfig => 'Configuración de bloqueo de app';

  @override
  String loadStatsFailed(Object error) {
    return 'No se pudieron cargar las estadísticas: $error';
  }

  @override
  String get overview => 'Resumen';

  @override
  String get daily => 'Diario';

  @override
  String get modelStatsByAgent => 'Por Agent';

  @override
  String get detail => 'Detalle';

  @override
  String get date => 'Fecha';

  @override
  String get agent => 'Agent';

  @override
  String get noData => 'Sin datos';

  @override
  String get totalCalls => 'Llamadas totales';

  @override
  String get calls => 'Llamadas';

  @override
  String callsCount(Object count) {
    return '$count llamadas';
  }

  @override
  String get selectDateRange => 'Seleccionar rango de fechas';

  @override
  String get totalTokens => 'Tokens totales';

  @override
  String get cacheRate => 'Tasa de caché';

  @override
  String get promptTokens => 'Tokens de prompt';

  @override
  String get completionTokens => 'Tokens de respuesta';

  @override
  String get cachedTokens => 'Tokens en caché';

  @override
  String get thoughtTokens => 'Tokens de razonamiento';

  @override
  String get prompt => 'Prompt';

  @override
  String get completion => 'Respuesta';

  @override
  String get cached => 'En caché';

  @override
  String get thought => 'Razonamiento';

  @override
  String get model => 'Modelo';

  @override
  String get scene => 'Escena';

  @override
  String get sceneId => 'ID de escena';

  @override
  String get tokenUsage => 'Uso de tokens';

  @override
  String get handler => 'Handler';

  @override
  String get modelBreakdown => 'Desglose por modelo';

  @override
  String get callDetails => 'Detalles de llamada';

  @override
  String recordDetailsTitle(Object scene) {
    return 'Detalles del registro: $scene';
  }

  @override
  String saveLlmConfigFailed(Object error) {
    return 'No se pudo guardar la configuración de LLM: $error';
  }

  @override
  String get webHtmlPreviewUnavailable =>
      'La vista previa HTML no está disponible en web. Véela en móvil.';

  @override
  String saveUserInfoFailed(Object error) {
    return 'No se pudo guardar la información del usuario: $error';
  }

  @override
  String get totalEstimatedCost => 'Costo total estimado';

  @override
  String get close => 'Cerrar';

  @override
  String get totalTokenConsumption => 'Consumo total de tokens';

  @override
  String get dataLoadFailedRetry =>
      'No se pudieron cargar los datos; inténtalo de nuevo más tarde.';

  @override
  String get timelineLoadFailedRetry =>
      'No se pudo cargar la línea de tiempo; inténtalo de nuevo más tarde.';

  @override
  String get newPerspective => 'Nueva perspectiva';

  @override
  String get startPoint => 'Inicio';

  @override
  String get endPoint => 'Fin';

  @override
  String get originalInput => 'Entrada original';

  @override
  String get referenceContent => 'Contenido de referencia';

  @override
  String referenceWithTitle(Object title) {
    return 'Referencia: $title';
  }

  @override
  String get actionCenterTitle => 'Acciones pendientes';

  @override
  String get noPendingActions => 'No hay acciones pendientes';

  @override
  String get clarificationNeeded => 'C.O.L.O.R. quiere confirmar';

  @override
  String get clarificationTextHint => 'Escribe una respuesta breve';

  @override
  String get clarificationTextRequired => 'Añade primero una respuesta breve';

  @override
  String get clarificationAnswered => 'Respondido';

  @override
  String clarificationAnswerPrefix(Object answer) {
    return 'Respuesta: $answer';
  }

  @override
  String get answerSaved => 'Respuesta guardada';

  @override
  String get clarificationOtherAnswer => 'Entrada manual';

  @override
  String get clarificationNotSure => 'No estoy seguro / prefiero no decirlo';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get footprintMap => 'Mapa de huellas';

  @override
  String get waypointPlaces => 'Lugares de paso';

  @override
  String get unknownPlace => 'Lugar desconocido';

  @override
  String get selectFromAlbum => 'Seleccionar del álbum';

  @override
  String get tellAiWhatHappened => 'Cuéntale a la IA qué pasó...';

  @override
  String recordingWithDuration(Object duration) {
    return 'Grabando: $duration';
  }

  @override
  String get playing => 'Reproduciendo...';

  @override
  String get sendLabel => 'Enviar';

  @override
  String attachedImagesMessage(Object count) {
    return 'Se enviaron $count imagen(es)';
  }

  @override
  String get noTaskData => 'No hay datos de tarea';

  @override
  String createdAtDate(Object date) {
    return 'Creado: $date';
  }

  @override
  String updatedAtDate(Object date) {
    return 'Actualizado: $date';
  }

  @override
  String durationLabel(Object duration) {
    return 'Duración: $duration';
  }

  @override
  String retryCount(Object count) {
    return 'Reintento: $count';
  }

  @override
  String get loadDetailFailedRetry =>
      'No se pudo cargar el detalle; inténtalo de nuevo más tarde.';

  @override
  String get loadFailed => 'Carga fallida';

  @override
  String loadHistoryFailed(Object error) {
    return 'No se pudo cargar el historial: $error';
  }

  @override
  String get reload => 'Recargar';

  @override
  String get aiInsightDetail => 'Detalle del insight';

  @override
  String relatedRecordsCount(Object count) {
    return 'Registros relacionados ($count)';
  }

  @override
  String get noRelatedRecords => 'No hay registros relacionados';

  @override
  String get useFingerprintToUnlock => 'Usar huella para desbloquear';

  @override
  String get locked => 'Bloqueado';

  @override
  String get wrongPassword => 'Contraseña incorrecta';

  @override
  String get enterPassword => 'Ingresar contraseña';

  @override
  String get colorLocked => 'C.O.L.O.R. está bloqueado';

  @override
  String get calendarShortSun => 'Dom';

  @override
  String get calendarShortMon => 'Lun';

  @override
  String get calendarShortTue => 'Mar';

  @override
  String get calendarShortWed => 'Mié';

  @override
  String get calendarShortThu => 'Jue';

  @override
  String get calendarShortFri => 'Vie';

  @override
  String get calendarShortSat => 'Sáb';

  @override
  String noRecordsOnDate(Object date) {
    return 'No hay registros el $date';
  }

  @override
  String get footprintPath => 'Ruta de huellas';

  @override
  String get lifeCompositionTable => 'Composición de vida';

  @override
  String get emotionReframe => 'Reencuadre emocional';

  @override
  String get chronicleOfThings => 'Crónica de las cosas';

  @override
  String get goalProgress => 'Progreso de objetivos';

  @override
  String get trendChart => 'Gráfico de tendencia';

  @override
  String get comparisonChart => 'Gráfico comparativo';

  @override
  String get todayTimeFlow => 'Flujo de tiempo de hoy';

  @override
  String get aiInputHint => 'Ya sean recuerdos o el presente, estoy aquí...';

  @override
  String get refreshSuperAgentStateTooltip =>
      'Borrar contexto de C.O.L.O.R. Agent';

  @override
  String get refreshSuperAgentStateTitle =>
      '¿Borrar el contexto histórico de C.O.L.O.R. Agent?';

  @override
  String get refreshSuperAgentStateMessage =>
      'El historial visible del chat se conservará, pero el contexto histórico de ejecución de C.O.L.O.R. Agent se borrará y las respuestas futuras empezarán desde un contexto nuevo. La memoria persistente, los archivos de la base de conocimiento, las tarjetas y otros datos guardados no se verán afectados. Úsalo cuando C.O.L.O.R. Agent siga comportándose de forma anómala. ¿Continuar?';

  @override
  String get refreshSuperAgentStateActiveRunMessage =>
      'Espera a que termine el mensaje actual de C.O.L.O.R. Agent antes de borrar el contexto.';

  @override
  String get refreshSuperAgentStateSuccess =>
      'Contexto de C.O.L.O.R. Agent borrado';

  @override
  String refreshSuperAgentStateFailed(Object error) {
    return 'No se pudo borrar el contexto de C.O.L.O.R. Agent: $error';
  }

  @override
  String get nothingHere => 'Todavía no hay nada aquí';

  @override
  String get nothingHereHint =>
      'Toca el botón de abajo para crear tu primera tarjeta';

  @override
  String get activityDetail => 'Detalle de actividad';

  @override
  String get noAgentActivityYet => 'Aún no hay actividad de Agent';

  @override
  String get processingEllipsis => 'Procesando...';

  @override
  String get agentBackgroundTitle => 'C.O.L.O.R. Agent';

  @override
  String get agentBackgroundPausedTitle => 'C.O.L.O.R. Agent está en pausa';

  @override
  String get agentBackgroundNeedsAttentionTitle =>
      'C.O.L.O.R. Agent necesita atención';

  @override
  String get agentBackgroundStageIdle => 'Inactivo';

  @override
  String get agentBackgroundStageProcessing => 'Procesando';

  @override
  String get agentBackgroundStageQueued => 'En cola';

  @override
  String get agentBackgroundStageRetrying => 'Esperando reintento';

  @override
  String get agentBackgroundStagePaused => 'En pausa';

  @override
  String get agentBackgroundStageCompleted => 'Completado';

  @override
  String get agentBackgroundStageNeedsAttention => 'Necesita atención';

  @override
  String get agentBackgroundStageAnalyzingMedia => 'Analizando medios';

  @override
  String get agentBackgroundStageGeneratingCard => 'Generando tarjeta';

  @override
  String get agentBackgroundStageUpdatingKnowledge =>
      'Actualizando conocimiento';

  @override
  String get agentBackgroundStagePreparingComment => 'Preparando comentario';

  @override
  String get agentBackgroundStageRoutingFollowUps => 'Enrutando seguimientos';

  @override
  String agentBackgroundTaskSummary(
      Object running, Object pending, Object retrying) {
    return 'En ejecución $running, pendientes $pending, reintentos $retrying';
  }

  @override
  String agentBackgroundTaskDetail(Object count) {
    return 'Procesando $count tarea(s) en cola.';
  }

  @override
  String get agentBackgroundNoTasks => 'No hay tareas en segundo plano.';

  @override
  String get agentBackgroundStarting => 'El procesamiento está empezando.';

  @override
  String get agentBackgroundCompletedDetail =>
      'Todas las tareas en segundo plano terminaron.';

  @override
  String get agentBackgroundFailedDetail =>
      'El procesamiento se detuvo con un error.';

  @override
  String get agentBackgroundPausedDetail =>
      'El procesamiento está en pausa y continuará más tarde.';

  @override
  String get agentBackgroundQueuedDetail =>
      'Esperando el siguiente paso de procesamiento.';

  @override
  String get agentBackgroundRetryingDetail =>
      'El paso actual se reintentará automáticamente.';

  @override
  String get agentBackgroundAnalyzeMediaDetail =>
      'Leyendo adjuntos y contexto local.';

  @override
  String get agentBackgroundGeneratingCardDetail =>
      'Convirtiendo el registro en una tarjeta de línea de tiempo.';

  @override
  String get agentBackgroundUpdatingKnowledgeDetail =>
      'Actualizando conocimiento y memoria locales.';

  @override
  String get agentBackgroundPreparingCommentDetail =>
      'Preparando un seguimiento del asistente.';

  @override
  String get agentBackgroundRoutingFollowUpsDetail =>
      'Revisando acciones de seguimiento para esta tarjeta.';

  @override
  String agentBackgroundPausedStatus(Object summary) {
    return 'En pausa - $summary';
  }

  @override
  String agentBackgroundNeedsAttentionStatus(Object summary) {
    return 'Necesita atención - $summary';
  }

  @override
  String get settings => 'Configuración';

  @override
  String get languageSettings => 'Idioma';

  @override
  String get languageSettingsDesc => 'Cambiar el idioma de la app';

  @override
  String get noPendingActionsToast => 'No hay acciones pendientes';

  @override
  String get knowledgeNewDiscovery => 'Nuevo descubrimiento de conocimiento';

  @override
  String discoveredNewInsightsCount(Object count) {
    return 'Se descubrieron $count nuevo(s) insight(s)';
  }

  @override
  String updatedExistingInsightsCount(Object count) {
    return 'Se actualizaron $count insight(s) existente(s)';
  }

  @override
  String get sectionNewInsights => 'Nuevos insights';

  @override
  String get sectionUpdatedInsights => 'Insights actualizados';

  @override
  String get unnamedInsight => 'Insight sin nombre';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get copy => 'Copiar';

  @override
  String get selectedLocation => 'Ubicación seleccionada';

  @override
  String get confirmLocationName => 'Confirmar nombre de ubicación';

  @override
  String get confirmLocationNameHint =>
      'Puedes editar el nombre (las coordenadas no cambian)';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get inputPlaceNameHint => 'Ingresa el nombre del lugar...';

  @override
  String currentCoordinates(Object lat, Object lng) {
    return 'Coordenadas: $lat, $lng';
  }

  @override
  String get confirmLocation => 'Confirmar ubicación';

  @override
  String get welcomeToColor => 'Bienvenido a C.O.L.O.R.';

  @override
  String get createUserIdToStart => 'Crea tu perfil';

  @override
  String get userIdLabel => 'Tu nombre / apodo';

  @override
  String get userIdHint => 'Ingresa tu nombre o apodo';

  @override
  String get pleaseEnterUserId => 'Ingresa tu nombre';

  @override
  String get userIdMaxLength => 'El nombre no debe superar 50 caracteres';

  @override
  String get startUsing => 'Continuar';

  @override
  String get userIdTip => 'Se usará para personalizar tu experiencia.';

  @override
  String get setupModelConfigTitle => 'Configurar un modelo de IA';

  @override
  String get setupModelConfigSubtitle =>
      'C.O.L.O.R. necesita un modelo de IA de frontera para organizar registros, analizar imágenes y generar insights. Elige un método de conexión.';

  @override
  String get setupModelConfigComplete => 'Completar e ir';

  @override
  String get aiService => 'Servicio de modelos de C.O.L.O.R.';

  @override
  String get aiModelHubTitle => 'Modelos y servicios de IA';

  @override
  String get aiModelHubSubtitle =>
      'Elige el servicio oficial de C.O.L.O.R. o conecta tu propio proveedor. El enrutamiento avanzado de modelos seguirá disponible cuando lo necesites.';

  @override
  String get aiSetupCurrentStatusTitle => 'Configuración actual';

  @override
  String get aiSetupStatusNotConfiguredTitle =>
      'El servicio de IA no está configurado';

  @override
  String get aiSetupStatusNotConfiguredDescription =>
      'Elige un método de conexión para activar la organización por IA de registros, medios e insights.';

  @override
  String get aiSetupStatusColorTitle =>
      'Usando el servicio oficial de C.O.L.O.R.';

  @override
  String get aiSetupStatusColorDescription =>
      'C.O.L.O.R. usará la conexión oficial y las credenciales de API administradas por tu cuenta de C.O.L.O.R..';

  @override
  String get aiSetupStatusCustomTitle =>
      'Usando configuración de proveedor personalizado';

  @override
  String get aiSetupStatusCustomDescription =>
      'C.O.L.O.R. usará tus credenciales de proveedor configuradas y las selecciones de roles de modelo.';

  @override
  String get aiSetupChooseConnectionTitle => 'Elige un método de conexión';

  @override
  String get aiSetupChooseConnectionDescription =>
      'Empieza por la ruta que coincide con la forma en que quieres que C.O.L.O.R. acceda a los modelos de IA.';

  @override
  String get aiSetupOfficialRouteDescription =>
      'Inicia sesión en C.O.L.O.R. para usar el servicio oficial de IA.';

  @override
  String get aiSetupCustomRouteDescription =>
      'Añade tu propio proveedor y clave API.';

  @override
  String get aiSetupCustomPageTitle => 'Servicio de IA personalizado';

  @override
  String get aiSetupCustomPageSubtitle =>
      'Configura primero las credenciales del proveedor y luego elige el modelo que C.O.L.O.R. debe usar.';

  @override
  String get aiSetupProviderCredentialsTitle => 'Proveedor y claves de API';

  @override
  String get aiSetupProviderCredentialsDescription =>
      'Añade o edita OpenAI, Anthropic, DeepSeek, Gemini, OpenRouter, Ollama u otro proveedor compatible.';

  @override
  String get modelRolesTitle => 'Elegir modelo principal';

  @override
  String get modelRolesDescription =>
      'Super Agent usa un modelo para entradas de texto e imagen. Las sobrescrituras avanzadas por Agent siguen disponibles abajo.';

  @override
  String get textModelRoleTitle => 'Modelo principal';

  @override
  String get textModelRoleDescription =>
      'Usado por Super Agent para texto, imágenes, tarjetas, conocimiento, insights, chat, comentarios y memoria.';

  @override
  String get modelConnectionsTitle => 'Proveedores de modelos y claves de API';

  @override
  String get modelConnectionsDescription =>
      'Conecta el servicio oficial de C.O.L.O.R. o añade tus propias credenciales de proveedor.';

  @override
  String get relatedAiCapabilitiesTitle =>
      'Capacidades avanzadas y relacionadas';

  @override
  String get relatedAiCapabilitiesDescription =>
      'Ajusta asignaciones de agentes, proveedor de ubicación y comportamiento de transcripción de voz.';

  @override
  String get aiSetupServiceCapabilitiesTitle => 'Capacidades del servicio';

  @override
  String get aiSetupServiceCapabilitiesDescription =>
      'Elige los proveedores que C.O.L.O.R. usa para capacidades cercanas impulsadas por IA, como voz y geocodificación inversa.';

  @override
  String get aiSetupAdvancedCustomizationTitle =>
      'Enrutamiento avanzado de modelos';

  @override
  String get aiSetupAdvancedCustomizationDescription =>
      'Para usuarios avanzados que quieren que agentes individuales usen proveedores o configuraciones de modelo diferentes.';

  @override
  String get locationProviderSettings => 'Proveedor de ubicación';

  @override
  String get speechProviderSettings => 'Transcripción de voz';

  @override
  String get advancedAgentModelAssignments =>
      'Asignaciones de modelos por Agent';

  @override
  String get openAdvancedAgentModelAssignments =>
      'Sobrescribir agentes individuales';

  @override
  String get noConfiguredModelOptions =>
      'Añade un proveedor o una clave de API antes de elegir roles de modelo.';

  @override
  String get modelSlotUpdated => 'Rol de modelo actualizado';

  @override
  String get aiServiceColorRouteTitle => 'Conectar a través de C.O.L.O.R.';

  @override
  String get aiServiceLongDescription =>
      'C.O.L.O.R. usa un sistema multiagente para organizar registros de vida, notas de conocimiento y contexto social, descubrir insights más profundos y ofrecer compañía de IA con memoria persistente. Tus datos se almacenan como Markdown de texto plano, preservando libertad y portabilidad de datos.';

  @override
  String get aiServiceCustomApiRouteTitle => 'Tengo una clave de API';

  @override
  String get aiServiceCustomModelDescription =>
      'Elige esto primero si ya tienes una clave de API de OpenAI, Anthropic, DeepSeek, Gemini u otro proveedor.';

  @override
  String get enableAiService => 'Conectar con C.O.L.O.R.';

  @override
  String get aiServiceReadyToast => 'La organización por IA está activada';

  @override
  String get aiServiceSettingsDescription =>
      'Si no tienes una clave de API, usa una cuenta de C.O.L.O.R. para conectarte a servicios de modelos principales.';

  @override
  String get advancedModelConfiguration => 'Configurar clave de API';

  @override
  String get skipForNow => 'Omitir por ahora';

  @override
  String get clearAuth => 'Borrar autenticación';

  @override
  String get authorizing => 'Autorizando...';

  @override
  String authFailed(Object error) {
    return 'Autenticación fallida: $error';
  }

  @override
  String get authorized => 'Autorizado';

  @override
  String authorizedAs(Object email) {
    return 'Autorizado como $email';
  }

  @override
  String get authorizedSuccessfully => 'Autorizado correctamente';

  @override
  String get reAuthorize => 'Volver a autorizar';

  @override
  String get authorizeWithOpenAi => 'Autorizar con OpenAI';

  @override
  String get authorizeWithGoogle => 'Autorizar con Google';

  @override
  String get config => 'Configuración';

  @override
  String get calendar => 'Calendario';

  @override
  String get reminders => 'Recordatorios';

  @override
  String get writeToSystemFailed => 'No se pudo escribir en el sistema';

  @override
  String permissionRequired(Object name) {
    return 'Se requiere permiso de $name';
  }

  @override
  String permissionRationale(Object name) {
    return 'Permite que la app acceda a $name en Configuración para que podamos crearlo por ti.';
  }

  @override
  String get goToSettings => 'Ir a Configuración';

  @override
  String get unknownAction => 'Acción desconocida';

  @override
  String get discoveredCalendarEvent => 'Evento de calendario encontrado';

  @override
  String get discoveredReminder => 'Recordatorio encontrado';

  @override
  String get addToCalendar => 'Añadir al calendario';

  @override
  String get addToReminders => 'Añadir a recordatorios';

  @override
  String get systemActionPendingExplanation =>
      'Aún no se ha añadido. Toca abajo para solicitar permiso y añadirlo a tu dispositivo.';

  @override
  String addedToSuccess(Object target) {
    return 'Añadido correctamente a $target';
  }

  @override
  String get ignore => 'Ignorar';

  @override
  String get confirmDelete => 'Confirmar eliminación';

  @override
  String get confirmDeleteSessionMessage =>
      '¿Eliminar esta conversación? Esto no se puede deshacer.';

  @override
  String get delete => 'Eliminar';

  @override
  String get deleteSuccess => 'Eliminado correctamente';

  @override
  String deleteFailed(Object error) {
    return 'Error al eliminar: $error';
  }

  @override
  String daysAgo(Object count) {
    return 'Hace $count días';
  }

  @override
  String get chatHistory => 'Historial de chat';

  @override
  String get enterFullScreenTooltip => 'Entrar en pantalla completa';

  @override
  String get exitFullScreenTooltip => 'Salir de pantalla completa';

  @override
  String get noConversations => 'No hay conversaciones';

  @override
  String loadSessionListFailed(Object error) {
    return 'No se pudo cargar la lista de conversaciones: $error';
  }

  @override
  String yesterdayAt(Object time) {
    return 'Ayer $time';
  }

  @override
  String get newChat => 'Nuevo chat';

  @override
  String messageCount(Object count) {
    return '$count mensajes';
  }

  @override
  String get organize => 'Organizar';

  @override
  String get pkmCategoryProject => 'Proyecto';

  @override
  String get pkmCategoryProjectSubtitle =>
      'Corto plazo · Objetivos · Fechas límite';

  @override
  String get pkmCategoryArea => 'Área';

  @override
  String get pkmCategoryAreaSubtitle =>
      'Largo plazo · Responsabilidad · Estándares';

  @override
  String get pkmCategoryResource => 'Recurso';

  @override
  String get pkmCategoryResourceSubtitle => 'Intereses · Inspiración · Reserva';

  @override
  String get pkmCategoryArchive => 'Archivo';

  @override
  String get pkmCategoryArchiveSubtitle => 'Hecho · Inactivo · Referencia';

  @override
  String get recentChanges => 'Cambios recientes';

  @override
  String get noRecentChangesInThreeDays =>
      'No hay cambios en los últimos 3 días';

  @override
  String get unpinned => 'Sin fijar';

  @override
  String get pinnedStyle => 'Estilo fijado';

  @override
  String operationFailed(Object error) {
    return 'Operación fallida: $error';
  }

  @override
  String get refreshingInsightData =>
      'Actualizando datos de insight; esto puede tardar un momento...';

  @override
  String refreshFailed(Object error) {
    return 'Actualización fallida: $error';
  }

  @override
  String get sortUpdated => 'Orden actualizado';

  @override
  String sortSaveFailed(Object error) {
    return 'No se pudo guardar el orden: $error';
  }

  @override
  String get insightCardDeleted => 'Tarjeta de insight eliminada';

  @override
  String deleteFailedShort(Object error) {
    return 'Eliminación fallida: $error';
  }

  @override
  String get knowledgeInsight => 'Insight de conocimiento';

  @override
  String get completeSort => 'Completar ordenación';

  @override
  String get noKnowledgeInsight => 'No hay insight de conocimiento';

  @override
  String insightProcessingBacklogMessage(Object count) {
    return 'Aún se están procesando $count tareas en segundo plano.';
  }

  @override
  String get insightUnavailableMessage =>
      'Este insight aún se está generando o se actualizó. Actualiza los insights e inténtalo más tarde.';

  @override
  String get artifactOpen => 'Abrir';

  @override
  String get updating => 'Actualizando...';

  @override
  String get update => 'Actualizar';

  @override
  String get enabled => 'Activado';

  @override
  String get disabled => 'Desactivado';

  @override
  String appLockCooldown(Object seconds) {
    return 'Demasiados intentos. Inténtalo de nuevo en $seconds s';
  }

  @override
  String get appLockOn => 'Bloqueo de app activado';

  @override
  String get appLockOff => 'Bloqueo de app desactivado';

  @override
  String get enableAppLockFirst => 'Activa primero el bloqueo de app';

  @override
  String get enterFourDigitPassword => 'Ingresa una contraseña de 4 dígitos';

  @override
  String get passwordSetAndLockOn =>
      'Contraseña establecida y bloqueo de app activado';

  @override
  String get appLockSettings => 'Configuración de bloqueo de app';

  @override
  String get enableAppLock => 'Activar bloqueo de app';

  @override
  String get enableAppLockSubtitle => 'Requiere contraseña al abrir la app';

  @override
  String get enableBiometrics => 'Activar biometría';

  @override
  String get biometricsSubtitle => 'Usa Face ID o Touch ID para desbloquear';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get setFourDigitPassword => 'Establecer contraseña de 4 dígitos';

  @override
  String get reenterPasswordToConfirm =>
      'Vuelve a ingresar la contraseña para confirmar';

  @override
  String get passwordMismatch =>
      'Las contraseñas no coinciden. Inténtalo de nuevo.';

  @override
  String confirmDeleteCharacter(Object name) {
    return '¿Eliminar el personaje \"$name\"? Esto no se puede deshacer.';
  }

  @override
  String get configureAiCharacter => 'Configurar personaje de IA';

  @override
  String get addCharacter => 'Añadir personaje';

  @override
  String get addCharacterSubtitle =>
      'Elige personajes de IA para unirse a tu equipo de insights. Analizarán tus datos de vida desde distintos ángulos.';

  @override
  String get noCharacters => 'No hay personajes';

  @override
  String loadCharacterFailed(Object error) {
    return 'No se pudieron cargar los personajes: $error';
  }

  @override
  String get noTags => 'Sin etiquetas';

  @override
  String get createSuccess => 'Creado correctamente';

  @override
  String get updateSuccess => 'Actualizado correctamente';

  @override
  String saveFailed(Object error) {
    return 'Guardado fallido: $error';
  }

  @override
  String get newCharacter => 'Nuevo personaje';

  @override
  String get editCharacter => 'Editar personaje';

  @override
  String get save => 'Guardar';

  @override
  String get characterName => 'Nombre del personaje';

  @override
  String get characterNameHint => 'Dale un nombre a tu personaje';

  @override
  String get pleaseEnterCharacterName => 'Ingresa el nombre del personaje';

  @override
  String get tagsLabel => 'Etiquetas';

  @override
  String get tagsHint =>
      'p. ej. sabiduría, reconocimiento, visión global\nSepara varias etiquetas con comas';

  @override
  String get characterPersonaLabel => 'Persona del personaje';

  @override
  String get characterPersonaHint =>
      'Incluye persona, guía de estilo, diálogo de ejemplo, filtros de conocimiento, etc.\nUsa ## para encabezados de sección.';

  @override
  String get pleaseEnterCharacterPersona => 'Ingresa la persona del personaje';

  @override
  String permissionRequestError(Object error) {
    return 'Error al solicitar permiso: $error';
  }

  @override
  String get permissionRequiredTitle => 'Permiso requerido';

  @override
  String get permissionPermanentlyDeniedMessage =>
      'Has denegado permanentemente este permiso o el sistema lo requiere. Actívalo en la configuración del sistema.';

  @override
  String get getting => 'Obteniendo...';

  @override
  String get unauthorized => 'No autorizado';

  @override
  String get authorizedGoToSettings =>
      'Autorizado. Ve a la configuración del sistema para cambiarlo.';

  @override
  String get location => 'Ubicación';

  @override
  String get locationPermissionReason =>
      'Para registrar lugares y funciones relacionadas con ubicación';

  @override
  String get photos => 'Fotos';

  @override
  String get photosPermissionReason =>
      'Para seleccionar fotos, guardar imágenes generadas, etc.';

  @override
  String get camera => 'Cámara';

  @override
  String get cameraPermissionReason => 'Para tomar fotos y videos';

  @override
  String get microphone => 'Micrófono';

  @override
  String get microphonePermissionReason =>
      'Para reconocimiento de voz, grabación, etc.';

  @override
  String get calendarPermissionReason =>
      'Para registrar agenda y leer eventos del calendario';

  @override
  String get remindersPermissionReason =>
      'Para registrar y leer tus recordatorios';

  @override
  String get fitnessAndMotion => 'Actividad física y movimiento';

  @override
  String get fitnessPermissionReason =>
      'Para registrar datos de salud y movimiento';

  @override
  String get notification => 'Notificación';

  @override
  String get notificationPermissionReason =>
      'Para enviar agenda y recordatorios importantes';

  @override
  String get colorAgentNotificationPermissionTitle =>
      'Mantener C.O.L.O.R. Agent en segundo plano';

  @override
  String get colorAgentNotificationPermissionMessage =>
      'C.O.L.O.R. Agent se ejecuta localmente en tu dispositivo. Con las notificaciones, C.O.L.O.R. puede mostrar el progreso y seguir procesando después de salir de la app o apagar la pantalla. Si las notificaciones están desactivadas, mantén C.O.L.O.R. abierto en primer plano hasta que la tarea termine.';

  @override
  String get loadDetailFailedRetryShort =>
      'No se pudo cargar el detalle; inténtalo de nuevo más tarde.';

  @override
  String get total => 'Total general';

  @override
  String get estimatedCost => 'Costo estimado';

  @override
  String get byAgent => 'Por Agent';

  @override
  String get timeUpdated => 'Hora actualizada';

  @override
  String updateFailed(Object error) {
    return 'Actualización fallida: $error';
  }

  @override
  String get locationUpdated => 'Ubicación actualizada';

  @override
  String get confirmDeleteCardMessage =>
      '¿Eliminar esta tarjeta? Esto no se puede deshacer.';

  @override
  String get cardDetailNotFound => 'Detalle de tarjeta no encontrado';

  @override
  String get saySomething => 'Di algo...';

  @override
  String get relatedMemories => 'Memorias relacionadas';

  @override
  String get viewMore => 'Ver más';

  @override
  String get relatedRecords => 'Registros relacionados';

  @override
  String get reply => 'Responder';

  @override
  String get replySent => 'Respuesta enviada';

  @override
  String get insightTemplateGalleryTitle => 'Plantillas de tarjetas de insight';

  @override
  String get timelineTemplateGalleryTitle =>
      'Plantillas de tarjetas de línea de tiempo';

  @override
  String get categoryTextual => 'Texto';

  @override
  String get timelineFilterAll => 'TODO';

  @override
  String get insights => 'Insights generados';

  @override
  String get memoryTitle => 'Memoria';

  @override
  String get longTermProfile => 'Perfil a largo plazo';

  @override
  String get recentBuffer => 'Búfer reciente';

  @override
  String errorLoadingMemory(Object error) {
    return 'Error al cargar memoria: $error';
  }

  @override
  String get agentConfiguration => 'Configuración de Agent';

  @override
  String get resetToDefaults => 'Restablecer valores predeterminados';

  @override
  String get resetAllAgentConfigurationsTitle =>
      'Restablecer todas las configuraciones de Agent';

  @override
  String get resetAllAgentConfigurationsMessage =>
      '¿Seguro que quieres restablecer todas las configuraciones de Agent a sus valores predeterminados? Esta acción no se puede deshacer.';

  @override
  String get resetButton => 'Restablecer';

  @override
  String loadDataFailed(Object error) {
    return 'No se pudieron cargar los datos: $error';
  }

  @override
  String saveConfigFailed(Object error) {
    return 'No se pudo guardar la configuración: $error';
  }

  @override
  String get selectLlmClient => 'Seleccionar cliente LLM:';

  @override
  String get agentConfigurationsReset =>
      'Configuraciones de Agent restablecidas';

  @override
  String resetFailed(Object error) {
    return 'No se pudo restablecer: $error';
  }

  @override
  String get modelConfiguration => 'Configuración de modelos';

  @override
  String get resetAllConfigurationsTitle =>
      'Restablecer todas las configuraciones';

  @override
  String get resetAllModelConfigurationsMessage =>
      '¿Seguro que quieres restablecer todas las configuraciones de modelo a sus valores predeterminados? Esta acción no se puede deshacer.';

  @override
  String get modelConfigurationsReset =>
      'Configuraciones de modelo restablecidas';

  @override
  String get cannotDeleteDefaultConfiguration =>
      'No se puede eliminar la configuración predeterminada';

  @override
  String get cannotDeleteConfigurationTitle =>
      'No se puede eliminar la configuración';

  @override
  String configUsedByAgentsMessage(Object agentList) {
    return 'Esta configuración está siendo usada por los siguientes agentes:\n\n$agentList\n\nReasigna estos agentes antes de eliminarla.';
  }

  @override
  String get ok => 'OK';

  @override
  String get deleteConfigurationTitle => 'Eliminar configuración';

  @override
  String confirmDeleteConfigMessage(Object key) {
    return '¿Seguro que quieres eliminar \"$key\"?';
  }

  @override
  String get defaultLabel => 'Predeterminado';

  @override
  String get setAsDefault => 'Establecer como predeterminado';

  @override
  String get invalidJsonInExtraField => 'JSON inválido en el campo Extra';

  @override
  String get keyAlreadyExists => 'La clave ya existe';

  @override
  String get resetConfigurationTitle => 'Restablecer configuración';

  @override
  String get resetConfigurationMessage =>
      '¿Restablecer esta configuración a sus valores iniciales predeterminados? Los cambios actuales se perderán.';

  @override
  String get configurationResetPressSave =>
      'Configuración restablecida. Pulsa Guardar para aplicar.';

  @override
  String get addConfiguration => 'Añadir configuración';

  @override
  String get editConfiguration => 'Editar configuración';

  @override
  String get duplicateConfiguration => 'Duplicar configuración';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get keyIdLabel => 'ID de configuración';

  @override
  String get keyIdHelper =>
      'Nombra esta configuración, por ejemplo deepseek o work-gpt.';

  @override
  String get required => 'Obligatorio';

  @override
  String get clientLabel => 'Proveedor de modelo';

  @override
  String get providerGroupOpenAi => 'OpenAI';

  @override
  String get providerGroupAnthropic => 'Anthropic';

  @override
  String get providerGroupGoogle => 'Google';

  @override
  String get providerGroupOthers => 'Populares';

  @override
  String get providerOpenAiApiKey => 'Clave de API';

  @override
  String get providerOpenAiResponses => 'Clave de API (Responses)';

  @override
  String get providerChatGptOauth => 'ChatGPT Pro/Plus';

  @override
  String get providerClaudeApiKey => 'Clave de API';

  @override
  String get providerBedrockSecret => 'Bedrock Secret';

  @override
  String get providerGemini => 'Gemini';

  @override
  String get providerGeminiOauth => 'Gemini (Google OAuth)';

  @override
  String get providerKimi => 'Kimi (Moonshot)';

  @override
  String get providerQwen => 'Aliyun';

  @override
  String get providerSeed => 'Volcengine';

  @override
  String get providerZhipu => 'Zhipu GLM';

  @override
  String get providerDeepSeek => 'DeepSeek';

  @override
  String get providerMinimax => 'MiniMax';

  @override
  String get providerOpenRouter => 'OpenRouter';

  @override
  String get providerOllama => 'Ollama (local)';

  @override
  String get providerMimo => 'Xiaomi MIMO';

  @override
  String get providerColor => 'Servicio proxy de C.O.L.O.R.';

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
  String get colorSignIn => 'Iniciar sesión';

  @override
  String get colorCreateAccount => 'Crear cuenta';

  @override
  String get colorUsername => 'Nombre de usuario';

  @override
  String get colorPassword => 'Contraseña';

  @override
  String get colorCreateAccountLink => 'Crear cuenta';

  @override
  String get colorSignInLink => 'Iniciar sesión en su lugar';

  @override
  String get colorTopUp => 'Recarga para empezar a usar C.O.L.O.R. AI';

  @override
  String get colorTopUpSuccess => '¡Recarga exitosa!';

  @override
  String get colorFillAllFields => 'Completa todos los campos';

  @override
  String get colorUsernameTooShort =>
      'El nombre de usuario debe tener al menos 6 caracteres';

  @override
  String get colorAuthFailed => 'Autenticación fallida';

  @override
  String get colorPaymentFailed => 'No se pudo crear el pago';

  @override
  String get colorLogout => 'Cerrar sesión';

  @override
  String get colorTopUpButton => 'Recargar';

  @override
  String get colorTopUpChooseAmount => 'Elige un monto';

  @override
  String colorTopUpEstimatedRecords(Object range) {
    return 'Aproximadamente $range registros';
  }

  @override
  String get colorTopUpPlanStarter => 'Inicial';

  @override
  String get colorTopUpPlanEveryday => 'Diario';

  @override
  String get colorTopUpPlanHighVolume => 'Alto volumen';

  @override
  String get colorTopUpPlanCustom => 'Créditos personalizados';

  @override
  String get colorTopUpPlanStarterSubtitle => 'Bueno para probar C.O.L.O.R. AI';

  @override
  String get colorTopUpPlanEverydaySubtitle =>
      'Bueno para organización regular';

  @override
  String get colorTopUpPlanHighVolumeSubtitle => 'Bueno para lotes más grandes';

  @override
  String get colorTopUpPlanCustomSubtitle => 'Ingresa USD 1-10,000';

  @override
  String get colorTopUpCustomEstimate =>
      'La estimación se basa en el monto ingresado';

  @override
  String get colorCustomAmount => 'Monto personalizado';

  @override
  String get colorViewHistory => 'Historial de uso';

  @override
  String colorBalanceLabel(Object amount) {
    return 'Saldo: $amount';
  }

  @override
  String get colorConfirmPassword => 'Confirmar contraseña';

  @override
  String get colorPasswordMismatch => 'Las contraseñas no coinciden';

  @override
  String colorPayAmount(Object amount) {
    return 'Recargar $amount';
  }

  @override
  String get modelIdLabel => 'Modelo';

  @override
  String get modelIdHelper => 'p. ej. gemini-3.1-pro-preview, gpt-4o';

  @override
  String get fetchingModels => 'Obteniendo modelos...';

  @override
  String get fetchModelsButton => 'Obtener modelos';

  @override
  String get enterApiKeyFirst =>
      'Ingresa primero la clave de API para obtener modelos';

  @override
  String get apiKeyLabel => 'Clave de API';

  @override
  String get baseUrlLabel => 'Endpoint de API';

  @override
  String get advancedSettings => 'Configuración avanzada';

  @override
  String get testConnectionSuccess => 'Conexión exitosa';

  @override
  String get testConnectionFailed => 'Conexión fallida';

  @override
  String get testTypeText => 'Texto';

  @override
  String get testTypeVision => 'Visión';

  @override
  String get testButton => 'Probar';

  @override
  String get testing => 'Probando...';

  @override
  String get proxyUrlOptional => 'URL de proxy (opcional)';

  @override
  String get proxyUrlHelper => 'p. ej. http://127.0.0.1:7890';

  @override
  String get temperatureLabel => 'Temperature';

  @override
  String get topPLabel => 'Top P';

  @override
  String get maxTokensLabel => 'Max Tokens';

  @override
  String get extraParamsJson => 'Parámetros extra (JSON)';

  @override
  String get invalidJson => 'JSON inválido';

  @override
  String get warning => 'Configuración incompleta';

  @override
  String get invalidConfigurationWarning =>
      'La configuración aún no está completa (por ejemplo, falta la clave de API o el ID de modelo). Aun así puedes guardarla y configurarla más tarde. ¿Continuar?';

  @override
  String invalidModelConfigDetailed(Object agentId, Object configKey) {
    return 'AI Agent \"$agentId\" necesita una configuración de modelo válida (clave: \"$configKey\") para funcionar. Revisa la configuración del modelo.';
  }

  @override
  String get invalidModelConfigPlain =>
      'Puedes seguir registrando sin IA. Activa la IA cuando quieras que organice y resuma lo que guardas.';

  @override
  String get keepRecording => 'Seguir registrando';

  @override
  String get turnOnAi => 'Activar IA';

  @override
  String get discardChangesTitle => '¿Salir de esta página?';

  @override
  String get discardChangesMessage =>
      'Si hiciste cambios, guárdalos antes de salir.';

  @override
  String get discardButton => 'Descartar';

  @override
  String get chooseLanguage => 'Elegir idioma';

  @override
  String get chooseAvatar => 'Elegir avatar';

  @override
  String get configureNow => 'Configurar ahora';

  @override
  String get modelNotConfiguredBanner =>
      'El modelo de IA aún no está configurado. Configúralo para desbloquear todas las funciones.';

  @override
  String get modelNotConfiguredSubmitHint =>
      'Configura un modelo de IA antes de publicar';

  @override
  String get processingStatus => 'Procesando';

  @override
  String get waitingForNetworkStatus => 'Esperando red';

  @override
  String get failedStatus => 'Fallido';

  @override
  String get failureReason => 'Motivo del fallo';

  @override
  String get unknownError => 'Ocurrió un error desconocido';

  @override
  String get enableFitness => 'Activar Fitness';

  @override
  String get fitnessBannerMessage =>
      'Permite acceso a fitness para registrar tus datos de salud y actividad.';

  @override
  String get fitnessDismissTitle => '¿Omitir acceso a Fitness?';

  @override
  String get fitnessDismissMessage =>
      'Sin permiso de fitness, la app no podrá recopilar automáticamente tus datos de salud para insights y autorregistro.';

  @override
  String get skipAnyway => 'Omitir de todos modos';

  @override
  String get proModelHint =>
      'Este modelo requiere una suscripción ChatGPT Pro/Plus.';

  @override
  String get searchKnowledgeBase => 'Buscar en la base de conocimiento...';

  @override
  String get searchKnowledgeHint =>
      'Ingresa una palabra clave para buscar nombres de archivos o contenido';

  @override
  String noSearchResults(Object query) {
    return 'No se encontraron resultados para \"$query\"';
  }

  @override
  String get onlyMarkdownPreview => 'Solo se admite vista previa de Markdown';

  @override
  String get backupAndRestore => 'Copia de seguridad y restauración';

  @override
  String get createBackup => 'Crear copia de seguridad';

  @override
  String get restoreBackup => 'Restaurar copia de seguridad';

  @override
  String get backupDescription =>
      'Empaqueta todos tus datos (tarjetas, base de conocimiento, insights, configuración) en un archivo .color. Guárdalo en iCloud Drive, Google Drive o cualquier ubicación mediante la hoja de compartir.';

  @override
  String get restoreDescription =>
      'Selecciona un archivo de copia .color para restaurar todos los datos. Esto sobrescribirá los datos actuales.';

  @override
  String get selectBackupFile => 'Seleccionar archivo de copia';

  @override
  String get estimatedSize => 'Tamaño estimado';

  @override
  String get backupComplete => 'Copia de seguridad creada';

  @override
  String backupFailed(Object error) {
    return 'Copia de seguridad fallida: $error';
  }

  @override
  String get confirmRestore => 'Confirmar restauración';

  @override
  String get confirmRestoreMessage =>
      'La restauración sobrescribirá todos los datos actuales, incluidas tarjetas, base de conocimiento, insights y configuración. Esto no se puede deshacer. ¿Continuar?';

  @override
  String get restoreComplete => 'Restauración completa';

  @override
  String get restoreAppliedHint => 'Datos restaurados y recargados.';

  @override
  String get restoreRestartHint =>
      'Los datos se restauraron. Reinicia la app para que todos los cambios surtan efecto.';

  @override
  String restoreFailed(Object error) {
    return 'Restauración fallida: $error';
  }

  @override
  String get invalidBackupFile =>
      'Archivo de copia de seguridad inválido. Selecciona un archivo .color.';

  @override
  String get automaticBackup => 'Copia de seguridad automática';

  @override
  String get autoBackupDescription =>
      'Cuando está activado, C.O.L.O.R. crea como máximo una instantánea local al día después de iniciar o al volver al primer plano.';

  @override
  String get backupSensitiveSettingsHint =>
      'Las claves API, los tokens de inicio de sesión y el bloqueo de la app no se incluyen de forma predeterminada.';

  @override
  String get backupIncludeAiConfigTitle =>
      'Incluir la configuración de IA en las copias de seguridad';

  @override
  String get backupIncludeAiConfigSubtitle =>
      'Si se activa, la configuración de los modelos y las claves API se guardan en texto plano en la copia y se restauran con ella. Guarda las copias en un lugar de confianza.';

  @override
  String get backupLocation => 'Ubicación';

  @override
  String get backupLocationDetails => 'Detalles de ubicación';

  @override
  String get backupLocationSummary => 'Mostrado en la app';

  @override
  String get backupLocationFullPath => 'Ruta completa';

  @override
  String get backupLocationUri => 'URI de acceso a carpeta';

  @override
  String get copyBackupLocationPath => 'Copiar ruta';

  @override
  String get backupLocationCopied => 'Ubicación de copia copiada';

  @override
  String androidBackupLocationSelected(Object folderName) {
    return 'Carpeta seleccionada: $folderName';
  }

  @override
  String get iosICloudBackupLocation => 'iCloud Drive > C.O.L.O.R. > Backups';

  @override
  String get iosAppDocumentsBackupLocation =>
      'Archivos > En mi iPhone > C.O.L.O.R. > Backups';

  @override
  String get autoBackupStatus => 'Estado';

  @override
  String get noAutoBackupYet => 'Aún no hay copia automática';

  @override
  String lastBackupAt(Object time) {
    return 'Última copia: $time';
  }

  @override
  String get autoBackupRetention => 'Retención';

  @override
  String autoBackupRetentionDays(Object days) {
    return '$days días';
  }

  @override
  String get autoBackupRetentionForever => 'Conservar para siempre';

  @override
  String get autoBackupMaxSize => 'Límite de almacenamiento';

  @override
  String autoBackupRetentionLimitHint(Object size) {
    return 'La limpieza automática mantiene las instantáneas automáticas por debajo de $size. Las instantáneas de seguridad y exportaciones manuales se conservan por separado.';
  }

  @override
  String get createSnapshotNow => 'Hacer copia ahora';

  @override
  String get backupLocationMenu => 'Cambiar ubicación';

  @override
  String get defaultBackupLocation => 'Carpeta de copia predeterminada';

  @override
  String get defaultBackupLocationAndroidDesc =>
      'Usa la carpeta externa específica de la app C.O.L.O.R.. No requiere permiso de almacenamiento.';

  @override
  String get chooseBackupLocation => 'Elegir carpeta de copia';

  @override
  String get chooseBackupLocationAndroidDesc =>
      'Elige una carpeta con el selector del sistema de Android y concede acceso persistente a C.O.L.O.R..';

  @override
  String get storedBackups => 'Copias guardadas';

  @override
  String get noStoredBackups =>
      'Las copias automáticas aparecerán aquí después de la primera instantánea.';

  @override
  String get backupTypeAutoSnapshot => 'Instantánea automática';

  @override
  String get backupTypeSafetySnapshot => 'Instantánea de seguridad';

  @override
  String get backupTypeManualBackup => 'Copia manual';

  @override
  String get refresh => 'Actualizar';

  @override
  String get restoreThisBackup => 'Restaurar esta copia';

  @override
  String get deleteThisBackup => 'Eliminar esta copia';

  @override
  String get confirmDeleteBackup => '¿Eliminar copia?';

  @override
  String confirmDeleteBackupMessage(Object fileName) {
    return '¿Eliminar $fileName? Esto elimina el archivo de copia guardado y no se puede deshacer.';
  }

  @override
  String backupDeleted(Object fileName) {
    return 'Copia eliminada: $fileName';
  }

  @override
  String backupDeleteFailed(Object error) {
    return 'No se pudo eliminar la copia: $error';
  }

  @override
  String get creatingSafetySnapshot => 'Creando instantánea de seguridad...';

  @override
  String autoBackupCreated(Object fileName) {
    return 'Instantánea creada: $fileName';
  }

  @override
  String backupLocationFailed(Object error) {
    return 'No se pudo actualizar la ubicación de copia: $error';
  }

  @override
  String get backupImportCreatedAt => 'Creado';

  @override
  String get backupImportSourceVersion => 'Versión de origen';

  @override
  String get backupImportFlavor => 'Build';

  @override
  String get backupLegacyFormat => 'Copia heredada (sin manifest)';

  @override
  String get restoreInProgress => 'Restaurando copia...';

  @override
  String get dataStorage => 'Almacenamiento de datos';

  @override
  String get dataStorageDescriptionAndroid =>
      'Elige una carpeta personalizada para guardar tu espacio de trabajo. Los datos se conservan al reinstalar la app.';

  @override
  String get dataStorageDescriptionIOS =>
      'Activa iCloud para sincronizar tu espacio de trabajo entre dispositivos y conservar datos al reinstalar la app.';

  @override
  String get storageLocationApp => 'Almacenamiento de la app';

  @override
  String get storageLocationAppDesc =>
      'Los datos se almacenan dentro de la app y se eliminarán al desinstalarla.';

  @override
  String get storageLocationCustom =>
      'Almacenamiento del dispositivo (carpeta personalizada)';

  @override
  String get storageLocationCustomDesc =>
      'Guarda datos en una carpeta que elijas. Los datos persisten al reinstalar si la carpeta permanece.';

  @override
  String get storageLocationICloud => 'Guardar en iCloud';

  @override
  String get storageLocationICloudDesc =>
      'Sincroniza tu espacio de trabajo entre dispositivos Apple. Los datos permanecen después de reinstalar.';

  @override
  String storageLocationCurrent(Object location) {
    return 'Actual: $location';
  }

  @override
  String get icloudRequiresCapability =>
      'Inicia sesión en iCloud y activa iCloud Drive para usar almacenamiento de iCloud.';

  @override
  String get loadingFromICloud => 'Restaurando datos desde iCloud…';

  @override
  String get switchingToICloud => 'Cambiando a almacenamiento de iCloud…';

  @override
  String get switchingStorage => 'Cambiando almacenamiento…';

  @override
  String get customFolderAccessDenied =>
      'No se puede leer ni escribir en esta carpeta. Concede permiso de almacenamiento o elige otra ubicación.';

  @override
  String get configured => 'Configurado';

  @override
  String get apiKeyNotSet =>
      'Clave de API no configurada — toca para configurar';

  @override
  String get bottomNavTimeline => 'Línea de tiempo';

  @override
  String get bottomNavLibrary => 'Biblioteca';

  @override
  String get aiGeneratedLabel => 'Generado por IA';

  @override
  String sourceTraceWithCount(Object count) {
    return 'TRAZA DE FUENTE ($count)';
  }

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountDesc =>
      'Eliminar permanentemente todos los datos locales y restablecer la app.';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar cuenta?';

  @override
  String get deleteAccountConfirmMessage =>
      'Esto eliminará permanentemente todos tus datos, incluidas tarjetas de línea de tiempo, base de conocimiento, grabaciones y configuración. Esta acción no se puede deshacer.';

  @override
  String deleteAccountTypeName(Object name) {
    return 'Escribe \"$name\" para confirmar';
  }

  @override
  String get deleteAccountTypeHint =>
      'Ingresa tu nombre de usuario para confirmar';

  @override
  String get llmConsentTitle => 'Consentimiento para compartir datos';

  @override
  String llmConsentMessage(Object provider) {
    return 'Para activar funciones de IA, C.O.L.O.R. necesita enviar tus datos a $provider para procesarlos. Esto incluye:\n\n• Texto que ingreses (notas, transcripciones de voz)\n• Metadatos de fotos y texto extraído (OCR)\n• Resúmenes de salud y actividad física\n• Contenido de tarjetas de línea de tiempo\n\nTus datos se envían directamente desde tu dispositivo a $provider. C.O.L.O.R. no almacena ni retransmite tus datos a través de ningún otro servidor.\n\nRevisa la política de privacidad de $provider para saber cómo manejan tus datos.\n\n¿Aceptas enviar tus datos a $provider para procesamiento de IA?';
  }

  @override
  String get llmConsentAgree => 'Acepto';

  @override
  String get llmConsentDecline => 'Rechazar';

  @override
  String get customAgents => 'Agentes personalizados';

  @override
  String get noCustomAgents => 'No hay agentes personalizados configurados.';

  @override
  String get deleteAgent => 'Eliminar Agent';

  @override
  String deleteAgentConfirm(Object name) {
    return '¿Eliminar el Agent personalizado \"$name\"?';
  }

  @override
  String get deleted => 'Eliminado';

  @override
  String get saved => 'Guardado';

  @override
  String get newAgent => 'Nuevo Agent';

  @override
  String get editAgent => 'Editar Agent';

  @override
  String get agentName => 'Nombre del Agent';

  @override
  String get agentNameHint => 'my-custom-agent';

  @override
  String get agentNameRequired => 'Obligatorio';

  @override
  String get agentNameInvalid => 'Solo letras, números y guiones';

  @override
  String get agentNameExists => 'El nombre ya existe';

  @override
  String get hostAgentType => 'Tipo de Agent host';

  @override
  String get skillDirectory => 'Directorio de Skill';

  @override
  String get skillDirInvalid =>
      'Debe ser una ruta relativa (sin / inicial ni ..)';

  @override
  String get workingDirectory => 'Directorio de trabajo (opcional)';

  @override
  String get workingDirectoryHint =>
      'Déjalo vacío para usar el valor predeterminado del espacio de trabajo';

  @override
  String get llmConfig => 'Configuración LLM';

  @override
  String get eventType => 'Tipo de evento';

  @override
  String get executionMode => 'Modo de ejecución';

  @override
  String get executionModeAsync => 'Asíncrono';

  @override
  String get executionModeSync => 'Síncrono';

  @override
  String get dependsOn => 'Depende de';

  @override
  String get dependsOnHint => 'Seleccionar dependencias';

  @override
  String get priority => 'Prioridad';

  @override
  String get maxRetries => 'Reintentos máximos';

  @override
  String get systemPromptLabel => 'Prompt del sistema (opcional)';

  @override
  String get systemPromptHint =>
      'Instrucciones adicionales añadidas al prompt del Agent host';

  @override
  String get eventSerializer => 'Serializador de eventos';

  @override
  String get eventSerializerDefault => 'Predeterminado (XML)';

  @override
  String get enabledLabel => 'Activado';

  @override
  String get skillsManagement => 'Gestión de Skills';

  @override
  String get skillsManagementEmpty => 'Aún no hay Skills';

  @override
  String get downloadSkill => 'Descargar Skill';

  @override
  String get downloadFile => 'Descargar archivo';

  @override
  String get downloading => 'Descargando...';

  @override
  String get downloadSuccess => 'Skill descargada correctamente';

  @override
  String downloadFailed(Object error) {
    return 'Descarga fallida: $error';
  }

  @override
  String get deleteConfirm => 'Confirmar eliminación';

  @override
  String deleteConfirmMessage(String name) {
    return '¿Seguro que quieres eliminar \"$name\"?';
  }

  @override
  String get invalidUrl => 'Ingresa una URL válida';

  @override
  String get urlHint => 'https://example.com/skill.zip';

  @override
  String get newFolder => 'Nueva carpeta';

  @override
  String get newFile => 'Nuevo archivo';

  @override
  String get folderName => 'Nombre de carpeta';

  @override
  String get fileName => 'Nombre de archivo';

  @override
  String get nameRequired => 'El nombre es obligatorio';

  @override
  String get nameInvalid => 'El nombre no puede contener / ni ..';

  @override
  String createFailed(Object error) {
    return 'Creación fallida: $error';
  }

  @override
  String get fileContent => 'Contenido del archivo';

  @override
  String get saveSuccess => 'Guardado correctamente';

  @override
  String downloadToCurrentDir(String dir) {
    return 'El zip se extraerá en el directorio actual: $dir';
  }

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicyDesc => 'Cómo maneja C.O.L.O.R. tus datos';

  @override
  String get llmAuthError =>
      'La autenticación de API falló. Revisa tu configuración de LLM en Configuración.';

  @override
  String get llmBadRequestError =>
      'El proveedor LLM rechazó la solicitud. Es posible que el formato de entrada no sea compatible con el modelo actual.';

  @override
  String get llmRateLimitError =>
      'Se superó el límite de uso de API. Inténtalo de nuevo más tarde.';

  @override
  String get llmServerError =>
      'El servicio LLM no está disponible temporalmente. Inténtalo de nuevo más tarde.';

  @override
  String get llmNetworkError =>
      'La conexión de red falló. Revisa tu conexión a internet.';

  @override
  String get llmUnknownError =>
      'Ocurrió un error inesperado al procesar tu contenido.';

  @override
  String get llmErrorDialogTitle => 'Procesamiento fallido';

  @override
  String get goToModelConfig => 'Ir a Configuración';

  @override
  String get speechModelDownloadTitle => 'Descargar modelo de voz';

  @override
  String speechModelDownloadDesc(Object sizeMB) {
    return 'Se requiere una descarga única del modelo (~${sizeMB}MB).\n\nUna vez descargado, la transcripción se ejecuta completamente en el dispositivo.';
  }

  @override
  String get speechModelStartDownload => 'Iniciar descarga';

  @override
  String get speechModelChooseSource => 'Elige fuente de descarga:';

  @override
  String get speechModelChinaMirror =>
      '🇨🇳 Espejo de China (más rápido en CN)';

  @override
  String get speechModelGithub => '🌐 GitHub (global)';

  @override
  String get speechModelDownloading => 'Descargando modelo...';

  @override
  String get speechModelConnecting => 'Conectando...';

  @override
  String get deleteSpeechModel => 'Eliminar modelo de voz';

  @override
  String get confirmDeleteSpeechModelMessage =>
      '¿Eliminar los archivos descargados del modelo local de reconocimiento de voz? Se descargarán de nuevo la próxima vez que se use voz a texto local.';

  @override
  String get speechModelDeletedSuccess =>
      'Archivos del modelo de voz eliminados';

  @override
  String get speechModelNotDownloaded =>
      'No se encontraron archivos descargados del modelo de voz';

  @override
  String speechModelDeleteFailed(Object error) {
    return 'No se pudieron eliminar los archivos del modelo de voz: $error';
  }

  @override
  String get speechNoResult => 'No se detectó voz';

  @override
  String get useLocalSpeechToTextTitle => 'Usar voz a texto local';

  @override
  String get useLocalSpeechToTextDesc =>
      'Cuando está activado, el audio se transcribe en el dispositivo antes de enviarse; es útil para modelos que no admiten entrada de audio. Cuando está desactivado, el audio original se envía directamente al modelo.';

  @override
  String get localSpeechModelTitle => 'Modelo de voz';

  @override
  String get localSpeechModelSenseVoice => 'SenseVoice';

  @override
  String get localSpeechModelWhisper => 'Multilingüe';

  @override
  String get localSpeechLanguageTitle => 'Idioma hablado';

  @override
  String get localSpeechLanguageAuto => 'Auto';

  @override
  String get localSpeechLanguageUnsupported =>
      'Este modelo del dispositivo no cubre ese idioma. Multilingüe incluye alemán y otros idiomas europeos. SenseVoice cubre chino, inglés, japonés, coreano y cantonés.';

  @override
  String get analyzeVocalToneTitle => 'Analizar el tono de voz';

  @override
  String get analyzeVocalToneDesc =>
      'Apagado por defecto. Al activarlo, se añade una nota corta sobre el ánimo y la energía al borrador de voz antes de enviarlo. Un modelo en el dispositivo se queda en el dispositivo. El audio va a tu modelo configurado solo cuando ese modelo del dispositivo no tiene una marca de tono.';

  @override
  String vocalToneLine(String mood, String energy) {
    return 'Tono de voz: $mood, $energy.';
  }

  @override
  String get vocalToneMoodHappy => 'alegre';

  @override
  String get vocalToneMoodSad => 'triste';

  @override
  String get vocalToneMoodAngry => 'enfadado';

  @override
  String get vocalToneMoodCalm => 'calmado';

  @override
  String get vocalToneMoodTense => 'tenso';

  @override
  String get vocalToneMoodDispleased => 'disgustado';

  @override
  String get vocalToneMoodSurprised => 'sorprendido';

  @override
  String get vocalToneMoodLaughter => 'risa';

  @override
  String get vocalToneMoodCrying => 'llanto';

  @override
  String get vocalToneEnergyLow => 'energía baja';

  @override
  String get vocalToneEnergySteady => 'energía estable';

  @override
  String get vocalToneEnergyHigh => 'energía alta';

  @override
  String get pendingAiProcessingHint => 'Configurar modelo de IA para procesar';

  @override
  String get visionBadge => 'Visión';

  @override
  String get notMultimodalHint =>
      'C.O.L.O.R. depende de capacidades de modelos multimodales para el análisis de medios. Si tus registros contienen imágenes, asegúrate de que el modelo configurado admita entrada de imagen.';

  @override
  String get defaultModelPrefix => 'Predeterminado';

  @override
  String get recommendedBadge => 'Recomendado';

  @override
  String get readOnlyBadge => 'CHAT';

  @override
  String get switchCompanion => 'Cambiar compañero';

  @override
  String get personaChatInputHint => 'Escribe un mensaje...';

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get yesterday => 'Ayer';

  @override
  String get showInsightTextTitle =>
      'Mostrar comentario de insight de C.O.L.O.R.';

  @override
  String get showInsightTextDesc =>
      'Si se muestra el insight de C.O.L.O.R. como comentario fijado en la sección de comentarios del detalle de la tarjeta.';

  @override
  String get enableCharacterAutonomyTitle => 'Percepción y contacto proactivo';

  @override
  String get enableCharacterAutonomyDesc =>
      'Permite que tu acompañante recuerde las nuevas entradas en segundo plano y decida cuándo escribirte.';

  @override
  String get enableCharacterCommentTitle =>
      'Comentario automático de personaje';

  @override
  String get enableCharacterCommentDesc =>
      'Los personajes comentan automáticamente en registros nuevos.';

  @override
  String get maxCommentCharactersTitle => 'Máximo de personajes comentando';

  @override
  String get maxCommentCharactersDesc =>
      'Cuántos personajes pueden comentar en cada registro.';

  @override
  String replyTo(String name) {
    return 'Responder a $name';
  }

  @override
  String get cdnSignalsComments => 'Nueva respuesta recibida';

  @override
  String get cdnSignalsInsight => 'Nuevo insight generado';

  @override
  String get cdnSignalsBoth => 'Nueva respuesta e insight';

  @override
  String get untitledCard => 'Tarjeta sin título';

  @override
  String get locationContextTitle => 'Contexto de ubicación';

  @override
  String get locationContextDescription =>
      'Contexto de ciudad y barrio actuales para chat con Agent';

  @override
  String get locationContextAttachTitle => 'Adjuntar ubicación actual al chat';

  @override
  String get locationContextAttachDesc =>
      'Usa el GPS del dispositivo y geocodificación inversa para proporcionar ciudad, distrito y barrio al Agent.';

  @override
  String get reverseGeocodingProvider => 'Proveedor de geocodificación inversa';

  @override
  String get amapProviderName => 'Amap';

  @override
  String get amapApiKey => 'Clave de API de Amap';

  @override
  String get amapGcj02Note =>
      'Amap usa coordenadas GCJ-02. El GPS del dispositivo se convierte antes de la geocodificación inversa.';

  @override
  String get contextGranularity => 'Granularidad de contexto';

  @override
  String get granularityCity => 'Ciudad';

  @override
  String get granularityDistrict => 'Distrito';

  @override
  String get granularityNeighborhood => 'Barrio';

  @override
  String get granularityStreet => 'Calle';

  @override
  String get granularityFullAddress => 'Candidato de dirección completa';

  @override
  String get locationFreshness => 'Actualidad de ubicación';

  @override
  String minutesShort(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get oneHour => '1 hora';

  @override
  String get testCurrentLocation => 'Probar ubicación actual';

  @override
  String locationTestFailed(String error) {
    return 'Falló: $error';
  }

  @override
  String get locationDebugGps => 'GPS';

  @override
  String get locationDebugReverseGeocode => 'Geocodificación inversa';

  @override
  String get locationDebugProvider => 'Proveedor';

  @override
  String get locationDebugAgentContext => 'Contexto de Agent';

  @override
  String get locationDebugSource => 'Fuente';

  @override
  String get locationDebugAddressSummary => 'Resumen de dirección';

  @override
  String get locationDebugFullAddress => 'Dirección completa';

  @override
  String get locationDebugCoordinates => 'Coordenadas';

  @override
  String get locationDebugAccuracy => 'Precisión';

  @override
  String get locationDebugReason => 'Motivo';

  @override
  String get locationDebugOk => 'OK';

  @override
  String get locationDebugUnavailable => 'no disponible';

  @override
  String get locationDebugInjected => 'inyectado';

  @override
  String get locationDebugNotInjected => 'no inyectado';

  @override
  String get locationStatusUpdatedAt => 'Actualizado';

  @override
  String get locationStatusSuccessTitle => 'La ubicación actual está lista';

  @override
  String get locationStatusSuccessBody =>
      'C.O.L.O.R. puede adjuntar este resumen de ubicación cuando el contexto de ubicación sea relevante.';

  @override
  String get locationStatusApproximateTitle => 'Solo ubicación aproximada';

  @override
  String get locationStatusApproximateBody =>
      'La precisión parece de nivel ciudad o zona. Puedes seguir usándola o activar Ubicación precisa en la configuración del sistema para un contexto más ajustado.';

  @override
  String get locationStatusServiceDisabledTitle =>
      'La ubicación del sistema está desactivada';

  @override
  String get locationStatusServiceDisabledBody =>
      'C.O.L.O.R. solo usa el GPS del dispositivo y no inferirá ubicación por red o IP. En Android, abre Ajustes de ubicación; en iOS, activa Ajustes > Privacidad y seguridad > Servicios de ubicación.';

  @override
  String get locationStatusPermissionDeniedTitle =>
      'Se necesita permiso de ubicación';

  @override
  String get locationStatusPermissionDeniedBody =>
      'Permite que C.O.L.O.R. use ubicación al probar o cuando el contexto de ubicación sea necesario. No se solicita acceso permanente.';

  @override
  String get locationStatusPermissionForeverTitle =>
      'El permiso de ubicación está bloqueado';

  @override
  String get locationStatusPermissionForeverBody =>
      'Abre la configuración de la app y permite ubicación para C.O.L.O.R.. En iOS, basta con Mientras se usa la app.';

  @override
  String get locationStatusDisabledTitle =>
      'El contexto de ubicación está desactivado';

  @override
  String get locationStatusDisabledBody =>
      'Activa el interruptor de arriba y guarda cuando quieras que C.O.L.O.R. adjunte ubicación del dispositivo al contexto de Agent.';

  @override
  String get locationStatusGeocodeUnavailableTitle =>
      'El GPS funciona, pero falló la búsqueda de dirección';

  @override
  String get locationStatusGeocodeUnavailableBody =>
      'C.O.L.O.R. tiene coordenadas, pero no inyectará contexto solo de GPS al Agent. Revisa el proveedor de geocodificación inversa e inténtalo de nuevo.';

  @override
  String get locationStatusUnavailableTitle => 'Ubicación no disponible';

  @override
  String get locationStatusUnavailableBody =>
      'Revisa los servicios de ubicación del sistema y el permiso de la app, luego prueba de nuevo.';

  @override
  String get allowLocationPermissionButton => 'Permitir permiso de ubicación';

  @override
  String get openAppSettingsButton => 'Abrir configuración de la app';

  @override
  String get openLocationSettingsButton => 'Abrir ajustes de ubicación';

  @override
  String get locationSettingsOpenFailed =>
      'No se pudo abrir la configuración del sistema.';

  @override
  String locationActionFailed(String error) {
    return 'Acción de ubicación fallida: $error';
  }

  @override
  String get settingsSearchPlaceholder => 'Buscar configuración...';

  @override
  String get settingsSearchEmpty => 'No se encontraron ajustes coincidentes';

  @override
  String get importCharacterCard => 'Importar personaje / habilidad';

  @override
  String get firstMessageLabel => 'Primer mensaje';

  @override
  String get firstMessageHint =>
      'Saludo enviado en la primera conversación (opcional)';

  @override
  String get systemPromptOverrideLabel =>
      'Sobrescritura del prompt del sistema';

  @override
  String get systemPromptOverrideHint =>
      'Sobrescribe el prompt del sistema predeterminado (avanzado, opcional)';

  @override
  String get postHistoryInstructionsLabel =>
      'Instrucciones posteriores al historial';

  @override
  String get postHistoryInstructionsHint =>
      'Instrucciones inyectadas después del historial de chat y antes de la respuesta (opcional)';

  @override
  String get mesExampleLabel => 'Ejemplos de mensajes';

  @override
  String get mesExampleHint =>
      'Diálogos de ejemplo que muestran el estilo del personaje (opcional)';

  @override
  String get worldBookTitle => 'World Book';

  @override
  String get worldBookSubtitle =>
      'Conocimiento de fondo inyectado cuando se activan palabras clave';

  @override
  String get characterMemoryTitle => 'Memoria del personaje';

  @override
  String get characterMemorySubtitle =>
      'Dinámicas de relación y memorias de interacción entre personaje y usuario';

  @override
  String get addTooltip => 'Añadir';

  @override
  String get constantBadge => 'Constante';

  @override
  String worldEntryFallbackName(Object index) {
    return 'Entrada $index';
  }

  @override
  String keywordsPrefix(Object keys) {
    return 'Palabras clave: $keys';
  }

  @override
  String memoryFallbackName(Object index) {
    return 'Memoria $index';
  }

  @override
  String get addWorldEntry => 'Añadir entrada de World Book';

  @override
  String get editWorldEntry => 'Editar entrada de World Book';

  @override
  String get commentTitleLabel => 'Comentario / Título';

  @override
  String get entryDescriptionHint => 'Descripción de entrada (opcional)';

  @override
  String get triggerKeywordsLabel => 'Palabras clave activadoras';

  @override
  String get triggerKeywordsHint =>
      'Separadas por comas, p. ej.: magia, hechizo';

  @override
  String get contentLabel => 'Contenido';

  @override
  String get worldEntryContentHint =>
      'Conocimiento de fondo inyectado cuando se activan palabras clave';

  @override
  String get enabledCheckbox => 'Activado';

  @override
  String get addMemory => 'Añadir memoria';

  @override
  String get editMemory => 'Editar memoria';

  @override
  String get memoryLabelField => 'Etiqueta';

  @override
  String get memoryLabelHint =>
      'Identificador único, p. ej.: preferencia de nombre';

  @override
  String get memoryContentHint => 'Contenido de memoria';

  @override
  String get salienceLabel => 'Relevancia: ';

  @override
  String get labelCannotBeEmpty => 'La etiqueta no puede estar vacía';

  @override
  String importSuccess(Object name) {
    return '$name importado correctamente';
  }

  @override
  String importFailed(Object error) {
    return 'Importación fallida: $error';
  }

  @override
  String get skillDescriptionLabel => 'Resumen de la habilidad';

  @override
  String skillReferencesCount(Object count) {
    return '$count archivos de referencia (se guardan en el espacio de trabajo del personaje tras importar y se leen cuando hace falta)';
  }

  @override
  String get supportedFormats => 'Formatos admitidos';

  @override
  String get tavernImportDescription =>
      '• Tarjetas de personaje SillyTavern V2 (.json)\n• Imágenes PNG con tarjetas incrustadas (.png)\n\nCampos como persona, World Book, etc. se mapearán automáticamente al formato de personaje de C.O.L.O.R..\n• Habilidades de personalidad (.md / .zip con SKILL.md)\n\nLos campos como persona y world book se asignan automáticamente al formato de C.O.L.O.R.; los archivos de habilidad se convierten en un personaje y sus referencias se guardan en su espacio de trabajo.';

  @override
  String get pickCharacterFile => 'Elegir archivo de personaje';

  @override
  String get repickFile => 'Elegir otro archivo';

  @override
  String get personaSettingSection => 'Persona';

  @override
  String get systemPromptSection => 'Prompt del sistema';

  @override
  String worldEntriesCount(Object count) {
    return 'World Book: $count entradas';
  }

  @override
  String fileLabel(Object filename) {
    return 'Archivo: $filename';
  }

  @override
  String conflictWarning(Object names) {
    return 'Ya existe un personaje con el mismo nombre: $names. Importar creará un nuevo personaje sin sobrescribir los existentes.';
  }

  @override
  String get setPrimaryCompanionTitle => 'Establecer como compañero principal';

  @override
  String get setPrimaryCompanionSubtitle =>
      'Establecer automáticamente como tu compañero principal después de importar';

  @override
  String get confirmImport => 'Confirmar importación';

  @override
  String get chatBackground => 'Fondo de chat';

  @override
  String get chooseChatBackgroundImage => 'Elegir imagen de fondo';

  @override
  String get earlyUpdateSettingsTitle => 'Actualizaciones de acceso Early';

  @override
  String get earlyUpdateSettingsDesc =>
      'Busca en los pre-lanzamientos de GitHub el APK Early correspondiente, descárgalo y entrégalo al instalador de Android.';

  @override
  String get earlyUpdateUnsupported =>
      'Las actualizaciones Early solo están disponibles en la build Android Early.';

  @override
  String get earlyUpdateAutoCheckTitle =>
      'Comprobar actualizaciones automáticamente';

  @override
  String get earlyUpdateAutoCheckDesc =>
      'Comprobar al iniciar como máximo una vez cada 12 horas.';

  @override
  String get earlyUpdateWifiOnlyTitle => 'Descargar solo con Wi-Fi';

  @override
  String get earlyUpdateWifiOnlyDesc =>
      'Omitir descargas de actualización al usar datos móviles.';

  @override
  String get earlyUpdateAutoInstallTitle =>
      'Descargar e instalar automáticamente';

  @override
  String get earlyUpdateAutoInstallDesc =>
      'Cuando se encuentre una nueva build, descargarla y abrir automáticamente el instalador de Android.';

  @override
  String get earlyUpdateCheckNow => 'Comprobar ahora';

  @override
  String get earlyUpdateChecking => 'Comprobando pre-lanzamientos de GitHub...';

  @override
  String get earlyUpdateSkippedMobile =>
      'Omitido porque las descargas solo con Wi-Fi están activadas.';

  @override
  String get earlyUpdateNoUpdate => 'Ya tienes la build Early más reciente.';

  @override
  String earlyUpdateFound(Object version, Object build) {
    return 'La build Early $version+$build está disponible.';
  }

  @override
  String get earlyUpdateDownloadAndInstall => 'Descargar e instalar';

  @override
  String get earlyUpdateDownloadInProgress => 'Descargando actualización...';

  @override
  String earlyUpdateDownloadingPercent(Object percent) {
    return 'Descargando actualización: $percent%';
  }

  @override
  String get earlyUpdateDownloadReadyToInstall =>
      'Paquete de actualización descargado. Listo para instalar.';

  @override
  String get earlyUpdateInstallDownloadedPackage =>
      'Instalar paquete descargado';

  @override
  String get earlyUpdateClearDownloadedPackage => 'Borrar paquete descargado';

  @override
  String get earlyUpdateClearDownloadedPackageSuccess =>
      'Paquete de actualización descargado borrado.';

  @override
  String get earlyUpdateInstallStarted => 'Instalador de Android abierto.';

  @override
  String get earlyUpdateInstallPermissionRequired =>
      'Permite que C.O.L.O.R. instale apps desconocidas y luego toca descargar e instalar otra vez.';

  @override
  String earlyUpdateLastChecked(Object time) {
    return 'Última comprobación: $time';
  }

  @override
  String earlyUpdateCheckFailed(Object error) {
    return 'Error al comprobar actualización: $error';
  }

  @override
  String get earlyUpdateDialogTitle => 'Actualización Early disponible';

  @override
  String get earlyUpdateReleaseNotes => 'Notas de la versión';

  @override
  String get dismissAllNotifications => 'Borrar todo';

  @override
  String get dismissByType => 'Borrar por tipo';

  @override
  String get dismissTypeSystemAction => 'Recordatorios y eventos';

  @override
  String get dismissTypeClarification => 'Aclaraciones';

  @override
  String get dismissTypeCardUpdate => 'Actualizaciones de tarjetas';

  @override
  String dismissedCount(Object count) {
    return '$count borrado(s)';
  }

  @override
  String get dataImportTitle => 'Importar archivos';

  @override
  String get dataImportSettingsDescription =>
      'Trae archivos antiguos a C.O.L.O.R. y decide después si quieres organizarlos.';

  @override
  String get dataImportDescription =>
      'Elige notas antiguas, registros exportados, documentos o archivos ZIP. C.O.L.O.R. guarda primero una copia y no modifica los originales. Después podrás decidir si quieres que C.O.L.O.R. te ayude a organizarlos.';

  @override
  String get dataImportSelectFiles => 'Elegir archivos para importar';

  @override
  String get dataImportImporting => 'Guardando archivos...';

  @override
  String get dataImportSuccess => 'Archivos guardados en C.O.L.O.R.';

  @override
  String get dataImportOnlyStored =>
      'Archivos guardados. No se inició organización.';

  @override
  String get dataImportQueued =>
      'C.O.L.O.R. organizará esta importación en segundo plano.';

  @override
  String get dataImportResultTitle => 'Importación completada';

  @override
  String dataImportResultSummary(Object count) {
    return 'Se guardaron $count archivos. Puedes organizarlos ahora o conservarlos como material original.';
  }

  @override
  String dataImportRenamedConflicts(Object count) {
    return '$count elementos tenían el mismo nombre y se renombraron para no sobrescribir nada.';
  }

  @override
  String dataImportSkippedUnsafeEntries(Object count) {
    return 'Se omitieron $count elementos inusuales del archivo comprimido; el resto se importó normalmente.';
  }

  @override
  String get dataImportChooseProcessing => 'Organizar estos archivos';

  @override
  String get dataImportProcessTitle => '¿Organizar esta importación?';

  @override
  String dataImportProcessPrompt(Object count) {
    return 'Importaste $count archivos. Elige si C.O.L.O.R. debe organizarlos ahora o solo conservar los originales.';
  }

  @override
  String get dataImportProcessKnowledgeBase =>
      'Organizar en la base de conocimiento';

  @override
  String get dataImportProcessKnowledgeBaseDesc =>
      'Ideal para documentos, notas, material de proyectos y referencias. C.O.L.O.R. extraerá información útil y la agrupará para usarla después.';

  @override
  String get dataImportProcessTimelineCards =>
      'Crear registros de línea de tiempo';

  @override
  String get dataImportProcessTimelineCardsDesc =>
      'Ideal para diarios, chats, historial de actividad y exportaciones antiguas. C.O.L.O.R. convertirá el contenido con fechas en registros cuando tenga sentido.';

  @override
  String get dataImportImpactNone =>
      'C.O.L.O.R. solo conservará estos archivos originales. No se iniciará organización con IA.';

  @override
  String get dataImportImpactKnowledgeBase =>
      'C.O.L.O.R. leerá estos archivos y organizará la información útil a largo plazo en la base de conocimiento. No creará registros de línea de tiempo de forma proactiva.';

  @override
  String get dataImportImpactTimelineCards =>
      'C.O.L.O.R. leerá estos archivos y creará registros de línea de tiempo para eventos o historial con fecha cuando corresponda. No organizará proactivamente la base de conocimiento.';

  @override
  String get dataImportImpactBoth =>
      'C.O.L.O.R. intentará crear registros de línea de tiempo y organizar información reutilizable en la base de conocimiento. Es lo más adecuado para un archivo personal completo.';

  @override
  String get dataImportFinish => 'Solo guardar';

  @override
  String get noImages => 'Sin imágenes';

  @override
  String get noMessages => 'Sin mensajes';

  @override
  String get sketchContent => 'Contenido del boceto';

  @override
  String get emptyFolder => 'Carpeta vacía';

  @override
  String get usernameAlreadyTaken => 'Ese nombre de usuario ya existe';

  @override
  String get registrationFailed => 'Error al registrarse';

  @override
  String get loginFailed => 'Error al iniciar sesión';

  @override
  String get paymentCreationFailed => 'No se pudo iniciar el pago';

  @override
  String get completePayment => 'Completar pago';

  @override
  String get commentReplyToYou => 'Tú';

  @override
  String get commentAuthorUser => 'Usuario';

  @override
  String get commentAuthorAi => 'IA';

  @override
  String get authorizationCancelled => 'Autorización cancelada';

  @override
  String timelineWeekNumberLabel(Object week) {
    return 'Semana $week';
  }

  @override
  String get timelineWeekLabel => 'Semana';

  @override
  String get eventCardDefaultTitle => 'Evento';

  @override
  String get memoryNoLongTermYet => 'Aún no hay recuerdos a largo plazo.';

  @override
  String get memoryNoRecentBuffer => 'No hay recuerdos recientes en el búfer.';

  @override
  String get memoryGeneralSubject => 'General';

  @override
  String get debugging => 'Depuración';

  @override
  String get agentStates => 'Estados del agente';

  @override
  String get logLevel => 'Nivel: ';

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
    return 'Estado: $status';
  }

  @override
  String taskScheduledLabel(Object date) {
    return 'Programado: $date';
  }

  @override
  String taskCompletedLabel(Object date) {
    return 'Completado: $date';
  }

  @override
  String get oauthCouldNotLaunchBrowser =>
      'No se pudo abrir el navegador para OAuth';

  @override
  String get authorizationTimedOut => 'La autorización expiró';

  @override
  String get libraryImportant => 'Documentos importantes';

  @override
  String get libraryTopics => 'Explorar por tema';

  @override
  String get libraryOriginals => 'Documentos originales';

  @override
  String get libraryImport => 'Importar';

  @override
  String get libraryPin => 'Fijar en el inicio';

  @override
  String get libraryUnpin => 'Desfijar';

  @override
  String get libraryHide => 'Ocultar del inicio';

  @override
  String get libraryShow => 'Mostrar en el inicio';

  @override
  String get libraryOpen => 'Abrir documento';

  @override
  String get libraryOrganize => 'Organizar documento';

  @override
  String get libraryOrganizeDraft =>
      'Ayúdame a organizar este archivo. Pregunta qué quiero cambiar y muéstrame la propuesta para confirmarla.';

  @override
  String libraryDocCount(int count) {
    return '$count archivos Markdown';
  }

  @override
  String libraryTaskProgress(int done, int total) {
    return '$done de $total completados';
  }

  @override
  String libraryTopicCount(int count) {
    return '$count documentos';
  }

  @override
  String get libraryMove => 'Mover o renombrar';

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
  String get quickNoteDraftRestored => 'Se restauró tu borrador sin guardar';

  @override
  String get recordImageTitle => 'Nota con imagen';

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
  String get skinDefaultName => 'Predeterminado';

  @override
  String get skinEyeCareName => 'Cuidado ocular';

  @override
  String get skinNightName => 'Noche';

  @override
  String get tagManagementTitle => 'Gestionar etiquetas';

  @override
  String get tagManagementNameRequired => 'Introduce un nombre de etiqueta';

  @override
  String get tagManagementDuplicate => 'Esta etiqueta ya existe';

  @override
  String tagManagementAddFailed(Object error) {
    return 'No se pudo añadir la etiqueta: $error';
  }

  @override
  String tagManagementDeleteTitle(Object tag) {
    return 'Eliminar la etiqueta $tag';
  }

  @override
  String get tagManagementDeleteMessage =>
      'Solo se elimina la definición de la etiqueta. Las tarjetas existentes conservan esta etiqueta.';

  @override
  String tagManagementDeleteFailed(Object error) {
    return 'No se pudo eliminar la etiqueta: $error';
  }

  @override
  String get tagManagementHint =>
      'Introduce una etiqueta nueva, p. ej. Resumen diario';

  @override
  String get tagManagementAdd => 'Añadir';

  @override
  String get tagManagementEmpty =>
      'Aún no hay etiquetas. Escribe una arriba para añadirla.';

  @override
  String get settingsWriteFailed =>
      'No se pudo guardar la configuración en este dispositivo';

  @override
  String hourlyCheckInSaveFailed(Object error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String hourlyCheckInApplyFailed(Object error) {
    return 'Configuración guardada, pero no se pudieron programar los recordatorios: $error';
  }

  @override
  String get hourlyCheckInUnsupported =>
      'Guardado, pero esta plataforma no admite recordatorios programados';

  @override
  String get hourlyCheckInPermissionWarning =>
      'Guardado, pero las notificaciones están desactivadas. Es posible que los recordatorios no aparezcan: permite las notificaciones en los ajustes del sistema.';

  @override
  String get hourlyCheckInExactAlarmWarning =>
      'Guardado, pero las alarmas exactas están desactivadas. Los recordatorios pueden llegar tarde.';

  @override
  String get hourlyCheckInSaved =>
      'Guardado. Los recordatorios seguirán la nueva programación.';

  @override
  String get hourlyCheckInEnableTitle => 'Activar recordatorios programados';

  @override
  String get hourlyCheckInEnableSubtitle =>
      'Me recuerda que anote lo que acabo de hacer';

  @override
  String get hourlyCheckInIntervalTitle => 'Frecuencia de los recordatorios';

  @override
  String get hourlyCheckInEveryHour => 'Cada hora';

  @override
  String hourlyCheckInEveryNHours(int hours) {
    return 'Cada $hours horas';
  }

  @override
  String get hourlyCheckInWindowTitle => 'Horario activo';

  @override
  String get hourlyCheckInFrom => 'Desde';

  @override
  String get hourlyCheckInTo => 'Hasta';

  @override
  String hourlyCheckInActiveTimes(Object times) {
    return 'Horas de recordatorio: $times';
  }

  @override
  String get hourlyCheckInTimeSeparator => ', ';

  @override
  String get hourlyCheckInReviewTitle => 'Recordatorio de repaso nocturno';

  @override
  String get hourlyCheckInReviewSubtitle =>
      'Un aviso diario a una hora fija para repasar';

  @override
  String get hourlyCheckInReviewTime => 'Hora de repaso';

  @override
  String get hourlyCheckInSaving => 'Guardando…';

  @override
  String get hourlyCheckInSave => 'Guardar configuración';

  @override
  String get cardStillProcessing =>
      'Esta tarjeta todavía se está procesando. Edítala cuando termine.';

  @override
  String get richNoteUnderline => 'Subrayado';

  @override
  String get richNoteInlineCode => 'Código en línea';

  @override
  String get richNoteTextColor => 'Color de texto';

  @override
  String get richNoteHighlight => 'Resaltar';

  @override
  String get richNoteLink => 'Enlace';

  @override
  String get richNoteClearFormatting => 'Borrar formato';

  @override
  String get richNoteCodeBlock => 'Bloque de código';

  @override
  String get richNoteParagraphNormal => 'Normal';

  @override
  String get richNoteAlign => 'Alinear';

  @override
  String get richNoteAlignLeft => 'Izquierda';

  @override
  String get richNoteAlignCenter => 'Centro';

  @override
  String get richNoteAlignRight => 'Derecha';

  @override
  String get richNoteLinkTextLabel => 'Texto';

  @override
  String personaEmojiMessage(Object emoji) {
    return 'Mensaje con emoji: $emoji';
  }

  @override
  String get personaSendMessage => 'Enviar mensaje';

  @override
  String get agentStateEmptyHint =>
      'Aún no hay archivos de estado del agente. Ejecuta un agente una vez y luego actualiza.';

  @override
  String get agentStateScrollToTop => 'Arriba';

  @override
  String get agentStateScrollToBottom => 'Abajo';

  @override
  String get agentStateFilterHint => 'Filtrar dentro de este estado...';

  @override
  String get logViewerSearchHint => 'Buscar registros...';

  @override
  String get modelConfigRegionLabel => 'Región';

  @override
  String get modelConfigAccessKeyIdLabel => 'ID de clave de acceso';

  @override
  String get modelConfigSecretAccessKeyLabel => 'Clave de acceso secreta';

  @override
  String get asyncTaskFailedHint =>
      'Error de procesamiento (toca para ver detalles)';

  @override
  String get asyncTaskPayloadLabel => 'Carga útil:';

  @override
  String get asyncTaskLastErrorLabel => 'Último error:';

  @override
  String get asyncTaskResultLabel => 'Resultado:';

  @override
  String asyncTaskDetailsTitle(Object type) {
    return 'Detalles de $type';
  }

  @override
  String get relatedTimelines => 'Cronologías relacionadas';

  @override
  String get cardTotalLabel => 'TOTAL';

  @override
  String get cardCurrentStreakLabel => 'RACHA ACTUAL';

  @override
  String get cardDaysLabel => 'DÍAS';

  @override
  String get cardSnapshotLabel => 'INSTANTÁNEA';

  @override
  String get videoDefaultTitle => 'Vídeo';

  @override
  String get richNoteHideKeyboard => 'Ocultar teclado';

  @override
  String get richNoteMoreFormats => 'Más formato';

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
  String get sidePanelMenuTooltip => 'Abrir menú';

  @override
  String get moodDiary => 'Diario de ánimo';

  @override
  String get sidePanelAddTag => 'Añadir etiqueta';

  @override
  String get tagListEmpty => 'Aún no hay etiquetas';

  @override
  String get tagRenameTitle => 'Cambiar nombre de etiqueta';

  @override
  String get tagRenameHint => 'Escribe el nuevo nombre de la etiqueta';

  @override
  String tagRenameFailed(String error) {
    return 'Error al cambiar el nombre: $error';
  }

  @override
  String tagDeleteTitle(String tag) {
    return 'Eliminar etiqueta $tag';
  }

  @override
  String get tagDeleteMessage =>
      'Quita esta etiqueta de todas las tarjetas; las tarjetas no se eliminan.';

  @override
  String get moodAdd => 'Añadir estado de ánimo';

  @override
  String get moodPickerTitle => '¿Cómo te sientes ahora?';

  @override
  String get moodCustomTitle => 'Estado de ánimo personalizado';

  @override
  String get moodCustomNameHint => 'Ponle un nombre a este estado';

  @override
  String get moodCustomNameRequired => 'Primero ponle un nombre al estado';

  @override
  String get moodCustomExisting => 'Mis estados personalizados';

  @override
  String get moodCustomEmpty => 'Aún no hay estados personalizados';

  @override
  String moodCustomDeleteTitle(String name) {
    return 'Eliminar estado personalizado $name';
  }

  @override
  String get moodCustomDeleteMessage =>
      'Los estados ya registrados no se verán afectados.';

  @override
  String get moodCustomEmojiLabel => 'Elige un emoji';

  @override
  String get moodCustomCategoryLabel => '¿A qué grupo pertenece?';

  @override
  String get moodContentHint => 'Escribe algo (opcional)';

  @override
  String get moodSubmit => 'Guardar';

  @override
  String get moodEditTitle => 'Editar estado de ánimo';

  @override
  String get moodDayEmptyHint =>
      'Aún no hay registros de ánimo. Pulsa «Añadir estado de ánimo» abajo.';

  @override
  String moodMonthSummary(int days, String mood) {
    return '$days días registrados este mes · Más frecuente: $mood';
  }

  @override
  String get moodMonthSummaryNoMood => 'Aún no hay registros este mes';

  @override
  String get moodDeleteTitle => '¿Eliminar este registro de ánimo?';

  @override
  String moodDayHeader(int month, int day, String weekday) {
    return '$weekday, $day/$month';
  }

  @override
  String get moodCategoryHappy => 'Alegría';

  @override
  String get moodCategoryCalm => 'Calma';

  @override
  String get moodCategorySad => 'Tristeza';

  @override
  String get moodCategoryAngry => 'Enfado';

  @override
  String get moodCategoryFear => 'Miedo';

  @override
  String get moodCategoryTired => 'Cansancio';

  @override
  String get moodDefaultHappy => 'Feliz,Emocionado,Satisfecho,Conmovido';

  @override
  String get moodDefaultCalm => 'Tranquilo,Relajado,Sereno,Esperanzado';

  @override
  String get moodDefaultSad => 'Triste,Desanimado,Dolido,Solo';

  @override
  String get moodDefaultAngry => 'Enfadado,Irritado,Disgustado,Celoso';

  @override
  String get moodDefaultFear => 'Asustado,Ansioso,Nervioso,Inquieto';

  @override
  String get moodDefaultTired => 'Cansado,Adormilado,Aburrido,Distraído';

  @override
  String get sidePanelAllCards => 'Tarjetas';

  @override
  String get sidePanelFriend => 'Tu amigo';

  @override
  String get timelineSearchHint => 'Buscar tarjetas…';

  @override
  String get timelineEmptyFilter => 'No hay tarjetas que coincidan';

  @override
  String get calendarNoRecords => 'Sin registros ese día';

  @override
  String get calendarClearDate => 'Borrar filtro de fecha';

  @override
  String get widgetEditorTitle => 'Tarjeta de inicio';

  @override
  String get widgetTypeNote => 'Nota';

  @override
  String get widgetTypeTodo => 'Lista de tareas';

  @override
  String get widgetTypeGoal => 'Progreso del objetivo';

  @override
  String get widgetTapToEdit => 'Toca para editar';

  @override
  String get widgetEmptyTodo => 'Hoy no hay tareas';

  @override
  String get widgetEmptyGoal => 'Aún no has elegido un objetivo';

  @override
  String get widgetProgressLabel => 'Progreso';

  @override
  String get widgetNoteHint => 'Escribe algo…';

  @override
  String get widgetNoteSavedHint =>
      'Se guarda como una tarjeta en tu cronología';

  @override
  String get widgetSaveAndNew => 'Escribir otra';

  @override
  String get widgetClearContent => 'Borrar contenido';

  @override
  String get widgetClearContentConfirm =>
      'La tarjeta vinculada quedará vacía. ¿Borrar su contenido?';

  @override
  String get widgetGoalSelectTitle => 'Elegir un objetivo';

  @override
  String get widgetNoActiveGoals => 'No hay objetivos activos';

  @override
  String get widgetTodoReadOnlyHint =>
      'Muestra solo las tareas de hoy. Toca un elemento para abrirlo en la app.';

  @override
  String get widgetGoalReadOnlyHint =>
      'Muestra el progreso del objetivo elegido. Toca el objetivo para abrir sus detalles.';

  @override
  String get widgetSavedToast => 'Guardado';

  @override
  String get widgetSaveEmptyNote => 'Escribe algo primero';

  @override
  String widgetGoalProgressText(Object count, Object target) {
    return '$count seguimientos · objetivo $target';
  }

  @override
  String widgetGoalProgressNoTarget(Object count) {
    return '$count seguimientos';
  }

  @override
  String widgetEditorLoadFailed(Object error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String get widgetNoteCardMissing =>
      'La tarjeta vinculada ya no existe. Escribe algo para guardar una nueva.';

  @override
  String get featureNotAvailableYet => 'Aún no disponible';

  @override
  String get checkForUpdates => 'Buscar actualizaciones';

  @override
  String get checkForUpdatesDesc => 'Buscar una versión más reciente';

  @override
  String get quickNoteTimeNow => 'Ahora';

  @override
  String get quickNoteAiOrganize => 'Organizar con IA';

  @override
  String get quickNoteEnrichTemplate => 'Enriquecer plantilla con IA';

  @override
  String get quickNoteTemplate => 'Plantilla de tarjeta';

  @override
  String get quickNoteTemplateAiOnlyHint =>
      'Requiere activar el enriquecimiento con IA';

  @override
  String get goalProgressTitle => 'Progreso del objetivo';

  @override
  String goalProgressLabel(int percent) {
    return '$percent%';
  }

  @override
  String get goalProgressAuto => 'Automático';

  @override
  String get goalProgressEdit => 'Ajustar progreso';

  @override
  String get goalProgressReset => 'Volver a automático';

  @override
  String get goalMilestonesTitle => 'Hitos';

  @override
  String get goalMilestoneAdd => 'Añadir hito';

  @override
  String get goalMilestoneEmpty =>
      'Aún no hay hitos. Divide el objetivo en pequeños pasos.';

  @override
  String get goalMilestoneHint => 'Nombre del hito';

  @override
  String get todoArchive => 'Archivar';

  @override
  String get todoUnarchive => 'Desarchivar';

  @override
  String get todoArchiveView => 'Archivados';

  @override
  String get todoArchiveEmpty => 'Aún no hay elementos archivados.';

  @override
  String get todoSearchHint => 'Buscar tareas…';

  @override
  String get todoFilterAll => 'Todas';

  @override
  String get todoFilterPending => 'Pendientes';

  @override
  String get todoFilterDone => 'Hechas';

  @override
  String get todoSearchEmpty => 'No hay tareas que coincidan';

  @override
  String get moodSearchHint => 'Buscar estados de ánimo o notas…';

  @override
  String get moodSearchEmpty => 'No hay registros que coincidan';

  @override
  String get moodTrendTitle => 'Tendencia de ánimo';

  @override
  String get moodTrendMonth => 'Últimos 30 días';

  @override
  String get moodTrendYear => 'Últimos 12 meses';

  @override
  String get moodDistributionTitle => 'Distribución de ánimo';

  @override
  String moodTrendTotal(int count) {
    return '$count registros';
  }

  @override
  String get moodTrendEmpty => 'Sin registros en este periodo';

  @override
  String get summaryManualGenerate => 'Generar resumen';

  @override
  String get summaryManualToday => 'Resumen de hoy';

  @override
  String get summaryManualWeek => 'Resumen de esta semana';

  @override
  String get summaryManualCustom => 'Rango personalizado';

  @override
  String get summaryManualPickStart => 'Elegir fecha de inicio';

  @override
  String get summaryManualPickEnd => 'Elegir fecha de fin';

  @override
  String get summaryManualDone => 'Resumen generado';

  @override
  String get personaChatCopy => 'Copiar';

  @override
  String get personaChatQuote => 'Citar';

  @override
  String get personaChatCopied => 'Copiado';

  @override
  String get personaChatSearch => 'Buscar en el chat';

  @override
  String get personaChatSearchHint => 'Buscar mensajes…';

  @override
  String get personaChatSearchEmpty => 'No hay mensajes que coincidan';

  @override
  String personaChatSearchCount(int count) {
    return '$count coincidencias';
  }

  @override
  String get personaChatMenu => 'Más';

  @override
  String get personaChatCharacterSettings => 'Ajustes del personaje';

  @override
  String get personaChatManageCharacters => 'Gestionar personajes';

  @override
  String get personaChatSendImage => 'Enviar imagen';

  @override
  String get personaChatImageFailed => 'No se pudo enviar la imagen';

  @override
  String get skillFilesTitle => 'Archivos de habilidad';

  @override
  String get skillFilesSubtitle =>
      'SKILL.md y referencias importados. Elimina o añade archivos.';

  @override
  String get skillFilesEmpty =>
      'Aún no hay archivos de habilidad. Añade un paquete .md o .zip.';

  @override
  String get skillFilesAdd => 'Añadir archivo';

  @override
  String skillFileDeleteConfirm(String name) {
    return '¿Eliminar «$name» del espacio del personaje?';
  }

  @override
  String skillFilesImportFailed(String error) {
    return 'Error en la operación: $error';
  }

  @override
  String get skillFilesAdded => 'Archivo añadido';

  @override
  String get skillFileDeleted => 'Archivo eliminado';

  @override
  String get skinFollowSystemName => 'Seguir el sistema';

  @override
  String get welcomeEmptySubtitle =>
      'Escribe tu primera nota o configura la IA para que organice por ti.';

  @override
  String get welcomeUseLocal => 'Usar en local';

  @override
  String get welcomeSetupAi => 'Configurar IA';

  @override
  String get welcomeFirstRecord => 'Escribir primera nota';

  @override
  String get exportDataTitle => 'Exportar datos';

  @override
  String get exportDataSubtitle =>
      'Exportar Markdown legible, imágenes y CSV de tareas / ánimo';

  @override
  String get exportRangeWeek => 'Últimos 7 días';

  @override
  String get exportRangeMonth => 'Últimos 30 días';

  @override
  String get exportRangeCustom => 'Rango personalizado';

  @override
  String get exportPickStart => 'Elegir fecha de inicio';

  @override
  String get exportPickEnd => 'Elegir fecha de fin';

  @override
  String get exportDone => 'Exportación completada';

  @override
  String exportFailed(String error) {
    return 'Error al exportar: $error';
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
