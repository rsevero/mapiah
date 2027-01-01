// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String aboutMapiahDialogBuildMode(Object buildMode) {
    return 'Modo de compilação: $buildMode';
  }

  @override
  String get aboutMapiahDialogChangelog => 'Alterações';

  @override
  String aboutMapiahDialogCompiledWith(
    Object flutterVersion,
    Object dartVersion,
  ) {
    return 'Compilado com Flutter $flutterVersion e Dart $dartVersion';
  }

  @override
  String get aboutMapiahDialogDevelopmentBuild => 'Versão de desenvolvimento';

  @override
  String aboutMapiahDialogDevelopmentBuildBranch(Object branch) {
    return 'Branch $branch';
  }

  @override
  String aboutMapiahDialogDevelopmentBuildCommit(
    Object commitId,
    Object commitDateTime,
  ) {
    return 'Commit $commitId de $commitDateTime';
  }

  @override
  String aboutMapiahDialogDevelopmentBuildLatestRelease(Object release) {
    return 'Baseada na versão $release';
  }

  @override
  String get aboutMapiahDialogDevelopmentBuildUncommittedChanges =>
      'Com alterações sem commit';

  @override
  String get aboutMapiahDialogLicense => 'Licença';

  @override
  String aboutMapiahDialogMapiahVersion(Object version) {
    return 'Versão $version';
  }

  @override
  String get aboutMapiahDialogMultipleWindows => 'várias janelas';

  @override
  String get aboutMapiahDialogPackageWindowsInstaller => 'instalador';

  @override
  String aboutMapiahDialogPlatform(Object platform) {
    return 'Plataforma: $platform';
  }

  @override
  String aboutMapiahDialogRelease(Object releaseName, Object releaseUrl) {
    return 'Versão $releaseName ($releaseUrl)';
  }

  @override
  String aboutMapiahDialogReleaseNoUrl(Object releaseName) {
    return 'Versão $releaseName';
  }

  @override
  String get aboutMapiahDialogReleaseUrlLabel => 'Página da versão';

  @override
  String get aboutMapiahDialogSingleWindow => 'janela única';

  @override
  String get aboutMapiahDialogWindowTitle => 'Sobre o Mapiah';

  @override
  String get appTitle => 'Mapiah';

  @override
  String get appTitleMultiWindow => 'Mapiah Multiwindow (experimental)';

  @override
  String get appTitleMultiWindowMain =>
      'Janela principal — Mapiah Multiwindow (experimental)';

  @override
  String appTitleMultiWindowMainWithFile(String fileName) {
    return '$fileName — Janela principal — Mapiah Multiwindow (experimental)';
  }

  @override
  String appTitleMultiWindowWithFile(String fileName) {
    return '$fileName — Mapiah Multiwindow (experimental)';
  }

  @override
  String appTitleWithFile(String fileName) {
    return '$fileName - Mapiah';
  }

  @override
  String autosaveRecoveryBackupTime(Object time) {
    return 'Backup de $time';
  }

  @override
  String autosaveRecoveryCommandLineProjectSkipped(Object path) {
    return 'O projeto indicado na linha de comando não foi aberto, para que o trabalho recuperado não se perca: $path';
  }

  @override
  String autosaveRecoveryCopiesWritten(Object files) {
    return 'Estes arquivos não puderam ser reabertos no seu projeto, por isso foram salvos como cópias recuperadas:\n$files';
  }

  @override
  String get autosaveRecoveryDialogMessage =>
      'O Mapiah não foi fechado normalmente. Estes arquivos tinham alterações não salvas. Recuperar traz todos de volta com as alterações não salvas, os arquivos .th2 no modo texto, para que você possa conferi-los antes de salvar.';

  @override
  String get autosaveRecoveryDialogTitle => 'Recuperar trabalho não salvo';

  @override
  String get autosaveRecoveryDiscard => 'Descartar';

  @override
  String get autosaveRecoveryDiscardConfirmMessage =>
      'Os backups destes arquivos serão apagados. Isso não pode ser desfeito.';

  @override
  String get autosaveRecoveryDiscardConfirmTitle =>
      'Descartar o trabalho não salvo?';

  @override
  String autosaveRecoveryFailed(Object files) {
    return 'Estes arquivos não puderam ser recuperados. Os backups deles foram mantidos, para serem oferecidos de novo na próxima vez que o Mapiah iniciar:\n$files';
  }

  @override
  String get autosaveRecoveryNewFile => 'Arquivo novo';

  @override
  String get autosaveRecoveryOriginalChanged =>
      'O arquivo mudou no disco depois deste backup';

  @override
  String get autosaveRecoveryOriginalMissing => 'O arquivo não existe mais';

  @override
  String get autosaveRecoveryOtherProjects =>
      'Os backups de outros projetos ficam guardados e serão oferecidos na próxima vez que o Mapiah iniciar.';

  @override
  String get autosaveRecoveryOutsideProject => 'Arquivos fora de projeto';

  @override
  String autosaveRecoveryProject(Object name) {
    return 'Projeto $name';
  }

  @override
  String get autosaveRecoveryProjectMissing =>
      'O arquivo principal do projeto não existe mais. Os seus arquivos de texto serão salvos ao lado dos originais, com um nome .recovered.';

  @override
  String get autosaveRecoveryRecover => 'Recuperar';

  @override
  String get buttonClose => 'Fechar';

  @override
  String get cannotSplitAreaBorderLine =>
      'Não é possível dividir uma linha que faz parte da borda de uma área';

  @override
  String get commandLineHelp =>
      'Uso: mapiah [opções] [arquivos]\n\nArquivos: desenhos (.th2) e projetos (arquivos de configuração) para abrir.\n\nOpções:\n  --th2 <arquivo>                    Abre um desenho. Repita para abrir mais.\n  --thconfig <arquivo>               Abre um projeto e executa o Therion nele.\n  --therion_run_parameters <opções>  Define as opções extras do Therion.\n  --new_instance                     Inicia outro Mapiah.\n  --ide_bridge <host:porta>          Conecta a uma IDE, que a acrescenta sozinha.\n  -h, --help                         Mostra esta ajuda.\n  --version                          Mostra a versão do Mapiah.';

  @override
  String commandLineUnknownOption(String option) {
    return 'Mapiah: opção desconhecida ignorada: $option. Veja mapiah --help.';
  }

  @override
  String get coordinateSystemsDialogTitle => 'Sistemas de coordenadas';

  @override
  String get coordinateSystemsFailed =>
      'Um arquivo não tem mais as linhas mostradas aqui. Feche o diálogo e abra-o de novo.';

  @override
  String get coordinateSystemsInputTitle => 'Bases fixas';

  @override
  String get coordinateSystemsLocalHint => 'Local (nenhum)';

  @override
  String get coordinateSystemsNoFixedStations =>
      'Nenhuma poligonal do projeto tem linhas fix.';

  @override
  String get coordinateSystemsNotForOutput =>
      'O Therion não consegue gerar saída neste sistema de coordenadas.';

  @override
  String coordinateSystemsOther(
    String block,
    String system,
    String file,
    int line,
  ) {
    return '$block: $system ($file, linha $line)';
  }

  @override
  String get coordinateSystemsOtherTitle => 'Outros dados de localização';

  @override
  String get coordinateSystemsOutputHelper =>
      'Vazio: o Therion usa o primeiro sistema de coordenadas de entrada que encontrar.';

  @override
  String get coordinateSystemsOutputLabel => 'Sistema de coordenadas de saída';

  @override
  String coordinateSystemsRowPlace(String file, int line) {
    return '$file, linha $line';
  }

  @override
  String get coordinateSystemsSetAllButton => 'Definir todos';

  @override
  String get coordinateSystemsSetAllLabel => 'Definir todos como';

  @override
  String get coordinateSystemsUnknown =>
      'Não é um sistema de coordenadas que o Therion conheça.';

  @override
  String get coordinateSystemsUnsaved =>
      'Os arquivos alterados precisam então ser salvos para o Therion ler as mudanças.';

  @override
  String get coordinateSystemsWarningInputOnly =>
      'Os dados de localização têm sistema de coordenadas, mas não há um de saída: o Therion usa o primeiro de entrada que encontrar.';

  @override
  String get coordinateSystemsWarningMixed =>
      'Alguns dados de localização têm sistema de coordenadas e outros não: quando algum tem, o Therion exige um para todos.';

  @override
  String get coordinateSystemsWarningOutputOnly =>
      'Há um sistema de coordenadas de saída, mas nenhum dado de localização tem um.';

  @override
  String coordinateSystemsWarningSeveralOutput(int count) {
    return 'O arquivo de configuração tem $count linhas cs no nível principal: o Therion usa só a última, a editada aqui.';
  }

  @override
  String get equateStationsAddStation => 'Adicionar base';

  @override
  String get equateStationsDialogTitle => 'Equiparar bases';

  @override
  String get equateStationsDuplicate => 'A mesma base aparece duas vezes.';

  @override
  String get equateStationsEquateButton => 'Equiparar';

  @override
  String get equateStationsNoPlace =>
      'Nenhum lugar do projeto pode receber este equate.';

  @override
  String equateStationsPlaceInsideSurvey(Object survey, Object file) {
    return 'Dentro da topografia $survey ($file)';
  }

  @override
  String get equateStationsPlaceLabel => 'Local';

  @override
  String equateStationsPlaceTopLevel(Object file) {
    return 'Nível principal de $file, fora de qualquer topografia';
  }

  @override
  String get equateStationsRemoveStation => 'Remover base';

  @override
  String equateStationsStationLabel(int number) {
    return 'Base $number';
  }

  @override
  String get equateStationsTooFew => 'Preencha pelo menos duas bases.';

  @override
  String get equateStationsUnknownStation =>
      'Não encontrada nas poligonais do projeto: será escrita como digitada.';

  @override
  String equateStationsUnsaved(Object file) {
    return '$file precisa ser salvo depois para que o Therion leia o equate.';
  }

  @override
  String get fileEditWindowWindowTitle => 'Edição de arquivo';

  @override
  String filePickerErrorBody(Object error) {
    return 'Não foi possível abrir a janela de arquivos.\n\n$error';
  }

  @override
  String get filePickerErrorTitle => 'Erro na janela de arquivos';

  @override
  String fixStationAlreadyFixed(Object station, Object file, int line) {
    return '$station já está fixa na linha $line de $file. Atualizar edita essa linha.';
  }

  @override
  String get fixStationCoordinatesHelper =>
      'Nas unidades de comprimento da poligonal: metros, a não ser que o comando units dela diga outra coisa.';

  @override
  String get fixStationDialogTitle => 'Fixar base';

  @override
  String get fixStationFailed =>
      'O arquivo da base não tem mais as linhas lidas dele. Feche o diálogo e abra-o de novo.';

  @override
  String get fixStationFixButton => 'Fixar';

  @override
  String fixStationFixedMoreTimes(int count) {
    return 'Ela tem $count linhas fix: a primeira é a editada.';
  }

  @override
  String get fixStationNotANumber => 'Não é um número.';

  @override
  String fixStationPreview(Object file, int line) {
    return 'Escreve estas linhas em $file, a partir da linha $line:';
  }

  @override
  String get fixStationStationLabel => 'Base';

  @override
  String get fixStationSystemEmpty => 'Escolha um sistema de coordenadas.';

  @override
  String get fixStationSystemLabel => 'Sistema de coordenadas';

  @override
  String get fixStationUnknownStation =>
      'Nenhuma base do projeto tem este nome: um fix vai na poligonal de uma base conhecida.';

  @override
  String fixStationUnsaved(Object file) {
    return '$file precisa então ser salvo para o Therion ler o fix.';
  }

  @override
  String get fixStationUpdateButton => 'Atualizar';

  @override
  String get fixStationWarningMixed =>
      'Outras linhas fix do projeto usam um sistema local e esta um geográfico, ou o contrário: o Therion não consegue posicioná-las juntas.';

  @override
  String get fixStationWarningNoCs =>
      'Outras linhas fix do projeto não têm linha cs: quando alguma tem, o Therion exige uma para todas.';

  @override
  String get fixStationXLabel => 'X (leste)';

  @override
  String get fixStationYLabel => 'Y (norte)';

  @override
  String get fixStationZLabel => 'Z (altitude)';

  @override
  String get helpDialogFailureToLoad => 'Falha ao carregar o conteúdo de ajuda';

  @override
  String get helpDialogTooltip => 'Ajuda';

  @override
  String get ideBridgeReloadDialogKeepMine => 'Manter minhas alterações';

  @override
  String get ideBridgeReloadDialogLoadFromDisk => 'Carregar do disco';

  @override
  String ideBridgeReloadDialogMessage(Object peerName) {
    return '$peerName alterou este arquivo no disco, e ele tem alterações não salvas aqui. Carregá-lo do disco descarta suas alterações.';
  }

  @override
  String ideBridgeReloadDialogTitle(Object fileName) {
    return '\"$fileName\" foi alterado no disco';
  }

  @override
  String ideBridgeStatusLinked(Object peerName) {
    return 'Conectado a $peerName';
  }

  @override
  String get ideBridgeStatusOff => 'Conexão com a IDE: desligada';

  @override
  String get initialPagePresentation =>
      'Mapiah: uma interface gráfica amigável para mapeamento de cavernas com o Therion.';

  @override
  String get joinAddItem => 'Adicionar item';

  @override
  String get joinAutomatic =>
      'O Therion já junta estas linhas sozinho onde as pontas delas coincidem.';

  @override
  String get joinButton => 'Juntar';

  @override
  String get joinCountHelper =>
      'Em quantos lugares os dois croquis se conectam. Vazio quer dizer um.';

  @override
  String get joinCountLabel => 'Número de conexões';

  @override
  String get joinDialogTitle => 'Juntar';

  @override
  String get joinEditDialogTitle => 'Editar join';

  @override
  String get joinEditFailed =>
      'A linha não pode ser alterada: nenhum lugar do projeto pode recebê-la, ou o arquivo dela mudou.';

  @override
  String joinEditPreview(int line, String file, String text) {
    return 'Muda a linha $line de $file para \"$text\".';
  }

  @override
  String get joinInvalidCount =>
      'O número de conexões precisa ser 2 ou mais, ou vazio.';

  @override
  String joinItemLabel(int number) {
    return 'Item $number';
  }

  @override
  String get joinLinePointFirst => 'Primeiro ponto';

  @override
  String get joinLinePointLabel => 'Ponto de linha';

  @override
  String get joinLinePointLast => 'Último ponto';

  @override
  String get joinLinePointNearest => 'Ponta mais próxima';

  @override
  String get joinMarkWithoutLine =>
      'Só linhas têm pontos de linha: remova o \":\" e o que vem depois dele.';

  @override
  String get joinMisreadPoint =>
      'O Therion 6.3.4 e as versões anteriores usam outro ponto aqui, porque a linha está invertida ou o croqui dela está espelhado. Confira o resultado, ou use a ponta mais próxima.';

  @override
  String get joinMixedProjections =>
      'Os itens estão em croquis de projeções diferentes.';

  @override
  String joinMovePreview(String text, int line, String file, String place) {
    return 'Um item está fora da topografia em que a linha está, então ela vai para a linha $line de $file, como \"$text\". Novo local: $place.';
  }

  @override
  String get joinNewID => 'Ainda não tem ID: recebe este quando você juntar.';

  @override
  String get joinNoPlace => 'Nenhum lugar do projeto pode receber este join.';

  @override
  String get joinRemoveItem => 'Remover item';

  @override
  String get joinRepeatedItems => 'O mesmo item aparece duas vezes.';

  @override
  String get joinScrapsWithOtherObjects =>
      'Um croqui só pode ser juntado a outro croqui.';

  @override
  String get joinSmooth => 'Juntar as linhas suavemente';

  @override
  String get joinTooFewItems => 'Preencha pelo menos dois itens.';

  @override
  String get joinTooManyScraps =>
      'Só dois croquis podem ser juntados por vez. Onde mais se encontram, junte as linhas deles.';

  @override
  String get joinUnknownItem =>
      'Não encontrado nos desenhos do projeto: será escrito como digitado.';

  @override
  String get joinUnknownMark =>
      'Uma linha não tem o ponto de linha escolhido para ela.';

  @override
  String joinUnreadableFiles(String files) {
    return 'Estes arquivos não puderam ser lidos, então os croquis, pontos e linhas deles não são sugeridos: $files';
  }

  @override
  String joinUnsaved(String file) {
    return '$file precisa ser salvo depois para que o Therion leia o join.';
  }

  @override
  String get joinsDialogTitle => 'Joins do projeto';

  @override
  String joinsDialogTitleSurvey(String survey) {
    return 'Joins da topografia $survey';
  }

  @override
  String get joinsEdit => 'Editar';

  @override
  String get joinsNone => 'Não há linhas join aqui.';

  @override
  String get joinsReadOnly =>
      'Está num arquivo .th2: clique na linha para mudá-la no texto do arquivo.';

  @override
  String get joinsRemove => 'Remover';

  @override
  String get joinsRemoveFailed =>
      'A linha não foi removida: o arquivo dela mudou.';

  @override
  String joinsRemoved(String file) {
    return 'A linha foi removida. $file precisa ser salvo depois para que o Therion leia a mudança.';
  }

  @override
  String joinsUnreadableFiles(String files) {
    return 'Não foi possível ler estes arquivos, então as linhas join deles não estão na lista: $files';
  }

  @override
  String languageName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'sys': 'Sistema',
      'en': 'English',
      'fr': 'Français',
      'pt': 'Português',
      'other': 'Desconhecido',
    });
    return '$_temp0';
  }

  @override
  String get mapiahCloseProjectButtonTooltip => 'Fechar projeto';

  @override
  String get mapiahHomeAboutMapiahDialog => 'Sobre o Mapiah';

  @override
  String get mapiahHomeHelpDialogTitle => 'Ajuda da página principal';

  @override
  String get mapiahKeyboardShortcutsTitle => 'Atalhos de teclado';

  @override
  String get mapiahKeyboardShortcutsTooltip => 'Atalhos de teclado';

  @override
  String get mapiahRunTherionButtonLabel => 'Reexecutar Therion';

  @override
  String get mapiahRunTherionButtonTooltip => 'Executar Therion';

  @override
  String get mapiahRunTherionHelpDialogTitle => 'Diálogo executar Therion';

  @override
  String get mapiahRunTherionLooseFileTooltip =>
      'O Therion precisa de um arquivo de configuração: o arquivo ativo não faz parte de um projeto com um';

  @override
  String get mapiahStationHoverTooltipTitle => 'Nome(s) da(s) base(s)';

  @override
  String mapiahTherionRunBrokenFileUnsavedFix(String path) {
    return '$path (correção não salva)';
  }

  @override
  String mapiahTherionRunBrokenFilesWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Estes $count arquivos carregados do projeto estão com problemas no disco. O Therion pode falhar:',
      one: 'Este arquivo carregado do projeto está com problemas no disco. O Therion pode falhar:',
    );
    return '$_temp0';
  }

  @override
  String get mapiahTherionRunCloseButtonTooltip => 'Fechar';

  @override
  String get mapiahTherionRunDialogTitle => 'Executar Therion';

  @override
  String mapiahTherionRunElapsedLabel(Object elapsed) {
    return 'Tempo decorrido: $elapsed s';
  }

  @override
  String mapiahTherionRunEndTime(Object time) {
    return 'Fim: $time';
  }

  @override
  String get mapiahTherionRunNoGeneratedFilesTooltip =>
      'O Therion não gerou arquivos nesta execução';

  @override
  String get mapiahTherionRunNoTherionOutputFound =>
      'Saída do Therion não encontrada';

  @override
  String get mapiahTherionRunOpenGeneratedFilesButtonLabel =>
      'Abrir arquivos gerados';

  @override
  String mapiahTherionRunOpenGeneratedFilesButtonTooltip(String files) {
    return 'Abrir $files com seus aplicativos padrão';
  }

  @override
  String get mapiahTherionRunOpenGeneratedFilesConfirmButton => 'Abrir';

  @override
  String get mapiahTherionRunOpenGeneratedFilesConfirmMessage =>
      'Estes arquivos serão abertos com seus aplicativos padrão:';

  @override
  String mapiahTherionRunOpenGeneratedFilesConfirmTitle(int count) {
    return 'Abrir $count arquivos gerados?';
  }

  @override
  String mapiahTherionRunOpenGeneratedFilesFailed(String files) {
    return 'Não foi possível abrir $files.';
  }

  @override
  String get mapiahTherionRunOutputLabel => 'Saída:';

  @override
  String get mapiahTherionRunParametersLabel => 'Parâmetros de execução:';

  @override
  String mapiahTherionRunStartTime(Object time) {
    return 'Início: $time';
  }

  @override
  String get mapiahTherionRunStatusError => 'erro';

  @override
  String get mapiahTherionRunStatusLabel => 'Situação:';

  @override
  String get mapiahTherionRunStatusOk => 'ok';

  @override
  String get mapiahTherionRunStatusRunning => 'executando';

  @override
  String get mapiahTherionRunStatusWarning => 'aviso';

  @override
  String mapiahTherionRunTHConfigFileLabel(Object fileName) {
    return 'Arquivo de configuração: $fileName';
  }

  @override
  String get mapiahTherionRunTherionLogBegin => 'Início de therion.log';

  @override
  String get mapiahTherionRunTherionLogEnd => 'Fim de therion.log';

  @override
  String get mapiahTherionRunTherionOutputBegin => 'Início da saída do Therion';

  @override
  String get mapiahTherionRunTherionOutputEnd => 'Fim da saída do Therion';

  @override
  String get menuBarBringAllToFront => 'Trazer todas para a frente';

  @override
  String get menuBarCloseTab => 'Fechar aba';

  @override
  String get menuBarConvert => 'Converter';

  @override
  String get menuBarDraw => 'Desenhar';

  @override
  String get menuBarEdit => 'Editar';

  @override
  String get menuBarElement => 'Elemento';

  @override
  String get menuBarFile => 'Arquivo';

  @override
  String get menuBarFindNext => 'Localizar próxima';

  @override
  String get menuBarFindPrevious => 'Localizar anterior';

  @override
  String get menuBarFullScreen => 'Tela cheia';

  @override
  String get menuBarHide => 'Ocultar o Mapiah';

  @override
  String get menuBarHideOthers => 'Ocultar outros';

  @override
  String get menuBarMapiahHelp => 'Ajuda do Mapiah';

  @override
  String get menuBarMinimize => 'Minimizar';

  @override
  String get menuBarMirror => 'Espelhar';

  @override
  String get menuBarNewProject => 'Novo projeto…';

  @override
  String get menuBarNextScrap => 'Próximo croqui';

  @override
  String get menuBarNextTab => 'Próxima aba';

  @override
  String get menuBarOpen => 'Abrir projeto/arquivo…';

  @override
  String get menuBarOpenAndRunTherion => 'Abrir projeto e executar o Therion…';

  @override
  String get menuBarOpenRecent => 'Abrir recente';

  @override
  String get menuBarOrder => 'Ordem';

  @override
  String get menuBarPaste => 'Colar';

  @override
  String get menuBarPreviousTab => 'Aba anterior';

  @override
  String get menuBarProject => 'Projeto';

  @override
  String get menuBarQuit => 'Encerrar o Mapiah';

  @override
  String get menuBarSaveAs => 'Salvar como…';

  @override
  String get menuBarSelectAll => 'Selecionar tudo';

  @override
  String get menuBarSettings => 'Configurações…';

  @override
  String get menuBarShowAll => 'Mostrar tudo';

  @override
  String get menuBarShowOrHide => 'Mostrar ou ocultar';

  @override
  String get menuBarView => 'Visualizar';

  @override
  String get menuBarWindow => 'Janela';

  @override
  String get menuBarZoom => 'Zoom';

  @override
  String get menuBarZoomTo => 'Zoom em';

  @override
  String get mergeAreasLineSegmentsOutsideBoundary =>
      'Mesclar áreas: segmentos de linha fora do contorno externo foram encontrados — mesclagem cancelada';

  @override
  String get mergeAreasNoSelectedAreas =>
      'Nenhuma área selecionada para mesclagem';

  @override
  String get mpAltitudeInvalidValueErrorMessage => 'Altitude inválida';

  @override
  String get mpAngleUnitDegree => 'grau';

  @override
  String get mpAngleUnitGrad => 'grad';

  @override
  String get mpAngleUnitMil => 'mil';

  @override
  String get mpAngleUnitMinute => 'minuto';

  @override
  String get mpAreaBordersAddButton => 'Adicionar borda de área';

  @override
  String get mpAreaBordersPanelTitle => 'Bordas da área';

  @override
  String get mpAttrAddButton => 'Adicionar atributo';

  @override
  String get mpAttrDeleteTooltip => 'Apagar atributo';

  @override
  String get mpAttrNameEmpty => 'Nome do atributo vazio';

  @override
  String get mpAttrNameInvalid => 'Nome de atributo com caracteres inválidos';

  @override
  String get mpAttrNameLabel => 'Nome';

  @override
  String get mpAttrValueEmpty => 'Valor do atributo vazio';

  @override
  String get mpAttrValueLabel => 'Valor';

  @override
  String get mpAuthorInvalidValueErrorMessage =>
      'Data/intervalo de data e nome de autor válidos';

  @override
  String get mpAzimuthAzimuthLabel => 'Azimute';

  @override
  String get mpAzimuthEast => 'Leste';

  @override
  String get mpAzimuthEastAbbreviation => 'L';

  @override
  String get mpAzimuthInvalidErrorMessage => 'Azimute inválido';

  @override
  String get mpAzimuthNorth => 'Norte';

  @override
  String get mpAzimuthNorthAbbreviation => 'N';

  @override
  String get mpAzimuthSouth => 'Sul';

  @override
  String get mpAzimuthSouthAbbreviation => 'S';

  @override
  String get mpAzimuthWest => 'Oeste';

  @override
  String get mpAzimuthWestAbbreviation => 'O';

  @override
  String get mpButtonApply => 'Aplicar';

  @override
  String get mpButtonCancel => 'Cancelar';

  @override
  String get mpButtonCreate => 'Criar';

  @override
  String get mpButtonOK => 'OK';

  @override
  String get mpButtonReset => 'Redefinir';

  @override
  String get mpButtonResetAllSettings => 'Redefinir todas as configurações';

  @override
  String get mpButtonSave => 'Salvar';

  @override
  String get mpButtonSaveAndClose => 'Salvar e fechar';

  @override
  String mpCSEPSGESRILabel(Object csOption) {
    return 'Identificador $csOption (1-99999)';
  }

  @override
  String get mpCSETRSLabel => 'Identificador opcional ETRS (28-37)';

  @override
  String get mpCSForOutputLabel => 'Para saída';

  @override
  String get mpCSInvalidValueErrorMessage => 'Valor inválido';

  @override
  String get mpCSOSGBMajorLabel => 'OSGB principal';

  @override
  String get mpCSOSGBMinorLabel => 'OSGB menor';

  @override
  String get mpCSUTMZoneNumberLabel => 'Número da zona UTM (1-60)';

  @override
  String get mpChoiceMultipleValues => 'vários valores';

  @override
  String get mpChoiceSet => 'Definido';

  @override
  String get mpChoiceUnset => 'Não definido';

  @override
  String get mpCommandDescriptionAddArea => 'Adicionar área';

  @override
  String get mpCommandDescriptionAddAreaBorderTHID => 'Adicionar borda de área';

  @override
  String get mpCommandDescriptionAddElement => 'Adicionar elemento';

  @override
  String get mpCommandDescriptionAddElements => 'Adicionar elementos';

  @override
  String get mpCommandDescriptionAddEmptyLine => 'Adicionar linha vazia';

  @override
  String get mpCommandDescriptionAddLine => 'Adicionar linha';

  @override
  String get mpCommandDescriptionAddLineSegment =>
      'Adicionar segmento de linha';

  @override
  String get mpCommandDescriptionAddLines => 'Adicionar linhas';

  @override
  String get mpCommandDescriptionAddPoint => 'Adicionar ponto';

  @override
  String get mpCommandDescriptionAddScrap => 'Adicionar croqui';

  @override
  String get mpCommandDescriptionAddXTherionImageInsertConfig =>
      'Adicionar imagem';

  @override
  String get mpCommandDescriptionCreateTHIDs => 'Criar IDs';

  @override
  String get mpCommandDescriptionCutElements => 'Recortar elementos';

  @override
  String get mpCommandDescriptionDuplicateElements => 'Duplicar elementos';

  @override
  String get mpCommandDescriptionEditAreaType => 'Editar tipo de área';

  @override
  String get mpCommandDescriptionEditAreasType => 'Editar tipo de áreas';

  @override
  String get mpCommandDescriptionEditBezierCurve => 'Editar curva Bézier';

  @override
  String get mpCommandDescriptionEditLine => 'Editar linha';

  @override
  String get mpCommandDescriptionEditLineSegment => 'Editar segmento de linha';

  @override
  String get mpCommandDescriptionEditLineSegmentType =>
      'Editar tipo de segmento de linha';

  @override
  String get mpCommandDescriptionEditLineSegmentsType =>
      'Editar tipo de segmentos de linha';

  @override
  String get mpCommandDescriptionEditLineType => 'Editar tipo de linha';

  @override
  String get mpCommandDescriptionEditLinesType => 'Editar tipo de linhas';

  @override
  String get mpCommandDescriptionEditPointType => 'Editar tipo de ponto';

  @override
  String get mpCommandDescriptionEditPointsType => 'Editar tipo de pontos';

  @override
  String get mpCommandDescriptionMoveArea => 'Mover área';

  @override
  String get mpCommandDescriptionMoveBezierLineSegment =>
      'Mover segmento de linha Bézier';

  @override
  String get mpCommandDescriptionMoveElements => 'Mover elementos';

  @override
  String get mpCommandDescriptionMoveLine => 'Mover linha';

  @override
  String get mpCommandDescriptionMoveLineSegments => 'Mover segmentos de linha';

  @override
  String get mpCommandDescriptionMoveLines => 'Mover linhas';

  @override
  String get mpCommandDescriptionMovePoint => 'Mover ponto';

  @override
  String get mpCommandDescriptionMoveStraightLineSegment =>
      'Mover segmento de linha reta';

  @override
  String get mpCommandDescriptionMultipleElements => 'Editar vários elementos';

  @override
  String get mpCommandDescriptionRemoveArea => 'Apagar área';

  @override
  String get mpCommandDescriptionRemoveAreaBorderTHID => 'Apagar borda de área';

  @override
  String get mpCommandDescriptionRemoveElement => 'Apagar elemento';

  @override
  String get mpCommandDescriptionRemoveElements => 'Apagar elementos';

  @override
  String get mpCommandDescriptionRemoveEmptyLine => 'Apagar linha vazia';

  @override
  String get mpCommandDescriptionRemoveLine => 'Apagar linha';

  @override
  String get mpCommandDescriptionRemoveLineSegment =>
      'Apagar segmento de linha';

  @override
  String get mpCommandDescriptionRemoveLineSegments =>
      'Apagar segmentos de linha';

  @override
  String get mpCommandDescriptionRemoveLines => 'Apagar linhas';

  @override
  String get mpCommandDescriptionRemoveOptionFromElement => 'Remover opção';

  @override
  String get mpCommandDescriptionRemoveOptionFromElements =>
      'Remover opção de diversos elementos';

  @override
  String get mpCommandDescriptionRemovePoint => 'Apagar ponto';

  @override
  String get mpCommandDescriptionRemoveScrap => 'Apagar croqui';

  @override
  String get mpCommandDescriptionRemoveXTherionImageInsertConfig =>
      'Remover imagem';

  @override
  String get mpCommandDescriptionRenameFile => 'Renomear arquivo';

  @override
  String get mpCommandDescriptionRenameScrap => 'Renomear croqui';

  @override
  String get mpCommandDescriptionRenameStation => 'Renomear base';

  @override
  String get mpCommandDescriptionRenameSurvey => 'Renomear topografia';

  @override
  String get mpCommandDescriptionReorderImages => 'Reordenar imagens';

  @override
  String get mpCommandDescriptionReorderScraps => 'Reordenar croquis';

  @override
  String get mpCommandDescriptionReplaceTH2FileContents => 'Edição de texto';

  @override
  String get mpCommandDescriptionSetFileEncoding =>
      'Definir codificação do arquivo';

  @override
  String get mpCommandDescriptionSetOptionToElement => 'Definir opção';

  @override
  String get mpCommandDescriptionSetOptionToElements =>
      'Definir opção para diversos elementos';

  @override
  String get mpCommandDescriptionSimplifyBezier => 'Simplificar curva Bézier';

  @override
  String get mpCommandDescriptionSimplifyLine => 'Simplificar linha';

  @override
  String get mpCommandDescriptionSimplifyLines => 'Simplificar linhas';

  @override
  String get mpCommandDescriptionSimplifyStraight => 'Simplificar linha reta';

  @override
  String get mpCommandDescriptionSimplifyToBezier =>
      'Simplificar transformando em curva Bézier';

  @override
  String get mpCommandDescriptionSimplifyToStraight =>
      'Simplificar transformando em linha reta';

  @override
  String get mpCommandDescriptionSubstituteLineSegments =>
      'Substituir segmentos de linha';

  @override
  String get mpCommandDescriptionToggleBorderOption =>
      'Alternar opção de borda de linha';

  @override
  String get mpCommandDescriptionToggleCloseOption =>
      'Alternar opção de fechamento de linha';

  @override
  String get mpCommandDescriptionToggleReverseOption =>
      'Alternar opção de inversão de linha';

  @override
  String get mpCommandDescriptionToggleSmoothOption =>
      'Alternar opção de suavização de linha';

  @override
  String get mpCommandDescriptionToggleVisibilityOption =>
      'Alternar opção de visibilidade';

  @override
  String get mpContextInvalidValueErrorMessage =>
      'Ambos os campos são obrigatórios';

  @override
  String get mpCopyrightInvalidMessageErrorMessage =>
      'Mensagem de direitos autorais inválida';

  @override
  String get mpCopyrightMessageLabel => 'Direitos autorais';

  @override
  String get mpDateIntervalEndDateHint => 'AAAA[.MM[.DD[@HH[:MM[:SS[.SS]]]]]]';

  @override
  String get mpDateIntervalEndDateLabel => 'Data de término';

  @override
  String get mpDateIntervalIntervalLabel => 'Intervalo';

  @override
  String get mpDateIntervalInvalidEndDateFormatErrorMessage =>
      'Data de término inválida';

  @override
  String get mpDateIntervalInvalidStartDateFormatErrorMessage =>
      'Data de início inválida';

  @override
  String get mpDateIntervalSingleDateLabel => 'Data';

  @override
  String get mpDateIntervalStartDateHint =>
      'AAAA[.MM[.DD[@HH[:MM[:SS[.SS]]]]]] ou \'-\'';

  @override
  String get mpDateIntervalStartDateLabel => 'Data de início';

  @override
  String get mpDateValueInvalidValueErrorMessage =>
      'Data ou intervalo inválidos';

  @override
  String get mpDefaultOptionsAreasTab => 'Áreas';

  @override
  String get mpDefaultOptionsLinesTab => 'Linhas';

  @override
  String get mpDefaultOptionsPointsTab => 'Pontos';

  @override
  String get mpDefaultOptionsReset => 'Redefinir';

  @override
  String get mpDefaultOptionsTitle => 'Opções padrão';

  @override
  String get mpDefaultOptionsToolbarTooltip => 'Opções padrão';

  @override
  String get mpDimensionsAboveLabel => 'Acima';

  @override
  String get mpDimensionsBelowLabel => 'Abaixo';

  @override
  String get mpDimensionsInvalidValueErrorMessage => 'Valor inválido';

  @override
  String get mpDistDistanceLabel => 'Distância';

  @override
  String get mpDistInvalidValueErrorMessage => 'Distância inválida';

  @override
  String get mpDoubleValueInvalidValueErrorMessage => 'Valor inválido';

  @override
  String get mpEditSingleLineStateStatusBarMessage => 'Editando linha';

  @override
  String get mpEncodingLabel => 'Codificação';

  @override
  String get mpErrorDialogFilenameLabel => 'Arquivo';

  @override
  String get mpErrorDialogFullPathLabel => 'Caminho completo';

  @override
  String get mpErrorReadingXVIFile => 'Erro ao ler arquivo XVI';

  @override
  String get mpExploredLengthLabel => 'Extensão';

  @override
  String get mpExtendStationLabel => 'Base';

  @override
  String get mpIDIDLabel => 'ID';

  @override
  String get mpIDInvalidValueErrorMessage =>
      'ID inválido: deve ser uma sequência de caracteres A-Z, a-z, 0-9 e _-/ (não começando com ‘-’).';

  @override
  String get mpIDMissingErrorMessage => 'ID é obrigatório.';

  @override
  String get mpIDNonUniqueValueErrorMessage => 'IDs devem ser únicos.';

  @override
  String get mpIntSpinBoxDecrease => 'Diminuir';

  @override
  String get mpIntSpinBoxIncrease => 'Aumentar';

  @override
  String get mpKeyAlt => 'Alt';

  @override
  String get mpKeyCtrl => 'Ctrl';

  @override
  String get mpKeyDelete => 'Del';

  @override
  String get mpKeyEscape => 'Esc';

  @override
  String get mpKeyShift => 'Shift';

  @override
  String get mpKeySpace => 'Espaço';

  @override
  String get mpLSizeLabel => 'Tamanho';

  @override
  String get mpLengthUnitCentimeter => 'centímetro';

  @override
  String get mpLengthUnitCentimeterAbbreviation => 'cm';

  @override
  String get mpLengthUnitFoot => 'pé';

  @override
  String get mpLengthUnitFootAbbreviation => 'ft';

  @override
  String get mpLengthUnitInch => 'polegada';

  @override
  String get mpLengthUnitInchAbbreviation => 'in';

  @override
  String get mpLengthUnitMeter => 'metro';

  @override
  String get mpLengthUnitMeterAbbreviation => 'm';

  @override
  String get mpLengthUnitYard => 'jarda';

  @override
  String get mpLengthUnitYardAbbreviation => 'yd';

  @override
  String get mpLineHeightHeightLabel => 'Altura';

  @override
  String get mpLineHeightInvalidValueErrorMessage => 'Altura inválida';

  @override
  String get mpLineSegmentTypeTypesTitle => 'Tipo de segmento de linha';

  @override
  String get mpMainWindow => 'Janela principal';

  @override
  String get mpMarkTextLabel => 'Identificador';

  @override
  String get mpModalBarrierSemanticsLabel => 'Barreira modal';

  @override
  String get mpMoreActionsTooltip => 'Mais ações';

  @override
  String get mpMoveToMainWindow => 'Mover para a janela principal';

  @override
  String get mpMoveToNewWindow => 'Mover para nova janela';

  @override
  String get mpMoveToWindow => 'Mover para a janela';

  @override
  String get mpMovingBezierCurveStateBarMessage => 'Movendo curva Bézier';

  @override
  String mpMovingElementsStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  ) {
    return 'Movendo $pointsAmount ponto(s), $linesAmount linha(s) e $areaAmount área(s)';
  }

  @override
  String mpMovingEndControlPointsStateBarMessage(Object endPointsAmount) {
    return 'Movendo $endPointsAmount pontos de controle';
  }

  @override
  String get mpMovingSingleControlPointStateBarMessage =>
      'Movendo ponto de controle';

  @override
  String get mpMultipleElementsClickedAllChoice => 'Todos';

  @override
  String get mpMultipleElementsClickedTitle => 'Vários elementos clicados';

  @override
  String get mpMultipleEndControlPointsClickedTitle => 'Vários pontos clicados';

  @override
  String get mpMultipleEndControlPointsControlPoint1 => 'Ponto de controle 1';

  @override
  String get mpMultipleEndControlPointsControlPoint2 => 'Ponto de controle 2';

  @override
  String get mpMultipleEndControlPointsEndPoint => 'Ponto final';

  @override
  String get mpNameStationLabel => 'Base';

  @override
  String get mpNamedScaleHuge => 'Enorme';

  @override
  String get mpNamedScaleLarge => 'Grande';

  @override
  String get mpNamedScaleNormal => 'Normal';

  @override
  String get mpNamedScaleSmall => 'Pequeno';

  @override
  String get mpNamedScaleTiny => 'Minúsculo';

  @override
  String get mpNewScrapDialogCreateNewScrap => 'Criar novo croqui';

  @override
  String get mpNewScrapDialogCreateScrapIDHint => 'Digite o ID do croqui';

  @override
  String get mpNewScrapDialogCreateScrapIDLabel => 'ID do croqui';

  @override
  String get mpNoTherionFound => 'Therion não encontrado';

  @override
  String mpNonEmptySelectionStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  ) {
    return '$pointsAmount ponto(s), $linesAmount linha(s) e $areaAmount área(s) selecionados';
  }

  @override
  String get mpOptionsEditLineSegmentTypes => 'Tipos de segmentos de linha';

  @override
  String get mpOptionsEditRenameStation => 'Renomear base…';

  @override
  String get mpOptionsEditTitle => 'Opções';

  @override
  String get mpPLATypeAll => 'Todos';

  @override
  String get mpPLATypeAreaTitle => 'Tipos de área';

  @override
  String get mpPLATypeCurrent => 'Atual';

  @override
  String get mpPLATypeDropdownSelectATypeLabel => 'Selecione um tipo';

  @override
  String get mpPLATypeLastUsed => 'Últimos usados';

  @override
  String get mpPLATypeLineTitle => 'Tipos de linha';

  @override
  String get mpPLATypeMostUsed => 'Mais usados';

  @override
  String get mpPLATypeNone => 'Nenhum';

  @override
  String get mpPLATypePointTitle => 'Tipos de ponto';

  @override
  String get mpPLATypeUnknownInvalid => 'Tipo inválido';

  @override
  String get mpPLATypeUnknownLabel => 'Tipo';

  @override
  String get mpPLScaleCommandOptionNamed => 'Pré-definidos';

  @override
  String get mpPLScaleCommandOptionNumeric => 'Numérico';

  @override
  String get mpPLScaleNumericLabel => 'Tamanho';

  @override
  String get mpPassageHeightCeiling => 'Teto';

  @override
  String get mpPassageHeightCeilingLabel => 'Teto';

  @override
  String get mpPassageHeightDepth => 'Profundidade';

  @override
  String get mpPassageHeightDepthLabel => 'Profundidade';

  @override
  String get mpPassageHeightDepthWarning => 'Profundidade inválida';

  @override
  String get mpPassageHeightDistanceBetweenFloorAndCeiling => 'Do piso ao teto';

  @override
  String get mpPassageHeightDistanceBetweenFloorAndCeilingLabel =>
      'Piso ao teto';

  @override
  String get mpPassageHeightDistanceToCeilingAndDistanceToFloor =>
      'Teto e piso';

  @override
  String get mpPassageHeightDistanceToCeilingAndDistanceToFloorLabel =>
      'Ao piso e ao teto';

  @override
  String get mpPassageHeightFloor => 'Piso';

  @override
  String get mpPassageHeightFloorLabel => 'Piso';

  @override
  String get mpPassageHeightHeight => 'Altura';

  @override
  String get mpPassageHeightHeightLabel => 'Altura';

  @override
  String get mpPassageHeightHeightWarning => 'Altura inválida';

  @override
  String get mpPersonNameHint => '\'Nome Sobrenome\' ou \'Nomes/Sobrenomes\'';

  @override
  String get mpPersonNameInvalidFormatErrorMessage => 'Nome inválido';

  @override
  String get mpPersonNameLabel => 'Nome';

  @override
  String get mpPointHeightChimney => 'Chaminé';

  @override
  String get mpPointHeightLengthWarning => 'Medida inválida';

  @override
  String get mpPointHeightPit => 'Poço';

  @override
  String get mpPointHeightPresumedMinus => 'Presumido negativo (-?)';

  @override
  String get mpPointHeightPresumedPlus => 'Presumido positivo (+?)';

  @override
  String get mpPointHeightStep => 'Degrau';

  @override
  String get mpPointHeightValueChimneyLabel => 'Altura';

  @override
  String get mpPointHeightValueChimneyObservation =>
      'Altura do teto (tratado como positivo)';

  @override
  String get mpPointHeightValuePitLabel => 'Profundidade';

  @override
  String get mpPointHeightValuePitObservation =>
      'Profundidade do poço (tratado como negativo)';

  @override
  String get mpPointHeightValueStepLabel => 'Altura';

  @override
  String get mpPointHeightValueStepObservation =>
      'Altura do degrau (tratado como positivo)';

  @override
  String get mpProjectionAngleWarning => 'Ângulo inválido (0 <= ângulo < 360)';

  @override
  String get mpProjectionElevationAzimuthLabel => 'Azimute';

  @override
  String get mpProjectionIndexLabel => 'Índice (opcional)';

  @override
  String get mpProjectionModeElevation => 'Perfil projetado';

  @override
  String get mpProjectionModeExtended => 'Perfil retificado';

  @override
  String get mpProjectionModeNone => 'Nenhuma';

  @override
  String get mpProjectionModePlan => 'Planta baixa';

  @override
  String get mpSaveAllTooltip => 'Salvar todos';

  @override
  String get mpScrapFreeText => 'Texto livre';

  @override
  String get mpScrapFromFile => 'Deste arquivo';

  @override
  String get mpScrapLabel => 'ID de croqui';

  @override
  String get mpScrapScale11Label => 'Real';

  @override
  String get mpScrapScale1ValueLabel => 'Real para 1 ponto';

  @override
  String get mpScrapScale1ValueObservation =>
      'Medida real por ponto do desenho';

  @override
  String get mpScrapScale21Label => 'Desenho';

  @override
  String get mpScrapScale22Label => 'Real';

  @override
  String get mpScrapScale2ValueObservation =>
      'Medida real por pontos do desenho';

  @override
  String get mpScrapScale2ValuesLabel => 'Real para pontos';

  @override
  String get mpScrapScale81Label => 'X1 desenho';

  @override
  String get mpScrapScale82Label => 'Y1 desenho';

  @override
  String get mpScrapScale83Label => 'X2 desenho';

  @override
  String get mpScrapScale84Label => 'Y2 desenho';

  @override
  String get mpScrapScale85Label => 'X1 real';

  @override
  String get mpScrapScale86Label => 'Y1 real';

  @override
  String get mpScrapScale87Label => 'X2 real';

  @override
  String get mpScrapScale88Label => 'Y2 real';

  @override
  String get mpScrapScale8ValueObservation =>
      'Coordenadas reais por coordenadas do desenho';

  @override
  String get mpScrapScale8ValuesLabel =>
      'Coordenadas reais por coordenadas do desenho';

  @override
  String get mpScrapScaleInvalidValueError => 'Referência de escala inválida';

  @override
  String get mpScrapWarning => 'Croqui não definido';

  @override
  String get mpSeconds => 's';

  @override
  String get mpSettingsEnumNewLineCreationMethodMapiahQuadratic =>
      'Quadrático do Mapiah';

  @override
  String get mpSettingsEnumNewLineCreationMethodXTherionCubicSmooth =>
      'Cúbico suave do xTherion';

  @override
  String get mpSettingsEnumPanMouseButtonMiddle => 'Botão do meio';

  @override
  String get mpSettingsEnumPanMouseButtonRight => 'Botão direito';

  @override
  String get mpSettingsEnumProjectTreeViewFolder => 'Por pasta';

  @override
  String get mpSettingsEnumProjectTreeViewProjectStructure =>
      'Pela estrutura do projeto';

  @override
  String get mpSettingsEnumTextEditorAutocompleteAutomatic => 'Automático';

  @override
  String mpSettingsEnumTextEditorAutocompleteManual(String shortcut) {
    return 'Só com $shortcut';
  }

  @override
  String get mpSettingsEnumTextEditorAutocompleteOff => 'Desligado';

  @override
  String get mpSettingsEnumVisualizationMethodMapiahPlaceholder =>
      'Marcador do Mapiah';

  @override
  String get mpSettingsEnumVisualizationMethodTherionASF => 'Therion ASF';

  @override
  String get mpSettingsEnumVisualizationMethodTherionAUT => 'Therion AUT';

  @override
  String get mpSettingsEnumVisualizationMethodTherionBCRA => 'Therion BCRA';

  @override
  String get mpSettingsEnumVisualizationMethodTherionDefault =>
      'Therion (padrão)';

  @override
  String get mpSettingsEnumVisualizationMethodTherionNSS => 'Therion NSS';

  @override
  String get mpSettingsEnumVisualizationMethodTherionNZSS => 'Therion NZSS';

  @override
  String get mpSettingsEnumVisualizationMethodTherionSBE => 'Therion SBE';

  @override
  String get mpSettingsEnumVisualizationMethodTherionSKBB => 'Therion SKBB';

  @override
  String get mpSettingsEnumVisualizationMethodTherionSM => 'Therion SM';

  @override
  String get mpSettingsEnumVisualizationMethodTherionUIS => 'Therion UIS';

  @override
  String mpSettingsIntegerOutOfRange(int min, int max) {
    return 'Digite um número inteiro de $min a $max';
  }

  @override
  String get mpSettingsInvalidInteger => 'Inteiro inválido';

  @override
  String get mpSettingsInvalidNumber => 'Número inválido';

  @override
  String get mpSettingsPageHelpDialogTitle => 'Ajuda para configurações';

  @override
  String get mpSettingsPageTitle => 'Configurações';

  @override
  String get mpSettingsSectionMain => 'Principal';

  @override
  String get mpSettingsSectionProjectTree => 'Árvore do projeto';

  @override
  String get mpSettingsSectionTH2Edit => 'Edição TH2';

  @override
  String get mpSettingsSectionTextEditor => 'Editor de texto';

  @override
  String get mpSettingsSectionTherion => 'Therion';

  @override
  String get mpSettingsSettingMainAutoSaveIntervalMinutes =>
      'Intervalo do backup automático (minutos)';

  @override
  String get mpSettingsSettingMainLocaleID => 'Idioma';

  @override
  String get mpSettingsSettingMainRecentProjectsCount =>
      'Projetos/arquivos recentes';

  @override
  String get mpSettingsSettingMainTherionExecutablePath =>
      'Caminho do executável do Therion';

  @override
  String get mpSettingsSettingMainTherionRunParameters =>
      'Parâmetros de execução do Therion';

  @override
  String get mpSettingsSettingProjectTreeDefaultView =>
      'Mostrar a árvore do projeto';

  @override
  String get mpSettingsSettingProjectTreeSidebarWidth =>
      'Largura da árvore do projeto';

  @override
  String get mpSettingsSettingTH2EditAreaPatternOpacityPercent =>
      'Opacidade do padrão de área (%)';

  @override
  String get mpSettingsSettingTH2EditAreaSymbolUnit =>
      'Unidade de símbolo de área';

  @override
  String get mpSettingsSettingTH2EditEnableElementTransforms =>
      'Ativar transformações de elementos';

  @override
  String get mpSettingsSettingTH2EditEnableSnap => 'Ativar ajuste';

  @override
  String get mpSettingsSettingTH2EditEnableSpecialBorderForIDSet =>
      'Ativar borda especial para ID definido';

  @override
  String
  get mpSettingsSettingTH2EditEnableSpecialBorderForSlopeLineWithoutLSize =>
      'Ativar borda especial para linha slope sem l-size';

  @override
  String get mpSettingsSettingTH2EditEnableSpecialBorderForVisibilityOff =>
      'Ativar borda especial para visibility off';

  @override
  String get mpSettingsSettingTH2EditExpandScrapsOfSelectedElements =>
      'Expandir na árvore do projeto os croquis dos elementos selecionados';

  @override
  String get mpSettingsSettingTH2EditKeepJunkLines => 'Manter linhas inúteis';

  @override
  String get mpSettingsSettingTH2EditLineSymbolUnit =>
      'Unidade de símbolo de linha';

  @override
  String get mpSettingsSettingTH2EditLineThickness => 'Espessura da linha';

  @override
  String get mpSettingsSettingTH2EditLoupeMagnification => 'Ampliação da lupa';

  @override
  String get mpSettingsSettingTH2EditNewLineCreationMethod =>
      'Método de criação de nova linha';

  @override
  String get mpSettingsSettingTH2EditNudgeFactor => 'Fator de ajuste';

  @override
  String get mpSettingsSettingTH2EditOpenFilesWithWarningsInTextMode =>
      'Abrir arquivos com avisos no modo texto';

  @override
  String get mpSettingsSettingTH2EditPanMouseButton =>
      'Botão do mouse que move o desenho';

  @override
  String get mpSettingsSettingTH2EditPointRadius => 'Raio do ponto';

  @override
  String get mpSettingsSettingTH2EditPointSymbolUnit =>
      'Unidade de símbolo de ponto';

  @override
  String get mpSettingsSettingTH2EditSelectionTolerance =>
      'Tolerância de seleção';

  @override
  String get mpSettingsSettingTH2EditShowDirectionTicksOnNonSelectedLines =>
      'Mostrar marcas de direção em linhas não selecionadas';

  @override
  String get mpSettingsSettingTH2EditShowLastUsedPLATypeButtons =>
      'Mostrar botões dos últimos tipos PLA usados';

  @override
  String get mpSettingsSettingTH2EditShowLinePoints =>
      'Mostrar pontos das linhas';

  @override
  String get mpSettingsSettingTH2EditShowLoupe => 'Mostrar lupa';

  @override
  String get mpSettingsSettingTH2EditSnapAngle => 'Ângulo preferencial';

  @override
  String get mpSettingsSettingTH2EditTwoFingerDragSpeed =>
      'Velocidade do arrasto com dois dedos';

  @override
  String get mpSettingsSettingTH2EditVisualizationMethod =>
      'Método de visualização';

  @override
  String get mpSettingsSettingTH2EditWriteScrapIDOnEndscrap =>
      'Escrever o ID do croqui no endscrap';

  @override
  String get mpSettingsSettingTextEditorAutocomplete => 'Autocompletar';

  @override
  String get mpSettingsSettingTextEditorAutocompleteBlockEnds =>
      'Autocompletar acrescenta fins de bloco';

  @override
  String get mpSettingsSettingTextEditorFontFamily => 'Fonte';

  @override
  String get mpSettingsSettingTextEditorFontSize => 'Tamanho da fonte';

  @override
  String get mpSettingsSettingTherionDebugLog1 => 'Debug log 1';

  @override
  String get mpSettingsTextEditorFontBuiltIn => 'Noto Sans Mono (embutida)';

  @override
  String get mpSettingsTextEditorFontNotFound =>
      'Esta fonte não foi encontrada; a Noto Sans Mono é usada no lugar dela.';

  @override
  String get mpSettingsTextEditorFontNotMonospaced =>
      'Esta fonte não é monoespaçada; colunas e indentação não ficarão alinhadas.';

  @override
  String get mpSketchAddFromFileButtonLabel => 'Adicionar de arquivo…';

  @override
  String get mpSketchAddLoadedImageButtonLabel => 'Adicionar imagem carregada';

  @override
  String get mpSketchCoordinateInvalid => 'Coordenada inválida';

  @override
  String get mpSketchFilenameLabel => 'Nome do arquivo';

  @override
  String get mpSketchRemoveButtonLabel => 'Remover esboço';

  @override
  String get mpSketchTransformedImageWarning =>
      'Esta imagem está redimensionada ou rotacionada no Mapiah. A escala e a rotação não são salvas com o esboço, então o Therion usará a imagem no seu tamanho original, a partir do seu canto inferior esquerdo atual.';

  @override
  String get mpSketchXLabel => 'X';

  @override
  String get mpSketchYLabel => 'Y';

  @override
  String get mpSnapLinePointTargetsLabel => 'Ajuste a pontos de linha';

  @override
  String get mpSnapPointTargetsLabel => 'Ajuste a pontos';

  @override
  String get mpSnapTargetLinePoint => 'Pontos de linha';

  @override
  String get mpSnapTargetLinePointByType => 'Pontos de linha por tipo de linha';

  @override
  String get mpSnapTargetNone => 'Nenhum';

  @override
  String get mpSnapTargetPoint => 'Pontos';

  @override
  String get mpSnapTargetPointByType => 'Pontos por tipo';

  @override
  String get mpSnapTargetXVIFileGridLine => 'Linhas de grade';

  @override
  String get mpSnapTargetXVIFileGridLineIntersection =>
      'Interseções de linhas de grade';

  @override
  String get mpSnapTargetXVIFileShot => 'Visadas';

  @override
  String get mpSnapTargetXVIFileSketchLine => 'Linhas do esboço';

  @override
  String get mpSnapTargetXVIFileStation => 'Bases';

  @override
  String get mpSnapTargetsWindowTitle => 'Alvos de ajuste';

  @override
  String get mpSnapToInactiveScraps => 'Ajustar a croquis inativos';

  @override
  String get mpSnapXVIFileTargetsLabel => 'Ajuste a arquivo XVI';

  @override
  String get mpStationNamesPrefixLabel => 'Prefixo';

  @override
  String get mpStationNamesPrefixMessageEmpty => 'Prefixo vazio';

  @override
  String get mpStationNamesSuffixLabel => 'Sufixo';

  @override
  String get mpStationNamesSuffixMessageEmpty => 'Sufixo vazio';

  @override
  String get mpStationTypeOptionWarning => 'Base não definida';

  @override
  String get mpStationTypeSurveyInvalidWarning => 'Topografia inválida';

  @override
  String get mpStationTypeSurveyLabel => 'Topografia';

  @override
  String get mpStationTypeUniqueEmptyWarning => 'Nome da base não definido';

  @override
  String get mpStationTypeUniqueInvalidWarning => 'Nome da base inválido';

  @override
  String get mpStationTypeUniqueLabel => 'Nome da base';

  @override
  String get mpStationsAddField => 'Adicionar campo';

  @override
  String get mpStationsNameEmpty => 'Nome vazio';

  @override
  String get mpStationsNameLabel => 'Base';

  @override
  String mpStatusBarMessageEditLinePointOrientationLSize(
    Object orientation,
    Object forcedOrientation,
    Object lsize,
    Object forcedLSize,
  ) {
    return 'Orientação: $orientation°$forcedOrientation, Tamanho: $lsize$forcedLSize';
  }

  @override
  String get mpStatusBarMessageEditLinePointOrientationLSizeForced =>
      ' (forçado)';

  @override
  String mpStatusBarMessageSingleSelectedAreaAreaBordersList(
    Object areaBordersCount,
    Object areaBordersList,
  ) {
    return ' - $areaBordersCount borda(s) de área: $areaBordersList';
  }

  @override
  String get mpStatusBarMessageSingleSelectedAreaNoAreaBorders =>
      ' - sem bordas de área';

  @override
  String mpStatusBarMessageSingleSelectedAreaType(Object areaType) {
    return 'Área $areaType';
  }

  @override
  String mpStatusBarMessageSingleSelectedElementID(Object elementID) {
    return ', ID: $elementID';
  }

  @override
  String get mpStatusBarMessageSingleSelectedElementSelectedControlPoint =>
      ' - selecionado: ponto de controle';

  @override
  String mpStatusBarMessageSingleSelectedElementSelectedEndPoints(
    Object count,
  ) {
    return ' - selecionado(s): $count ponto(s) final(is)';
  }

  @override
  String mpStatusBarMessageSingleSelectedElementSubtype(Object subtype) {
    return ', subtipo $subtype';
  }

  @override
  String mpStatusBarMessageSingleSelectedLineLineSegmentsCount(
    Object lineSegmentsCount,
    Object straightLineSegmentsCount,
    Object bezierLineSegmentsCount,
  ) {
    return ' - $lineSegmentsCount segmento(s) ($straightLineSegmentsCount reto(s), $bezierLineSegmentsCount Bézier)';
  }

  @override
  String get mpStatusBarMessageSingleSelectedLineNoLineSegments =>
      ' - sem segmentos';

  @override
  String mpStatusBarMessageSingleSelectedLineParentArea(Object parentArea) {
    return ' - borda de \'$parentArea\'';
  }

  @override
  String mpStatusBarMessageSingleSelectedLineType(Object lineType) {
    return 'Linha $lineType';
  }

  @override
  String mpStatusBarMessageSingleSelectedPointType(Object pointType) {
    return 'Ponto $pointType';
  }

  @override
  String mpTH2FileEditPageMousePosition(Object x, Object y) {
    return 'x: $x, y: $y';
  }

  @override
  String get mpTabControllerNotFound => 'Controlador não encontrado';

  @override
  String get mpTextTextLabel => 'Texto';

  @override
  String get mpTextTypeOptionWarning => 'Texto não definido';

  @override
  String mpTherionCannotExecuteCommand(Object commandLine) {
    return 'Falha ao executar o comando: $commandLine';
  }

  @override
  String get mpTherionFailsToRun => 'O Therion não funciona';

  @override
  String get mpTherionFailsToRunAdvice =>
      'O Mapiah pode usar o Therion assim que ele funcionar em um terminal. Uma mensagem sobre uma biblioteca compartilhada (.so ou .dll) ausente geralmente significa que o Therion foi compilado para versões mais antigas das bibliotecas do seu sistema: reinstale-o, ou compile-o de novo se foi você quem o compilou. Para usar outro executável do Therion, informe o caminho dele nas configurações do Mapiah.';

  @override
  String mpTherionFailsToRunMessage(String executable, int exitCode) {
    return 'O Mapiah encontrou o Therion em $executable, mas ele para com o código de erro $exitCode ao ser iniciado. Mensagem do Therion:';
  }

  @override
  String get mpTherionFailsToRunNoOutput =>
      'O Therion não deu nenhuma mensagem.';

  @override
  String mpTherionRunNeedsConfigFile(Object fileName) {
    return 'O Therion precisa de um arquivo de configuração para executar. $fileName foi aberto sem executar o Therion.';
  }

  @override
  String get mpTitleTextLabel => 'Título';

  @override
  String mpURLCannotOpen(String url) {
    return 'Não foi possível abrir a URL: $url';
  }

  @override
  String mpURLInvalid(String url) {
    return 'URL inválida: $url';
  }

  @override
  String mpURLOpenFailed(String url) {
    return 'Falha ao abrir a URL: $url';
  }

  @override
  String get mpUnhandledErrorException => 'Exceção não tratada:';

  @override
  String get mpUnhandledErrorStackTrace => 'Pilha de chamadas:';

  @override
  String get mpUnhandledErrorTitle => 'Erro não tratado';

  @override
  String get mpUnrecognizedCommandOptionTextLabel => 'Opção não reconhecida';

  @override
  String get mpZoomPercentageTooltip =>
      'Clique para digitar uma porcentagem de zoom';

  @override
  String get multiWindowSingleWindowDialogTitle =>
      'Várias janelas não disponíveis';

  @override
  String get multiWindowSingleWindowNotice =>
      'O Mapiah Multiwindow funciona aqui com uma só janela: várias janelas precisam de uma sessão Wayland.';

  @override
  String get noCoincidingLineExtremitiesFound =>
      'Nenhuma extremidade coincidente encontrada entre as linhas selecionadas';

  @override
  String get noLinesAtCrossingsFound =>
      'Nenhum cruzamento encontrado entre as linhas selecionadas';

  @override
  String openAnotherProjectDialogMessage(
    Object openProject,
    Object newProject,
  ) {
    return 'O Mapiah está com o projeto $openProject aberto. O que você quer fazer com $newProject?';
  }

  @override
  String get openAnotherProjectDialogNewWindow =>
      'Abrir em uma nova janela do Mapiah';

  @override
  String get openAnotherProjectDialogReplace => 'Substituir o projeto aberto';

  @override
  String get openAnotherProjectDialogTitle => 'Abrir outro projeto?';

  @override
  String openFilesNotFound(Object files) {
    return 'Arquivos não encontrados: $files';
  }

  @override
  String openNewMapiahWindowFailed(Object file) {
    return 'Não foi possível abrir uma nova janela do Mapiah para $file.';
  }

  @override
  String get parsingErrors => 'Erros na interpretação do arquivo';

  @override
  String get parsingWarnings => 'Avisos na interpretação do arquivo';

  @override
  String projectFileLeftRenamedMessage(String oldName, String newName) {
    return '$oldName agora é $newName no disco, mas o projeto ainda lê o nome antigo. Renomeie o arquivo de volta fora do Mapiah.';
  }

  @override
  String projectRedoDialogAll(int count) {
    return 'Refazer nos $count arquivos';
  }

  @override
  String get projectRedoDialogNextChange => 'Refazer a próxima alteração';

  @override
  String projectRedoDialogTitle(String command) {
    return 'Refazer \"$command\" em todos os arquivos?';
  }

  @override
  String projectRedoKeepsFileNameMessage(String fileName) {
    return 'Só o texto deste arquivo foi refeito: $fileName mantém o nome no disco.';
  }

  @override
  String projectRedoOnlyHereMessage(String command, String files) {
    return '\"$command\" foi refeito só neste arquivo. Estes arquivos mudaram depois ou perderam o histórico de desfazer: $files.';
  }

  @override
  String get projectRedoRenameFileDialogButton => 'Refazer a renomeação';

  @override
  String projectRedoRenameFileDialogTitle(String command) {
    return 'Refazer \"$command\"?';
  }

  @override
  String get projectSearchBackToTreeTooltip => 'Voltar à árvore do projeto';

  @override
  String get projectSearchCaseSensitiveTooltip =>
      'Diferenciar maiúsculas de minúsculas';

  @override
  String get projectSearchEmptyQuery =>
      'Digite um texto para pesquisar em vários arquivos.';

  @override
  String projectSearchFileMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ocorrências',
      one: '1 ocorrência',
    );
    return '$_temp0';
  }

  @override
  String projectSearchMatchLocation(int line, int column) {
    return 'Linha $line, coluna $column';
  }

  @override
  String get projectSearchNoMatches => 'Nenhuma ocorrência encontrada.';

  @override
  String get projectSearchNoOpenTabs =>
      'Nenhuma aba de texto aberta para pesquisar.';

  @override
  String get projectSearchNoProject =>
      'Abra um projeto para pesquisar seus arquivos.';

  @override
  String get projectSearchOpenTooltip => 'Pesquisar nos arquivos';

  @override
  String get projectSearchQueryHint => 'Pesquisar';

  @override
  String projectSearchReadFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não puderam ser lidos',
      one: '1 arquivo não pôde ser lido',
    );
    return '$_temp0.';
  }

  @override
  String get projectSearchRefreshTooltip => 'Atualizar pesquisa';

  @override
  String get projectSearchReplaceAborted =>
      'A substituição em massa foi cancelada porque os resultados da pesquisa ou o projeto mudaram. Nada foi modificado.';

  @override
  String get projectSearchReplaceAllButton => 'Substituir todas';

  @override
  String get projectSearchReplaceCancelButton => 'Cancelar';

  @override
  String get projectSearchReplaceCompleteCloseButton => 'Fechar';

  @override
  String projectSearchReplaceCompleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não puderam ser salvos',
      one: '1 arquivo não pôde ser salvo',
    );
    return '$_temp0.';
  }

  @override
  String projectSearchReplaceCompleteIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não foram totalmente salvos',
      one: '1 arquivo não foi totalmente salvo',
    );
    return '$_temp0 porque edições mais recentes ou uma mudança de projeto interferiram.';
  }

  @override
  String projectSearchReplaceCompleteMaterialized(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count arquivos com substituições não salvas foram deixados abertos em abas de editor',
      one: '1 arquivo com substituições não salvas foi deixado aberto em uma aba de editor',
    );
    return '$_temp0 para recuperação.';
  }

  @override
  String projectSearchReplaceCompleteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos foram ignorados',
      one: '1 arquivo foi ignorado',
    );
    return '$_temp0 porque seu conteúdo ou vínculo com o projeto mudou.';
  }

  @override
  String projectSearchReplaceCompleteSummary(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount ocorrências salvas',
      one: '1 ocorrência salva',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount arquivos',
      one: '1 arquivo',
    );
    return '$_temp0 em $_temp1.';
  }

  @override
  String get projectSearchReplaceCompleteTitle =>
      'Substituição em massa concluída';

  @override
  String projectSearchReplaceConfirmBody(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount ocorrências',
      one: '1 ocorrência',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount arquivos',
      one: '1 arquivo',
    );
    return 'Substituir $_temp0 em $_temp1? Os arquivos do projeto afetados serão salvos. Para desfazer, use Desfazer em qualquer um desses arquivos.';
  }

  @override
  String get projectSearchReplaceConfirmButton => 'Substituir todas';

  @override
  String projectSearchReplaceConfirmExcluded(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount ocorrências somente de pesquisa',
      one: '1 ocorrência somente de pesquisa',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount arquivos',
      one: '1 arquivo',
    );
    String _temp2 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: 'não serão alteradas',
      one: 'não será alterada',
    );
    return '$_temp0 em $_temp1 $_temp2.';
  }

  @override
  String get projectSearchReplaceConfirmTitle => 'Substituir todas';

  @override
  String get projectSearchReplaceOnlyStandalone =>
      'Todas as ocorrências estão em arquivos somente de pesquisa, portanto a substituição em massa não está disponível.';

  @override
  String get projectSearchReplacePreflightFailed =>
      'A substituição em massa não pôde iniciar porque um ou mais arquivos falharam nas verificações prévias. Nada foi modificado.';

  @override
  String get projectSearchReplacementHint => 'Substituir';

  @override
  String get projectSearchReplacing => 'Substituindo…';

  @override
  String get projectSearchScopeLabel => 'Escopo';

  @override
  String get projectSearchScopeOpenTabs => 'Abas de texto abertas';

  @override
  String get projectSearchScopeProjectFiles => 'Arquivos do projeto';

  @override
  String get projectSearchSearching => 'Pesquisando…';

  @override
  String get projectSearchStandaloneIndicator => 'Somente pesquisa';

  @override
  String get projectSearchStandaloneTooltip =>
      'Este arquivo não faz parte do projeto carregado. Você pode abri-lo e navegar até as ocorrências, mas a substituição em massa não o modificará nem o salvará.';

  @override
  String projectSearchSummary(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount ocorrências',
      one: '1 ocorrência',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount arquivos',
      one: '1 arquivo',
    );
    return '$_temp0 em $_temp1';
  }

  @override
  String get projectSearchTitle => 'Pesquisar nos arquivos';

  @override
  String get projectSearchToggleReplaceTooltip => 'Alternar substituição';

  @override
  String get projectTreeCloseProjectTooltip => 'Fechar projeto';

  @override
  String get projectTreeCollapseSidebarTooltip => 'Recolher árvore do projeto';

  @override
  String get projectTreeCoordinateSystems => 'Sistemas de coordenadas…';

  @override
  String projectTreeCopyPaths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiar $count caminhos',
      one: 'Copiar caminho',
    );
    return '$_temp0';
  }

  @override
  String get projectTreeCreateMissingFile => 'Criar arquivo';

  @override
  String projectTreeCreateMissingFileFailed(Object path, Object error) {
    return 'Não foi possível criar $path: $error';
  }

  @override
  String get projectTreeEmptyState => 'Nenhum projeto aberto';

  @override
  String get projectTreeEquateStations => 'Equiparar bases…';

  @override
  String projectTreeErrorSummary(int count) {
    return 'Erros do projeto: $count';
  }

  @override
  String projectTreeErrorSummaryLine(String file, String message) {
    return '$file: $message';
  }

  @override
  String get projectTreeExpandSidebarTooltip => 'Expandir árvore do projeto';

  @override
  String get projectTreeFixStation => 'Fixar base…';

  @override
  String projectTreeIncludeAlreadyIncluded(Object file) {
    return '$file já está incluído ali.';
  }

  @override
  String get projectTreeIncludeAnyway => 'Incluir mesmo assim';

  @override
  String get projectTreeIncludeExistingChooseSeveral => 'Escolher vários…';

  @override
  String get projectTreeIncludeExistingFileAfter =>
      'Incluir arquivo existente depois';

  @override
  String get projectTreeIncludeExistingFileBefore =>
      'Incluir arquivo existente antes';

  @override
  String get projectTreeIncludeExistingFileInside =>
      'Incluir arquivo existente dentro';

  @override
  String get projectTreeIncludeExistingMore => 'Mais…';

  @override
  String get projectTreeIncludeExistingPickerFilterHint => 'Filtrar';

  @override
  String projectTreeIncludeExistingPickerInclude(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Incluir $count arquivos',
      one: 'Incluir 1 arquivo',
      zero: 'Incluir',
    );
    return '$_temp0';
  }

  @override
  String get projectTreeIncludeExistingPickerSelectAll =>
      'Selecionar todos os mostrados';

  @override
  String get projectTreeIncludeExistingPickerTitle =>
      'Incluir arquivo existente';

  @override
  String projectTreeIncludeFileMissing(Object file) {
    return '$file não existe mais.';
  }

  @override
  String projectTreeIncludeIn(Object file) {
    return 'Incluir em $file';
  }

  @override
  String get projectTreeIncludeInMenu => 'Incluir em…';

  @override
  String get projectTreeIncludeNewFileAfter => 'Incluir novo arquivo depois';

  @override
  String get projectTreeIncludeNewFileBefore => 'Incluir novo arquivo antes';

  @override
  String get projectTreeIncludeNewFileInside => 'Incluir novo arquivo dentro';

  @override
  String projectTreeIncludeNoDefaultPlace(Object file) {
    return '$file não tem um lugar padrão no projeto: use Incluir em….';
  }

  @override
  String projectTreeIncludeScrapClashMessage(Object file, Object ids) {
    return '$file tem croquis cujos IDs já são usados onde ele seria incluído: $ids. O Therion vai reportar um erro até que sejam renomeados. Incluir mesmo assim?';
  }

  @override
  String get projectTreeIncludeScrapClashTitle => 'IDs de croqui já usados';

  @override
  String projectTreeIncludeSeveralAtDefaultPlaces(int count) {
    return 'Incluir $count arquivos, cada um em seu lugar padrão';
  }

  @override
  String projectTreeIncludeSeveralIn(int count, Object file) {
    return 'Incluir $count arquivos em $file';
  }

  @override
  String projectTreeIncludeTargetSurvey(Object survey, Object file) {
    return 'survey $survey ($file)';
  }

  @override
  String get projectTreeJoin => 'Juntar…';

  @override
  String get projectTreeJoins => 'Joins…';

  @override
  String get projectTreeNewFileAlreadyIncluded =>
      'Este arquivo já está incluído aqui.';

  @override
  String get projectTreeNewFileChooseFolderDialogTitle =>
      'Escolha onde criar o arquivo';

  @override
  String projectTreeNewFileCreateFailed(Object error) {
    return 'Não foi possível criar o arquivo: $error';
  }

  @override
  String projectTreeNewFileDialogTitle(Object extension) {
    return 'Novo arquivo $extension';
  }

  @override
  String get projectTreeNewFileExists =>
      'Já existe um arquivo ou pasta com este nome aqui.';

  @override
  String get projectTreeNewFileFolderLabel => 'Pasta';

  @override
  String projectTreeNewFileIncludeLine(
    Object line,
    Object file,
    int lineNumber,
  ) {
    return 'Adiciona \"$line\" a $file, na linha $lineNumber.';
  }

  @override
  String projectTreeNewFileIncludeLineUnsaved(Object file) {
    return '$file precisa ser salvo depois para que o Therion leia o novo arquivo.';
  }

  @override
  String get projectTreeNewFileNameLabel => 'Nome do arquivo';

  @override
  String get projectTreeNewFileNoPlace =>
      'Não há lugar para a linha de inclusão aqui.';

  @override
  String get projectTreeNewFileProjectChanged =>
      'O projeto mudou enquanto isso. Tente novamente.';

  @override
  String projectTreeNewFileScrapID(Object scrapID) {
    return 'Seu croqui: $scrapID';
  }

  @override
  String get projectTreeNewFileToBeCreated => 'Arquivo que será criado:';

  @override
  String get projectTreeNewProjectBrowse => 'Procurar…';

  @override
  String get projectTreeNewProjectButton => 'Novo projeto';

  @override
  String get projectTreeNewProjectChooseLocationDialogTitle =>
      'Escolha a pasta do projeto';

  @override
  String projectTreeNewProjectCreateFailed(Object error) {
    return 'Não foi possível criar o projeto: $error';
  }

  @override
  String get projectTreeNewProjectCreateFolder => 'Criar pasta';

  @override
  String projectTreeNewProjectCreateFolderFailed(Object error) {
    return 'Não foi possível criar a pasta: $error';
  }

  @override
  String projectTreeNewProjectCreateFolderIn(Object folder) {
    return 'Dentro de $folder';
  }

  @override
  String get projectTreeNewProjectFilesToBeCreated =>
      'Arquivos que serão criados:';

  @override
  String projectTreeNewProjectFolderClashes(Object files) {
    return 'A pasta já tem $files.';
  }

  @override
  String get projectTreeNewProjectFolderLabel => 'Pasta do projeto';

  @override
  String get projectTreeNewProjectFolderMissing => 'A pasta não existe.';

  @override
  String get projectTreeNewProjectFolderNameHelper =>
      'O nome da pasta é também o nome do projeto.';

  @override
  String get projectTreeNewProjectFolderNameLabel => 'Nome da pasta';

  @override
  String get projectTreeNewProjectFolderNameTaken =>
      'Já existe um arquivo ou pasta com este nome aqui.';

  @override
  String get projectTreeNewProjectNameEmpty => 'Digite um nome.';

  @override
  String get projectTreeNewProjectNameInvalidCharacters =>
      'Use apenas letras sem acento, dígitos, \"_\" e \"-\".';

  @override
  String get projectTreeNewProjectNameLabel => 'Nome do projeto';

  @override
  String get projectTreeNewProjectNameStartsWithDash =>
      'O nome não pode começar com \"-\".';

  @override
  String projectTreeNewProjectNameTooLong(Object max) {
    return 'No máximo $max caracteres.';
  }

  @override
  String get projectTreeNewProjectNoFolder =>
      'Nenhuma pasta escolhida. Escolha uma com Procurar… ou Criar pasta.';

  @override
  String get projectTreeNewTH2File => 'Arquivo .th2…';

  @override
  String get projectTreeNewTHFile => 'Arquivo .th…';

  @override
  String get projectTreeOpenContainingFolder => 'Abrir a pasta do arquivo';

  @override
  String projectTreeOpenContainingFolderFailed(String folder) {
    return 'Não foi possível abrir a pasta: $folder';
  }

  @override
  String get projectTreeOpenFolder => 'Abrir pasta';

  @override
  String get projectTreeOpenProjectButton => 'Abrir projeto/arquivo';

  @override
  String get projectTreeRecentProjectNotFound => 'Não encontrado';

  @override
  String get projectTreeRecentProjectsCaption => 'Projetos/arquivos recentes';

  @override
  String get projectTreeRecentProjectsClear => 'Limpar lista';

  @override
  String get projectTreeRecentProjectsTooltip =>
      'Abrir projeto/arquivo recente';

  @override
  String projectTreeRedoCommand(String command) {
    return 'Refazer \'$command\'';
  }

  @override
  String get projectTreeRefreshProjectTooltip => 'Atualizar projeto';

  @override
  String get projectTreeRemoveFromProject => 'Remover do projeto';

  @override
  String projectTreeRemoveFromProjectMessage(String file) {
    return 'O Therion não vai mais ler $file. O arquivo continua no disco, e a sua linha fica comentada.';
  }

  @override
  String projectTreeRemoveFromProjectMessageWithFiles(String file, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'os $count arquivos que ele lê',
      one: 'o arquivo que ele lê',
    );
    return 'O Therion não vai mais ler $file, nem $_temp0. Os arquivos continuam no disco, e a linha fica comentada.';
  }

  @override
  String get projectTreeRemoveFromProjectNoLine =>
      'Esta linha não tem linha de inclusão para comentar.';

  @override
  String get projectTreeRemoveFromProjectRemove => 'Remover';

  @override
  String get projectTreeRemoveFromProjectSaveAndRemove => 'Salvar e remover';

  @override
  String projectTreeRemoveFromProjectStillRead(
    String file,
    String includingFile,
    int line,
  ) {
    return '$file ainda é lido por $includingFile, linha $line.';
  }

  @override
  String get projectTreeRemoveFromProjectTitle => 'Remover do projeto?';

  @override
  String projectTreeRemoveFromProjectUnsaved(String files) {
    return 'As mudanças não salvas em $files são salvas antes.';
  }

  @override
  String get projectTreeRenameFile => 'Renomear arquivo…';

  @override
  String get projectTreeRenameScrap => 'Renomear croqui…';

  @override
  String get projectTreeRenameStation => 'Renomear base…';

  @override
  String get projectTreeRenameSurvey => 'Renomear topografia…';

  @override
  String get projectTreeRunTherionButton => 'Executar Therion';

  @override
  String get projectTreeSearchHint => 'Filtrar árvore';

  @override
  String get projectTreeSelectProjectDialogTitle =>
      'Selecionar projeto ou arquivo Therion';

  @override
  String get projectTreeShowByFolder => 'Mostrar a árvore do projeto por pasta';

  @override
  String get projectTreeShowByProjectStructure =>
      'Mostrar a árvore do projeto pela estrutura do projeto';

  @override
  String get projectTreeTitle => 'Projeto';

  @override
  String projectTreeUndoCommand(String command) {
    return 'Desfazer \'$command\'';
  }

  @override
  String projectTreeUnincludedHeader(int count) {
    return 'Não incluídos no projeto ($count)';
  }

  @override
  String get projectTreeUnincludedRefresh => 'Atualizar';

  @override
  String get projectTreeUnincludedTooltip =>
      'Não incluído no projeto: o Therion não lê este arquivo.';

  @override
  String get projectTreeUnincludedTruncated =>
      'Nem todas as pastas foram examinadas';

  @override
  String projectUndoBlockedMessage(String files) {
    return 'Nenhum arquivo foi alterado. Estes arquivos mudaram depois ou perderam o histórico de desfazer: $files.';
  }

  @override
  String projectUndoDialogAll(int count) {
    return 'Desfazer nos $count arquivos';
  }

  @override
  String projectUndoDialogFileRename(String oldName, String newName) {
    return '$oldName é renomeado para $newName no disco na hora.';
  }

  @override
  String projectUndoDialogFiles(int count) {
    return 'O comando alterou $count arquivos:';
  }

  @override
  String get projectUndoDialogOnlyHere => 'Só neste arquivo';

  @override
  String get projectUndoDialogPreviousChange => 'Desfazer a alteração anterior';

  @override
  String projectUndoDialogTitle(String command) {
    return 'Desfazer \"$command\" em todos os arquivos?';
  }

  @override
  String get projectUndoDialogUnsavedFiles =>
      'Estes arquivos também mudam, sem serem salvos:';

  @override
  String projectUndoFileKeepsNameMessage(String fileName) {
    return '$fileName mantém o nome: um arquivo que o lê mudou depois, ou o outro nome está em uso.';
  }

  @override
  String projectUndoFileNotRenamedMessage(String fileName) {
    return 'Nada foi alterado, porque não foi possível renomear $fileName no disco.';
  }

  @override
  String projectUndoKeepsFileNameMessage(String fileName) {
    return 'Só o texto deste arquivo foi desfeito: $fileName mantém o nome no disco.';
  }

  @override
  String get projectUndoNotNowMessage =>
      'Nenhum arquivo foi alterado, porque um arquivo estava ocupado. Tente de novo.';

  @override
  String projectUndoOnlyHereMessage(String command, String files) {
    return '\"$command\" foi desfeito só neste arquivo. Estes arquivos mudaram depois ou perderam o histórico de desfazer: $files.';
  }

  @override
  String get projectUndoRenameFileDialogButton => 'Desfazer a renomeação';

  @override
  String projectUndoRenameFileDialogTitle(String command) {
    return 'Desfazer \"$command\"?';
  }

  @override
  String get renameFileBusy =>
      'O arquivo não foi renomeado, porque o Therion está em execução ou um arquivo está sendo lido ou salvo. Tente novamente depois.';

  @override
  String renameFileDialogTitle(String fileName) {
    return 'Renomear $fileName';
  }

  @override
  String get renameFileEmptyName => 'Digite um nome.';

  @override
  String get renameFileInvalidName => 'Um arquivo não pode ter esse nome.';

  @override
  String renameFileLineNotUnderstood(String place) {
    return 'O Mapiah não consegue alterar a linha que lê o arquivo: $place.';
  }

  @override
  String get renameFileNameTaken =>
      'Esta pasta, ou o projeto, já tem um arquivo ou pasta com esse nome.';

  @override
  String get renameFileNewNameLabel => 'Novo nome';

  @override
  String renameFileNotInEncoding(String place) {
    return 'A codificação do arquivo que o lê não consegue escrever esse nome: $place.';
  }

  @override
  String get renameFileNotParsed =>
      'O arquivo não foi renomeado, porque não foi possível ler o projeto com o novo nome.';

  @override
  String get renameFileNotRenameable =>
      'Este arquivo não faz mais parte do projeto.';

  @override
  String renameFileNotRenamedOnDisk(String error) {
    return 'Não foi possível renomear o arquivo no disco: $error';
  }

  @override
  String get renameFileOtherKind =>
      'O nome de um arquivo de configuração não pode terminar em .th ou .th2: o Mapiah o tomaria por outro tipo de arquivo.';

  @override
  String renameFileReadsAnotherFile(String place) {
    return 'Com esse nome, o Therion leria o arquivo errado em $place, por causa das pastas em que ele procura.';
  }

  @override
  String get renameFileSameName => 'Esse já é o nome do arquivo.';

  @override
  String get renameFileUnsaved =>
      'Os arquivos alterados ficam sem salvar. Salve-os: até lá, o projeto no disco ainda lê o nome antigo, e o Therion não vai encontrar o arquivo.';

  @override
  String get renameLookingForChanges => 'Procurando as mudanças…';

  @override
  String get renameScrapDialogTitle => 'Renomear croqui';

  @override
  String get renameScrapEndscrapWarning =>
      'O Therion não aceita esse ID no endscrap, por isso ele será removido de lá. Nada mais depende dele.';

  @override
  String get renameScrapFailed => 'Não foi possível renomear o croqui.';

  @override
  String renameScrapIDTaken(String kind, String place) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'area': 'Uma área',
      'centreline': 'Uma poligonal',
      'line': 'Uma linha',
      'map': 'Um mapa',
      'point': 'Um ponto',
      'scrap': 'Um croqui',
      'station': 'Uma base',
      'survey': 'Uma topografia',
      'other': 'Outro objeto',
    });
    return '$_temp0 da mesma topografia já tem esse ID: $place.';
  }

  @override
  String get renameScrapInvalidID =>
      'O Therion não aceita esse ID: use letras sem acento, algarismos, _, - e /, e, depois do primeiro caractere, também \', *, +, vírgula e ponto.';

  @override
  String get renameScrapNewIDHelper =>
      'Só o ID do próprio croqui: ele continua onde está.';

  @override
  String get renameScrapNewIDLabel => 'Novo ID';

  @override
  String get renameScrapNoReferences =>
      'Os arquivos do projeto não têm esse croqui.';

  @override
  String get renameScrapSameID => 'Esse já é o ID do croqui.';

  @override
  String get renameScrapScrapLabel => 'Croqui';

  @override
  String get renameScrapUnknownScrap => 'Nenhum croqui do projeto tem esse ID.';

  @override
  String get renameStationConfirmMerge => 'Renomear mesmo assim';

  @override
  String get renameStationDialogTitle => 'Renomear base';

  @override
  String get renameStationFailed => 'Não foi possível renomear a base.';

  @override
  String get renameStationInvalidName =>
      'O Therion não aceita esse nome: use letras, algarismos, _, - e /, e, depois do primeiro caractere, também \', *, +, vírgula e ponto.';

  @override
  String renameStationMerges(Object station) {
    return '$station já existe: renomear faz das duas uma só base.';
  }

  @override
  String get renameStationNewNameHelper =>
      'Sem a topografia: a base continua na sua topografia.';

  @override
  String get renameStationNewNameLabel => 'Novo nome';

  @override
  String get renameStationNoReferences =>
      'Nenhum arquivo do projeto cita essa base.';

  @override
  String renameStationPrefixMismatch(Object file) {
    return '$file acrescenta um prefixo ou sufixo de station-names que esse nome não tem.';
  }

  @override
  String renameStationPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mudanças:',
      one: '1 mudança:',
    );
    return '$_temp0';
  }

  @override
  String get renameStationRenameButton => 'Renomear';

  @override
  String get renameStationSameName => 'Esse já é o nome da base.';

  @override
  String get renameStationStationLabel => 'Base';

  @override
  String renameStationTH2NotLoaded(Object file) {
    return 'Não foi possível ler $file.';
  }

  @override
  String renameStationTH2TextHasProblems(Object file) {
    return '$file está no modo texto, com problemas: corrija-os e renomeie de novo.';
  }

  @override
  String get renameStationUnknownStation =>
      'Nenhuma base do projeto tem esse nome.';

  @override
  String get renameStationUnsaved => 'Os arquivos alterados ficam sem salvar.';

  @override
  String get renameSurveyDialogTitle => 'Renomear topografia';

  @override
  String get renameSurveyFailed => 'Não foi possível renomear a topografia.';

  @override
  String get renameSurveyInvalidName =>
      'O Therion não aceita esse nome: use letras sem acento, algarismos, _ e /, e, depois do primeiro caractere, também -.';

  @override
  String get renameSurveyNewNameHelper =>
      'Só o nome da própria topografia: ela continua onde está.';

  @override
  String get renameSurveyNoReferences =>
      'Os arquivos do projeto não têm essa topografia.';

  @override
  String get renameSurveySameName => 'Esse já é o nome da topografia.';

  @override
  String get renameSurveySiblingExists =>
      'Outra topografia no mesmo lugar já tem esse nome.';

  @override
  String get renameSurveySurveyLabel => 'Topografia';

  @override
  String get renameSurveyUnknownSurvey =>
      'Nenhuma topografia do projeto tem esse nome.';

  @override
  String get telemetryConsentDialogAccept => 'Sim, participar';

  @override
  String get telemetryConsentDialogBody =>
      'O Mapiah pode coletar dados de uso anônimos e agregados para ajudar a melhorar o aplicativo. Nenhuma informação pessoal, conteúdo de arquivos ou dados identificadores é coletado ou transmitido. Você pode alterar esta configuração a qualquer momento em Configurações.';

  @override
  String get telemetryConsentDialogDecline => 'Não, obrigado';

  @override
  String get telemetryConsentDialogLearnMore =>
      'Saiba mais sobre o que é coletado';

  @override
  String get telemetryConsentDialogTitle => 'Ajude a melhorar o Mapiah';

  @override
  String get telemetrySettingsReviewLink =>
      'Revisar detalhes de telemetria e consentimento';

  @override
  String get telemetrySettingsSectionTitle => 'Telemetria';

  @override
  String get telemetrySettingsToggleLabel =>
      'Compartilhar dados de uso anônimos';

  @override
  String get textEditorCompletionKindAreaType => 'tipo de área';

  @override
  String get textEditorCompletionKindFile => 'arquivo';

  @override
  String get textEditorCompletionKindFirstLinePoint => 'primeiro ponto';

  @override
  String get textEditorCompletionKindFolder => 'pasta';

  @override
  String get textEditorCompletionKindKeyword => 'palavra-chave';

  @override
  String get textEditorCompletionKindLastLinePoint => 'último ponto';

  @override
  String get textEditorCompletionKindLayout => 'layout';

  @override
  String get textEditorCompletionKindLineId => 'ID de linha';

  @override
  String get textEditorCompletionKindLineMark => 'marca';

  @override
  String get textEditorCompletionKindLineType => 'tipo de linha';

  @override
  String get textEditorCompletionKindMap => 'mapa';

  @override
  String get textEditorCompletionKindOption => 'opção';

  @override
  String get textEditorCompletionKindPointId => 'ID de ponto';

  @override
  String get textEditorCompletionKindPointType => 'tipo de ponto';

  @override
  String get textEditorCompletionKindScrap => 'croqui';

  @override
  String get textEditorCompletionKindStation => 'base';

  @override
  String get textEditorCompletionKindSurvey => 'topografia';

  @override
  String get textEditorCompletionKindValue => 'valor';

  @override
  String get textEditorEmptyHint => 'Arquivo vazio';

  @override
  String get textEditorFindCaseSensitiveTooltip =>
      'Diferenciar maiúsculas de minúsculas';

  @override
  String get textEditorFindCloseTooltip => 'Fechar barra de localização';

  @override
  String get textEditorFindHint => 'Localizar';

  @override
  String textEditorFindMatchCount(int current, int total) {
    return '$current/$total';
  }

  @override
  String get textEditorFindNextTooltip => 'Próxima ocorrência';

  @override
  String get textEditorFindPreviousTooltip => 'Ocorrência anterior';

  @override
  String get textEditorFindToggleReplaceTooltip => 'Alternar substituição';

  @override
  String get textEditorFindTooltip => 'Localizar';

  @override
  String get textEditorRedoTooltip => 'Refazer';

  @override
  String get textEditorReplaceAllButton => 'Substituir todas';

  @override
  String get textEditorReplaceButton => 'Substituir';

  @override
  String get textEditorReplaceHint => 'Substituir';

  @override
  String get textEditorRevertTooltip => 'Reverter alterações não salvas';

  @override
  String get textEditorSaveTooltip => 'Salvar arquivo';

  @override
  String get textEditorTabLoadFailedMessage => 'Falha ao carregar o arquivo';

  @override
  String get textEditorTabSaveAs => 'Salvar como';

  @override
  String get textEditorTabSaveAsDestinationCollision =>
      'Este caminho já está aberto ou já faz parte do projeto.';

  @override
  String get textEditorTabSaveAsDialogTitle => 'Salvar arquivo como';

  @override
  String get textEditorToggleComment => 'Alternar comentário';

  @override
  String get textEditorUndoTooltip => 'Desfazer';

  @override
  String get th2ActiveScrapCantBeHiddenTooltip =>
      'O croqui ativo não pode ser ocultado';

  @override
  String get th2BrokenFileCopyPath => 'Copiar caminho';

  @override
  String get th2BrokenFileDetails => 'Detalhes';

  @override
  String get th2BrokenFileEditAsText => 'Editar como texto';

  @override
  String get th2BrokenFileEditAsTextTooltip => 'Editar como texto';

  @override
  String get th2BrokenFileExplanation =>
      'Este arquivo tem erros de estrutura ou de leitura, então o Mapiah não pode exibi-lo na área de desenho. Corrija-o com Editar como texto, ou em outro editor de texto e recarregue.';

  @override
  String th2BrokenFileTextInvalidEncodingMessage(
    String filename,
    String encoding,
  ) {
    return '$filename não é um texto $encoding válido, então não pode ser editado aqui. Converta-o para $encoding, ou adicione ou corrija a linha encoding para indicar a codificação que ele usa, em outro editor de texto e recarregue.';
  }

  @override
  String th2BrokenFileTextUnknownEncodingMessage(
    String filename,
    String encoding,
  ) {
    return 'O Mapiah não conhece a codificação $encoding de $filename, e o arquivo não é um texto UTF-8 válido, então não pode ser editado aqui. Ajuste a linha encoding para a codificação que ele usa, em outro editor de texto e recarregue.';
  }

  @override
  String th2BrokenFileTextUnreadableMessage(String filename) {
    return 'O Mapiah não consegue ler $filename como texto.';
  }

  @override
  String th2CreateTHIDsDoneMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IDs criados.',
      one: '1 ID criado.',
    );
    return '$_temp0';
  }

  @override
  String get th2EditModeCanvasTooltip => 'Área de desenho';

  @override
  String get th2EditModeTextTooltip => 'Texto';

  @override
  String get th2ElementTreeAddScrap => 'Adicionar croqui';

  @override
  String get th2ElementTreeBringForward => 'Avançar';

  @override
  String get th2ElementTreeBringToFront => 'Trazer para a frente';

  @override
  String th2ElementTreeBrokenBadgeTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemas',
      one: '1 problema',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeBrokenFile =>
      'Arquivo com problemas: corrija-o com Editar como texto, ou fora do Mapiah e recarregue';

  @override
  String get th2ElementTreeCopy => 'Copiar';

  @override
  String get th2ElementTreeCreateAllTHIDs =>
      'Criar IDs para todos os elementos';

  @override
  String get th2ElementTreeCreateScrapTHIDs => 'Criar IDs para os elementos';

  @override
  String get th2ElementTreeCreateTHIDs => 'Criar IDs';

  @override
  String get th2ElementTreeCut => 'Recortar';

  @override
  String get th2ElementTreeDelete => 'Apagar';

  @override
  String th2ElementTreeDragCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeDrawingOrderTooltip =>
      'As linhas seguem a ordem do arquivo: como no Therion, a primeira é desenhada por último (em cima) e a última é desenhada primeiro (embaixo).';

  @override
  String get th2ElementTreeDuplicate => 'Duplicar';

  @override
  String get th2ElementTreeHide => 'Ocultar';

  @override
  String get th2ElementTreeLoadError =>
      'Não foi possível carregar este arquivo';

  @override
  String get th2ElementTreeLoading => 'Carregando…';

  @override
  String th2ElementTreeMoreProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…e mais $count',
      one: '…e mais 1',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeMoveToScrap => 'Mover para o croqui';

  @override
  String get th2ElementTreeOutsideProjectHeader =>
      'Arquivos abertos fora do projeto';

  @override
  String th2ElementTreeProblemLine(int lineNumber, String detail) {
    return 'Linha $lineNumber: $detail';
  }

  @override
  String get th2ElementTreeReload => 'Recarregar';

  @override
  String get th2ElementTreeRenameStation => 'Renomear base…';

  @override
  String get th2ElementTreeScrapContainsSelection =>
      'Contém elementos selecionados';

  @override
  String get th2ElementTreeScrapOptions => 'Opções…';

  @override
  String get th2ElementTreeSendBackward => 'Recuar';

  @override
  String get th2ElementTreeSendToBack => 'Enviar para trás';

  @override
  String get th2ElementTreeShow => 'Mostrar';

  @override
  String th2ElementTreeWarningBadgeTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas que o Therion lê de outro modo',
      one: '1 linha que o Therion lê de outro modo',
    );
    return '$_temp0';
  }

  @override
  String th2ElementTreeWarningLine(String sourceLine, String detail) {
    return '$sourceLine: $detail';
  }

  @override
  String get th2FileEditLoupeGripTooltip =>
      'Arraste para mover a lupa. Clique duas vezes para devolvê-la ao canto.';

  @override
  String get th2FileEditPageAddArea => 'Criar área';

  @override
  String th2FileEditPageAddAreaStatusBarMessage(Object type) {
    return 'Selecione uma linha para ser incluída como borda da nova área do tipo $type';
  }

  @override
  String get th2FileEditPageAddElementOptions => 'Criar elemento';

  @override
  String get th2FileEditPageAddFreehandLine => 'Criar linha à mão livre';

  @override
  String th2FileEditPageAddFreehandLineStatusBarMessage(Object type) {
    return 'Desenhe uma linha $type à mão livre como uma série de segmentos retos';
  }

  @override
  String get th2FileEditPageAddImageButton => 'Adicionar imagem';

  @override
  String get th2FileEditPageAddLine => 'Criar linha';

  @override
  String get th2FileEditPageAddLineSegments =>
      'Criar segmentos de linha entre segmentos de linha selecionados';

  @override
  String th2FileEditPageAddLineStatusBarMessage(Object type) {
    return 'Clique para criar uma linha do tipo $type';
  }

  @override
  String th2FileEditPageAddLineToAreaStatusBarMessage(Object type) {
    return 'Selecione uma linha para ser incluída como borda da área $type selecionada';
  }

  @override
  String get th2FileEditPageAddPoint => 'Criar ponto';

  @override
  String th2FileEditPageAddPointStatusBarMessage(Object type) {
    return 'Clique para criar um ponto do tipo $type';
  }

  @override
  String get th2FileEditPageAddScrapButton => 'Adicionar croqui';

  @override
  String get th2FileEditPageChangeImageTitle => 'Alterar imagens';

  @override
  String get th2FileEditPageChangeImageTool => 'Alterar imagem';

  @override
  String get th2FileEditPageConvertLineSegmentsToBezier =>
      'Converter segmentos de linha para Bézier';

  @override
  String get th2FileEditPageConvertLineSegmentsToStraight =>
      'Converter segmentos de linha para reta';

  @override
  String get th2FileEditPageCopyElements => 'Copiar elementos';

  @override
  String get th2FileEditPageCopyScrapButton => 'Copiar croqui';

  @override
  String get th2FileEditPageCreateMapConnectionLines =>
      'Criar linhas de conexão de mapa';

  @override
  String get th2FileEditPageCutElements => 'Recortar elementos';

  @override
  String get th2FileEditPageCutScrapButton => 'Recortar croqui';

  @override
  String get th2FileEditPageDeselectAllElements =>
      'Desselecionar todos os elementos';

  @override
  String get th2FileEditPageDeselectAllEndPoints =>
      'Desselecionar todos os pontos de linha';

  @override
  String get th2FileEditPageDisableImageEditModeButton =>
      'Parar de editar imagem';

  @override
  String get th2FileEditPageDuplicateElements => 'Duplicar elementos';

  @override
  String get th2FileEditPageDuplicateScrapButton => 'Duplicar croqui';

  @override
  String get th2FileEditPageElementRotateStatusBarMessage =>
      'Modo de girar elementos';

  @override
  String get th2FileEditPageEmptySelectionStatusBarMessage =>
      'Nenhum elemento selecionado';

  @override
  String get th2FileEditPageEnableImageEditModeButton => 'Editar imagem';

  @override
  String get th2FileEditPageHelpDialogTitle => 'Ajuda do editor de desenho';

  @override
  String get th2FileEditPageHideSelectedElements =>
      'Ocultar elementos selecionados';

  @override
  String get th2FileEditPageImageGridVisibilityTooltip =>
      'Alternar visibilidade da grade';

  @override
  String get th2FileEditPageImageMoveOverlayLabel => 'Mover';

  @override
  String get th2FileEditPageImageMoveStatusBarMessage =>
      'Modo de transformar imagem';

  @override
  String get th2FileEditPageImageRotateOverlayLabel => 'Girar';

  @override
  String get th2FileEditPageImageRotateStatusBarMessage =>
      'Modo de girar imagem';

  @override
  String get th2FileEditPageImageScaleOverlayLabel => 'Redimensionar';

  @override
  String get th2FileEditPageImageScaleStatusBarMessage =>
      'Modo de redimensionar imagem';

  @override
  String get th2FileEditPageImageVisibilityTooltip =>
      'Alternar visibilidade da imagem';

  @override
  String get th2FileEditPageInteractiveSimplifyLines =>
      'Simplificar linhas interativamente';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesCanvasToleranceLabel =>
      'Tolerância na área de desenho';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesDescription =>
      'Visualize as linhas selecionadas enquanto ajusta o método e a intensidade da simplificação.';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesForceBezier =>
      'Forçar curvas Bézier';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesForceStraight =>
      'Forçar segmentos retos';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesIntensityLabel =>
      'Intensidade';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesKeepOriginal =>
      'Manter tipos originais dos segmentos';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesMethodLabel => 'Método';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesScreenToleranceLabel =>
      'Equivalente de tolerância na tela';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusAfterLabel =>
      'Depois';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusBeforeLabel =>
      'Antes';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusBezierLabel =>
      'Bézier';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusLabel =>
      'Contagem de segmentos';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusStraightLabel =>
      'Reto';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusTotalLabel => 'Total';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesTitle =>
      'Simplificar linhas interativamente';

  @override
  String get th2FileEditPageJoinLinesAtCoincidingExtremities =>
      'Juntar linhas em extremidades coincidentes';

  @override
  String get th2FileEditPageLoadImageButton => 'Carregar imagem';

  @override
  String th2FileEditPageLoadingFile(Object filename) {
    return 'Lendo arquivo $filename…';
  }

  @override
  String get th2FileEditPageMergeAreas => 'Mesclar áreas';

  @override
  String get th2FileEditPageMirrorElementsHorizontally =>
      'Espelhar elementos horizontalmente';

  @override
  String get th2FileEditPageMirrorElementsVertically =>
      'Espelhar elementos verticalmente';

  @override
  String get th2FileEditPageMirrorImageHorizontally =>
      'Espelhar imagem horizontalmente';

  @override
  String get th2FileEditPageMirrorImageVertically =>
      'Espelhar imagem verticalmente';

  @override
  String get th2FileEditPageNoRedoAvailable => 'Nenhuma ação para refazer';

  @override
  String get th2FileEditPageNoUndoAvailable => 'Nenhuma ação para desfazer';

  @override
  String get th2FileEditPageNodeEditTool => 'Editar linha';

  @override
  String get th2FileEditPageOpenOptionWindow => 'Abrir janela de opções';

  @override
  String get th2FileEditPageOptionTool => 'Opções';

  @override
  String get th2FileEditPagePanToOtherLineEnd =>
      'Mover a vista para a outra ponta da linha';

  @override
  String get th2FileEditPagePanTool => 'Mover ponto de vista';

  @override
  String get th2FileEditPagePasteElements => 'Colar elementos';

  @override
  String th2FileEditPageRedo(Object redoDescription) {
    return 'Refazer \'$redoDescription\'';
  }

  @override
  String get th2FileEditPageRemoveButton => 'Apagar';

  @override
  String get th2FileEditPageRemoveImageButton => 'Remover imagem';

  @override
  String get th2FileEditPageRemoveScrapButton => 'Apagar croqui';

  @override
  String get th2FileEditPageResetImageButton =>
      'Redefinir transformação da imagem';

  @override
  String get th2FileEditPageReverseLine => 'Inverter linha';

  @override
  String get th2FileEditPageSave => 'Salvar';

  @override
  String get th2FileEditPageSaveAs => 'Salvar como';

  @override
  String get th2FileEditPageSaveAsDialogTitle => 'Salvar arquivo .th2 como';

  @override
  String get th2FileEditPageSearchSelectAddToSelection => 'Adicionar à seleção';

  @override
  String get th2FileEditPageSearchSelectAll => 'Todos';

  @override
  String get th2FileEditPageSearchSelectAreas => 'Áreas';

  @override
  String get th2FileEditPageSearchSelectButton => 'Pesquisar e selecionar';

  @override
  String get th2FileEditPageSearchSelectByID => 'Por ID';

  @override
  String get th2FileEditPageSearchSelectByLineSegmentOption =>
      'Por opção de segmento de linha';

  @override
  String get th2FileEditPageSearchSelectByOption => 'Por opção';

  @override
  String get th2FileEditPageSearchSelectBySubtype => 'Por subtipo';

  @override
  String get th2FileEditPageSearchSelectByType => 'Por tipo';

  @override
  String get th2FileEditPageSearchSelectCancel => 'Cancelar';

  @override
  String get th2FileEditPageSearchSelectLines => 'Linhas';

  @override
  String th2FileEditPageSearchSelectMatchCount(Object count) {
    return '$count elementos correspondem';
  }

  @override
  String get th2FileEditPageSearchSelectOptionSet => 'Definido';

  @override
  String get th2FileEditPageSearchSelectOptionUndefined => 'Indefinido';

  @override
  String get th2FileEditPageSearchSelectOptionUnset => 'Não definido';

  @override
  String get th2FileEditPageSearchSelectPoints => 'Pontos';

  @override
  String get th2FileEditPageSearchSelectRemoveFromSelection =>
      'Remover da seleção';

  @override
  String get th2FileEditPageSearchSelectReset => 'Redefinir';

  @override
  String get th2FileEditPageSearchSelectSetSelection => 'Definir seleção';

  @override
  String get th2FileEditPageSearchSelectTitle => 'Pesquisar e selecionar';

  @override
  String get th2FileEditPageSelectAllElements =>
      'Selecionar todos os elementos';

  @override
  String get th2FileEditPageSelectAllEndPoints =>
      'Selecionar todos os pontos de linha';

  @override
  String get th2FileEditPageSelectTool => 'Selecionar';

  @override
  String get th2FileEditPageSelectionWindowZoomStatusBarMessage =>
      'Arraste para desenhar o retângulo de zoom';

  @override
  String get th2FileEditPageShowAllHiddenElements =>
      'Mostrar todos os elementos ocultos';

  @override
  String get th2FileEditPageSimplifyLines => 'Simplificar linhas';

  @override
  String get th2FileEditPageSimplifyLinesForcingBezier =>
      'Simplificar linhas forçando Bézier';

  @override
  String get th2FileEditPageSimplifyLinesForcingStraight =>
      'Simplificar linhas forçando reto';

  @override
  String get th2FileEditPageSmoothLineSegments =>
      'Alternar opção de suavização nos segmentos de linha';

  @override
  String get th2FileEditPageSnapButton => 'Ajustar a pontos';

  @override
  String get th2FileEditPageSplitLineAtSelectedEndPoints =>
      'Dividir nos pontos de linha selecionados';

  @override
  String get th2FileEditPageSplitLinesAtCrossings =>
      'Dividir linhas selecionadas nos cruzamentos';

  @override
  String get th2FileEditPageToggleAllGridsVisibilityHideAllTooltip =>
      'Ocultar todas as grades';

  @override
  String get th2FileEditPageToggleAllGridsVisibilityShowAllTooltip =>
      'Mostrar todas as grades';

  @override
  String get th2FileEditPageToggleAllImagesVisibilityHideAllTooltip =>
      'Ocultar todas as imagens';

  @override
  String get th2FileEditPageToggleAllImagesVisibilityShowAllTooltip =>
      'Mostrar todas as imagens';

  @override
  String get th2FileEditPageToggleAllScrapsVisibilityHideOthersTooltip =>
      'Ocultar todos exceto o ativo';

  @override
  String get th2FileEditPageToggleAllScrapsVisibilityShowAllTooltip =>
      'Mostrar todos os croquis';

  @override
  String get th2FileEditPageToggleCloseOption =>
      'Alternar opção de fechamento nas linhas selecionadas';

  @override
  String get th2FileEditPageToggleDirectionTicks =>
      'Alternar marcas de direção em linhas não selecionadas';

  @override
  String get th2FileEditPageToggleLoupe => 'Alternar lupa';

  @override
  String get th2FileEditPageToggleScrapVisibilityTooltip =>
      'Alternar visibilidade do croqui';

  @override
  String get th2FileEditPageToggleSlopeBorderOption =>
      'Alternar opção de borda nas linhas de declive selecionadas';

  @override
  String get th2FileEditPageToggleSnap => 'Alternar ajuste';

  @override
  String get th2FileEditPageToggleVisibilityOption =>
      'Alternar opção de visibilidade nos elementos selecionados';

  @override
  String th2FileEditPageUndo(Object undoDescription) {
    return 'Desfazer \'$undoDescription\'';
  }

  @override
  String get th2FileEditPageZoomIn => 'Aproximar';

  @override
  String get th2FileEditPageZoomOneToOne => 'Zoom 1:1';

  @override
  String get th2FileEditPageZoomOptions => 'Opções de zoom';

  @override
  String get th2FileEditPageZoomOut => 'Afastar';

  @override
  String get th2FileEditPageZoomOutFile => 'Zoom arquivo';

  @override
  String get th2FileEditPageZoomOutScrap => 'Zoom no croqui';

  @override
  String get th2FileEditPageZoomToSelection => 'Zoom seleção';

  @override
  String get th2FileEditPageZoomToSelectionWindow =>
      'Desenhar retângulo de zoom';

  @override
  String get th2FilePickSVGHeightLabel => 'Altura';

  @override
  String get th2FilePickSVGImportErrorTitle =>
      'Não foi possível importar a imagem SVG';

  @override
  String get th2FilePickSVGInvalidDimensionError =>
      'Informe um valor maior que zero';

  @override
  String get th2FilePickSVGMissingMetadataBody =>
      'Este arquivo SVG não tem nem viewBox nem metadados de width/height. Informe a largura e a altura da imagem para continuar a importação.';

  @override
  String get th2FilePickSVGMissingMetadataLabel => 'Metadados ausentes';

  @override
  String get th2FilePickSVGViewBoxLabel => 'viewBox';

  @override
  String get th2FilePickSVGWidthHeightLabel => 'width/height';

  @override
  String get th2FilePickSVGWidthLabel => 'Largura';

  @override
  String get th2FilePickSelectImageFile => 'Selecione um arquivo de imagem';

  @override
  String get th2FileProblemInvalidBorderReference =>
      'Borda de área não aponta para uma linha válida';

  @override
  String get th2FileProblemMissingEndarea => 'Área sem endarea';

  @override
  String get th2FileProblemMissingEndline => 'Linha sem endline';

  @override
  String get th2FileProblemMissingEndscrap => 'Croqui sem endscrap';

  @override
  String get th2FileProblemParseError =>
      'Conteúdo TH2 não reconhecido ou inválido';

  @override
  String get th2FileProblemPlaOutsideScrap =>
      'Ponto, linha ou área fora de um croqui';

  @override
  String get th2FileProblemRepeatedID => 'Este ID já é usado no arquivo';

  @override
  String get th2FileProblemScrapInsideScrap => 'Croqui dentro de outro croqui';

  @override
  String get th2FileProblemStrayEndscrap => 'endscrap sem um croqui aberto';

  @override
  String get th2FilePropertiesPageClose => 'Fechar';

  @override
  String get th2FilePropertiesPageEncodingDescription =>
      'A codificação de caracteres usada ao salvar o arquivo. Alterar isso não recodifica o conteúdo existente; afeta apenas como o arquivo é escrito.';

  @override
  String get th2FilePropertiesPageEncodingLabel => 'Codificação';

  @override
  String get th2FilePropertiesPageTitle => 'Propriedades do arquivo';

  @override
  String get th2FileTabsPageCloseTabTooltip => 'Fechar arquivo';

  @override
  String get th2FileTabsPagePropertiesTabTooltip => 'Propriedades do arquivo';

  @override
  String get th2FileWarningCommentStart =>
      'O Therion lê o comentário desta linha de outro modo: ele só começa um comentário num # que inicia uma palavra, fora de aspas e colchetes.';

  @override
  String get th2FileWarningEndscrapID =>
      'O Therion não aceita o ID deste endscrap: ele deve ser o ID do seu croqui, só com letras sem acentos, dígitos, _, / e -. Você também pode omiti-lo.';

  @override
  String get th2FileWarningNameCase =>
      'O Therion só conhece comandos e nomes de opções em minúsculas, então não conhece um desta linha, que o Mapiah lê de qualquer forma.';

  @override
  String get th2FileWarningNonAsciiSpace =>
      'O Therion não conta um espaço não separável, ou outro espaço não ASCII, como espaço em branco: ele o lê como parte de uma palavra, então lê as palavras desta linha de outro modo.';

  @override
  String get th2FileWarningQuoteInName =>
      'O Therion não aceita aspas duplas no nome de uma base ou na referência a um croqui.';

  @override
  String get th2FileWarningValueCase =>
      'O Therion só conhece em minúsculas os valores de opções como -align, -clip ou smooth, então rejeita um desta linha, que o Mapiah lê de qualquer forma.';

  @override
  String th2MoveRejectedAreaBorderNotLine(String area) {
    return '$area tem uma referência de borda que não é uma linha';
  }

  @override
  String th2MoveRejectedAreaBorderShared(String line, String area) {
    return 'A borda $line também pertence a $area; mova juntas todas as áreas que usam essa borda';
  }

  @override
  String th2MoveRejectedAreaBorderWrongScrap(String line) {
    return 'A borda $line está em outro croqui';
  }

  @override
  String get th2MoveRejectedCrossFile =>
      'Elementos só podem ser movidos dentro do próprio arquivo';

  @override
  String get th2MoveRejectedDrawablePlacement =>
      'Pontos, linhas e áreas devem ficar dentro de um croqui';

  @override
  String get th2MoveRejectedGeneric => 'Não pode ser colocado aqui';

  @override
  String th2MoveRejectedLineBorderShared(String line, String area) {
    return '$line é borda de $area; mova juntas todas as áreas que usam essa borda';
  }

  @override
  String get th2MoveRejectedMixedScrapsAndDrawables =>
      'Croquis não podem ser movidos junto com pontos, linhas ou áreas';

  @override
  String get th2MoveRejectedScrapPlacement =>
      'Croquis só podem ser colocados entre croquis';

  @override
  String th2SaveAsTargetOpenEmptiedMessage(String filename) {
    return '$filename está aberto em outra aba, por isso não foi sobrescrito, mas a janela de arquivos o esvaziou e o Mapiah não conseguiu restaurá-lo.';
  }

  @override
  String th2SaveAsTargetOpenMessage(String filename) {
    return '$filename está aberto em outra aba, por isso não foi sobrescrito.';
  }

  @override
  String get th2TextCantApplyBanner =>
      'O texto tem problemas e não pode ser aplicado. Corrija as linhas marcadas ou descarte as alterações do texto.';

  @override
  String get th2TextDiagnosticAddedEnding =>
      'Uma quebra de linha será adicionada ao final desta linha';

  @override
  String th2TextDiagnosticAddedLine(String text) {
    return 'Texto será adicionado perto desta linha:\n$text';
  }

  @override
  String get th2TextDiagnosticGenericRewrite =>
      'Este texto será escrito de outra forma';

  @override
  String th2TextDiagnosticMovedSetting(int line) {
    return 'Esta configuração será movida para a linha $line';
  }

  @override
  String get th2TextDiagnosticRemovedBorderOfShortLine =>
      'Esta borda de área se refere a uma linha removida e será removida';

  @override
  String get th2TextDiagnosticRemovedDuplicateLinePoint =>
      'Este ponto de linha duplicado será removido';

  @override
  String get th2TextDiagnosticRemovedEmptyArea =>
      'Esta área não tem borda e será removida';

  @override
  String get th2TextDiagnosticRemovedShortLine =>
      'Esta linha tem menos de dois pontos e será removida';

  @override
  String get th2TextDiagnosticRewrittenLine => 'Esta linha será reescrita';

  @override
  String th2TextDiagnosticUnencodableCharacter(String encoding) {
    return 'Caractere não representável na codificação $encoding';
  }

  @override
  String get th2TextDiagnosticUnreadableText => 'Não foi possível ler o texto';

  @override
  String get th2TextDiagnosticUnsupportedLineEnding =>
      'Fim de linha não suportado: retorno de carro sem avanço de linha';

  @override
  String get th2TextDiagnosticValidationFailed =>
      'Não foi possível verificar o texto';

  @override
  String get th2TextDiscardChangesButton => 'Descartar alterações do texto';

  @override
  String get th2TextEditorDiscardTooltip => 'Descartar alterações do texto';

  @override
  String get th2TextEditorReopenFailedMessage =>
      'Não foi possível reabrir o editor de texto, então o Mapiah voltou à área de desenho. Nada foi perdido; pressione F2 para editar o texto novamente.';

  @override
  String get th2TextKeepEditingButton => 'Continuar editando';

  @override
  String get th2TextLeaveBrokenFileTooltip => 'Sair do modo texto';

  @override
  String get th2TextShownByHistoryMessage =>
      'Este passo do texto tem erros, por isso o Mapiah mostra o texto em vez do desenho. Continue desfazendo ou refazendo: o desenho volta assim que o texto não tiver erros.';

  @override
  String get th2TextUnsupportedLineEndingMessage =>
      'Este arquivo contém um retorno de carro sem avanço de linha, que o editor de texto não suporta.';

  @override
  String get thAreaBedrock => 'Rocha matriz';

  @override
  String get thAreaBlocks => 'Blocos';

  @override
  String get thAreaClay => 'Argila';

  @override
  String get thAreaDebris => 'Escombros';

  @override
  String get thAreaFlowstone => 'Travertino';

  @override
  String get thAreaIce => 'Gelo';

  @override
  String get thAreaMoonmilk => 'Leite de lua';

  @override
  String get thAreaMudcrack => 'Lama rachada';

  @override
  String get thAreaPebbles => 'Seixos';

  @override
  String get thAreaPillar => 'Coluna';

  @override
  String get thAreaPillarWithCurtains => 'Coluna com cortinas';

  @override
  String get thAreaPillars => 'Colunas';

  @override
  String get thAreaPillarsWithCurtains => 'Colunas com cortinas';

  @override
  String get thAreaSand => 'Areia';

  @override
  String get thAreaSnow => 'Neve';

  @override
  String get thAreaStalactite => 'Estalactite';

  @override
  String get thAreaStalactiteStalagmite => 'Estalactite e estalagmite';

  @override
  String get thAreaStalagmite => 'Estalagmite';

  @override
  String get thAreaSump => 'Sifão';

  @override
  String get thAreaU => 'Usuário';

  @override
  String get thAreaUnknown => 'Desconhecido';

  @override
  String get thAreaWater => 'Água';

  @override
  String get thCommandOptionAdjust => 'Ajustar';

  @override
  String get thCommandOptionAlign => 'Alinhar';

  @override
  String get thCommandOptionAltitude => 'Altitude';

  @override
  String get thCommandOptionAltitudeFix => 'Ref. 0 (fix)';

  @override
  String get thCommandOptionAltitudeValue => 'Altitude';

  @override
  String get thCommandOptionAnchors => 'Âncoras';

  @override
  String get thCommandOptionAttr => 'Atributo do usuário';

  @override
  String get thCommandOptionAuthor => 'Autor';

  @override
  String get thCommandOptionBorder => 'Borda';

  @override
  String get thCommandOptionCS => 'Sistema de coordenadas';

  @override
  String get thCommandOptionClip => 'Recortar';

  @override
  String get thCommandOptionClose => 'Fechar';

  @override
  String get thCommandOptionContext => 'Contexto';

  @override
  String get thCommandOptionCopyright => 'Direitos autorais';

  @override
  String get thCommandOptionDateValue => 'Data';

  @override
  String get thCommandOptionDimensionsValue => 'Dimensões';

  @override
  String get thCommandOptionDist => 'Distância';

  @override
  String get thCommandOptionExplored => 'Explorado';

  @override
  String get thCommandOptionExtend => 'Estender';

  @override
  String get thCommandOptionFlip => 'Virar';

  @override
  String get thCommandOptionFrom => 'De';

  @override
  String get thCommandOptionHead => 'Cabeça';

  @override
  String get thCommandOptionId => 'ID';

  @override
  String get thCommandOptionLSize => 'Tamanho';

  @override
  String get thCommandOptionLengthUnit => 'Unidade';

  @override
  String get thCommandOptionLineDirection => 'Direção';

  @override
  String get thCommandOptionLineGradient => 'Gradiente';

  @override
  String get thCommandOptionLineHeight => 'Altura';

  @override
  String get thCommandOptionLinePointDirection => 'Direção';

  @override
  String get thCommandOptionLinePointGradient => 'Gradiente';

  @override
  String get thCommandOptionMark => 'Marca';

  @override
  String get thCommandOptionName => 'Base';

  @override
  String get thCommandOptionOrientation => 'Orientação';

  @override
  String get thCommandOptionOutline => 'Contorno';

  @override
  String get thCommandOptionPLScale => 'Escala';

  @override
  String get thCommandOptionPassageHeightValue => 'Altura da passagem';

  @override
  String get thCommandOptionPlace => 'Lugar';

  @override
  String get thCommandOptionPointHeightValue => 'Altura do ponto';

  @override
  String get thCommandOptionProjection => 'Projeção';

  @override
  String get thCommandOptionRebelays => 'Rebelays';

  @override
  String get thCommandOptionReverse => 'Inverter';

  @override
  String get thCommandOptionScrap => 'Croqui';

  @override
  String get thCommandOptionScrapScale => 'Escala';

  @override
  String get thCommandOptionSketch => 'Esboço';

  @override
  String get thCommandOptionSmooth => 'Suavizar';

  @override
  String get thCommandOptionStationNames => 'Nomes das bases';

  @override
  String get thCommandOptionStations => 'Bases';

  @override
  String get thCommandOptionSubtype => 'Subtipo';

  @override
  String get thCommandOptionText => 'Texto';

  @override
  String get thCommandOptionTitle => 'Título';

  @override
  String get thCommandOptionUnrecognized => 'Opção de comando não reconhecida';

  @override
  String get thCommandOptionVisibility => 'Visibilidade';

  @override
  String get thCommandOptionWalls => 'Paredes';

  @override
  String get thElementArea => 'Área';

  @override
  String get thElementAreaBorderTHID => 'ID de borda de área';

  @override
  String get thElementBezierCurveLineSegment => 'Segmento de linha Bézier';

  @override
  String get thElementComment => 'Comentário';

  @override
  String get thElementEmptyLine => 'Linha vazia';

  @override
  String get thElementEncoding => 'Codificação';

  @override
  String get thElementEndArea => 'Fim de área';

  @override
  String get thElementEndComment => 'Fim de comentário';

  @override
  String get thElementEndLine => 'Fim de linha';

  @override
  String get thElementEndScrap => 'Fim de croqui';

  @override
  String get thElementJoin => 'Join';

  @override
  String get thElementLine => 'Linha';

  @override
  String get thElementLineSegment => 'Segmento de linha';

  @override
  String get thElementMultilineComment => 'Comentário multilinha';

  @override
  String get thElementMultilineCommentContent =>
      'Conteúdo de comentário multilinha';

  @override
  String get thElementPoint => 'Ponto';

  @override
  String get thElementScrap => 'Croqui';

  @override
  String get thElementStraightLineSegment => 'Segmento de linha reta';

  @override
  String get thElementUnrecognized => 'Elemento não reconhecido';

  @override
  String get thElementXTherionConfig => 'Configuração XTherion';

  @override
  String get thLineAbyssEntrance => 'Entrada do abismo';

  @override
  String get thLineArrow => 'Seta';

  @override
  String get thLineBorder => 'Borda';

  @override
  String get thLineCeilingMeander => 'Meandro do teto';

  @override
  String get thLineCeilingStep => 'Degrau do teto';

  @override
  String get thLineChimney => 'Chaminé';

  @override
  String get thLineContour => 'Contorno';

  @override
  String get thLineDripline => 'Linha de gotejamento';

  @override
  String get thLineFault => 'Falha';

  @override
  String get thLineFixedLadder => 'Escada fixa';

  @override
  String get thLineFloorMeander => 'Meandro do piso';

  @override
  String get thLineFloorStep => 'Degrau do piso';

  @override
  String get thLineFlowstone => 'Travertino';

  @override
  String get thLineGradient => 'Gradiente';

  @override
  String get thLineHandrail => 'Corrimão';

  @override
  String get thLineJoint => 'Junta';

  @override
  String get thLineLabel => 'Rótulo';

  @override
  String get thLineLowCeiling => 'Teto baixo';

  @override
  String get thLineMapConnection => 'Conexão de mapa';

  @override
  String get thLineMoonmilk => 'Leite de lua';

  @override
  String get thLineOverhang => 'Saliente';

  @override
  String get thLinePit => 'Poço';

  @override
  String get thLinePitChimney => 'Chaminé do poço';

  @override
  String get thLinePitch => 'Lance';

  @override
  String get thLineRimstoneDam => 'Dique de travertino';

  @override
  String get thLineRimstonePool => 'Piscina de travertino';

  @override
  String get thLineRockBorder => 'Borda de rocha';

  @override
  String get thLineRockEdge => 'Quina de rocha';

  @override
  String get thLineRope => 'Corda';

  @override
  String get thLineRopeLadder => 'Escada de corda';

  @override
  String get thLineSection => 'Corte';

  @override
  String get thLineSlope => 'Declive';

  @override
  String get thLineSteps => 'Degraus';

  @override
  String get thLineSurvey => 'Topografia';

  @override
  String get thLineU => 'Usuário';

  @override
  String get thLineUnknown => 'Desconhecido';

  @override
  String get thLineViaFerrata => 'Via ferrata';

  @override
  String get thLineWalkWay => 'Passarela';

  @override
  String get thLineWall => 'Parede';

  @override
  String get thLineWaterFlow => 'Fluxo de água';

  @override
  String get thMultipleChoiceAdjustHorizontal => 'Horizontal';

  @override
  String get thMultipleChoiceAdjustVertical => 'Vertical';

  @override
  String get thMultipleChoiceAlignBottom => 'Inferior';

  @override
  String get thMultipleChoiceAlignBottomLeft => 'Inferior esquerdo';

  @override
  String get thMultipleChoiceAlignBottomRight => 'Inferior direito';

  @override
  String get thMultipleChoiceAlignCenter => 'Centro';

  @override
  String get thMultipleChoiceAlignLeft => 'Esquerda';

  @override
  String get thMultipleChoiceAlignRight => 'Direita';

  @override
  String get thMultipleChoiceAlignTop => 'Superior';

  @override
  String get thMultipleChoiceAlignTopLeft => 'Superior esquerdo';

  @override
  String get thMultipleChoiceAlignTopRight => 'Superior direito';

  @override
  String get thMultipleChoiceArrowPositionBegin => 'Início';

  @override
  String get thMultipleChoiceArrowPositionBoth => 'Ambos';

  @override
  String get thMultipleChoiceArrowPositionEnd => 'Fim';

  @override
  String get thMultipleChoiceFlipNone => 'Nenhum';

  @override
  String get thMultipleChoiceLinePointGradientPoint => 'Ponto';

  @override
  String get thMultipleChoiceOnOffAutoAuto => 'Automático';

  @override
  String get thMultipleChoiceOnOffOff => 'Desligado';

  @override
  String get thMultipleChoiceOnOffOn => 'Ligado';

  @override
  String get thMultipleChoiceOutlineIn => 'Dentro';

  @override
  String get thMultipleChoiceOutlineOut => 'Fora';

  @override
  String get thMultipleChoicePlaceDefault => 'Padrão';

  @override
  String get thPointAirDraught => 'Corrente de ar';

  @override
  String get thPointAltar => 'Altar';

  @override
  String get thPointAltitude => 'Altitude';

  @override
  String get thPointAnastomosis => 'Anastomose';

  @override
  String get thPointAnchor => 'Âncora';

  @override
  String get thPointAragonite => 'Aragonita';

  @override
  String get thPointArcheoExcavation => 'Escavação arqueológica';

  @override
  String get thPointArcheoMaterial => 'Material arqueológico';

  @override
  String get thPointAudio => 'Áudio';

  @override
  String get thPointBat => 'Morcego';

  @override
  String get thPointBedrock => 'Rocha matriz';

  @override
  String get thPointBlocks => 'Blocos';

  @override
  String get thPointBones => 'Ossos';

  @override
  String get thPointBorehole => 'Furo de sondagem';

  @override
  String get thPointBreakdownChoke => 'Bloqueio de desmoronamento';

  @override
  String get thPointBridge => 'Ponte';

  @override
  String get thPointCamp => 'Acampamento';

  @override
  String get thPointCavePearl => 'Pérola';

  @override
  String get thPointClay => 'Argila';

  @override
  String get thPointClayChoke => 'Bloqueio de argila';

  @override
  String get thPointClayTree => 'Árvore de argila';

  @override
  String get thPointContinuation => 'Continuação';

  @override
  String get thPointCrystal => 'Cristal';

  @override
  String get thPointCurtain => 'Cortina';

  @override
  String get thPointCurtains => 'Cortinas';

  @override
  String get thPointDanger => 'Perigo';

  @override
  String get thPointDate => 'Data';

  @override
  String get thPointDebris => 'Escombros';

  @override
  String get thPointDig => 'Escavação';

  @override
  String get thPointDimensions => 'Dimensões';

  @override
  String get thPointDiscPillar => 'Pilar de disco';

  @override
  String get thPointDiscPillars => 'Pilares de disco';

  @override
  String get thPointDiscStalactite => 'Estalactite de disco';

  @override
  String get thPointDiscStalactites => 'Estalactites de disco';

  @override
  String get thPointDiscStalagmite => 'Estalagmite de disco';

  @override
  String get thPointDiscStalagmites => 'Estalagmites de disco';

  @override
  String get thPointDisk => 'Disco';

  @override
  String get thPointElectricLight => 'Luz elétrica';

  @override
  String get thPointEntrance => 'Entrada';

  @override
  String get thPointExVoto => 'Ex-voto';

  @override
  String get thPointExtra => 'Extra';

  @override
  String get thPointFixedLadder => 'Escada fixa';

  @override
  String get thPointFlowstone => 'Travertino';

  @override
  String get thPointFlowstoneChoke => 'Bloqueio de travertino';

  @override
  String get thPointFlute => 'Flauta';

  @override
  String get thPointGate => 'Portão';

  @override
  String get thPointGradient => 'Gradiente';

  @override
  String get thPointGuano => 'Guano';

  @override
  String get thPointGypsum => 'Gesso';

  @override
  String get thPointGypsumFlower => 'Flor de gesso';

  @override
  String get thPointHandrail => 'Corrimão';

  @override
  String get thPointHeight => 'Altura';

  @override
  String get thPointHelictite => 'Helictite';

  @override
  String get thPointHelictites => 'Helictites';

  @override
  String get thPointHumanBones => 'Ossos humanos';

  @override
  String get thPointIce => 'Gelo';

  @override
  String get thPointIcePillar => 'Pilar de gelo';

  @override
  String get thPointIceStalactite => 'Estalactite de gelo';

  @override
  String get thPointIceStalagmite => 'Estalagmite de gelo';

  @override
  String get thPointKarren => 'Karren';

  @override
  String get thPointLabel => 'Rótulo';

  @override
  String get thPointLowEnd => 'Extremidade baixa';

  @override
  String get thPointMapConnection => 'Conexão de mapa';

  @override
  String get thPointMasonry => 'Alvenaria';

  @override
  String get thPointMoonmilk => 'Leite de lua';

  @override
  String get thPointMud => 'Lama';

  @override
  String get thPointMudcrack => 'Rachadura de lama';

  @override
  String get thPointNameplate => 'Placa de nome';

  @override
  String get thPointNarrowEnd => 'Extremidade estreita';

  @override
  String get thPointNoEquipment => 'Sem equipamento';

  @override
  String get thPointNoWheelchair => 'Sem cadeira de rodas';

  @override
  String get thPointPaleoMaterial => 'Material paleontológico';

  @override
  String get thPointPassageHeight => 'Altura da passagem';

  @override
  String get thPointPebbles => 'Seixos';

  @override
  String get thPointPendant => 'Pendente';

  @override
  String get thPointPhoto => 'Foto';

  @override
  String get thPointPillar => 'Pilar';

  @override
  String get thPointPillarWithCurtains => 'Pilar com cortinas';

  @override
  String get thPointPillars => 'Pilares';

  @override
  String get thPointPillarsWithCurtains => 'Pilares com cortinas';

  @override
  String get thPointPopcorn => 'Coraloide';

  @override
  String get thPointRaft => 'Jangada';

  @override
  String get thPointRaftCone => 'Cone de jangada';

  @override
  String get thPointRemark => 'Observação';

  @override
  String get thPointRimstoneDam => 'Dique de travertino';

  @override
  String get thPointRimstonePool => 'Piscina de travertino';

  @override
  String get thPointRoot => 'Raiz';

  @override
  String get thPointRope => 'Corda';

  @override
  String get thPointRopeLadder => 'Escada de corda';

  @override
  String get thPointSand => 'Areia';

  @override
  String get thPointScallop => 'Escalope';

  @override
  String get thPointSection => 'Corte';

  @override
  String get thPointSeedGermination => 'Germinação de sementes';

  @override
  String get thPointSink => 'Sifão';

  @override
  String get thPointSnow => 'Neve';

  @override
  String get thPointSodaStraw => 'Canudo';

  @override
  String get thPointSpring => 'Fonte';

  @override
  String get thPointStalactite => 'Estalactite';

  @override
  String get thPointStalactiteStalagmite => 'Estalactite e estalagmite';

  @override
  String get thPointStalactites => 'Estalactites';

  @override
  String get thPointStalactitesStalagmites => 'Estalactites e estalagmites';

  @override
  String get thPointStalagmite => 'Estalagmite';

  @override
  String get thPointStalagmites => 'Estalagmites';

  @override
  String get thPointStation => 'Base';

  @override
  String get thPointStationName => 'Nome da base';

  @override
  String get thPointSteps => 'Degraus';

  @override
  String get thPointTraverse => 'Travessia';

  @override
  String get thPointTreeTrunk => 'Tronco de árvore';

  @override
  String get thPointU => 'Usuário';

  @override
  String get thPointUnknown => 'Desconhecido';

  @override
  String get thPointVegetableDebris => 'Detritos vegetais';

  @override
  String get thPointViaFerrata => 'Via ferrata';

  @override
  String get thPointVolcano => 'Vulcão';

  @override
  String get thPointWalkway => 'Passarela';

  @override
  String get thPointWallCalcite => 'Calcita';

  @override
  String get thPointWater => 'Água';

  @override
  String get thPointWaterDrip => 'Gotejamento de água';

  @override
  String get thPointWaterFlow => 'Fluxo de água';

  @override
  String get thPointWheelchair => 'Cadeira de rodas';

  @override
  String thProjectOpenFailed(Object error) {
    return 'Falha ao abrir o projeto: $error';
  }

  @override
  String thProjectParseCommandCase(String command, String lowercase) {
    return 'O Therion só conhece os comandos em minúsculas, então não conhece \"$command\" e para com um erro nesta linha. O Mapiah o lê como \"$lowercase\".';
  }

  @override
  String thProjectParseCycleDetected(String fileName) {
    return 'Ciclo detectado: \"$fileName\" já está carregado.';
  }

  @override
  String thProjectParseExtraArguments(String command, String argument) {
    return '\"$argument\" é um argumento a mais para \"$command\", então o Therion para com um erro nesta linha, lendo-o como uma opção desconhecida.';
  }

  @override
  String thProjectParseFileNotFound(String path) {
    return 'Arquivo não encontrado: $path';
  }

  @override
  String thProjectParseImportFileNotFound(String path) {
    return 'Arquivo de importação não encontrado: $path';
  }

  @override
  String thProjectParseInvalidEncoding(String encoding) {
    return 'O arquivo não é um texto $encoding válido. Seus bytes inválidos aparecem como caracteres substitutos e são salvos sem alteração. Adicione uma linha \"encoding\" com a codificação real do arquivo.';
  }

  @override
  String thProjectParseMissingArguments(String command, String count) {
    return '\"$command\" não tem os argumentos que o Therion exige (pelo menos $count), então o Therion para com um erro nesta linha.';
  }

  @override
  String thProjectParsePathEndsInNonAscii(String path) {
    return 'O caminho \"$path\" termina a linha com um caractere não ASCII. O Therion o descarta no Linux x86-64, no Windows e no macOS, mas o mantém no Linux ARM, então o caminho indica um arquivo diferente conforme onde o Therion roda. Coloque o caminho entre aspas, ou um comentário depois dele.';
  }

  @override
  String thProjectParseSyntaxError(String line, String detail) {
    return 'Erro de sintaxe na linha $line: $detail';
  }

  @override
  String thProjectParseWrongArgumentCount(String command) {
    return '\"$command\" não é seguido do único nome de arquivo que o Therion espera, então o Therion para com um erro nesta linha.';
  }

  @override
  String thProjectReloadFailed(Object error) {
    return 'Falha ao recarregar o projeto: $error';
  }

  @override
  String thProjectSaveAsFailed(Object path, Object destination, Object error) {
    return 'Falha ao salvar $path como $destination: $error';
  }

  @override
  String thProjectSaveFailed(Object path, Object error) {
    return 'Falha ao salvar $path: $error';
  }

  @override
  String get thProjectTreeDirtyDotTooltip => 'Alterações não salvas';

  @override
  String thProjectTreeErrorDotLine(int lineNumber, String detail) {
    return 'Linha $lineNumber: $detail';
  }

  @override
  String thProjectTreeErrorDotMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…e mais $count',
      one: '…e mais 1',
    );
    return '$_temp0';
  }

  @override
  String thProjectTreeErrorDotTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemas',
      one: '1 problema',
    );
    return '$_temp0';
  }

  @override
  String get thProjectTreeMissingFileCreateHint =>
      'Para criá-lo, clique com o botão direito na sua linha na árvore do projeto e escolha \"Criar arquivo\".';

  @override
  String thProjectTreeMissingFileMessage(
    String path,
    String includingFile,
    int line,
  ) {
    return '$path não existe. Ele é mencionado na linha $line do arquivo $includingFile.';
  }

  @override
  String thProjectTreeMissingRootMessage(String path) {
    return '$path não existe.';
  }

  @override
  String get thProjection => 'Projeção';

  @override
  String get thSubtypeEmpty => 'Subtipo vazio';

  @override
  String get thSubtypeLabel => 'Subtipo';

  @override
  String get thSubtypeLineBorderInvisible => 'Invisível';

  @override
  String get thSubtypeLineBorderPresumed => 'Presumida';

  @override
  String get thSubtypeLineBorderTemporary => 'Temporária';

  @override
  String get thSubtypeLineBorderVisible => 'Visível';

  @override
  String get thSubtypeLineSurveyCave => 'Caverna';

  @override
  String get thSubtypeLineSurveySurface => 'Superfície';

  @override
  String get thSubtypeLineWallBedrock => 'Rocha matriz';

  @override
  String get thSubtypeLineWallBlocks => 'Blocos';

  @override
  String get thSubtypeLineWallClay => 'Argila';

  @override
  String get thSubtypeLineWallDebris => 'Escombros';

  @override
  String get thSubtypeLineWallFlowstone => 'Escorrimento';

  @override
  String get thSubtypeLineWallIce => 'Gelo';

  @override
  String get thSubtypeLineWallInvisible => 'Invisível';

  @override
  String get thSubtypeLineWallMoonmilk => 'Leite de lua';

  @override
  String get thSubtypeLineWallOverlying => 'Galeria superior';

  @override
  String get thSubtypeLineWallPebbles => 'Seixos';

  @override
  String get thSubtypeLineWallPit => 'Poço';

  @override
  String get thSubtypeLineWallPresumed => 'Presumida';

  @override
  String get thSubtypeLineWallSand => 'Areia';

  @override
  String get thSubtypeLineWallUnderlying => 'Galeria inferior';

  @override
  String get thSubtypeLineWallUnsurveyed => 'Não topografada';

  @override
  String get thSubtypeLineWaterFlowConjectural => 'Conjectural';

  @override
  String get thSubtypeLineWaterFlowIntermittent => 'Intermitente';

  @override
  String get thSubtypeLineWaterFlowPermanent => 'Permanente';

  @override
  String get thSubtypePointAirDraughtSummer => 'Verão';

  @override
  String get thSubtypePointAirDraughtUndefined => 'Indefinido';

  @override
  String get thSubtypePointAirDraughtWinter => 'Inverno';

  @override
  String get thSubtypePointStationFixed => 'Fixa';

  @override
  String get thSubtypePointStationNatural => 'Natural';

  @override
  String get thSubtypePointStationPainted => 'Pintada';

  @override
  String get thSubtypePointStationTemporary => 'Temporária';

  @override
  String get thSubtypePointWaterFlowIntermittent => 'Intermitente';

  @override
  String get thSubtypePointWaterFlowPaleo => 'Paleofluxo';

  @override
  String get thSubtypePointWaterFlowPermanent => 'Permanente';

  @override
  String get unsavedChangesDialogDontSave => 'Não salvar';

  @override
  String get unsavedChangesDialogMessage =>
      'Suas alterações serão perdidas se você não salvá-las.';

  @override
  String get unsavedChangesDialogSaveAll => 'Salvar todos';

  @override
  String unsavedChangesDialogTitle(Object fileName) {
    return 'Salvar as alterações em \"$fileName\"?';
  }

  @override
  String unsavedChangesSaveFailedMessage(Object fileName) {
    return 'Não foi possível salvar \"$fileName\". As alterações foram mantidas, e nada foi fechado nem recarregado.';
  }

  @override
  String updateAvailableBody(
    Object currentVersion,
    Object latestVersion,
    Object tagName,
    Object releaseUrl,
  ) {
    return 'Uma versão mais recente está disponível.\n\nAtual: $currentVersion\nMais recente: $latestVersion ($tagName)\n\nDownload: $releaseUrl';
  }

  @override
  String updateAvailableInstalledVersionAge(int commitCount, int dayCount) {
    String _temp0 = intl.Intl.pluralLogic(
      commitCount,
      locale: localeName,
      other: '$commitCount commits',
      one: '1 commit',
    );
    String _temp1 = intl.Intl.pluralLogic(
      dayCount,
      locale: localeName,
      other: '$dayCount dias',
      one: '1 dia',
    );
    return 'A versão instalada está $_temp0 e $_temp1 atrás da versão estável mais recente.';
  }

  @override
  String get updateAvailableTitle => 'Atualização disponível';

  @override
  String updateAvailableTitleWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versões do Mapiah mais recentes disponíveis',
      one: '1 versão do Mapiah mais recente disponível',
    );
    return '$_temp0';
  }

  @override
  String updateCheckFailedHttpStatusBody(Object statusCode) {
    return 'O servidor de atualizações retornou HTTP $statusCode.';
  }

  @override
  String get updateCheckFailedNoAnswerBody =>
      'Não foi possível verificar atualizações porque o servidor não respondeu. Verifique sua conexão com a internet.';

  @override
  String get updateCheckFailedParsingBody =>
      'Não foi possível ler a versão mais recente no servidor de atualizações.';

  @override
  String updateCheckFailedParsingWithTagBody(Object tagName) {
    return 'Não foi possível interpretar a tag da versão mais recente: $tagName';
  }

  @override
  String get updateCheckFailedTitle => 'Falha ao verificar atualização';
}
