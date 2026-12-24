// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get chatThinkingMessage => 'Elaborazione in corso…';

  @override
  String get preparingSelectedPhotos => 'Preparazione delle foto…';

  @override
  String get selectedPhotosPreparationFailed =>
      'Impossibile preparare alcune foto. Riprova o rimuovi le foto contrassegnate.';

  @override
  String get timesLabel => 'Volte';

  @override
  String modelSetAsDefault(Object modelId) {
    return 'Imposta $modelId come modello predefinito';
  }

  @override
  String get retry => 'Riprova';

  @override
  String get unknownModel => 'Modello sconosciuto';

  @override
  String get notSet => 'Non impostato';

  @override
  String get confirmClear => 'Conferma chiaro';

  @override
  String get confirmClearTokenMessage =>
      'Cancellare l\'utente corrente? Dovrai inserire nuovamente l\'ID utente.';

  @override
  String get cancel => 'Cancellare';

  @override
  String get confirm => 'Confermare';

  @override
  String get tokenCleared => 'Utente cancellato';

  @override
  String clearTokenFailed(Object error) {
    return 'Impossibile cancellare l\'utente: $error';
  }

  @override
  String get selectDateRangeOptional =>
      'Seleziona l\'intervallo di date (facoltativo):';

  @override
  String get startDate => 'Data di inizio';

  @override
  String get endDate => 'Data di fine';

  @override
  String get select => 'Selezionare';

  @override
  String get processLimitOptional => 'Limite di processo (facoltativo)';

  @override
  String get leaveEmptyForAll => 'Lascia vuoto per elaborare tutto';

  @override
  String get startProcessing => 'Inizia l\'elaborazione';

  @override
  String get userIdNotFound => 'ID utente non trovato';

  @override
  String createTaskFailed(Object error) {
    return 'Impossibile creare l\'attività: $error';
  }

  @override
  String get reprocessCards => 'Rielaborare le carte';

  @override
  String get reprocessCardsTaskCreated =>
      'Richiesta di rielaborazione in coda nel Super Agent';

  @override
  String get reprocessCardsDownstreamMode => 'Ambito';

  @override
  String get reprocessCardsCardOnly => 'Solo carte';

  @override
  String get reprocessCardsCardOnlyDesc =>
      'Chiedi al Super Agent di rivedere e rigenerare le carte della sequenza temporale selezionate.';

  @override
  String get reprocessCardsRerunDownstream => 'Schede e relativi seguiti';

  @override
  String get reprocessCardsRerunDownstreamDesc =>
      'Chiedi a Super Agent di prendere in considerazione anche il PKM correlato e gli aggiornamenti approfonditi quando necessario.';

  @override
  String get reanalyzeMediaAssets => 'Rileggere gli allegati multimediali';

  @override
  String get reanalyzeMediaAssetsDesc =>
      'Chiedi al Super Agent di ispezionare nuovamente il supporto allegato durante la rigenerazione delle carte.';

  @override
  String get regenerateComments => 'Rigenera i commenti';

  @override
  String get regenerateCommentsTaskCreated =>
      'Rigenera l\'attività di commenti creata, in esecuzione in background';

  @override
  String get rebuildSearchIndex => 'Ricostruisci l\'indice di ricerca';

  @override
  String get rebuildSearchIndexSuccess =>
      'Indice di ricerca ricostruito correttamente';

  @override
  String get rebuildSearchIndexFailed =>
      'Impossibile ricostruire l\'indice di ricerca';

  @override
  String get clearData => 'Cancella dati';

  @override
  String get confirmClearDataMessage => 'Cancellare i dati?';

  @override
  String get confirmClearDataDeletesWorkspaceMessage =>
      'Tutti i dati dell\'area di lavoro locale per l\'utente corrente verranno eliminati, inclusi schede, contenuti multimediali, file della conoscenza, approfondimenti, memoria, cronologia chat e stato del sistema.\n\nQuesta azione non può essere annullata!';

  @override
  String get clearFailedAgentContexts =>
      'Cancella il contesto della conversazione non riuscita';

  @override
  String get confirmClearFailedAgentContextsMessage =>
      'Cancellare il contesto della conversazione salvata per gli agenti Insight e Pianificazione? Ciò è utile dopo aver modificato i modelli quando i messaggi dell\'agente precedenti non sono più compatibili. Fatti, carte, conoscenze, ricordi e impostazioni del modello non verranno cancellati.';

  @override
  String failedAgentContextsCleared(Object count) {
    return 'Cancellato $count contesto/i di conversazione salvato/i';
  }

  @override
  String clearFailedAgentContextsFailed(Object error) {
    return 'Impossibile cancellare il contesto della conversazione: $error';
  }

  @override
  String get cloneToTestUser => 'Clona per testare l\'utente';

  @override
  String get confirmCloneToTestUserMessage =>
      'Copia l\'area di lavoro corrente in un nuovo utente di prova locale e passa ad esso. Lo stato di runtime dell\'agente non viene copiato. I tuoi attuali dati utente non verranno modificati.';

  @override
  String get testUserIdLabel => 'Testare l\'ID utente';

  @override
  String get testUserIdHelper =>
      'Utilizza lettere, numeri, trattini o trattini bassi.';

  @override
  String get testUserIdInvalid =>
      'Utilizza solo lettere, numeri, trattini o trattini bassi.';

  @override
  String get overwriteExistingTestUser =>
      'Sostituisci l\'utente di prova esistente con lo stesso ID';

  @override
  String testUserCloneSuccess(Object userId) {
    return 'Passato all\'utente di prova $userId';
  }

  @override
  String testUserCloneFailed(Object error) {
    return 'Impossibile clonare l\'utente di prova: $error';
  }

  @override
  String get dataClearedSuccess => 'Dati cancellati con successo';

  @override
  String clearDataFailed(Object error) {
    return 'Impossibile cancellare i dati: $error';
  }

  @override
  String get personalCenter => 'Centro personale';

  @override
  String get personalSignature => 'Firma personale';

  @override
  String get personalSignaturePlaceholder =>
      'Tocca per aggiungere una firma personale';

  @override
  String get personalSignatureHint => 'Scrivi una breve frase su di te';

  @override
  String get viewLogs => 'Visualizza i registri';

  @override
  String get systemAuthorization => 'Autorizzazione del sistema';

  @override
  String get aiCharacterConfig => 'Configurazione dei caratteri AI';

  @override
  String get modelConfig => 'Configurazione del modello';

  @override
  String get agentConfig => 'Configurazione dell\'agente';

  @override
  String get experimentalLab => 'Laboratori';

  @override
  String get experimentalLabDescription =>
      'Funzionalità sperimentali che potrebbero cambiare o spostarsi in seguito.';

  @override
  String get modelUsageStats => 'Statistiche sull\'utilizzo del modello';

  @override
  String get asyncTaskList => 'Elenco attività asincrone';

  @override
  String get clearLocalToken => 'Cancella utente';

  @override
  String get insightCardTemplates => 'Modelli di schede informative';

  @override
  String get timelineCardTemplates =>
      'Modelli di carte della sequenza temporale';

  @override
  String get logViewer => 'Visualizzatore di registro';

  @override
  String get autoRefresh => 'Aggiornamento automatico';

  @override
  String get lineCount => 'Conteggio righe:';

  @override
  String get all => 'Tutto';

  @override
  String get schedule => 'Programma';

  @override
  String get appLockConfig => 'Configurazione del blocco dell\'app';

  @override
  String loadStatsFailed(Object error) {
    return 'Impossibile caricare le statistiche: $error';
  }

  @override
  String get overview => 'Panoramica';

  @override
  String get daily => 'Quotidiano';

  @override
  String get modelStatsByAgent => 'Per agente';

  @override
  String get detail => 'Dettaglio';

  @override
  String get date => 'Data';

  @override
  String get agent => 'Agente';

  @override
  String get noData => 'Nessun dato';

  @override
  String get totalCalls => 'Chiamate totali';

  @override
  String get calls => 'Chiamate';

  @override
  String callsCount(Object count) {
    return '$count chiama';
  }

  @override
  String get selectDateRange => 'Seleziona l\'intervallo di date';

  @override
  String get totalTokens => 'Gettoni totali';

  @override
  String get cacheRate => 'Tasso di cache';

  @override
  String get promptTokens => 'Gettoni di richiesta';

  @override
  String get completionTokens => 'Gettoni di completamento';

  @override
  String get cachedTokens => 'Token memorizzati nella cache';

  @override
  String get thoughtTokens => 'Gettoni di pensiero';

  @override
  String get prompt => 'Richiesta';

  @override
  String get completion => 'Completamento';

  @override
  String get cached => 'Memorizzato nella cache';

  @override
  String get thought => 'Pensiero';

  @override
  String get model => 'Modello';

  @override
  String get scene => 'Scena';

  @override
  String get sceneId => 'Identificativo della scena';

  @override
  String get tokenUsage => 'Utilizzo dei gettoni';

  @override
  String get handler => 'Gestore';

  @override
  String get modelBreakdown => 'Ripartizione del modello';

  @override
  String get callDetails => 'Dettagli della chiamata';

  @override
  String recordDetailsTitle(Object scene) {
    return 'Dettagli registrazione: $scene';
  }

  @override
  String saveLlmConfigFailed(Object error) {
    return 'Impossibile salvare la configurazione LLM: $error';
  }

  @override
  String get webHtmlPreviewUnavailable =>
      'L\'anteprima HTML non è disponibile sul Web. Si prega di visualizzare sul cellulare.';

  @override
  String saveUserInfoFailed(Object error) {
    return 'Impossibile salvare le informazioni dell\'utente: $error';
  }

  @override
  String get totalEstimatedCost => 'Costo totale stimato';

  @override
  String get close => 'Vicino';

  @override
  String get totalTokenConsumption => 'Consumo totale di token';

  @override
  String get dataLoadFailedRetry =>
      'Caricamento dati non riuscito, riprova più tardi.';

  @override
  String get timelineLoadFailedRetry =>
      'Caricamento della sequenza temporale non riuscito, riprova più tardi.';

  @override
  String get newPerspective => 'Nuova prospettiva';

  @override
  String get startPoint => 'Inizio';

  @override
  String get endPoint => 'FINE';

  @override
  String get originalInput => 'Ingresso originale';

  @override
  String get referenceContent => 'Contenuto di riferimento';

  @override
  String referenceWithTitle(Object title) {
    return 'Riferimento: $title';
  }

  @override
  String get actionCenterTitle => 'Azioni in sospeso';

  @override
  String get noPendingActions => 'Nessuna azione in sospeso';

  @override
  String get clarificationNeeded => 'C.O.L.O.R. vuole confermare';

  @override
  String get clarificationTextHint => 'Digita una risposta breve';

  @override
  String get clarificationTextRequired => 'Aggiungi prima una risposta breve';

  @override
  String get clarificationAnswered => 'Risposto';

  @override
  String clarificationAnswerPrefix(Object answer) {
    return 'Risposta: $answer';
  }

  @override
  String get answerSaved => 'Risposta salvata';

  @override
  String get clarificationOtherAnswer => 'Inserimento manuale';

  @override
  String get clarificationNotSure => 'Non sono sicuro/preferisco non dirlo';

  @override
  String get yes => 'SÌ';

  @override
  String get no => 'NO';

  @override
  String get footprintMap => 'Mappa delle impronte';

  @override
  String get waypointPlaces => 'Luoghi di passaggio';

  @override
  String get unknownPlace => 'Luogo sconosciuto';

  @override
  String get selectFromAlbum => 'Seleziona dall\'album';

  @override
  String get tellAiWhatHappened => 'Racconta all\'IA cosa è successo...';

  @override
  String recordingWithDuration(Object duration) {
    return 'Registrazione: $duration';
  }

  @override
  String get playing => 'Giocando...';

  @override
  String get sendLabel => 'Inviare';

  @override
  String attachedImagesMessage(Object count) {
    return 'Inviato/i immagini $count';
  }

  @override
  String get noTaskData => 'Nessun dato sull\'attività';

  @override
  String createdAtDate(Object date) {
    return 'Creato: $date';
  }

  @override
  String updatedAtDate(Object date) {
    return 'Aggiornato: $date';
  }

  @override
  String durationLabel(Object duration) {
    return 'Durata: $duration';
  }

  @override
  String retryCount(Object count) {
    return 'Riprova: $count';
  }

  @override
  String get loadDetailFailedRetry =>
      'Caricamento dettagli non riuscito, riprova più tardi.';

  @override
  String get loadFailed => 'Caricamento non riuscito';

  @override
  String loadHistoryFailed(Object error) {
    return 'Impossibile caricare la cronologia: $error';
  }

  @override
  String get reload => 'Ricaricare';

  @override
  String get aiInsightDetail => 'Dettaglio approfondimento';

  @override
  String relatedRecordsCount(Object count) {
    return 'Record correlati ($count)';
  }

  @override
  String get noRelatedRecords => 'Nessun record correlato';

  @override
  String get useFingerprintToUnlock => 'Usa l\'impronta digitale per sbloccare';

  @override
  String get locked => 'Bloccato';

  @override
  String get wrongPassword => 'Password errata';

  @override
  String get enterPassword => 'Inserisci la password';

  @override
  String get colorLocked => 'C.O.L.O.R. è bloccato';

  @override
  String get calendarShortSun => 'Sole';

  @override
  String get calendarShortMon => 'Lun';

  @override
  String get calendarShortTue => 'Mar';

  @override
  String get calendarShortWed => 'Mercoledì';

  @override
  String get calendarShortThu => 'Gio';

  @override
  String get calendarShortFri => 'Ven';

  @override
  String get calendarShortSat => 'Sab';

  @override
  String noRecordsOnDate(Object date) {
    return 'Nessun record su $date';
  }

  @override
  String get footprintPath => 'Percorso dell\'impronta';

  @override
  String get lifeCompositionTable => 'Composizione della vita';

  @override
  String get emotionReframe => 'Riformulazione delle emozioni';

  @override
  String get chronicleOfThings => 'Cronaca delle cose';

  @override
  String get goalProgress => 'Progresso dell\'obiettivo';

  @override
  String get trendChart => 'Grafico delle tendenze';

  @override
  String get comparisonChart => 'Grafico comparativo';

  @override
  String get todayTimeFlow => 'Il flusso del tempo di oggi';

  @override
  String get aiInputHint =>
      'Che si tratti di ricordi o del presente, sono qui...';

  @override
  String get refreshSuperAgentStateTooltip =>
      'Cancella il contesto dell\'agente C.O.L.O.R.';

  @override
  String get refreshSuperAgentStateTitle =>
      'Cancellare il contesto della cronologia dell\'agente C.O.L.O.R.?';

  @override
  String get refreshSuperAgentStateMessage =>
      'La cronologia chat visibile rimarrà, ma il contesto storico di runtime di C.O.L.O.R. Agent verrà cancellato e le risposte future inizieranno da un nuovo contesto. La memoria persistente, i file della knowledge base, le schede e gli altri dati salvati non sono interessati. Utilizzare questo quando C.O.L.O.R. Agent continua a comportarsi in modo anomalo. Continuare?';

  @override
  String get refreshSuperAgentStateActiveRunMessage =>
      'Attendere fino al termine del messaggio corrente di C.O.L.O.R. Agent prima di cancellare il contesto.';

  @override
  String get refreshSuperAgentStateSuccess =>
      'Il contesto dell\'agente C.O.L.O.R. è stato cancellato';

  @override
  String refreshSuperAgentStateFailed(Object error) {
    return 'Impossibile cancellare il contesto dell\'agente C.O.L.O.R.: $error';
  }

  @override
  String get nothingHere => 'Niente qui ancora';

  @override
  String get nothingHereHint =>
      'Tocca il pulsante qui sotto per creare la tua prima carta';

  @override
  String get activityDetail => 'Dettaglio attività';

  @override
  String get noAgentActivityYet => 'Nessuna attività dell\'agente ancora';

  @override
  String get processingEllipsis => 'Elaborazione...';

  @override
  String get agentBackgroundTitle => 'Agente C.O.L.O.R.';

  @override
  String get agentBackgroundPausedTitle =>
      'L\'agente C.O.L.O.R. è stato messo in pausa';

  @override
  String get agentBackgroundNeedsAttentionTitle =>
      'L\'agente C.O.L.O.R. ha bisogno di attenzione';

  @override
  String get agentBackgroundStageIdle => 'Oziare';

  @override
  String get agentBackgroundStageProcessing => 'Elaborazione';

  @override
  String get agentBackgroundStageQueued => 'In coda';

  @override
  String get agentBackgroundStageRetrying => 'In attesa di riprovare';

  @override
  String get agentBackgroundStagePaused => 'In pausa';

  @override
  String get agentBackgroundStageCompleted => 'Completato';

  @override
  String get agentBackgroundStageNeedsAttention => 'Ha bisogno di attenzione';

  @override
  String get agentBackgroundStageAnalyzingMedia => 'Analisi dei media';

  @override
  String get agentBackgroundStageGeneratingCard => 'Scheda generatrice';

  @override
  String get agentBackgroundStageUpdatingKnowledge =>
      'Aggiornamento della conoscenza';

  @override
  String get agentBackgroundStagePreparingComment =>
      'Preparazione del commento';

  @override
  String get agentBackgroundStageRoutingFollowUps => 'Follow-up del percorso';

  @override
  String agentBackgroundTaskSummary(
      Object running, Object pending, Object retrying) {
    return 'In esecuzione $running, In sospeso $pending, Riprova $retrying';
  }

  @override
  String agentBackgroundTaskDetail(Object count) {
    return 'Elaborazione delle attività in coda $count.';
  }

  @override
  String get agentBackgroundNoTasks => 'Nessuna attività in background.';

  @override
  String get agentBackgroundStarting => 'L\'elaborazione è in corso.';

  @override
  String get agentBackgroundCompletedDetail =>
      'Tutte le attività in background sono state completate.';

  @override
  String get agentBackgroundFailedDetail =>
      'L\'elaborazione è stata interrotta con un errore.';

  @override
  String get agentBackgroundPausedDetail =>
      'L\'elaborazione è sospesa e continuerà più tardi.';

  @override
  String get agentBackgroundQueuedDetail =>
      'In attesa della fase di lavorazione successiva.';

  @override
  String get agentBackgroundRetryingDetail =>
      'Il passaggio corrente verrà riprovato automaticamente.';

  @override
  String get agentBackgroundAnalyzeMediaDetail =>
      'Lettura degli allegati e contesto locale.';

  @override
  String get agentBackgroundGeneratingCardDetail =>
      'Trasformare il record in una scheda della sequenza temporale.';

  @override
  String get agentBackgroundUpdatingKnowledgeDetail =>
      'Aggiornamento della conoscenza e della memoria locale.';

  @override
  String get agentBackgroundPreparingCommentDetail =>
      'Preparazione di un follow-up dell\'assistente.';

  @override
  String get agentBackgroundRoutingFollowUpsDetail =>
      'Controllo delle azioni successive per questa carta.';

  @override
  String agentBackgroundPausedStatus(Object summary) {
    return 'In pausa - $summary';
  }

  @override
  String agentBackgroundNeedsAttentionStatus(Object summary) {
    return 'Ha bisogno di attenzione - $summary';
  }

  @override
  String get settings => 'Impostazioni';

  @override
  String get languageSettings => 'Lingua';

  @override
  String get languageSettingsDesc =>
      'Cambia la lingua di visualizzazione dell\'app';

  @override
  String get noPendingActionsToast => 'Nessuna azione in sospeso';

  @override
  String get knowledgeNewDiscovery => 'Conoscenza nuova scoperta';

  @override
  String discoveredNewInsightsCount(Object count) {
    return 'Scoperto/i $count nuovi approfondimenti';
  }

  @override
  String updatedExistingInsightsCount(Object count) {
    return 'Aggiornati $count approfondimenti esistenti';
  }

  @override
  String get sectionNewInsights => 'Nuovi approfondimenti';

  @override
  String get sectionUpdatedInsights => 'Approfondimenti aggiornati';

  @override
  String get unnamedInsight => 'Intuizione senza nome';

  @override
  String get copiedToClipboard => 'Copiato negli appunti';

  @override
  String get copy => 'Copia';

  @override
  String get selectedLocation => 'Località selezionata';

  @override
  String get confirmLocationName => 'Conferma il nome della posizione';

  @override
  String get confirmLocationNameHint =>
      'Puoi modificare il nome (le coordinate rimangono le stesse)';

  @override
  String get nameLabel => 'Nome';

  @override
  String get inputPlaceNameHint => 'Inserisci il nome del luogo...';

  @override
  String currentCoordinates(Object lat, Object lng) {
    return 'Coordinate: $lat, $lng';
  }

  @override
  String get confirmLocation => 'Conferma la posizione';

  @override
  String get welcomeToColor => 'Benvenuti in C.O.L.O.R.';

  @override
  String get createUserIdToStart => 'Crea il tuo profilo';

  @override
  String get userIdLabel => 'Il tuo nome/soprannome';

  @override
  String get userIdHint => 'Inserisci il tuo nome o soprannome';

  @override
  String get pleaseEnterUserId => 'Per favore inserisci il tuo nome';

  @override
  String get userIdMaxLength => 'Il nome non deve superare i 50 caratteri';

  @override
  String get startUsing => 'Continuare';

  @override
  String get userIdTip =>
      'Questo verrà utilizzato per personalizzare la tua esperienza.';

  @override
  String get setupModelConfigTitle =>
      'Configura un modello di intelligenza artificiale';

  @override
  String get setupModelConfigSubtitle =>
      'C.O.L.O.R. ha bisogno di un modello di intelligenza artificiale di frontiera per organizzare record, analizzare immagini e generare approfondimenti. Scegli un metodo di connessione.';

  @override
  String get setupModelConfigComplete => 'Completa e vai';

  @override
  String get aiService => 'Servizio modelli C.O.L.O.R.';

  @override
  String get aiModelHubTitle => 'Modelli e servizi di intelligenza artificiale';

  @override
  String get aiModelHubSubtitle =>
      'Scegli il servizio ufficiale di C.O.L.O.R. o porta il tuo fornitore. Il routing avanzato dei modelli rimane disponibile quando ne hai bisogno.';

  @override
  String get aiSetupCurrentStatusTitle => 'Configurazione attuale';

  @override
  String get aiSetupStatusNotConfiguredTitle =>
      'Il servizio AI non è configurato';

  @override
  String get aiSetupStatusNotConfiguredDescription =>
      'Scegli un metodo di connessione per abilitare l\'organizzazione AI per record, contenuti multimediali e approfondimenti.';

  @override
  String get aiSetupStatusColorTitle =>
      'Utilizzando il servizio ufficiale C.O.L.O.R.';

  @override
  String get aiSetupStatusColorDescription =>
      'C.O.L.O.R. utilizzerà la connessione ufficiale e le credenziali API gestite dal tuo account C.O.L.O.R..';

  @override
  String get aiSetupStatusCustomTitle =>
      'Utilizzo delle impostazioni personalizzate del provider';

  @override
  String get aiSetupStatusCustomDescription =>
      'C.O.L.O.R. utilizzerà le credenziali del fornitore configurato e le selezioni del ruolo del modello.';

  @override
  String get aiSetupChooseConnectionTitle => 'Scegli un metodo di connessione';

  @override
  String get aiSetupChooseConnectionDescription =>
      'Inizia con il percorso che corrisponde al modo in cui desideri che C.O.L.O.R. acceda ai modelli IA.';

  @override
  String get aiSetupOfficialRouteDescription =>
      'Accedi a C.O.L.O.R. per utilizzare il servizio AI ufficiale.';

  @override
  String get aiSetupCustomRouteDescription =>
      'Aggiungi il tuo provider e la chiave API.';

  @override
  String get aiSetupCustomPageTitle => 'Servizio IA personalizzato';

  @override
  String get aiSetupCustomPageSubtitle =>
      'Configura prima le credenziali del provider, quindi scegli il modello che C.O.L.O.R. dovrà utilizzare.';

  @override
  String get aiSetupProviderCredentialsTitle => 'Provider e chiavi API';

  @override
  String get aiSetupProviderCredentialsDescription =>
      'Aggiungi o modifica OpenAI, Anthropic, DeepSeek, Gemini, OpenRouter, Ollama o un altro provider compatibile.';

  @override
  String get modelRolesTitle => 'Scegli il modello principale';

  @override
  String get modelRolesDescription =>
      'Super Agent utilizza un modello per gli input di testo e immagini. Le sostituzioni avanzate dell\'agente rimangono disponibili di seguito.';

  @override
  String get textModelRoleTitle => 'Modello primario';

  @override
  String get textModelRoleDescription =>
      'Utilizzato da Super Agent per testo, immagini, schede, conoscenza, approfondimenti, chat, commenti e memoria.';

  @override
  String get modelConnectionsTitle => 'Provider di modelli e chiavi API';

  @override
  String get modelConnectionsDescription =>
      'Connetti il ​​servizio ufficiale di C.O.L.O.R. o aggiungi le credenziali del tuo fornitore.';

  @override
  String get relatedAiCapabilitiesTitle => 'Funzionalità avanzate e correlate';

  @override
  String get relatedAiCapabilitiesDescription =>
      'Ottimizza le assegnazioni degli agenti, il provider di posizione e il comportamento di trascrizione vocale.';

  @override
  String get aiSetupServiceCapabilitiesTitle => 'Capacità di servizio';

  @override
  String get aiSetupServiceCapabilitiesDescription =>
      'Scegli i fornitori utilizzati da C.O.L.O.R. per le funzionalità adiacenti basate sull\'intelligenza artificiale come il parlato e la geocodifica inversa.';

  @override
  String get aiSetupAdvancedCustomizationTitle =>
      'Routing avanzato del modello';

  @override
  String get aiSetupAdvancedCustomizationDescription =>
      'Per utenti esperti che desiderano che i singoli agenti utilizzino provider o configurazioni di modelli diversi.';

  @override
  String get locationProviderSettings => 'Fornitore di posizione';

  @override
  String get speechProviderSettings => 'Trascrizione del discorso';

  @override
  String get advancedAgentModelAssignments =>
      'Assegnazioni del modello di agente';

  @override
  String get openAdvancedAgentModelAssignments =>
      'Sostituisci i singoli agenti';

  @override
  String get noConfiguredModelOptions =>
      'Aggiungi un provider o una chiave API prima di scegliere i ruoli del modello.';

  @override
  String get modelSlotUpdated => 'Ruolo del modello aggiornato';

  @override
  String get aiServiceColorRouteTitle => 'Connettiti tramite C.O.L.O.R.';

  @override
  String get aiServiceLongDescription =>
      'C.O.L.O.R. utilizza un sistema multi-agente per organizzare documenti di vita, note di conoscenza e contesto sociale, scoprire approfondimenti più profondi e fornire compagnia all\'intelligenza artificiale con memoria persistente. I tuoi dati vengono archiviati come Markdown in testo semplice, preservando la libertà e la portabilità dei dati.';

  @override
  String get aiServiceCustomApiRouteTitle => 'Ho una chiave API';

  @override
  String get aiServiceCustomModelDescription =>
      'Scegli prima questa se disponi già di una chiave API di OpenAI, Anthropic, DeepSeek, Gemini o un altro provider.';

  @override
  String get enableAiService => 'Connettiti con C.O.L.O.R.';

  @override
  String get aiServiceReadyToast =>
      'L\'organizzazione dell\'intelligenza artificiale è attiva';

  @override
  String get aiServiceSettingsDescription =>
      'Se non disponi di una chiave API, utilizza un account C.O.L.O.R. per connetterti ai servizi del modello tradizionale.';

  @override
  String get advancedModelConfiguration => 'Configura la chiave API';

  @override
  String get skipForNow => 'Salta per ora';

  @override
  String get clearAuth => 'Cancella autenticazione';

  @override
  String get authorizing => 'Autorizzando...';

  @override
  String authFailed(Object error) {
    return 'Autenticazione non riuscita: $error';
  }

  @override
  String get authorized => 'Autorizzato';

  @override
  String authorizedAs(Object email) {
    return 'Autorizzato come $email';
  }

  @override
  String get authorizedSuccessfully => 'Autorizzato con successo';

  @override
  String get reAuthorize => 'Riautorizza';

  @override
  String get authorizeWithOpenAi => 'Autorizza con OpenAI';

  @override
  String get authorizeWithGoogle => 'Autorizza con Google';

  @override
  String get config => 'Configurazione';

  @override
  String get calendar => 'Calendario';

  @override
  String get reminders => 'Promemoria';

  @override
  String get writeToSystemFailed => 'Impossibile scrivere sul sistema';

  @override
  String permissionRequired(Object name) {
    return 'È richiesta l\'autorizzazione $name';
  }

  @override
  String permissionRationale(Object name) {
    return 'Consenti all\'app di accedere al tuo $name nelle Impostazioni in modo che possiamo crearlo per te.';
  }

  @override
  String get goToSettings => 'Vai su Impostazioni';

  @override
  String get unknownAction => 'Azione sconosciuta';

  @override
  String get discoveredCalendarEvent =>
      'Evento in calendario in attesa di conferma';

  @override
  String get discoveredReminder => 'Promemoria in attesa di conferma';

  @override
  String get addToCalendar => 'Aggiungi al calendario';

  @override
  String get addToReminders => 'Aggiungi ai promemoria';

  @override
  String get systemActionPendingExplanation =>
      'Non ancora aggiunto. Tocca di seguito per richiedere l\'autorizzazione e aggiungerla al tuo dispositivo.';

  @override
  String addedToSuccess(Object target) {
    return 'Aggiunto con successo a $target';
  }

  @override
  String get ignore => 'Ignorare';

  @override
  String get confirmDelete => 'Conferma l\'eliminazione';

  @override
  String get confirmDeleteSessionMessage =>
      'Eliminare questa conversazione? Questa operazione non può essere annullata.';

  @override
  String get delete => 'Eliminare';

  @override
  String get deleteSuccess => 'Eliminato con successo';

  @override
  String deleteFailed(Object error) {
    return 'Eliminazione non riuscita: $error';
  }

  @override
  String daysAgo(Object count) {
    return '$count giorni fa';
  }

  @override
  String get chatHistory => 'Cronologia chat';

  @override
  String get enterFullScreenTooltip => 'Entra a schermo intero';

  @override
  String get exitFullScreenTooltip => 'Esci dallo schermo intero';

  @override
  String get noConversations => 'Nessuna conversazione';

  @override
  String loadSessionListFailed(Object error) {
    return 'Impossibile caricare l\'elenco delle sessioni: $error';
  }

  @override
  String yesterdayAt(Object time) {
    return 'Ieri $time';
  }

  @override
  String get newChat => 'Nuova chiacchierata';

  @override
  String messageCount(Object count) {
    return '$count messaggi';
  }

  @override
  String get organize => 'Organizzare';

  @override
  String get pkmCategoryProject => 'Progetto';

  @override
  String get pkmCategoryProjectSubtitle =>
      'A breve termine · Obiettivi · Scadenze';

  @override
  String get pkmCategoryArea => 'Zona';

  @override
  String get pkmCategoryAreaSubtitle =>
      'A lungo termine · Responsabilità · Standard';

  @override
  String get pkmCategoryResource => 'Risorsa';

  @override
  String get pkmCategoryResourceSubtitle => 'Interessi · Ispirazione · Riserva';

  @override
  String get pkmCategoryArchive => 'Archivio';

  @override
  String get pkmCategoryArchiveSubtitle => 'Fatto · Inattivo · Riferimento';

  @override
  String get recentChanges => 'Cambiamenti recenti';

  @override
  String get noRecentChangesInThreeDays =>
      'Nessun cambiamento negli ultimi 3 giorni';

  @override
  String get unpinned => 'Sbloccato';

  @override
  String get pinnedStyle => 'Stile appuntato';

  @override
  String operationFailed(Object error) {
    return 'Operazione non riuscita: $error';
  }

  @override
  String get refreshingInsightData =>
      'Aggiornamento dei dati approfonditi. L\'operazione potrebbe richiedere qualche istante...';

  @override
  String refreshFailed(Object error) {
    return 'Aggiornamento non riuscito: $error';
  }

  @override
  String get sortUpdated => 'Ordinamento aggiornato';

  @override
  String sortSaveFailed(Object error) {
    return 'Impossibile salvare l\'ordinamento: $error';
  }

  @override
  String get insightCardDeleted => 'Scheda informativa eliminata';

  @override
  String deleteFailedShort(Object error) {
    return 'Eliminazione non riuscita: $error';
  }

  @override
  String get knowledgeInsight => 'Approfondimento della conoscenza';

  @override
  String get completeSort => 'Ordinamento completo';

  @override
  String get noKnowledgeInsight => 'Nessuna conoscenza approfondita';

  @override
  String insightProcessingBacklogMessage(Object count) {
    return 'Le attività in background $count sono ancora in fase di elaborazione.';
  }

  @override
  String get insightUnavailableMessage =>
      'Questo insight è ancora in fase di generazione o è stato aggiornato. Aggiorna gli approfondimenti e riprova più tardi.';

  @override
  String get artifactOpen => 'Aprire';

  @override
  String get updating => 'Aggiornamento...';

  @override
  String get update => 'Aggiornamento';

  @override
  String get enabled => 'Abilitato';

  @override
  String get disabled => 'Disabilitato';

  @override
  String appLockCooldown(Object seconds) {
    return 'Troppi tentativi. Riprova tra $seconds s';
  }

  @override
  String get appLockOn => 'Blocco app abilitato';

  @override
  String get appLockOff => 'Blocco app disabilitato';

  @override
  String get enableAppLockFirst => 'Abilita prima il blocco dell\'app';

  @override
  String get enterFourDigitPassword => 'Inserisci la password di 4 cifre';

  @override
  String get passwordSetAndLockOn =>
      'Password impostata e blocco app abilitato';

  @override
  String get appLockSettings => 'Impostazioni di blocco dell\'app';

  @override
  String get enableAppLock => 'Abilita il blocco dell\'app';

  @override
  String get enableAppLockSubtitle => 'Password richiesta all\'avvio dell\'app';

  @override
  String get enableBiometrics => 'Abilita la biometria';

  @override
  String get biometricsSubtitle => 'Utilizza Face ID o Touch ID per sbloccare';

  @override
  String get changePassword => 'Cambiare la password';

  @override
  String get setFourDigitPassword => 'Imposta una password di 4 cifre';

  @override
  String get reenterPasswordToConfirm =>
      'Reinserire la password per confermare';

  @override
  String get passwordMismatch =>
      'Le password non corrispondono. Per favore riprova.';

  @override
  String confirmDeleteCharacter(Object name) {
    return 'Eliminare il carattere \"$name\"? Questa operazione non può essere annullata.';
  }

  @override
  String get configureAiCharacter => 'Configura il personaggio AI';

  @override
  String get addCharacter => 'Aggiungi carattere';

  @override
  String get addCharacterSubtitle =>
      'Scegli i personaggi IA per unirti al tuo team di intuizione. Analizzeranno i dati della tua vita da diverse angolazioni.';

  @override
  String get noCharacters => 'Nessun personaggio';

  @override
  String loadCharacterFailed(Object error) {
    return 'Impossibile caricare i caratteri: $error';
  }

  @override
  String get noTags => 'Nessun tag';

  @override
  String get createSuccess => 'Creato con successo';

  @override
  String get updateSuccess => 'Aggiornato con successo';

  @override
  String saveFailed(Object error) {
    return 'Salvataggio non riuscito: $error';
  }

  @override
  String get newCharacter => 'Nuovo personaggio';

  @override
  String get editCharacter => 'Modifica personaggio';

  @override
  String get save => 'Salva';

  @override
  String get characterName => 'Nome del personaggio';

  @override
  String get characterNameHint => 'Dai un nome al tuo personaggio';

  @override
  String get pleaseEnterCharacterName => 'Inserisci il nome del personaggio';

  @override
  String get tagsLabel => 'Tag';

  @override
  String get tagsHint =>
      'per esempio. saggezza, riconoscimento, macro\nSepara più tag con virgole';

  @override
  String get characterPersonaLabel => 'Persona di carattere';

  @override
  String get characterPersonaHint =>
      'Includi persona, guida di stile, dialogo di esempio, filtri di conoscenza, ecc.\nUtilizzare ## per le intestazioni delle sezioni.';

  @override
  String get pleaseEnterCharacterPersona =>
      'Inserisci il personaggio del personaggio';

  @override
  String permissionRequestError(Object error) {
    return 'Errore nella richiesta di autorizzazione: $error';
  }

  @override
  String get permissionRequiredTitle => 'Permesso richiesto';

  @override
  String get permissionPermanentlyDeniedMessage =>
      'Hai negato permanentemente questa autorizzazione oppure il sistema la richiede. Si prega di abilitarlo nelle impostazioni di sistema.';

  @override
  String get getting => 'Ottenere...';

  @override
  String get unauthorized => 'Non autorizzato';

  @override
  String get authorizedGoToSettings =>
      'Autorizzato. Vai alle impostazioni di sistema per modificare.';

  @override
  String get location => 'Posizione';

  @override
  String get locationPermissionReason =>
      'Per registrare luoghi e caratteristiche relative alla posizione';

  @override
  String get photos => 'Foto';

  @override
  String get photosPermissionReason =>
      'Per selezionare foto, salvare immagini generate, ecc.';

  @override
  String get camera => 'Telecamera';

  @override
  String get cameraPermissionReason => 'Per scattare foto e video';

  @override
  String get microphone => 'Microfono';

  @override
  String get microphonePermissionReason =>
      'Per il riconoscimento vocale, la registrazione, ecc.';

  @override
  String get calendarPermissionReason =>
      'Per registrare il programma e leggere gli eventi del calendario';

  @override
  String get remindersPermissionReason =>
      'Per registrare e leggere i tuoi promemoria';

  @override
  String get fitnessAndMotion => 'Fitness e movimento';

  @override
  String get fitnessPermissionReason =>
      'Per la registrazione di dati sulla salute e sul movimento';

  @override
  String get notification => 'Notifica';

  @override
  String get notificationPermissionReason =>
      'Per inviare programmi e promemoria importanti';

  @override
  String get colorAgentNotificationPermissionTitle =>
      'Mantieni C.O.L.O.R. Agent in esecuzione in background';

  @override
  String get colorAgentNotificationPermissionMessage =>
      'C.O.L.O.R. Agent viene eseguito localmente sul tuo dispositivo. Le notifiche consentono a C.O.L.O.R. di mostrare i progressi e di continuare l\'elaborazione dopo aver lasciato l\'app o spento lo schermo. Se le notifiche sono disattivate, mantieni C.O.L.O.R. aperto in primo piano fino al termine dell\'attività.';

  @override
  String get loadDetailFailedRetryShort =>
      'Caricamento dettagli non riuscito, riprova più tardi.';

  @override
  String get total => 'Totale';

  @override
  String get estimatedCost => 'Costo stimato';

  @override
  String get byAgent => 'Per Agente';

  @override
  String get timeUpdated => 'Ora aggiornata';

  @override
  String updateFailed(Object error) {
    return 'Aggiornamento non riuscito: $error';
  }

  @override
  String get locationUpdated => 'Posizione aggiornata';

  @override
  String get confirmDeleteCardMessage =>
      'Eliminare questa carta? Questa operazione non può essere annullata.';

  @override
  String get cardDetailNotFound => 'Dettagli della carta non trovati';

  @override
  String get saySomething => 'Di \'qualcosa...';

  @override
  String get relatedMemories => 'Ricordi correlati';

  @override
  String get viewMore => 'Visualizza altro';

  @override
  String get relatedRecords => 'Record correlati';

  @override
  String get reply => 'Rispondere';

  @override
  String get replySent => 'Risposta inviata';

  @override
  String get insightTemplateGalleryTitle => 'Modelli di schede informative';

  @override
  String get timelineTemplateGalleryTitle =>
      'Modelli di carte della sequenza temporale';

  @override
  String get categoryTextual => 'Testuale';

  @override
  String get timelineFilterAll => 'TUTTO';

  @override
  String get insights => 'Approfondimenti';

  @override
  String get memoryTitle => 'Memoria';

  @override
  String get longTermProfile => 'Profilo a lungo termine';

  @override
  String get recentBuffer => 'Buffer recente';

  @override
  String errorLoadingMemory(Object error) {
    return 'Errore durante il caricamento della memoria: $error';
  }

  @override
  String get agentConfiguration => 'Configurazione dell\'agente';

  @override
  String get resetToDefaults => 'Ripristina le impostazioni predefinite';

  @override
  String get resetAllAgentConfigurationsTitle =>
      'Reimposta tutte le configurazioni dell\'agente';

  @override
  String get resetAllAgentConfigurationsMessage =>
      'Sei sicuro di voler reimpostare tutte le configurazioni dell\'agente sui valori predefiniti? Questa azione non può essere annullata.';

  @override
  String get resetButton => 'Reset';

  @override
  String loadDataFailed(Object error) {
    return 'Impossibile caricare i dati: $error';
  }

  @override
  String saveConfigFailed(Object error) {
    return 'Impossibile salvare la configurazione: $error';
  }

  @override
  String get selectLlmClient => 'Seleziona cliente LLM:';

  @override
  String get agentConfigurationsReset =>
      'Ripristino delle configurazioni dell\'agente';

  @override
  String resetFailed(Object error) {
    return 'Impossibile reimpostare: $error';
  }

  @override
  String get modelConfiguration => 'Configurazione del modello';

  @override
  String get resetAllConfigurationsTitle =>
      'Ripristina tutte le configurazioni';

  @override
  String get resetAllModelConfigurationsMessage =>
      'Sei sicuro di voler reimpostare tutte le configurazioni del modello sui valori predefiniti? Questa azione non può essere annullata.';

  @override
  String get modelConfigurationsReset =>
      'Ripristino delle configurazioni del modello';

  @override
  String get cannotDeleteDefaultConfiguration =>
      'Impossibile eliminare la configurazione predefinita';

  @override
  String get cannotDeleteConfigurationTitle =>
      'Impossibile eliminare la configurazione';

  @override
  String configUsedByAgentsMessage(Object agentList) {
    return 'Questa configurazione è attualmente utilizzata dai seguenti agenti:\n\n$agentList\n\nRiassegna questi agenti prima di eliminarli.';
  }

  @override
  String get ok => 'OK';

  @override
  String get deleteConfigurationTitle => 'Elimina configurazione';

  @override
  String confirmDeleteConfigMessage(Object key) {
    return 'Sei sicuro di voler eliminare \"$key\"?';
  }

  @override
  String get defaultLabel => 'Predefinito';

  @override
  String get setAsDefault => 'Imposta come predefinito';

  @override
  String get invalidJsonInExtraField => 'JSON non valido nel campo Extra';

  @override
  String get keyAlreadyExists => 'La chiave esiste già';

  @override
  String get resetConfigurationTitle => 'Ripristina configurazione';

  @override
  String get resetConfigurationMessage =>
      'Ripristinare questa configurazione ai valori predefiniti iniziali? Le modifiche attuali andranno perse.';

  @override
  String get configurationResetPressSave =>
      'Ripristino della configurazione. Premi Salva per applicare.';

  @override
  String get addConfiguration => 'Aggiungi configurazione';

  @override
  String get editConfiguration => 'Modifica configurazione';

  @override
  String get duplicateConfiguration => 'Configurazione duplicata';

  @override
  String get duplicate => 'Duplicato';

  @override
  String get keyIdLabel => 'ID di configurazione';

  @override
  String get keyIdHelper =>
      'Assegna un nome a questa configurazione, ad esempio deepseek o work-gpt.';

  @override
  String get required => 'Necessario';

  @override
  String get clientLabel => 'Fornitore di modelli';

  @override
  String get providerGroupOpenAi => 'OpenAI';

  @override
  String get providerGroupAnthropic => 'Antropico';

  @override
  String get providerGroupGoogle => 'Google';

  @override
  String get providerGroupOthers => 'Popolare';

  @override
  String get providerOpenAiApiKey => 'Chiave API';

  @override
  String get providerOpenAiResponses => 'Chiave API (risposte)';

  @override
  String get providerChatGptOauth => 'ChatGPT Pro/Plus';

  @override
  String get providerClaudeApiKey => 'Chiave API';

  @override
  String get providerBedrockSecret => 'Segreto del fondamento roccioso';

  @override
  String get providerGemini => 'Gemelli';

  @override
  String get providerGeminiOauth => 'Gemelli (Google OAuth)';

  @override
  String get providerKimi => 'Kimi (Moonshot)';

  @override
  String get providerQwen => 'Aliyun';

  @override
  String get providerSeed => 'Volcengine';

  @override
  String get providerZhipu => 'ZhipuGLM';

  @override
  String get providerDeepSeek => 'DeepSeek';

  @override
  String get providerMinimax => 'MiniMax';

  @override
  String get providerOpenRouter => 'OpenRouter';

  @override
  String get providerOllama => 'Ollama (locale)';

  @override
  String get providerMimo => 'Xiaomi MIMO';

  @override
  String get providerColor => 'Servizio proxy C.O.L.O.R.';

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
  String get colorSignIn => 'Registrazione';

  @override
  String get colorCreateAccount => 'Creare un account';

  @override
  String get colorUsername => 'Nome utente';

  @override
  String get colorPassword => 'Password';

  @override
  String get colorCreateAccountLink => 'Creare un account';

  @override
  String get colorSignInLink => 'Accedi invece';

  @override
  String get colorTopUp => 'Ricarica per iniziare a utilizzare C.O.L.O.R. AI';

  @override
  String get colorTopUpSuccess => 'Ricarica riuscita!';

  @override
  String get colorFillAllFields => 'Si prega di compilare tutti i campi';

  @override
  String get colorUsernameTooShort =>
      'Il nome utente deve contenere almeno 6 caratteri';

  @override
  String get colorAuthFailed => 'Autenticazione non riuscita';

  @override
  String get colorPaymentFailed => 'Impossibile creare il pagamento';

  @override
  String get colorLogout => 'Esci';

  @override
  String get colorTopUpButton => 'Ricaricare';

  @override
  String get colorTopUpChooseAmount => 'Scegli un importo';

  @override
  String colorTopUpEstimatedRecords(Object range) {
    return 'Informazioni sui record $range';
  }

  @override
  String get colorTopUpPlanStarter => 'Antipasto';

  @override
  String get colorTopUpPlanEveryday => 'Ogni giorno';

  @override
  String get colorTopUpPlanHighVolume => 'Alto volume';

  @override
  String get colorTopUpPlanCustom => 'Crediti personalizzati';

  @override
  String get colorTopUpPlanStarterSubtitle => 'Buono per provare C.O.L.O.R. AI';

  @override
  String get colorTopUpPlanEverydaySubtitle =>
      'Buono per l\'organizzazione regolare';

  @override
  String get colorTopUpPlanHighVolumeSubtitle => 'Buono per lotti più grandi';

  @override
  String get colorTopUpPlanCustomSubtitle =>
      'Inserisci un valore compreso tra 1 e 10.000 USD';

  @override
  String get colorTopUpCustomEstimate =>
      'La stima si basa sull\'importo inserito';

  @override
  String get colorCustomAmount => 'Importo personalizzato';

  @override
  String get colorViewHistory => 'Cronologia dell\'utilizzo';

  @override
  String colorBalanceLabel(Object amount) {
    return 'Saldo: $amount';
  }

  @override
  String get colorConfirmPassword => 'Conferma password';

  @override
  String get colorPasswordMismatch => 'Le password non corrispondono';

  @override
  String colorPayAmount(Object amount) {
    return 'Ricarica $amount';
  }

  @override
  String get modelIdLabel => 'Modello';

  @override
  String get modelIdHelper => 'per esempio. gemini-3.1-pro-anteprima, gpt-4o';

  @override
  String get fetchingModels => 'Recupero modelli in corso...';

  @override
  String get fetchModelsButton => 'Recupera modelli';

  @override
  String get enterApiKeyFirst =>
      'Inserisci prima la chiave API per recuperare i modelli';

  @override
  String get apiKeyLabel => 'Chiave API';

  @override
  String get baseUrlLabel => 'Endpoint API';

  @override
  String get advancedSettings => 'Impostazioni avanzate';

  @override
  String get testConnectionSuccess => 'Connessione riuscita';

  @override
  String get testConnectionFailed => 'Connessione non riuscita';

  @override
  String get testTypeText => 'Testo';

  @override
  String get testTypeVision => 'Visione';

  @override
  String get testButton => 'Test';

  @override
  String get testing => 'Prova...';

  @override
  String get proxyUrlOptional => 'URL proxy (facoltativo)';

  @override
  String get proxyUrlHelper => 'per esempio. http://127.0.0.1:7890';

  @override
  String get temperatureLabel => 'Temperatura';

  @override
  String get topPLabel => 'Superiore P';

  @override
  String get maxTokensLabel => 'Gettoni massimi';

  @override
  String get extraParamsJson => 'Parametri aggiuntivi (JSON)';

  @override
  String get invalidJson => 'JSON non valido';

  @override
  String get warning => 'Configurazione incompleta';

  @override
  String get invalidConfigurationWarning =>
      'La configurazione non è ancora completa (ad esempio, manca la chiave API o l\'ID modello). Puoi comunque salvarlo e configurarlo in seguito. Continuare?';

  @override
  String invalidModelConfigDetailed(Object agentId, Object configKey) {
    return 'L\'agente AI \"$agentId\" necessita di una configurazione del modello valida (chiave: \"$configKey\") per funzionare. Si prega di verificare le impostazioni del modello.';
  }

  @override
  String get invalidModelConfigPlain =>
      'Puoi continuare a registrare senza IA. Attiva l\'IA quando vuoi che organizzi e riassuma ciò che salvi.';

  @override
  String get keepRecording => 'Continua a registrare';

  @override
  String get turnOnAi => 'Attiva IA';

  @override
  String get discardChangesTitle => 'Lasciare questa pagina?';

  @override
  String get discardChangesMessage =>
      'Se hai apportato modifiche, salvale prima di uscire.';

  @override
  String get discardButton => 'Scartare';

  @override
  String get chooseLanguage => 'Scegli la lingua';

  @override
  String get chooseAvatar => 'Scegli Avatar';

  @override
  String get configureNow => 'Configura ora';

  @override
  String get modelNotConfiguredBanner =>
      'Modello AI non ancora configurato. Configuralo per sbloccare tutte le funzionalità.';

  @override
  String get modelNotConfiguredSubmitHint =>
      'Configura un modello AI prima della pubblicazione';

  @override
  String get processingStatus => 'Elaborazione';

  @override
  String get waitingForNetworkStatus => 'In attesa della rete';

  @override
  String get failedStatus => 'Fallito';

  @override
  String get failureReason => 'Motivo del fallimento';

  @override
  String get unknownError => 'Si è verificato un errore sconosciuto';

  @override
  String get enableFitness => 'Abilita Fitness';

  @override
  String get fitnessBannerMessage =>
      'Consenti l\'accesso al fitness per monitorare i dati relativi alla tua salute e alle tue attività.';

  @override
  String get fitnessDismissTitle => 'Saltare l\'accesso al fitness?';

  @override
  String get fitnessDismissMessage =>
      'Senza l\'autorizzazione per l\'attività fisica, l\'app non sarà in grado di raccogliere automaticamente i tuoi dati sanitari per approfondimenti e registrazioni automatiche.';

  @override
  String get skipAnyway => 'Salta comunque';

  @override
  String get proModelHint =>
      'Questo modello richiede un abbonamento ChatGPT Pro/Plus.';

  @override
  String get searchKnowledgeBase => 'Cerca nella base di conoscenza...';

  @override
  String get searchKnowledgeHint =>
      'Inserisci la parola chiave per cercare nomi di file o contenuti';

  @override
  String noSearchResults(Object query) {
    return 'Nessun risultato trovato per \"$query\"';
  }

  @override
  String get onlyMarkdownPreview => 'È supportata solo l\'anteprima Markdown';

  @override
  String get backupAndRestore => 'Backup e ripristino';

  @override
  String get createBackup => 'Crea backup';

  @override
  String get restoreBackup => 'Ripristina backup';

  @override
  String get backupDescription =>
      'Raccogli tutti i tuoi dati (schede, knowledge base, approfondimenti, impostazioni) in un file .color. Salvalo su iCloud Drive, Google Drive o qualsiasi posizione tramite il foglio di condivisione.';

  @override
  String get restoreDescription =>
      'Seleziona un file di backup .color per ripristinare tutti i dati. Ciò sovrascriverà i dati correnti.';

  @override
  String get selectBackupFile => 'Seleziona File di backup';

  @override
  String get estimatedSize => 'Dimensioni stimate';

  @override
  String get backupComplete => 'Backup creato';

  @override
  String backupFailed(Object error) {
    return 'Backup non riuscito: $error';
  }

  @override
  String get confirmRestore => 'Conferma ripristino';

  @override
  String get confirmRestoreMessage =>
      'Il ripristino sovrascriverà tutti i dati correnti, incluse schede, knowledge base, approfondimenti e impostazioni. Questa operazione non può essere annullata. Continuare?';

  @override
  String get restoreComplete => 'Ripristino completato';

  @override
  String get restoreAppliedHint => 'Dati ripristinati e ricaricati.';

  @override
  String get restoreRestartHint =>
      'I dati sono stati ripristinati. Riavvia l\'app affinché tutte le modifiche abbiano effetto.';

  @override
  String restoreFailed(Object error) {
    return 'Ripristino non riuscito: $error';
  }

  @override
  String get invalidBackupFile =>
      'File di backup non valido. Seleziona un file .color.';

  @override
  String get automaticBackup => 'Backup automatico';

  @override
  String get autoBackupDescription =>
      'Se abilitato, C.O.L.O.R. crea al massimo uno snapshot locale al giorno dopo l\'avvio o quando torna in primo piano.';

  @override
  String get backupSensitiveSettingsHint =>
      'Chiavi API, token di accesso e blocco app non sono inclusi per impostazione predefinita.';

  @override
  String get backupIncludeAiConfigTitle =>
      'Includi la configurazione IA nei backup';

  @override
  String get backupIncludeAiConfigSubtitle =>
      'Se attivo, impostazioni dei modelli e chiavi API vengono scritte in chiaro nel backup e ripristinate con esso. Conserva i backup in un luogo di cui ti fidi.';

  @override
  String get backupLocation => 'Posizione';

  @override
  String get backupLocationDetails => 'Dettagli sulla posizione';

  @override
  String get backupLocationSummary => 'Mostrato nell\'app';

  @override
  String get backupLocationFullPath => 'Percorso completo';

  @override
  String get backupLocationUri => 'URI di accesso alla cartella';

  @override
  String get copyBackupLocationPath => 'Copia percorso';

  @override
  String get backupLocationCopied => 'Posizione del backup copiata';

  @override
  String androidBackupLocationSelected(Object folderName) {
    return 'Cartella selezionata: $folderName';
  }

  @override
  String get iosICloudBackupLocation => 'iCloud Drive > C.O.L.O.R. > Backup';

  @override
  String get iosAppDocumentsBackupLocation =>
      'File > Sul mio iPhone > C.O.L.O.R. > Backup';

  @override
  String get autoBackupStatus => 'Stato';

  @override
  String get noAutoBackupYet => 'Nessun backup automatico ancora';

  @override
  String lastBackupAt(Object time) {
    return 'Ultimo backup: $time';
  }

  @override
  String get autoBackupRetention => 'Conservazione';

  @override
  String autoBackupRetentionDays(Object days) {
    return '$days giorni';
  }

  @override
  String get autoBackupRetentionForever => 'Conserva per sempre';

  @override
  String get autoBackupMaxSize => 'Tappo di stoccaggio';

  @override
  String autoBackupRetentionLimitHint(Object size) {
    return 'La pulizia automatica mantiene gli snapshot automatici in $size. Le istantanee di sicurezza e le esportazioni manuali vengono conservate separatamente.';
  }

  @override
  String get createSnapshotNow => 'Esegui il backup adesso';

  @override
  String get backupLocationMenu => 'Cambia posizione';

  @override
  String get defaultBackupLocation => 'Cartella di backup predefinita';

  @override
  String get defaultBackupLocationAndroidDesc =>
      'Utilizza la cartella dei file esterni specifica dell\'app di C.O.L.O.R.. Non è necessaria alcuna autorizzazione di archiviazione.';

  @override
  String get chooseBackupLocation => 'Scegli la cartella di backup';

  @override
  String get chooseBackupLocationAndroidDesc =>
      'Scegli una cartella con il selettore di sistema di Android e concedi l\'accesso permanente a C.O.L.O.R..';

  @override
  String get storedBackups => 'Backup archiviati';

  @override
  String get noStoredBackups =>
      'I backup automatici verranno visualizzati qui dopo la prima istantanea.';

  @override
  String get backupTypeAutoSnapshot => 'Istantanea automatica';

  @override
  String get backupTypeSafetySnapshot => 'Istantanea sulla sicurezza';

  @override
  String get backupTypeManualBackup => 'Backup manuale';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get restoreThisBackup => 'Ripristina questo backup';

  @override
  String get deleteThisBackup => 'Elimina questo backup';

  @override
  String get confirmDeleteBackup => 'Eliminare il backup?';

  @override
  String confirmDeleteBackupMessage(Object fileName) {
    return 'Eliminare $fileName? Questa operazione rimuove il file di backup archiviato e non può essere annullata.';
  }

  @override
  String backupDeleted(Object fileName) {
    return 'Backup eliminato: $fileName';
  }

  @override
  String backupDeleteFailed(Object error) {
    return 'Impossibile eliminare il backup: $error';
  }

  @override
  String get creatingSafetySnapshot => 'Creazione istantanea di sicurezza...';

  @override
  String autoBackupCreated(Object fileName) {
    return 'Istantanea creata: $fileName';
  }

  @override
  String backupLocationFailed(Object error) {
    return 'Impossibile aggiornare la posizione del backup: $error';
  }

  @override
  String get backupImportCreatedAt => 'Creato';

  @override
  String get backupImportSourceVersion => 'Versione sorgente';

  @override
  String get backupImportFlavor => 'Costruire';

  @override
  String get backupLegacyFormat => 'Backup legacy (nessun manifest)';

  @override
  String get restoreInProgress => 'Ripristino del backup...';

  @override
  String get dataStorage => 'Archiviazione dei dati';

  @override
  String get dataStorageDescriptionAndroid =>
      'Scegli una cartella personalizzata in cui archiviare il tuo spazio di lavoro. I dati vengono conservati quando reinstalli l\'app.';

  @override
  String get dataStorageDescriptionIOS =>
      'Attiva iCloud per sincronizzare il tuo spazio di lavoro su tutti i dispositivi e conservare i dati quando reinstalli l\'app.';

  @override
  String get storageLocationApp => 'Archiviazione dell\'app';

  @override
  String get storageLocationAppDesc =>
      'I dati vengono archiviati all\'interno dell\'app e verranno rimossi durante la disinstallazione.';

  @override
  String get storageLocationCustom =>
      'Archiviazione del dispositivo (cartella personalizzata)';

  @override
  String get storageLocationCustomDesc =>
      'Memorizza i dati in una cartella di tua scelta. I dati persistono durante la reinstallazione se la cartella rimane.';

  @override
  String get storageLocationICloud => 'Archivia su iCloud';

  @override
  String get storageLocationICloudDesc =>
      'Sincronizza il tuo spazio di lavoro su tutti i dispositivi Apple. I dati rimangono dopo la reinstallazione.';

  @override
  String storageLocationCurrent(Object location) {
    return 'Attuale: $location';
  }

  @override
  String get icloudRequiresCapability =>
      'Accedi a iCloud e attiva iCloud Drive per utilizzare lo spazio di archiviazione di iCloud.';

  @override
  String get loadingFromICloud => 'Ripristino dei dati da iCloud…';

  @override
  String get switchingToICloud =>
      'Passaggio allo spazio di archiviazione iCloud…';

  @override
  String get switchingStorage => 'Cambio di spazio di archiviazione…';

  @override
  String get customFolderAccessDenied =>
      'Impossibile leggere o scrivere in questa cartella. Concedi l\'autorizzazione di archiviazione o scegli un\'altra posizione.';

  @override
  String get configured => 'Configurato';

  @override
  String get apiKeyNotSet => 'Chiave API non impostata: tocca per configurare';

  @override
  String get bottomNavTimeline => 'Cronologia';

  @override
  String get bottomNavLibrary => 'Biblioteca';

  @override
  String get aiGeneratedLabel => 'Generato dall\'intelligenza artificiale';

  @override
  String sourceTraceWithCount(Object count) {
    return 'TRACCIA ORIGINE ($count)';
  }

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountDesc =>
      'Elimina definitivamente tutti i dati locali e ripristina l\'app.';

  @override
  String get deleteAccountConfirmTitle => 'Eliminare l\'account?';

  @override
  String get deleteAccountConfirmMessage =>
      'Ciò eliminerà definitivamente tutti i tuoi dati, comprese le schede della sequenza temporale, la knowledge base, le registrazioni e le impostazioni. Questa azione non può essere annullata.';

  @override
  String deleteAccountTypeName(Object name) {
    return 'Digita \"$name\" per confermare';
  }

  @override
  String get deleteAccountTypeHint =>
      'Inserisci il tuo nome utente per confermare';

  @override
  String get llmConsentTitle => 'Consenso alla condivisione dei dati';

  @override
  String llmConsentMessage(Object provider) {
    return 'Per abilitare le funzionalità AI, C.O.L.O.R. deve inviare i tuoi dati a $provider per l\'elaborazione. Ciò include:\n\n• Testo inserito (note, trascrizioni vocali)\n• Metadati delle foto e testo estratto (OCR)\n• Riepiloghi di salute e forma fisica\n• Contenuto della scheda Cronologia\n\nI tuoi dati vengono inviati direttamente dal tuo dispositivo a $provider. C.O.L.O.R. non memorizza né trasmette i tuoi dati attraverso nessun altro server.\n\nConsulta l\'informativa sulla privacy di $provider per sapere come gestiscono i tuoi dati.\n\nAccetti di inviare i tuoi dati a $provider per l\'elaborazione AI?';
  }

  @override
  String get llmConsentAgree => 'Sono d\'accordo';

  @override
  String get llmConsentDecline => 'Declino';

  @override
  String get customAgents => 'Agenti personalizzati';

  @override
  String get noCustomAgents => 'Nessun agente personalizzato configurato.';

  @override
  String get deleteAgent => 'Elimina agente';

  @override
  String deleteAgentConfirm(Object name) {
    return 'Eliminare l\'agente personalizzato \"$name\"?';
  }

  @override
  String get deleted => 'Eliminato';

  @override
  String get saved => 'Salvato';

  @override
  String get newAgent => 'Nuovo agente';

  @override
  String get editAgent => 'Modifica agente';

  @override
  String get agentName => 'Nome dell\'agente';

  @override
  String get agentNameHint => 'il mio agente personalizzato';

  @override
  String get agentNameRequired => 'Necessario';

  @override
  String get agentNameInvalid => 'Solo lettere, cifre e trattini';

  @override
  String get agentNameExists => 'Il nome esiste già';

  @override
  String get hostAgentType => 'Tipo di agente host';

  @override
  String get skillDirectory => 'Elenco delle competenze';

  @override
  String get skillDirInvalid =>
      'Deve essere un percorso relativo (non iniziale / o ..)';

  @override
  String get workingDirectory => 'Directory di lavoro (facoltativo)';

  @override
  String get workingDirectoryHint =>
      'Lasciare vuoto per impostazione predefinita dell\'area di lavoro';

  @override
  String get llmConfig => 'Configurazione LLM';

  @override
  String get eventType => 'Tipo di evento';

  @override
  String get executionMode => 'Modalità di esecuzione';

  @override
  String get executionModeAsync => 'Asincrono';

  @override
  String get executionModeSync => 'Sincronizzazione';

  @override
  String get dependsOn => 'Dipende';

  @override
  String get dependsOnHint => 'Seleziona dipendenze';

  @override
  String get priority => 'Priorità';

  @override
  String get maxRetries => 'Numero massimo di tentativi';

  @override
  String get systemPromptLabel => 'Prompt del sistema (facoltativo)';

  @override
  String get systemPromptHint =>
      'Ulteriori istruzioni aggiunte al prompt dell\'agente host';

  @override
  String get eventSerializer => 'Serializzatore di eventi';

  @override
  String get eventSerializerDefault => 'Predefinito (XML)';

  @override
  String get enabledLabel => 'Abilitato';

  @override
  String get skillsManagement => 'Gestione delle competenze';

  @override
  String get skillsManagementEmpty => 'Nessuna competenza ancora';

  @override
  String get downloadSkill => 'Scarica Abilità';

  @override
  String get downloadFile => 'Scarica file';

  @override
  String get downloading => 'Download in corso...';

  @override
  String get downloadSuccess => 'Abilità scaricata correttamente';

  @override
  String downloadFailed(Object error) {
    return 'Download non riuscito: $error';
  }

  @override
  String get deleteConfirm => 'Conferma eliminazione';

  @override
  String deleteConfirmMessage(String name) {
    return 'Sei sicuro di voler eliminare \"$name\"?';
  }

  @override
  String get invalidUrl => 'Inserisci un URL valido';

  @override
  String get urlHint => 'https://example.com/skill.zip';

  @override
  String get newFolder => 'Nuova cartella';

  @override
  String get newFile => 'Nuovo fascicolo';

  @override
  String get folderName => 'Nome della cartella';

  @override
  String get fileName => 'Nome del file';

  @override
  String get nameRequired => 'Il nome è obbligatorio';

  @override
  String get nameInvalid => 'Il nome non può contenere / o ..';

  @override
  String createFailed(Object error) {
    return 'Creazione non riuscita: $error';
  }

  @override
  String get fileContent => 'Contenuto del file';

  @override
  String get saveSuccess => 'Salvato con successo';

  @override
  String downloadToCurrentDir(String dir) {
    return 'Lo zip verrà estratto nella directory corrente: $dir';
  }

  @override
  String get privacyPolicy => 'politica sulla riservatezza';

  @override
  String get privacyPolicyDesc => 'Come C.O.L.O.R. gestisce i tuoi dati';

  @override
  String get llmAuthError =>
      'Autenticazione API non riuscita. Controlla la configurazione LLM in Impostazioni.';

  @override
  String get llmBadRequestError =>
      'La richiesta è stata respinta dal fornitore LLM. Il formato di input potrebbe non essere supportato dal modello attuale.';

  @override
  String get llmRateLimitError =>
      'Limite di velocità API superato. Per favore riprova più tardi.';

  @override
  String get llmServerError =>
      'Il servizio LLM è temporaneamente non disponibile. Per favore riprova più tardi.';

  @override
  String get llmNetworkError =>
      'Connessione di rete non riuscita. Controlla la tua connessione Internet.';

  @override
  String get llmUnknownError =>
      'Si è verificato un errore imprevisto durante l\'elaborazione del contenuto.';

  @override
  String get llmErrorDialogTitle => 'Elaborazione non riuscita';

  @override
  String get goToModelConfig => 'Vai su Impostazioni';

  @override
  String get speechModelDownloadTitle => 'Scarica il modello vocale';

  @override
  String speechModelDownloadDesc(Object sizeMB) {
    return 'È richiesto un download del modello una tantum (~${sizeMB}MB).\n\nUna volta scaricata, la trascrizione viene eseguita interamente sul dispositivo.';
  }

  @override
  String get speechModelStartDownload => 'Avvia il download';

  @override
  String get speechModelChooseSource => 'Scegli la fonte di download:';

  @override
  String get speechModelChinaMirror => '🇨🇳 China Mirror (più veloce in CN)';

  @override
  String get speechModelGithub => '🌐 GitHub (globale)';

  @override
  String get speechModelDownloading => 'Download del modello...';

  @override
  String get speechModelConnecting => 'Connessione...';

  @override
  String get deleteSpeechModel => 'Elimina modello vocale';

  @override
  String get confirmDeleteSpeechModelMessage =>
      'Eliminare i file del modello di riconoscimento vocale locale scaricati? Verranno scaricati di nuovo la prossima volta che verrà utilizzata la sintesi vocale locale.';

  @override
  String get speechModelDeletedSuccess => 'File del modello vocale eliminati';

  @override
  String get speechModelNotDownloaded =>
      'Nessun file del modello vocale scaricato trovato';

  @override
  String speechModelDeleteFailed(Object error) {
    return 'Impossibile eliminare i file del modello vocale: $error';
  }

  @override
  String get speechNoResult => 'Nessun parlato rilevato';

  @override
  String get useLocalSpeechToTextTitle =>
      'Utilizza la parlata locale per inviare messaggi di testo';

  @override
  String get useLocalSpeechToTextDesc =>
      'Se abilitato, l\'audio viene trascritto sul dispositivo prima dell\'invio, utile per i modelli che non supportano l\'input audio. Quando disabilitato, l\'audio originale viene inviato direttamente al modello.';

  @override
  String get localSpeechModelTitle => 'Modello vocale';

  @override
  String get localSpeechModelSenseVoice => 'SenseVoice';

  @override
  String get localSpeechModelWhisper => 'Multilingue';

  @override
  String get localSpeechLanguageTitle => 'Lingua parlata';

  @override
  String get localSpeechLanguageAuto => 'Auto';

  @override
  String get localSpeechLanguageUnsupported =>
      'Questo modello sul dispositivo non copre quella lingua. Multilingue include il tedesco e altre lingue europee. SenseVoice copre cinese, inglese, giapponese, coreano e cantonese.';

  @override
  String get analyzeVocalToneTitle => 'Analizza il tono della voce';

  @override
  String get analyzeVocalToneDesc =>
      'Spento per impostazione predefinita. Quando è acceso, una nota breve su umore ed energia viene aggiunta alla bozza vocale prima dell\'invio. Un modello sul dispositivo resta sul dispositivo. L\'audio va al modello configurato solo se quel modello sul dispositivo non ha un segno di tono.';

  @override
  String vocalToneLine(String mood, String energy) {
    return 'Tono della voce: $mood, $energy.';
  }

  @override
  String get vocalToneMoodHappy => 'felice';

  @override
  String get vocalToneMoodSad => 'triste';

  @override
  String get vocalToneMoodAngry => 'arrabbiato';

  @override
  String get vocalToneMoodCalm => 'calmo';

  @override
  String get vocalToneMoodTense => 'teso';

  @override
  String get vocalToneMoodDispleased => 'scontento';

  @override
  String get vocalToneMoodSurprised => 'sorpreso';

  @override
  String get vocalToneMoodLaughter => 'risata';

  @override
  String get vocalToneMoodCrying => 'pianto';

  @override
  String get vocalToneEnergyLow => 'energia bassa';

  @override
  String get vocalToneEnergySteady => 'energia stabile';

  @override
  String get vocalToneEnergyHigh => 'energia alta';

  @override
  String get pendingAiProcessingHint => 'Configura il modello AI da elaborare';

  @override
  String get visionBadge => 'Visione';

  @override
  String get notMultimodalHint =>
      'C.O.L.O.R. si affida alle capacità del modello multimodale per l\'analisi dei media. Se i tuoi record contengono immagini, assicurati che il modello configurato supporti l\'input di immagini.';

  @override
  String get defaultModelPrefix => 'Predefinito';

  @override
  String get recommendedBadge => 'Raccomandato';

  @override
  String get readOnlyBadge => 'CHIACCHIERATA';

  @override
  String get switchCompanion => 'Cambia compagno';

  @override
  String get personaChatInputHint => 'Digita un messaggio...';

  @override
  String get today => 'Oggi';

  @override
  String get tomorrow => 'Domani';

  @override
  String get yesterday => 'Ieri';

  @override
  String get showInsightTextTitle =>
      'Mostra il commento di approfondimento C.O.L.O.R.';

  @override
  String get showInsightTextDesc =>
      'Se mostrare l\'approfondimento C.O.L.O.R. come commento appuntato nella sezione dei commenti sui dettagli della carta.';

  @override
  String get enableCharacterAutonomyTitle => 'Percezione e contatto spontaneo';

  @override
  String get enableCharacterAutonomyDesc =>
      'Consenti al tuo compagno di ricordare le nuove annotazioni in background e decidere quando scriverti.';

  @override
  String get enableCharacterCommentTitle => 'Commento automatico dei caratteri';

  @override
  String get enableCharacterCommentDesc =>
      'I personaggi commentano automaticamente i nuovi record.';

  @override
  String get maxCommentCharactersTitle =>
      'Numero massimo di caratteri di commento';

  @override
  String get maxCommentCharactersDesc =>
      'Quanti caratteri possono commentare ciascun record.';

  @override
  String replyTo(String name) {
    return 'Rispondi a $name';
  }

  @override
  String get cdnSignalsComments => 'Nuova risposta ricevuta';

  @override
  String get cdnSignalsInsight => 'Nuove informazioni generate';

  @override
  String get cdnSignalsBoth => 'Nuova risposta e approfondimento';

  @override
  String get untitledCard => 'Carta senza titolo';

  @override
  String get locationContextTitle => 'Contesto della posizione';

  @override
  String get locationContextDescription =>
      'Contesto attuale della città e del quartiere per la chat dell\'agente';

  @override
  String get locationContextAttachTitle =>
      'Allega la posizione corrente alla chat';

  @override
  String get locationContextAttachDesc =>
      'Utilizza il GPS del dispositivo e la geocodificazione inversa per fornire all\'agente il contesto di città, distretto e quartiere.';

  @override
  String get reverseGeocodingProvider => 'Provider di geocodifica inversa';

  @override
  String get amapProviderName => 'Una mappa';

  @override
  String get amapApiKey => 'Chiave API Amap';

  @override
  String get amapGcj02Note =>
      'Amap utilizza le coordinate GCJ-02. Il GPS del dispositivo viene convertito prima della geocodifica inversa.';

  @override
  String get contextGranularity => 'Granularità del contesto';

  @override
  String get granularityCity => 'Città';

  @override
  String get granularityDistrict => 'Quartiere';

  @override
  String get granularityNeighborhood => 'Quartiere';

  @override
  String get granularityStreet => 'Strada';

  @override
  String get granularityFullAddress => 'Candidato con indirizzo completo';

  @override
  String get locationFreshness => 'Freschezza della posizione';

  @override
  String minutesShort(int minutes) {
    return '$minutes minuti';
  }

  @override
  String get oneHour => '1 ora';

  @override
  String get testCurrentLocation => 'Testare la posizione attuale';

  @override
  String locationTestFailed(String error) {
    return 'Non riuscito: $error';
  }

  @override
  String get locationDebugGps => 'GPS';

  @override
  String get locationDebugReverseGeocode => 'Geocodifica inversa';

  @override
  String get locationDebugProvider => 'Fornitore';

  @override
  String get locationDebugAgentContext => 'Contesto dell\'agente';

  @override
  String get locationDebugSource => 'Fonte';

  @override
  String get locationDebugAddressSummary => 'Riepilogo degli indirizzi';

  @override
  String get locationDebugFullAddress => 'Indirizzo completo';

  @override
  String get locationDebugCoordinates => 'Coordinate';

  @override
  String get locationDebugAccuracy => 'Precisione';

  @override
  String get locationDebugReason => 'Motivo';

  @override
  String get locationDebugOk => 'OK';

  @override
  String get locationDebugUnavailable => 'non disponibile';

  @override
  String get locationDebugInjected => 'iniettato';

  @override
  String get locationDebugNotInjected => 'non iniettato';

  @override
  String get locationStatusUpdatedAt => 'Aggiornato';

  @override
  String get locationStatusSuccessTitle => 'La posizione attuale è pronta';

  @override
  String get locationStatusSuccessBody =>
      'C.O.L.O.R. può allegare questo riepilogo della posizione quando il contesto della posizione è rilevante.';

  @override
  String get locationStatusApproximateTitle => 'Posizione solo approssimativa';

  @override
  String get locationStatusApproximateBody =>
      'La precisione sembra a livello di città o area. Puoi continuare a usarlo o abilitare Posizione precisa nelle impostazioni di sistema per un contesto più ristretto.';

  @override
  String get locationStatusServiceDisabledTitle =>
      'La posizione del sistema è disattivata';

  @override
  String get locationStatusServiceDisabledBody =>
      'C.O.L.O.R. utilizza solo il GPS del dispositivo e non deduce la posizione dalla rete o dall\'IP. Su Android, apri le impostazioni di Posizione; su iOS, abilita Impostazioni > Privacy e sicurezza > Servizi di localizzazione.';

  @override
  String get locationStatusPermissionDeniedTitle =>
      'È necessaria l\'autorizzazione alla posizione';

  @override
  String get locationStatusPermissionDeniedBody =>
      'Consenti a C.O.L.O.R. di utilizzare la posizione durante i test o quando è necessario il contesto della posizione. Non è sempre richiesto l\'accesso.';

  @override
  String get locationStatusPermissionForeverTitle =>
      'L\'autorizzazione alla posizione è bloccata';

  @override
  String get locationStatusPermissionForeverBody =>
      'Apri le impostazioni dell\'app e consenti la posizione per C.O.L.O.R.. Su iOS, è sufficiente utilizzare l\'app.';

  @override
  String get locationStatusDisabledTitle =>
      'Il contesto della posizione è disattivato';

  @override
  String get locationStatusDisabledBody =>
      'Attiva l\'interruttore in alto e salva quando desideri che C.O.L.O.R. alleghi la posizione del dispositivo al contesto dell\'agente.';

  @override
  String get locationStatusGeocodeUnavailableTitle =>
      'Il GPS funziona, la ricerca dell\'indirizzo non è riuscita';

  @override
  String get locationStatusGeocodeUnavailableBody =>
      'C.O.L.O.R. ha le coordinate ma non inserirà nell\'agente il contesto solo GPS. Controlla il provider di geocodifica inversa e riprova.';

  @override
  String get locationStatusUnavailableTitle => 'Posizione non disponibile';

  @override
  String get locationStatusUnavailableBody =>
      'Controlla i servizi di localizzazione del sistema e l\'autorizzazione dell\'app, quindi prova di nuovo.';

  @override
  String get allowLocationPermissionButton =>
      'Consenti l\'autorizzazione alla posizione';

  @override
  String get openAppSettingsButton => 'Apri le impostazioni dell\'app';

  @override
  String get openLocationSettingsButton => 'Apri le impostazioni di posizione';

  @override
  String get locationSettingsOpenFailed =>
      'Impossibile aprire le impostazioni di sistema.';

  @override
  String locationActionFailed(String error) {
    return 'Azione sulla posizione non riuscita: $error';
  }

  @override
  String get settingsSearchPlaceholder => 'Cerca impostazioni...';

  @override
  String get settingsSearchEmpty =>
      'Nessuna impostazione corrispondente trovata';

  @override
  String get importCharacterCard => 'Importa personaggio / competenza';

  @override
  String get firstMessageLabel => 'Primo messaggio';

  @override
  String get firstMessageHint =>
      'Saluto inviato alla prima conversazione (facoltativo)';

  @override
  String get systemPromptOverrideLabel => 'Ignora la richiesta di sistema';

  @override
  String get systemPromptOverrideHint =>
      'Sostituisci il prompt di sistema predefinito (avanzato, facoltativo)';

  @override
  String get postHistoryInstructionsLabel => 'Istruzioni post-storia';

  @override
  String get postHistoryInstructionsHint =>
      'Istruzioni inserite dopo la cronologia della chat, prima della risposta (facoltativo)';

  @override
  String get mesExampleLabel => 'Esempi di messaggi';

  @override
  String get mesExampleHint =>
      'Dialoghi di esempio che mostrano lo stile del carattere (facoltativo)';

  @override
  String get worldBookTitle => 'Libro del mondo';

  @override
  String get worldBookSubtitle =>
      'Conoscenza di base inserita quando vengono attivate le parole chiave';

  @override
  String get characterMemoryTitle => 'Memoria dei personaggi';

  @override
  String get characterMemorySubtitle =>
      'Dinamiche di relazione e ricordi di interazione tra personaggio e utente';

  @override
  String get addTooltip => 'Aggiungere';

  @override
  String get constantBadge => 'Costante';

  @override
  String worldEntryFallbackName(Object index) {
    return 'Voce $index';
  }

  @override
  String keywordsPrefix(Object keys) {
    return 'Parole chiave: $keys';
  }

  @override
  String memoryFallbackName(Object index) {
    return 'Memoria $index';
  }

  @override
  String get addWorldEntry => 'Aggiungi voce di libro mondiale';

  @override
  String get editWorldEntry => 'Modifica la voce del libro mondiale';

  @override
  String get commentTitleLabel => 'Commento/Titolo';

  @override
  String get entryDescriptionHint => 'Descrizione della voce (facoltativa)';

  @override
  String get triggerKeywordsLabel => 'Parole chiave attivatrici';

  @override
  String get triggerKeywordsHint =>
      'Separati da virgole, ad esempio: magia, incantesimo';

  @override
  String get contentLabel => 'Contenuto';

  @override
  String get worldEntryContentHint =>
      'Conoscenza di base inserita quando si attivano le parole chiave';

  @override
  String get enabledCheckbox => 'Abilitato';

  @override
  String get addMemory => 'Aggiungi memoria';

  @override
  String get editMemory => 'Modifica memoria';

  @override
  String get memoryLabelField => 'Etichetta';

  @override
  String get memoryLabelHint =>
      'Identificatore univoco, ad esempio: preferenza del nome';

  @override
  String get memoryContentHint => 'Contenuto della memoria';

  @override
  String get salienceLabel => 'Salienza:';

  @override
  String get labelCannotBeEmpty => 'L\'etichetta non può essere vuota';

  @override
  String importSuccess(Object name) {
    return '$name importato correttamente';
  }

  @override
  String importFailed(Object error) {
    return 'Importazione non riuscita: $error';
  }

  @override
  String get skillDescriptionLabel => 'Panoramica della competenza';

  @override
  String skillReferencesCount(Object count) {
    return '$count file di riferimento (salvati nello spazio di lavoro del personaggio dopo l\'importazione, letti su richiesta)';
  }

  @override
  String get supportedFormats => 'Formati supportati';

  @override
  String get tavernImportDescription =>
      '• Carte personaggio SillyTavern V2 (.json)\n• Immagini PNG con schede incorporate (.png)\n\nCampi come persona, libro mondiale, ecc. verranno automaticamente mappati sul formato carattere C.O.L.O.R..\n• Competenze di personalità (.md / .zip con SKILL.md)\n\nCampi come persona e world book vengono mappati automaticamente al formato C.O.L.O.R.; i file di competenza diventano un personaggio e i riferimenti vengono salvati nel suo spazio di lavoro.';

  @override
  String get pickCharacterFile => 'Scegli File di caratteri';

  @override
  String get repickFile => 'Scegli un altro file';

  @override
  String get personaSettingSection => 'Persona';

  @override
  String get systemPromptSection => 'Richiesta di sistema';

  @override
  String worldEntriesCount(Object count) {
    return 'Libro del mondo: $count voci';
  }

  @override
  String fileLabel(Object filename) {
    return 'File: $filename';
  }

  @override
  String conflictWarning(Object names) {
    return 'Esiste già un carattere con lo stesso nome: $names. L\'importazione creerà un nuovo carattere senza sovrascrivere quelli esistenti.';
  }

  @override
  String get setPrimaryCompanionTitle => 'Imposta come compagno principale';

  @override
  String get setPrimaryCompanionSubtitle =>
      'Impostato automaticamente come compagno principale dopo l\'importazione';

  @override
  String get confirmImport => 'Conferma l\'importazione';

  @override
  String get chatBackground => 'Sfondo della chat';

  @override
  String get chooseChatBackgroundImage => 'Scegli l\'immagine di sfondo';

  @override
  String get earlyUpdateSettingsTitle => 'Aggiornamenti in accesso anticipato';

  @override
  String get earlyUpdateSettingsDesc =>
      'Controlla le pre-release di GitHub per l\'APK iniziale corrispondente, scaricalo e consegnalo al programma di installazione di Android.';

  @override
  String get earlyUpdateUnsupported =>
      'I primi aggiornamenti sono disponibili solo nella build Android Early.';

  @override
  String get earlyUpdateAutoCheckTitle =>
      'Controllo automatico degli aggiornamenti';

  @override
  String get earlyUpdateAutoCheckDesc =>
      'Controllare all\'avvio al massimo una volta ogni 12 ore.';

  @override
  String get earlyUpdateWifiOnlyTitle => 'Scarica solo tramite Wi-Fi';

  @override
  String get earlyUpdateWifiOnlyDesc =>
      'Salta i download degli aggiornamenti durante l\'utilizzo dei dati mobili.';

  @override
  String get earlyUpdateAutoInstallTitle =>
      'Download e installazione automatici';

  @override
  String get earlyUpdateAutoInstallDesc =>
      'Quando viene trovata una nuova build, scaricala e apri automaticamente il programma di installazione Android.';

  @override
  String get earlyUpdateCheckNow => 'Controlla ora';

  @override
  String get earlyUpdateChecking => 'Controllo delle pre-release di GitHub...';

  @override
  String get earlyUpdateSkippedMobile =>
      'Saltato perché i download solo Wi-Fi sono abilitati.';

  @override
  String get earlyUpdateNoUpdate => 'Sei già sull\'ultima versione Early.';

  @override
  String earlyUpdateFound(Object version, Object build) {
    return 'La versione iniziale $version+$build è disponibile.';
  }

  @override
  String get earlyUpdateDownloadAndInstall => 'Scarica e installa';

  @override
  String get earlyUpdateDownloadInProgress =>
      'Download dell\'aggiornamento in corso...';

  @override
  String earlyUpdateDownloadingPercent(Object percent) {
    return 'Download aggiornamento: $percent%';
  }

  @override
  String get earlyUpdateDownloadReadyToInstall =>
      'Pacchetto di aggiornamento scaricato. Pronto per l\'installazione.';

  @override
  String get earlyUpdateInstallDownloadedPackage =>
      'Installa il pacchetto scaricato';

  @override
  String get earlyUpdateClearDownloadedPackage =>
      'Cancella il pacchetto scaricato';

  @override
  String get earlyUpdateClearDownloadedPackageSuccess =>
      'Pacchetto di aggiornamento scaricato cancellato.';

  @override
  String get earlyUpdateInstallStarted =>
      'È stato aperto il programma di installazione di Android.';

  @override
  String get earlyUpdateInstallPermissionRequired =>
      'Consenti a C.O.L.O.R. di installare app sconosciute, quindi tocca Scarica e installa di nuovo.';

  @override
  String earlyUpdateLastChecked(Object time) {
    return 'Ultimo controllo: $time';
  }

  @override
  String earlyUpdateCheckFailed(Object error) {
    return 'Controllo aggiornamento non riuscito: $error';
  }

  @override
  String get earlyUpdateDialogTitle => 'Aggiornamento anticipato disponibile';

  @override
  String get earlyUpdateReleaseNotes => 'Note sulla versione';

  @override
  String get dismissAllNotifications => 'Cancella tutto';

  @override
  String get dismissByType => 'Cancella per tipo';

  @override
  String get dismissTypeSystemAction => 'Promemoria ed eventi';

  @override
  String get dismissTypeClarification => 'Chiarimenti';

  @override
  String get dismissTypeCardUpdate => 'Aggiornamenti della carta';

  @override
  String dismissedCount(Object count) {
    return '$count cancellato';
  }

  @override
  String get dataImportTitle => 'Importa file';

  @override
  String get dataImportSettingsDescription =>
      'Porta i vecchi file in C.O.L.O.R., poi decidi se organizzarli.';

  @override
  String get dataImportDescription =>
      'Scegli vecchie note, record esportati, documenti o archivi ZIP. C.O.L.O.R. salva prima una copia e lascia intatti i file originali. Dopo l\'importazione, puoi decidere se C.O.L.O.R. deve aiutarti a organizzarli.';

  @override
  String get dataImportSelectFiles => 'Scegli i file da importare';

  @override
  String get dataImportImporting => 'Salvataggio file...';

  @override
  String get dataImportSuccess => 'File salvati in C.O.L.O.R.';

  @override
  String get dataImportOnlyStored =>
      'File salvati. Nessuna organizzazione è iniziata.';

  @override
  String get dataImportQueued =>
      'C.O.L.O.R. organizzerà questa importazione in background.';

  @override
  String get dataImportResultTitle => 'Importazione completata';

  @override
  String dataImportResultSummary(Object count) {
    return 'I file $count sono stati salvati. Puoi organizzarli ora o lasciarli come materiale originale.';
  }

  @override
  String dataImportRenamedConflicts(Object count) {
    return 'Gli elementi $count avevano lo stesso nome e sono stati rinominati per evitare di sovrascrivere nulla.';
  }

  @override
  String dataImportSkippedUnsafeEntries(Object count) {
    return '$count elementi di archivio insoliti sono stati saltati; il resto è stato importato normalmente.';
  }

  @override
  String get dataImportChooseProcessing => 'Organizza questi file';

  @override
  String get dataImportProcessTitle => 'Organizzare questa importazione?';

  @override
  String dataImportProcessPrompt(Object count) {
    return 'Hai importato file $count. Scegli se C.O.L.O.R. deve organizzarli adesso o conservare solo gli originali.';
  }

  @override
  String get dataImportProcessKnowledgeBase =>
      'Organizzare in una base di conoscenza';

  @override
  String get dataImportProcessKnowledgeBaseDesc =>
      'Ideale per documenti, note, materiale di progetto e riferimenti. C.O.L.O.R. estrarrà le informazioni utili e le raggrupperà per un uso successivo.';

  @override
  String get dataImportProcessTimelineCards =>
      'Crea record della sequenza temporale';

  @override
  String get dataImportProcessTimelineCardsDesc =>
      'Ideale per diari, registri di chat, cronologia delle attività e vecchie esportazioni. C.O.L.O.R. trasformerà i contenuti basati sul tempo in record quando avrà senso.';

  @override
  String get dataImportImpactNone =>
      'C.O.L.O.R. conserverà solo questi file originali. Nessuna organizzazione AI verrà avviata.';

  @override
  String get dataImportImpactKnowledgeBase =>
      'C.O.L.O.R. leggerà questi file e organizzerà informazioni utili a lungo termine nella base di conoscenza. Non creerà in modo proattivo record della sequenza temporale.';

  @override
  String get dataImportImpactTimelineCards =>
      'C.O.L.O.R. leggerà questi file e creerà registrazioni della sequenza temporale per eventi della vita o cronologia datata, quando appropriato. Non organizzerà in modo proattivo la base di conoscenza.';

  @override
  String get dataImportImpactBoth =>
      'C.O.L.O.R. proverà a creare record di sequenza temporale e organizzare le informazioni riutilizzabili nella base di conoscenza. Questo è l\'ideale per un archivio personale completo.';

  @override
  String get dataImportFinish => 'Salvateli e basta';

  @override
  String get noImages => 'Nessuna immagine';

  @override
  String get noMessages => 'Nessun messaggio';

  @override
  String get sketchContent => 'Contenuto dello schizzo';

  @override
  String get emptyFolder => 'Cartella vuota';

  @override
  String get usernameAlreadyTaken => 'Nome utente già preso';

  @override
  String get registrationFailed => 'La registrazione non è riuscita';

  @override
  String get loginFailed => 'Accesso non riuscito';

  @override
  String get paymentCreationFailed => 'Impossibile avviare il pagamento';

  @override
  String get completePayment => 'Pagamento completo';

  @override
  String get commentReplyToYou => 'Voi';

  @override
  String get commentAuthorUser => 'Utente';

  @override
  String get commentAuthorAi => 'AI';

  @override
  String get authorizationCancelled => 'Autorizzazione annullata';

  @override
  String timelineWeekNumberLabel(Object week) {
    return 'Settimana $week';
  }

  @override
  String get timelineWeekLabel => 'Settimana';

  @override
  String get eventCardDefaultTitle => 'Evento';

  @override
  String get memoryNoLongTermYet => 'Ancora nessun ricordo a lungo termine.';

  @override
  String get memoryNoRecentBuffer => 'Nessun ricordo recente nel buffer.';

  @override
  String get memoryGeneralSubject => 'Generale';

  @override
  String get debugging => 'Debug';

  @override
  String get agentStates => 'Stati degli agenti';

  @override
  String get logLevel => 'Livello: ';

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
    return 'Stato: $status';
  }

  @override
  String taskScheduledLabel(Object date) {
    return 'Pianificato: $date';
  }

  @override
  String taskCompletedLabel(Object date) {
    return 'Completato: $date';
  }

  @override
  String get oauthCouldNotLaunchBrowser =>
      'Impossibile aprire il browser per OAuth';

  @override
  String get authorizationTimedOut => 'Autorizzazione scaduta';

  @override
  String get libraryImportant => 'Documenti importanti';

  @override
  String get libraryTopics => 'Sfoglia per argomento';

  @override
  String get libraryOriginals => 'Documenti originali';

  @override
  String get libraryImport => 'Importa';

  @override
  String get libraryPin => 'Fissa nella home';

  @override
  String get libraryUnpin => 'Rimuovi dai fissati';

  @override
  String get libraryHide => 'Nascondi dalla home';

  @override
  String get libraryShow => 'Mostra nella home';

  @override
  String get libraryOpen => 'Apri documento';

  @override
  String get libraryOrganize => 'Organizza documento';

  @override
  String get libraryOrganizeDraft =>
      'Aiutami a organizzare questo file. Chiedimi cosa cambiare e mostrami la proposta da confermare.';

  @override
  String libraryDocCount(int count) {
    return '$count file Markdown';
  }

  @override
  String libraryTaskProgress(int done, int total) {
    return '$done di $total completati';
  }

  @override
  String libraryTopicCount(int count) {
    return '$count documenti';
  }

  @override
  String get libraryMove => 'Sposta o rinomina';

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
  String get quickNoteDraftRestored => 'Bozza non salvata ripristinata';

  @override
  String get recordImageTitle => 'Nota immagine';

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
  String get skinDefaultName => 'Predefinito';

  @override
  String get skinEyeCareName => 'Protezione occhi';

  @override
  String get skinNightName => 'Notte';

  @override
  String get tagManagementTitle => 'Gestisci tag';

  @override
  String get tagManagementNameRequired => 'Inserisci un nome per il tag';

  @override
  String get tagManagementDuplicate => 'Questo tag esiste già';

  @override
  String tagManagementAddFailed(Object error) {
    return 'Impossibile aggiungere il tag: $error';
  }

  @override
  String tagManagementDeleteTitle(Object tag) {
    return 'Elimina il tag $tag';
  }

  @override
  String get tagManagementDeleteMessage =>
      'Viene rimossa solo la definizione del tag: le card esistenti mantengono il tag.';

  @override
  String tagManagementDeleteFailed(Object error) {
    return 'Impossibile eliminare il tag: $error';
  }

  @override
  String get tagManagementHint =>
      'Inserisci un nuovo tag, ad es. Riepilogo giornaliero';

  @override
  String get tagManagementAdd => 'Aggiungi';

  @override
  String get tagManagementEmpty =>
      'Non ci sono ancora tag. Inseriscine uno sopra per aggiungerlo.';

  @override
  String get settingsWriteFailed =>
      'Impossibile salvare le impostazioni sul dispositivo';

  @override
  String hourlyCheckInSaveFailed(Object error) {
    return 'Impossibile salvare: $error';
  }

  @override
  String hourlyCheckInApplyFailed(Object error) {
    return 'Impostazioni salvate, ma impossibile pianificare i promemoria: $error';
  }

  @override
  String get hourlyCheckInUnsupported =>
      'Salvato, ma i promemoria pianificati non sono supportati su questa piattaforma';

  @override
  String get hourlyCheckInPermissionWarning =>
      'Salvato, ma le notifiche sono disattivate. I promemoria potrebbero non apparire: consenti le notifiche nelle impostazioni di sistema.';

  @override
  String get hourlyCheckInExactAlarmWarning =>
      'Salvato, ma le sveglie esatte sono disattivate. I promemoria potrebbero arrivare in ritardo.';

  @override
  String get hourlyCheckInSaved =>
      'Salvato. I promemoria seguiranno il nuovo orario.';

  @override
  String get hourlyCheckInEnableTitle => 'Attiva promemoria pianificati';

  @override
  String get hourlyCheckInEnableSubtitle =>
      'Mi ricorda di annotare cosa ho appena fatto';

  @override
  String get hourlyCheckInIntervalTitle => 'Frequenza dei promemoria';

  @override
  String get hourlyCheckInEveryHour => 'Ogni ora';

  @override
  String hourlyCheckInEveryNHours(int hours) {
    return 'Ogni $hours ore';
  }

  @override
  String get hourlyCheckInWindowTitle => 'Fasce orarie attive';

  @override
  String get hourlyCheckInFrom => 'Dalle';

  @override
  String get hourlyCheckInTo => 'Alle';

  @override
  String hourlyCheckInActiveTimes(Object times) {
    return 'Orari dei promemoria: $times';
  }

  @override
  String get hourlyCheckInTimeSeparator => ', ';

  @override
  String get hourlyCheckInReviewTitle => 'Promemoria di revisione serale';

  @override
  String get hourlyCheckInReviewSubtitle =>
      'Un promemoria quotidiano a ora fissa per riguardare indietro';

  @override
  String get hourlyCheckInReviewTime => 'Orario di revisione';

  @override
  String get hourlyCheckInSaving => 'Salvataggio…';

  @override
  String get hourlyCheckInSave => 'Salva impostazioni';

  @override
  String get cardStillProcessing =>
      'Questa scheda è ancora in elaborazione. Modificala una volta completata.';

  @override
  String get richNoteUnderline => 'Sottolineato';

  @override
  String get richNoteInlineCode => 'Codice in linea';

  @override
  String get richNoteTextColor => 'Colore testo';

  @override
  String get richNoteHighlight => 'Evidenzia';

  @override
  String get richNoteLink => 'Link';

  @override
  String get richNoteClearFormatting => 'Cancella formattazione';

  @override
  String get richNoteCodeBlock => 'Blocco di codice';

  @override
  String get richNoteParagraphNormal => 'Normale';

  @override
  String get richNoteAlign => 'Allinea';

  @override
  String get richNoteAlignLeft => 'Sinistra';

  @override
  String get richNoteAlignCenter => 'Centro';

  @override
  String get richNoteAlignRight => 'Destra';

  @override
  String get richNoteLinkTextLabel => 'Testo';

  @override
  String personaEmojiMessage(Object emoji) {
    return 'Messaggio emoji: $emoji';
  }

  @override
  String get personaSendMessage => 'Invia messaggio';

  @override
  String get agentStateEmptyHint =>
      'Ancora nessun file di stato dell\'agente. Esegui un agente una volta, poi aggiorna.';

  @override
  String get agentStateScrollToTop => 'In alto';

  @override
  String get agentStateScrollToBottom => 'In basso';

  @override
  String get agentStateFilterHint => 'Filtra in questo stato...';

  @override
  String get logViewerSearchHint => 'Cerca nei log...';

  @override
  String get modelConfigRegionLabel => 'Regione';

  @override
  String get modelConfigAccessKeyIdLabel => 'ID chiave di accesso';

  @override
  String get modelConfigSecretAccessKeyLabel => 'Chiave di accesso segreta';

  @override
  String get asyncTaskFailedHint =>
      'Elaborazione non riuscita (tocca per i dettagli)';

  @override
  String get asyncTaskPayloadLabel => 'Payload:';

  @override
  String get asyncTaskLastErrorLabel => 'Ultimo errore:';

  @override
  String get asyncTaskResultLabel => 'Risultato:';

  @override
  String asyncTaskDetailsTitle(Object type) {
    return 'Dettagli di $type';
  }

  @override
  String get relatedTimelines => 'Cronologie correlate';

  @override
  String get cardTotalLabel => 'TOTALE';

  @override
  String get cardCurrentStreakLabel => 'SERIE ATTUALE';

  @override
  String get cardDaysLabel => 'GIORNI';

  @override
  String get cardSnapshotLabel => 'ISTANTANEA';

  @override
  String get videoDefaultTitle => 'Video';

  @override
  String get richNoteHideKeyboard => 'Nascondi tastiera';

  @override
  String get richNoteMoreFormats => 'Altre formattazioni';

  @override
  String get richNoteList => 'Elenco';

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
  String get sidePanelMenuTooltip => 'Apri menu';

  @override
  String get moodDiary => 'Diario dell\'umore';

  @override
  String get sidePanelAddTag => 'Aggiungi etichetta';

  @override
  String get tagListEmpty => 'Ancora nessuna etichetta';

  @override
  String get tagRenameTitle => 'Rinomina etichetta';

  @override
  String get tagRenameHint => 'Inserisci il nuovo nome dell\'etichetta';

  @override
  String tagRenameFailed(String error) {
    return 'Rinomina non riuscita: $error';
  }

  @override
  String tagDeleteTitle(String tag) {
    return 'Elimina etichetta $tag';
  }

  @override
  String get tagDeleteMessage =>
      'Rimuove questa etichetta da tutte le schede; le schede restano.';

  @override
  String get moodAdd => 'Aggiungi umore';

  @override
  String get moodPickerTitle => 'Come ti senti adesso?';

  @override
  String get moodCustomTitle => 'Umore personalizzato';

  @override
  String get moodCustomNameHint => 'Dai un nome a questo umore';

  @override
  String get moodCustomNameRequired => 'Dai prima un nome all\'umore';

  @override
  String get moodCustomExisting => 'I miei umori personalizzati';

  @override
  String get moodCustomEmpty => 'Nessun umore personalizzato';

  @override
  String moodCustomDeleteTitle(String name) {
    return 'Elimina umore personalizzato $name';
  }

  @override
  String get moodCustomDeleteMessage =>
      'Gli umori già registrati non cambiano.';

  @override
  String get moodCustomEmojiLabel => 'Scegli un\'emoji';

  @override
  String get moodCustomCategoryLabel => 'A quale gruppo appartiene?';

  @override
  String get moodContentHint => 'Scrivi qualcosa (facoltativo)';

  @override
  String get moodSubmit => 'Salva';

  @override
  String get moodEditTitle => 'Modifica umore';

  @override
  String get moodDayEmptyHint =>
      'Nessun umore registrato. Tocca «Aggiungi umore» qui sotto.';

  @override
  String moodMonthSummary(int days, String mood) {
    return '$days giorni questo mese · Più frequente: $mood';
  }

  @override
  String get moodMonthSummaryNoMood => 'Nessuna voce questo mese';

  @override
  String get moodDeleteTitle => 'Eliminare questa voce di umore?';

  @override
  String moodDayHeader(int month, int day, String weekday) {
    return '$weekday, $day/$month';
  }

  @override
  String get moodCategoryHappy => 'Gioia';

  @override
  String get moodCategoryCalm => 'Calma';

  @override
  String get moodCategorySad => 'Tristezza';

  @override
  String get moodCategoryAngry => 'Rabbia';

  @override
  String get moodCategoryFear => 'Paura';

  @override
  String get moodCategoryTired => 'Stanchezza';

  @override
  String get moodDefaultHappy => 'Felice,Entusiasta,Soddisfatto,Commosso';

  @override
  String get moodDefaultCalm => 'Calmo,Rilassato,Sereno,Fiducioso';

  @override
  String get moodDefaultSad => 'Triste,Abbattuto,Ferito,Solo';

  @override
  String get moodDefaultAngry => 'Arrabbiato,Irritato,Scontento,Geloso';

  @override
  String get moodDefaultFear => 'Spaventato,Ansioso,Nervoso,Inquieto';

  @override
  String get moodDefaultTired => 'Stanco,Assonnato,Annoiato,Sognante';

  @override
  String get sidePanelAllCards => 'Schede';

  @override
  String get sidePanelFriend => 'Il tuo amico';

  @override
  String get timelineSearchHint => 'Cerca schede…';

  @override
  String get timelineEmptyFilter => 'Nessuna scheda corrispondente';

  @override
  String get calendarNoRecords => 'Nessun record in questo giorno';

  @override
  String get calendarClearDate => 'Cancella filtro data';

  @override
  String get widgetEditorTitle => 'Scheda Home';

  @override
  String get widgetTypeNote => 'Nota';

  @override
  String get widgetTypeTodo => 'Lista di cose da fare';

  @override
  String get widgetTypeGoal => 'Avanzamento obiettivo';

  @override
  String get widgetTapToEdit => 'Tocca per modificare';

  @override
  String get widgetEmptyTodo => 'Nessuna cosa da fare oggi';

  @override
  String get widgetEmptyGoal => 'Nessun obiettivo selezionato';

  @override
  String get widgetProgressLabel => 'Avanzamento';

  @override
  String get widgetNoteHint => 'Scrivi qualcosa…';

  @override
  String get widgetNoteSavedHint => 'Salvato come scheda nella tua cronologia';

  @override
  String get widgetSaveAndNew => 'Scrivine un\'altra';

  @override
  String get widgetClearContent => 'Cancella contenuto';

  @override
  String get widgetClearContentConfirm =>
      'La scheda collegata verrà svuotata. Cancellarne il contenuto?';

  @override
  String get widgetGoalSelectTitle => 'Scegli un obiettivo';

  @override
  String get widgetNoActiveGoals => 'Nessun obiettivo attivo';

  @override
  String get widgetTodoReadOnlyHint =>
      'Mostra solo le cose da fare di oggi. Tocca una voce per aprirla nell\'app.';

  @override
  String get widgetGoalReadOnlyHint =>
      'Mostra l\'avanzamento dell\'obiettivo scelto. Tocca l\'obiettivo per aprire i dettagli.';

  @override
  String get widgetSavedToast => 'Salvato';

  @override
  String get widgetSaveEmptyNote => 'Scrivi prima qualcosa';

  @override
  String widgetGoalProgressText(Object count, Object target) {
    return '$count aggiornamenti · obiettivo $target';
  }

  @override
  String widgetGoalProgressNoTarget(Object count) {
    return '$count aggiornamenti';
  }

  @override
  String widgetEditorLoadFailed(Object error) {
    return 'Salvataggio non riuscito: $error';
  }

  @override
  String get widgetNoteCardMissing =>
      'La scheda collegata non esiste più. Scrivi qualcosa per salvarne una nuova.';

  @override
  String get featureNotAvailableYet => 'Non ancora disponibile';

  @override
  String get checkForUpdates => 'Verifica aggiornamenti';

  @override
  String get checkForUpdatesDesc =>
      'Controlla se è disponibile una nuova versione';

  @override
  String get quickNoteTimeNow => 'Adesso';

  @override
  String get quickNoteAiOrganize => 'Organizza con IA';

  @override
  String get quickNoteEnrichTemplate => 'Arricchisci modello IA';

  @override
  String get quickNoteTemplate => 'Modello scheda';

  @override
  String get quickNoteTemplateAiOnlyHint =>
      'Richiede l\'arricchimento IA attivo';

  @override
  String get goalProgressTitle => 'Avanzamento obiettivo';

  @override
  String goalProgressLabel(int percent) {
    return '$percent%';
  }

  @override
  String get goalProgressAuto => 'Automatico';

  @override
  String get goalProgressEdit => 'Modifica avanzamento';

  @override
  String get goalProgressReset => 'Usa automatico';

  @override
  String get goalMilestonesTitle => 'Traguardi';

  @override
  String get goalMilestoneAdd => 'Aggiungi traguardo';

  @override
  String get goalMilestoneEmpty =>
      'Ancora nessun traguardo. Dividi l\'obiettivo in piccoli passi.';

  @override
  String get goalMilestoneHint => 'Nome del traguardo';

  @override
  String get todoArchive => 'Archivia';

  @override
  String get todoUnarchive => 'Annulla archiviazione';

  @override
  String get todoArchiveView => 'Archiviati';

  @override
  String get todoArchiveEmpty => 'Nessun elemento archiviato.';

  @override
  String get todoSearchHint => 'Cerca attività…';

  @override
  String get todoFilterAll => 'Tutte';

  @override
  String get todoFilterPending => 'Aperte';

  @override
  String get todoFilterDone => 'Completate';

  @override
  String get todoSearchEmpty => 'Nessuna attività corrispondente';

  @override
  String get moodSearchHint => 'Cerca umori o note…';

  @override
  String get moodSearchEmpty => 'Nessuna voce corrispondente';

  @override
  String get moodTrendTitle => 'Andamento dell\'umore';

  @override
  String get moodTrendMonth => 'Ultimi 30 giorni';

  @override
  String get moodTrendYear => 'Ultimi 12 mesi';

  @override
  String get moodDistributionTitle => 'Distribuzione dell\'umore';

  @override
  String moodTrendTotal(int count) {
    return '$count voci';
  }

  @override
  String get moodTrendEmpty => 'Nessuna voce in questo periodo';

  @override
  String get summaryManualGenerate => 'Genera riepilogo';

  @override
  String get summaryManualToday => 'Riepilogo di oggi';

  @override
  String get summaryManualWeek => 'Riepilogo di questa settimana';

  @override
  String get summaryManualCustom => 'Intervallo personalizzato';

  @override
  String get summaryManualPickStart => 'Scegli data di inizio';

  @override
  String get summaryManualPickEnd => 'Scegli data di fine';

  @override
  String get summaryManualDone => 'Riepilogo generato';

  @override
  String get personaChatCopy => 'Copia';

  @override
  String get personaChatQuote => 'Cita';

  @override
  String get personaChatCopied => 'Copiato';

  @override
  String get personaChatSearch => 'Cerca nella chat';

  @override
  String get personaChatSearchHint => 'Cerca messaggi…';

  @override
  String get personaChatSearchEmpty => 'Nessun messaggio corrispondente';

  @override
  String personaChatSearchCount(int count) {
    return '$count risultati';
  }

  @override
  String get personaChatMenu => 'Altro';

  @override
  String get personaChatCharacterSettings => 'Impostazioni personaggio';

  @override
  String get personaChatManageCharacters => 'Gestisci personaggi';

  @override
  String get personaChatSendImage => 'Invia immagine';

  @override
  String get personaChatImageFailed => 'Impossibile inviare l\'immagine';

  @override
  String get skillFilesTitle => 'File di abilità';

  @override
  String get skillFilesSubtitle =>
      'SKILL.md e riferimenti importati. Rimuovi o aggiungi file.';

  @override
  String get skillFilesEmpty =>
      'Nessun file di abilità. Aggiungi un pacchetto .md o .zip.';

  @override
  String get skillFilesAdd => 'Aggiungi file';

  @override
  String skillFileDeleteConfirm(String name) {
    return 'Rimuovere \"$name\" dallo spazio del personaggio?';
  }

  @override
  String skillFilesImportFailed(String error) {
    return 'Operazione non riuscita: $error';
  }

  @override
  String get skillFilesAdded => 'File aggiunto';

  @override
  String get skillFileDeleted => 'File rimosso';

  @override
  String get skinFollowSystemName => 'Segui il sistema';

  @override
  String get welcomeEmptySubtitle =>
      'Scrivi la prima nota o configura l’IA per organizzare al posto tuo.';

  @override
  String get welcomeUseLocal => 'Usa in locale';

  @override
  String get welcomeSetupAi => 'Configura IA';

  @override
  String get welcomeFirstRecord => 'Scrivi prima nota';

  @override
  String get exportDataTitle => 'Esporta dati';

  @override
  String get exportDataSubtitle =>
      'Esporta Markdown leggibile, immagini e CSV di attività / umore';

  @override
  String get exportRangeWeek => 'Ultimi 7 giorni';

  @override
  String get exportRangeMonth => 'Ultimi 30 giorni';

  @override
  String get exportRangeCustom => 'Intervallo personalizzato';

  @override
  String get exportPickStart => 'Scegli data iniziale';

  @override
  String get exportPickEnd => 'Scegli data finale';

  @override
  String get exportDone => 'Esportazione completata';

  @override
  String exportFailed(String error) {
    return 'Esportazione non riuscita: $error';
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
