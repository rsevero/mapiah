// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String aboutMapiahDialogBuildMode(Object buildMode) {
    return 'Mode de compilation : $buildMode';
  }

  @override
  String get aboutMapiahDialogChangelog => 'Journal des modifications';

  @override
  String aboutMapiahDialogCompiledWith(
    Object flutterVersion,
    Object dartVersion,
  ) {
    return 'Compilé avec Flutter $flutterVersion et Dart $dartVersion';
  }

  @override
  String get aboutMapiahDialogDevelopmentBuild => 'Version de développement';

  @override
  String aboutMapiahDialogDevelopmentBuildBranch(Object branch) {
    return 'Branche $branch';
  }

  @override
  String aboutMapiahDialogDevelopmentBuildCommit(
    Object commitId,
    Object commitDateTime,
  ) {
    return 'Commit $commitId du $commitDateTime';
  }

  @override
  String aboutMapiahDialogDevelopmentBuildLatestRelease(Object release) {
    return 'Basée sur la version $release';
  }

  @override
  String get aboutMapiahDialogDevelopmentBuildUncommittedChanges =>
      'Avec des modifications non commitées';

  @override
  String get aboutMapiahDialogLicense => 'Licence';

  @override
  String aboutMapiahDialogMapiahVersion(Object version) {
    return 'Version $version';
  }

  @override
  String get aboutMapiahDialogMultipleWindows => 'plusieurs fenêtres';

  @override
  String get aboutMapiahDialogPackageWindowsInstaller =>
      'programme d\'installation';

  @override
  String aboutMapiahDialogPlatform(Object platform) {
    return 'Plateforme : $platform';
  }

  @override
  String aboutMapiahDialogRelease(Object releaseName, Object releaseUrl) {
    return 'La version $releaseName ($releaseUrl)';
  }

  @override
  String aboutMapiahDialogReleaseNoUrl(Object releaseName) {
    return 'La version $releaseName';
  }

  @override
  String get aboutMapiahDialogReleaseUrlLabel => 'Page de la version';

  @override
  String get aboutMapiahDialogSingleWindow => 'une seule fenêtre';

  @override
  String get aboutMapiahDialogWindowTitle => 'À propos de Mapiah';

  @override
  String get appTitle => 'Mapiah';

  @override
  String get appTitleMultiWindow => 'Mapiah Multiwindow (expérimental)';

  @override
  String get appTitleMultiWindowMain =>
      'Fenêtre principale — Mapiah Multiwindow (expérimental)';

  @override
  String appTitleMultiWindowMainWithFile(String fileName) {
    return '$fileName — Fenêtre principale — Mapiah Multiwindow (expérimental)';
  }

  @override
  String appTitleMultiWindowWithFile(String fileName) {
    return '$fileName — Mapiah Multiwindow (expérimental)';
  }

  @override
  String appTitleWithFile(String fileName) {
    return '$fileName - Mapiah';
  }

  @override
  String autosaveRecoveryBackupTime(Object time) {
    return 'Sauvegarde de $time';
  }

  @override
  String autosaveRecoveryCommandLineProjectSkipped(Object path) {
    return 'Le projet donné en ligne de commande n\'a pas été ouvert, pour ne pas perdre le travail récupéré : $path';
  }

  @override
  String autosaveRecoveryCopiesWritten(Object files) {
    return 'Ces fichiers n\'ont pas pu être rouverts dans leur projet. Ils ont été enregistrés comme copies récupérées :\n$files';
  }

  @override
  String get autosaveRecoveryDialogMessage =>
      'Mapiah ne s\'est pas fermé normalement. Ces fichiers avaient des modifications non enregistrées. « Récupérer » les rouvre tous avec leurs modifications non enregistrées, les fichiers .th2 en mode texte, pour que vous puissiez les vérifier avant de les enregistrer.';

  @override
  String get autosaveRecoveryDialogTitle =>
      'Récupérer le travail non enregistré';

  @override
  String get autosaveRecoveryDiscard => 'Abandonner';

  @override
  String get autosaveRecoveryDiscardConfirmMessage =>
      'Les sauvegardes de ces fichiers seront supprimées. Cette action est définitive.';

  @override
  String get autosaveRecoveryDiscardConfirmTitle =>
      'Abandonner le travail non enregistré ?';

  @override
  String autosaveRecoveryFailed(Object files) {
    return 'Ces fichiers n\'ont pas pu être récupérés. Leurs sauvegardes sont conservées et vous seront proposées au prochain démarrage de Mapiah :\n$files';
  }

  @override
  String get autosaveRecoveryNewFile => 'Nouveau fichier';

  @override
  String get autosaveRecoveryOriginalChanged =>
      'Le fichier a changé sur le disque après cette sauvegarde';

  @override
  String get autosaveRecoveryOriginalMissing => 'Le fichier n\'existe plus';

  @override
  String get autosaveRecoveryOtherProjects =>
      'Les sauvegardes des autres projets sont conservées et vous seront proposées au prochain démarrage de Mapiah.';

  @override
  String get autosaveRecoveryOutsideProject => 'Fichiers hors projet';

  @override
  String autosaveRecoveryProject(Object name) {
    return 'Projet $name';
  }

  @override
  String get autosaveRecoveryProjectMissing =>
      'Le fichier principal du projet n\'existe plus. Ses fichiers texte seront enregistrés à côté des originaux, avec .recovered dans leur nom.';

  @override
  String get autosaveRecoveryRecover => 'Récupérer';

  @override
  String get buttonClose => 'Fermer';

  @override
  String get cannotSplitAreaBorderLine =>
      'Impossible de couper une ligne qui fait partie du contour d\'une aire';

  @override
  String get commandLineHelp =>
      'Utilisation : mapiah [options] [fichiers]\n\nFichiers : dessins (.th2) et projets (fichiers de configuration) à ouvrir.\n\nOptions :\n  --th2 <fichier>                    Ouvre un dessin. À répéter pour d\'autres.\n  --thconfig <fichier>               Ouvre un projet et lance Therion dessus.\n  --therion_run_parameters <options> Donne à Therion des options en plus.\n  --new_instance                     Démarre un autre Mapiah.\n  --ide_bridge <hôte:port>           Relie à un IDE, qui l\'ajoute lui-même.\n  -h, --help                         Affiche cette aide.\n  --version                          Affiche la version de Mapiah.';

  @override
  String commandLineUnknownOption(String option) {
    return 'Mapiah : option inconnue ignorée : $option. Voir mapiah --help.';
  }

  @override
  String get coordinateSystemsDialogTitle => 'Systèmes de coordonnées';

  @override
  String get coordinateSystemsFailed =>
      'Un fichier ne contient plus les lignes affichées ici. Fermez cette fenêtre et rouvrez-la.';

  @override
  String get coordinateSystemsInputTitle => 'Stations fixées';

  @override
  String get coordinateSystemsLocalHint => 'Local (aucun)';

  @override
  String get coordinateSystemsNoFixedStations =>
      'Aucune centreline du projet n\'a de ligne fix.';

  @override
  String get coordinateSystemsNotForOutput =>
      'Therion ne peut pas écrire ses sorties dans ce système de coordonnées.';

  @override
  String coordinateSystemsOther(
    String block,
    String system,
    String file,
    int line,
  ) {
    return '$block : $system ($file, ligne $line)';
  }

  @override
  String get coordinateSystemsOtherTitle => 'Autres données de position';

  @override
  String get coordinateSystemsOutputHelper =>
      'Vide : Therion utilise le premier système de coordonnées d\'entrée qu\'il trouve.';

  @override
  String get coordinateSystemsOutputLabel => 'Système de coordonnées de sortie';

  @override
  String coordinateSystemsRowPlace(String file, int line) {
    return '$file, ligne $line';
  }

  @override
  String get coordinateSystemsSetAllButton => 'Appliquer à tous';

  @override
  String get coordinateSystemsSetAllLabel => 'Choisir pour tous';

  @override
  String get coordinateSystemsUnknown =>
      'Therion ne connaît pas ce système de coordonnées.';

  @override
  String get coordinateSystemsUnsaved =>
      'Vous devrez ensuite enregistrer les fichiers modifiés pour que Therion lise les changements.';

  @override
  String get coordinateSystemsWarningInputOnly =>
      'Les données de position ont un système de coordonnées, mais aucun n\'est défini en sortie : Therion utilise le premier système d\'entrée qu\'il trouve.';

  @override
  String get coordinateSystemsWarningMixed =>
      'Certaines données de position ont un système de coordonnées et d\'autres non : dès qu\'une donnée en a un, Therion en exige un pour toutes.';

  @override
  String get coordinateSystemsWarningOutputOnly =>
      'Un système de coordonnées de sortie est défini, mais aucune donnée de position n\'en a un.';

  @override
  String coordinateSystemsWarningSeveralOutput(int count) {
    return 'Le fichier de configuration a $count lignes cs au premier niveau : Therion utilise seulement la dernière, celle qui est modifiée ici.';
  }

  @override
  String get equateStationsAddStation => 'Ajouter une station';

  @override
  String get equateStationsDialogTitle => 'Égaler des stations';

  @override
  String get equateStationsDuplicate =>
      'La même station est indiquée deux fois.';

  @override
  String get equateStationsEquateButton => 'Égaler';

  @override
  String get equateStationsNoPlace =>
      'Aucun endroit du projet ne peut recevoir cet equate.';

  @override
  String equateStationsPlaceInsideSurvey(Object survey, Object file) {
    return 'Dans le survey $survey ($file)';
  }

  @override
  String get equateStationsPlaceLabel => 'Emplacement';

  @override
  String equateStationsPlaceTopLevel(Object file) {
    return 'Premier niveau de $file, hors de tout survey';
  }

  @override
  String get equateStationsRemoveStation => 'Retirer la station';

  @override
  String equateStationsStationLabel(int number) {
    return 'Station $number';
  }

  @override
  String get equateStationsTooFew => 'Indiquez au moins deux stations.';

  @override
  String get equateStationsUnknownStation =>
      'Introuvable dans les centrelines du projet : le nom sera écrit tel quel.';

  @override
  String equateStationsUnsaved(Object file) {
    return 'Vous devrez ensuite enregistrer $file pour que Therion lise l\'equate.';
  }

  @override
  String get fileEditWindowWindowTitle => 'Modification du fichier';

  @override
  String filePickerErrorBody(Object error) {
    return 'La fenêtre de choix de fichier n\'a pas pu s\'ouvrir.\n\n$error';
  }

  @override
  String get filePickerErrorTitle => 'Erreur de la fenêtre de choix de fichier';

  @override
  String fixStationAlreadyFixed(Object station, Object file, int line) {
    return '$station est déjà fixée à la ligne $line de $file. « Mettre à jour » modifie cette ligne.';
  }

  @override
  String get fixStationCoordinatesHelper =>
      'Dans les unités de longueur de la centreline : en mètres, sauf si sa commande units en indique d\'autres.';

  @override
  String get fixStationDialogTitle => 'Fixer une station';

  @override
  String get fixStationFailed =>
      'Le fichier de la station ne contient plus les lignes lues. Fermez cette fenêtre et rouvrez-la.';

  @override
  String get fixStationFixButton => 'Fixer';

  @override
  String fixStationFixedMoreTimes(int count) {
    return 'Elle a $count lignes fix : la première est modifiée.';
  }

  @override
  String get fixStationNotANumber => 'Ce n\'est pas un nombre.';

  @override
  String fixStationPreview(Object file, int line) {
    return 'Écrit ces lignes dans $file, à partir de la ligne $line :';
  }

  @override
  String get fixStationStationLabel => 'Station';

  @override
  String get fixStationSystemEmpty => 'Choisissez un système de coordonnées.';

  @override
  String get fixStationSystemLabel => 'Système de coordonnées';

  @override
  String get fixStationUnknownStation =>
      'Aucune station du projet ne porte ce nom : une ligne fix s\'écrit dans la centreline d\'une station connue.';

  @override
  String fixStationUnsaved(Object file) {
    return 'Vous devrez ensuite enregistrer $file pour que Therion lise la ligne fix.';
  }

  @override
  String get fixStationUpdateButton => 'Mettre à jour';

  @override
  String get fixStationWarningMixed =>
      'D\'autres lignes fix du projet utilisent un système local et celle-ci un système géographique, ou l\'inverse : Therion ne peut pas les placer ensemble.';

  @override
  String get fixStationWarningNoCs =>
      'D\'autres lignes fix du projet n\'ont pas de ligne cs : dès que l\'une en a une, Therion en exige une pour toutes.';

  @override
  String get fixStationXLabel => 'X (est)';

  @override
  String get fixStationYLabel => 'Y (nord)';

  @override
  String get fixStationZLabel => 'Z (altitude)';

  @override
  String get helpDialogFailureToLoad => 'Impossible de charger l\'aide';

  @override
  String get helpDialogTooltip => 'Aide';

  @override
  String get ideBridgeReloadDialogKeepMine => 'Garder mes modifications';

  @override
  String get ideBridgeReloadDialogLoadFromDisk => 'Charger depuis le disque';

  @override
  String ideBridgeReloadDialogMessage(Object peerName) {
    return '$peerName a modifié ce fichier sur le disque, et il contient ici des modifications non enregistrées. Le charger depuis le disque supprime vos modifications.';
  }

  @override
  String ideBridgeReloadDialogTitle(Object fileName) {
    return '« $fileName » a changé sur le disque';
  }

  @override
  String ideBridgeStatusLinked(Object peerName) {
    return 'Relié à $peerName';
  }

  @override
  String get ideBridgeStatusOff => 'Liaison IDE : désactivée';

  @override
  String get initialPagePresentation =>
      'Mapiah : une interface graphique simple pour dessiner des topographies de cavités avec Therion.';

  @override
  String get joinAddItem => 'Ajouter un élément';

  @override
  String get joinAutomatic =>
      'Therion raccorde déjà ces lignes de lui-même là où leurs extrémités coïncident.';

  @override
  String get joinButton => 'Raccorder';

  @override
  String get joinCountHelper =>
      'Nombre d\'endroits où les deux scraps se raccordent. Vide : un seul.';

  @override
  String get joinCountLabel => 'Nombre de raccords';

  @override
  String get joinDialogTitle => 'Raccorder';

  @override
  String get joinEditDialogTitle => 'Modifier un raccord';

  @override
  String get joinEditFailed =>
      'La ligne ne peut pas être modifiée : aucun endroit du projet ne peut la recevoir, ou son fichier a changé.';

  @override
  String joinEditPreview(int line, String file, String text) {
    return 'Remplace la ligne $line de $file par « $text ».';
  }

  @override
  String get joinInvalidCount =>
      'Le nombre de raccords doit être vide, ou égal à 2 ou plus.';

  @override
  String joinItemLabel(int number) {
    return 'Élément $number';
  }

  @override
  String get joinLinePointFirst => 'Premier point';

  @override
  String get joinLinePointLabel => 'Point de ligne';

  @override
  String get joinLinePointLast => 'Dernier point';

  @override
  String get joinLinePointNearest => 'Extrémité proche';

  @override
  String get joinMarkWithoutLine =>
      'Seules les lignes ont des points de ligne : supprimez « : » et ce qui suit.';

  @override
  String get joinMisreadPoint =>
      'Jusqu\'à la version 6.3.4, Therion lit ici un autre point (ligne inversée ou scrap retourné). Vérifiez, ou choisissez « Extrémité proche ».';

  @override
  String get joinMixedProjections =>
      'Les éléments sont dans des scraps de projections différentes.';

  @override
  String joinMovePreview(String text, int line, String file, String place) {
    return 'Un élément est hors du survey où se trouve la ligne. Elle va donc à la ligne $line de $file, sous la forme « $text ». Nouvel emplacement : $place.';
  }

  @override
  String get joinNewID => 'Pas encore d\'ID : le raccord lui donnera celui-ci.';

  @override
  String get joinNoPlace =>
      'Aucun endroit du projet ne peut recevoir ce raccord.';

  @override
  String get joinRemoveItem => 'Retirer l\'élément';

  @override
  String get joinRepeatedItems => 'Le même élément est indiqué deux fois.';

  @override
  String get joinScrapsWithOtherObjects =>
      'Un scrap se raccorde seulement à un autre scrap.';

  @override
  String get joinSmooth => 'Lisser le raccord entre les lignes';

  @override
  String get joinTooFewItems => 'Indiquez au moins deux éléments.';

  @override
  String get joinTooManyScraps =>
      'Vous pouvez raccorder seulement deux scraps à la fois. Là où plus de deux scraps se rencontrent, raccordez plutôt leurs lignes.';

  @override
  String get joinUnknownItem =>
      'Introuvable dans les dessins du projet : le nom sera écrit tel quel.';

  @override
  String get joinUnknownMark =>
      'Une ligne n\'a pas le point de ligne choisi pour elle.';

  @override
  String joinUnreadableFiles(String files) {
    return 'Ces fichiers n\'ont pas pu être lus, et leurs scraps, points et lignes ne sont donc pas proposés : $files';
  }

  @override
  String joinUnsaved(String file) {
    return 'Vous devrez ensuite enregistrer $file pour que Therion lise le raccord.';
  }

  @override
  String get joinsDialogTitle => 'Raccords du projet';

  @override
  String joinsDialogTitleSurvey(String survey) {
    return 'Raccords du survey $survey';
  }

  @override
  String get joinsEdit => 'Modifier';

  @override
  String get joinsNone => 'Il n\'y a pas de ligne join ici.';

  @override
  String get joinsReadOnly =>
      'Cette ligne est dans un fichier .th2 : cliquez dessus pour la modifier dans le texte du fichier.';

  @override
  String get joinsRemove => 'Supprimer';

  @override
  String get joinsRemoveFailed =>
      'La ligne n\'a pas été supprimée : son fichier a changé.';

  @override
  String joinsRemoved(String file) {
    return 'La ligne est supprimée. Vous devrez ensuite enregistrer $file pour que Therion lise la modification.';
  }

  @override
  String joinsUnreadableFiles(String files) {
    return 'Ces fichiers n\'ont pas pu être lus, et leurs lignes join ne sont donc pas dans la liste : $files';
  }

  @override
  String languageName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'sys': 'Système',
      'en': 'English',
      'fr': 'Français',
      'pt': 'Português',
      'other': 'Inconnue',
    });
    return '$_temp0';
  }

  @override
  String get mapiahCloseProjectButtonTooltip => 'Fermer le projet';

  @override
  String get mapiahHomeAboutMapiahDialog => 'À propos de Mapiah';

  @override
  String get mapiahHomeHelpDialogTitle => 'Aide de la page principale';

  @override
  String get mapiahKeyboardShortcutsTitle => 'Raccourcis clavier';

  @override
  String get mapiahKeyboardShortcutsTooltip => 'Raccourcis clavier';

  @override
  String get mapiahRunTherionButtonLabel => 'Relancer Therion';

  @override
  String get mapiahRunTherionButtonTooltip => 'Lancer Therion';

  @override
  String get mapiahRunTherionHelpDialogTitle =>
      'Fenêtre d\'exécution de Therion';

  @override
  String get mapiahRunTherionLooseFileTooltip =>
      'Therion a besoin d\'un fichier de configuration : le fichier actif ne fait pas partie d\'un projet qui en a un';

  @override
  String get mapiahStationHoverTooltipTitle => 'Nom du ou des points station';

  @override
  String mapiahTherionRunBrokenFileUnsavedFix(String path) {
    return '$path (correction non enregistrée)';
  }

  @override
  String mapiahTherionRunBrokenFilesWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ces $count fichiers chargés du projet sont endommagés sur le disque. Therion peut échouer :',
      one: 'Ce fichier chargé du projet est endommagé sur le disque. Therion peut échouer :',
    );
    return '$_temp0';
  }

  @override
  String get mapiahTherionRunCloseButtonTooltip => 'Fermer';

  @override
  String get mapiahTherionRunDialogTitle => 'Lancer Therion';

  @override
  String mapiahTherionRunElapsedLabel(Object elapsed) {
    return 'Temps écoulé : $elapsed s';
  }

  @override
  String mapiahTherionRunEndTime(Object time) {
    return 'Fin : $time';
  }

  @override
  String get mapiahTherionRunNoGeneratedFilesTooltip =>
      'Therion n\'a produit aucun fichier lors de cette exécution';

  @override
  String get mapiahTherionRunNoTherionOutputFound => 'Aucune sortie de Therion';

  @override
  String get mapiahTherionRunOpenGeneratedFilesButtonLabel =>
      'Ouvrir les fichiers produits';

  @override
  String mapiahTherionRunOpenGeneratedFilesButtonTooltip(String files) {
    return 'Ouvrir $files avec leurs applications par défaut';
  }

  @override
  String get mapiahTherionRunOpenGeneratedFilesConfirmButton => 'Ouvrir';

  @override
  String get mapiahTherionRunOpenGeneratedFilesConfirmMessage =>
      'Ces fichiers vont s\'ouvrir avec leurs applications par défaut :';

  @override
  String mapiahTherionRunOpenGeneratedFilesConfirmTitle(int count) {
    return 'Ouvrir $count fichiers produits ?';
  }

  @override
  String mapiahTherionRunOpenGeneratedFilesFailed(String files) {
    return 'Impossible d\'ouvrir $files.';
  }

  @override
  String get mapiahTherionRunOutputLabel => 'Sortie :';

  @override
  String get mapiahTherionRunParametersLabel => 'Paramètres d\'exécution :';

  @override
  String mapiahTherionRunStartTime(Object time) {
    return 'Début : $time';
  }

  @override
  String get mapiahTherionRunStatusError => 'erreur';

  @override
  String get mapiahTherionRunStatusLabel => 'État :';

  @override
  String get mapiahTherionRunStatusOk => 'réussi';

  @override
  String get mapiahTherionRunStatusRunning => 'en cours';

  @override
  String get mapiahTherionRunStatusWarning => 'avertissement';

  @override
  String mapiahTherionRunTHConfigFileLabel(Object fileName) {
    return 'Fichier de configuration : $fileName';
  }

  @override
  String get mapiahTherionRunTherionLogBegin => 'Début de therion.log';

  @override
  String get mapiahTherionRunTherionLogEnd => 'Fin de therion.log';

  @override
  String get mapiahTherionRunTherionOutputBegin =>
      'Début de la sortie de Therion';

  @override
  String get mapiahTherionRunTherionOutputEnd => 'Fin de la sortie de Therion';

  @override
  String get menuBarBringAllToFront => 'Tout ramener au premier plan';

  @override
  String get menuBarCloseTab => 'Fermer l\'onglet';

  @override
  String get menuBarConvert => 'Convertir';

  @override
  String get menuBarDraw => 'Dessin';

  @override
  String get menuBarEdit => 'Édition';

  @override
  String get menuBarElement => 'Élément';

  @override
  String get menuBarFile => 'Fichier';

  @override
  String get menuBarFindNext => 'Résultat suivant';

  @override
  String get menuBarFindPrevious => 'Résultat précédent';

  @override
  String get menuBarFullScreen => 'Plein écran';

  @override
  String get menuBarHide => 'Masquer Mapiah';

  @override
  String get menuBarHideOthers => 'Masquer les autres';

  @override
  String get menuBarMapiahHelp => 'Aide de Mapiah';

  @override
  String get menuBarMinimize => 'Réduire';

  @override
  String get menuBarMirror => 'Retourner';

  @override
  String get menuBarNewProject => 'Nouveau projet…';

  @override
  String get menuBarNextScrap => 'Scrap suivant';

  @override
  String get menuBarNextTab => 'Onglet suivant';

  @override
  String get menuBarOpen => 'Ouvrir un projet/fichier…';

  @override
  String get menuBarOpenAndRunTherion => 'Ouvrir un projet et lancer Therion…';

  @override
  String get menuBarOpenRecent => 'Ouvrir un projet/fichier récent';

  @override
  String get menuBarOrder => 'Ordre';

  @override
  String get menuBarPaste => 'Coller';

  @override
  String get menuBarPreviousTab => 'Onglet précédent';

  @override
  String get menuBarProject => 'Projet';

  @override
  String get menuBarQuit => 'Quitter Mapiah';

  @override
  String get menuBarSaveAs => 'Enregistrer sous…';

  @override
  String get menuBarSelectAll => 'Tout sélectionner';

  @override
  String get menuBarSettings => 'Réglages…';

  @override
  String get menuBarShowAll => 'Tout afficher';

  @override
  String get menuBarShowOrHide => 'Afficher ou masquer';

  @override
  String get menuBarView => 'Présentation';

  @override
  String get menuBarWindow => 'Fenêtre';

  @override
  String get menuBarZoom => 'Zoom';

  @override
  String get menuBarZoomTo => 'Zoomer sur';

  @override
  String get mergeAreasLineSegmentsOutsideBoundary =>
      'Fusionner les aires : des segments de ligne sont en dehors du contour extérieur. La fusion est annulée';

  @override
  String get mergeAreasNoSelectedAreas =>
      'Aucune aire sélectionnée à fusionner';

  @override
  String get mpAltitudeInvalidValueErrorMessage => 'Altitude non valide';

  @override
  String get mpAngleUnitDegree => 'degré';

  @override
  String get mpAngleUnitGrad => 'grade';

  @override
  String get mpAngleUnitMil => 'mil';

  @override
  String get mpAngleUnitMinute => 'minute';

  @override
  String get mpAreaBordersAddButton => 'Ajouter un contour d\'aire';

  @override
  String get mpAreaBordersPanelTitle => 'Contours de l\'aire';

  @override
  String get mpAttrAddButton => 'Ajouter un attribut';

  @override
  String get mpAttrDeleteTooltip => 'Supprimer l\'attribut';

  @override
  String get mpAttrNameEmpty => 'Le nom de l\'attribut est vide';

  @override
  String get mpAttrNameInvalid =>
      'Caractères non valides dans le nom de l\'attribut';

  @override
  String get mpAttrNameLabel => 'Nom';

  @override
  String get mpAttrValueEmpty => 'La valeur de l\'attribut est vide';

  @override
  String get mpAttrValueLabel => 'Valeur';

  @override
  String get mpAuthorInvalidValueErrorMessage =>
      'Date ou intervalle et nom de personne non valides';

  @override
  String get mpAzimuthAzimuthLabel => 'Azimut';

  @override
  String get mpAzimuthEast => 'Est';

  @override
  String get mpAzimuthEastAbbreviation => 'E';

  @override
  String get mpAzimuthInvalidErrorMessage => 'Azimut non valide';

  @override
  String get mpAzimuthNorth => 'Nord';

  @override
  String get mpAzimuthNorthAbbreviation => 'N';

  @override
  String get mpAzimuthSouth => 'Sud';

  @override
  String get mpAzimuthSouthAbbreviation => 'S';

  @override
  String get mpAzimuthWest => 'Ouest';

  @override
  String get mpAzimuthWestAbbreviation => 'O';

  @override
  String get mpButtonApply => 'Appliquer';

  @override
  String get mpButtonCancel => 'Annuler';

  @override
  String get mpButtonCreate => 'Créer';

  @override
  String get mpButtonOK => 'OK';

  @override
  String get mpButtonReset => 'Réinitialiser';

  @override
  String get mpButtonResetAllSettings => 'Réinitialiser tous les réglages';

  @override
  String get mpButtonSave => 'Enregistrer';

  @override
  String get mpButtonSaveAndClose => 'Enregistrer et fermer';

  @override
  String mpCSEPSGESRILabel(Object csOption) {
    return 'Identifiant $csOption (1-99999)';
  }

  @override
  String get mpCSETRSLabel => 'Identifiant ETRS facultatif (28-37)';

  @override
  String get mpCSForOutputLabel => 'Pour la sortie';

  @override
  String get mpCSInvalidValueErrorMessage => 'Valeur non valide';

  @override
  String get mpCSOSGBMajorLabel => 'Carré OSGB principal';

  @override
  String get mpCSOSGBMinorLabel => 'Carré OSGB secondaire';

  @override
  String get mpCSUTMZoneNumberLabel => 'Numéro de zone (1-60)';

  @override
  String get mpChoiceMultipleValues => 'valeurs multiples';

  @override
  String get mpChoiceSet => 'Définie';

  @override
  String get mpChoiceUnset => 'Non définie';

  @override
  String get mpCommandDescriptionAddArea => 'Ajouter une aire';

  @override
  String get mpCommandDescriptionAddAreaBorderTHID =>
      'Ajouter une ligne de contour d\'aire';

  @override
  String get mpCommandDescriptionAddElement => 'Ajouter un élément';

  @override
  String get mpCommandDescriptionAddElements => 'Ajouter des éléments';

  @override
  String get mpCommandDescriptionAddEmptyLine => 'Ajouter une ligne vide';

  @override
  String get mpCommandDescriptionAddLine => 'Ajouter une ligne';

  @override
  String get mpCommandDescriptionAddLineSegment =>
      'Ajouter un segment de ligne';

  @override
  String get mpCommandDescriptionAddLines => 'Ajouter des lignes';

  @override
  String get mpCommandDescriptionAddPoint => 'Ajouter un point';

  @override
  String get mpCommandDescriptionAddScrap => 'Ajouter un scrap';

  @override
  String get mpCommandDescriptionAddXTherionImageInsertConfig =>
      'Ajouter une image';

  @override
  String get mpCommandDescriptionCreateTHIDs => 'Créer des ID';

  @override
  String get mpCommandDescriptionCutElements => 'Couper des éléments';

  @override
  String get mpCommandDescriptionDuplicateElements => 'Dupliquer des éléments';

  @override
  String get mpCommandDescriptionEditAreaType => 'Modifier le type de l\'aire';

  @override
  String get mpCommandDescriptionEditAreasType =>
      'Modifier le type de plusieurs aires';

  @override
  String get mpCommandDescriptionEditBezierCurve =>
      'Modifier une courbe de Bézier';

  @override
  String get mpCommandDescriptionEditLine => 'Modifier une ligne';

  @override
  String get mpCommandDescriptionEditLineSegment =>
      'Modifier un segment de ligne';

  @override
  String get mpCommandDescriptionEditLineSegmentType =>
      'Modifier le type du segment de ligne';

  @override
  String get mpCommandDescriptionEditLineSegmentsType =>
      'Modifier le type de plusieurs segments de ligne';

  @override
  String get mpCommandDescriptionEditLineType => 'Modifier le type de la ligne';

  @override
  String get mpCommandDescriptionEditLinesType =>
      'Modifier le type de plusieurs lignes';

  @override
  String get mpCommandDescriptionEditPointType => 'Modifier le type du point';

  @override
  String get mpCommandDescriptionEditPointsType =>
      'Modifier le type de plusieurs points';

  @override
  String get mpCommandDescriptionMoveArea => 'Déplacer une aire';

  @override
  String get mpCommandDescriptionMoveBezierLineSegment =>
      'Déplacer un segment de Bézier';

  @override
  String get mpCommandDescriptionMoveElements => 'Déplacer des éléments';

  @override
  String get mpCommandDescriptionMoveLine => 'Déplacer une ligne';

  @override
  String get mpCommandDescriptionMoveLineSegments =>
      'Déplacer des segments de ligne';

  @override
  String get mpCommandDescriptionMoveLines => 'Déplacer des lignes';

  @override
  String get mpCommandDescriptionMovePoint => 'Déplacer un point';

  @override
  String get mpCommandDescriptionMoveStraightLineSegment =>
      'Déplacer un segment droit';

  @override
  String get mpCommandDescriptionMultipleElements =>
      'Modifier plusieurs éléments';

  @override
  String get mpCommandDescriptionRemoveArea => 'Supprimer une aire';

  @override
  String get mpCommandDescriptionRemoveAreaBorderTHID =>
      'Supprimer une ligne de contour d\'aire';

  @override
  String get mpCommandDescriptionRemoveElement => 'Supprimer un élément';

  @override
  String get mpCommandDescriptionRemoveElements => 'Supprimer des éléments';

  @override
  String get mpCommandDescriptionRemoveEmptyLine => 'Supprimer une ligne vide';

  @override
  String get mpCommandDescriptionRemoveLine => 'Supprimer une ligne';

  @override
  String get mpCommandDescriptionRemoveLineSegment =>
      'Supprimer un segment de ligne';

  @override
  String get mpCommandDescriptionRemoveLineSegments =>
      'Supprimer des segments de ligne';

  @override
  String get mpCommandDescriptionRemoveLines => 'Supprimer des lignes';

  @override
  String get mpCommandDescriptionRemoveOptionFromElement =>
      'Supprimer une option';

  @override
  String get mpCommandDescriptionRemoveOptionFromElements =>
      'Supprimer une option de plusieurs éléments';

  @override
  String get mpCommandDescriptionRemovePoint => 'Supprimer un point';

  @override
  String get mpCommandDescriptionRemoveScrap => 'Supprimer un scrap';

  @override
  String get mpCommandDescriptionRemoveXTherionImageInsertConfig =>
      'Supprimer une image';

  @override
  String get mpCommandDescriptionRenameFile => 'Renommer un fichier';

  @override
  String get mpCommandDescriptionRenameScrap => 'Renommer un scrap';

  @override
  String get mpCommandDescriptionRenameStation => 'Renommer une station';

  @override
  String get mpCommandDescriptionRenameSurvey => 'Renommer un survey';

  @override
  String get mpCommandDescriptionReorderImages => 'Changer l\'ordre des images';

  @override
  String get mpCommandDescriptionReorderScraps => 'Changer l\'ordre des scraps';

  @override
  String get mpCommandDescriptionReplaceTH2FileContents => 'Modifier le texte';

  @override
  String get mpCommandDescriptionSetFileEncoding =>
      'Choisir l\'encodage du fichier';

  @override
  String get mpCommandDescriptionSetOptionToElement => 'Définir une option';

  @override
  String get mpCommandDescriptionSetOptionToElements =>
      'Définir une option sur plusieurs éléments';

  @override
  String get mpCommandDescriptionSimplifyBezier =>
      'Simplifier une courbe de Bézier';

  @override
  String get mpCommandDescriptionSimplifyLine => 'Simplifier une ligne';

  @override
  String get mpCommandDescriptionSimplifyLines => 'Simplifier des lignes';

  @override
  String get mpCommandDescriptionSimplifyStraight =>
      'Simplifier une ligne droite';

  @override
  String get mpCommandDescriptionSimplifyToBezier =>
      'Simplifier en courbe de Bézier';

  @override
  String get mpCommandDescriptionSimplifyToStraight =>
      'Simplifier en ligne droite';

  @override
  String get mpCommandDescriptionSubstituteLineSegments =>
      'Remplacer des segments de ligne';

  @override
  String get mpCommandDescriptionToggleBorderOption =>
      'Changer l\'option de bordure';

  @override
  String get mpCommandDescriptionToggleCloseOption =>
      'Changer l\'option de fermeture';

  @override
  String get mpCommandDescriptionToggleReverseOption =>
      'Changer l\'option d\'inversion';

  @override
  String get mpCommandDescriptionToggleSmoothOption =>
      'Changer l\'option de lissage';

  @override
  String get mpCommandDescriptionToggleVisibilityOption =>
      'Changer l\'option de visibilité';

  @override
  String get mpContextInvalidValueErrorMessage =>
      'Les deux champs sont obligatoires';

  @override
  String get mpCopyrightInvalidMessageErrorMessage =>
      'Texte de copyright non valide';

  @override
  String get mpCopyrightMessageLabel => 'Copyright';

  @override
  String get mpDateIntervalEndDateHint => 'AAAA[.MM[.JJ[@HH[:MM[:SS[.SS]]]]]]';

  @override
  String get mpDateIntervalEndDateLabel => 'Date de fin';

  @override
  String get mpDateIntervalIntervalLabel => 'Intervalle';

  @override
  String get mpDateIntervalInvalidEndDateFormatErrorMessage =>
      'Date de fin non valide';

  @override
  String get mpDateIntervalInvalidStartDateFormatErrorMessage =>
      'Date de début non valide';

  @override
  String get mpDateIntervalSingleDateLabel => 'Date';

  @override
  String get mpDateIntervalStartDateHint =>
      'AAAA[.MM[.JJ[@HH[:MM[:SS[.SS]]]]]] ou \'-\'';

  @override
  String get mpDateIntervalStartDateLabel => 'Date de début';

  @override
  String get mpDateValueInvalidValueErrorMessage =>
      'Date ou intervalle non valide';

  @override
  String get mpDefaultOptionsAreasTab => 'Aires';

  @override
  String get mpDefaultOptionsLinesTab => 'Lignes';

  @override
  String get mpDefaultOptionsPointsTab => 'Points';

  @override
  String get mpDefaultOptionsReset => 'Réinitialiser';

  @override
  String get mpDefaultOptionsTitle => 'Options par défaut';

  @override
  String get mpDefaultOptionsToolbarTooltip => 'Options par défaut';

  @override
  String get mpDimensionsAboveLabel => 'Au-dessus';

  @override
  String get mpDimensionsBelowLabel => 'Au-dessous';

  @override
  String get mpDimensionsInvalidValueErrorMessage => 'Dimension non valide';

  @override
  String get mpDistDistanceLabel => 'Distance';

  @override
  String get mpDistInvalidValueErrorMessage =>
      'Distance non valide : entrez un nombre';

  @override
  String get mpDoubleValueInvalidValueErrorMessage => 'Nombre non valide';

  @override
  String get mpEditSingleLineStateStatusBarMessage =>
      'Modification d\'une ligne';

  @override
  String get mpEncodingLabel => 'Encodage';

  @override
  String get mpErrorDialogFilenameLabel => 'Fichier';

  @override
  String get mpErrorDialogFullPathLabel => 'Chemin complet';

  @override
  String get mpErrorReadingXVIFile => 'Erreur de lecture du fichier XVI';

  @override
  String get mpExploredLengthLabel => 'Longueur';

  @override
  String get mpExtendStationLabel => 'Station';

  @override
  String get mpIDIDLabel => 'ID';

  @override
  String get mpIDInvalidValueErrorMessage =>
      'ID non valide : utilisez une suite de caractères A-Z, a-z, 0-9 et _-/ (sans commencer par « - »).';

  @override
  String get mpIDMissingErrorMessage => 'L\'ID est obligatoire';

  @override
  String get mpIDNonUniqueValueErrorMessage => 'L\'ID doit être unique';

  @override
  String get mpIntSpinBoxDecrease => 'Diminuer';

  @override
  String get mpIntSpinBoxIncrease => 'Augmenter';

  @override
  String get mpKeyAlt => 'Alt';

  @override
  String get mpKeyCtrl => 'Ctrl';

  @override
  String get mpKeyDelete => 'Suppr';

  @override
  String get mpKeyEscape => 'Échap';

  @override
  String get mpKeyShift => 'Maj';

  @override
  String get mpKeySpace => 'Espace';

  @override
  String get mpLSizeLabel => 'Taille';

  @override
  String get mpLengthUnitCentimeter => 'centimètre';

  @override
  String get mpLengthUnitCentimeterAbbreviation => 'cm';

  @override
  String get mpLengthUnitFoot => 'pied';

  @override
  String get mpLengthUnitFootAbbreviation => 'ft';

  @override
  String get mpLengthUnitInch => 'pouce';

  @override
  String get mpLengthUnitInchAbbreviation => 'in';

  @override
  String get mpLengthUnitMeter => 'mètre';

  @override
  String get mpLengthUnitMeterAbbreviation => 'm';

  @override
  String get mpLengthUnitYard => 'yard';

  @override
  String get mpLengthUnitYardAbbreviation => 'yd';

  @override
  String get mpLineHeightHeightLabel => 'Hauteur';

  @override
  String get mpLineHeightInvalidValueErrorMessage =>
      'Hauteur de ligne non valide';

  @override
  String get mpLineSegmentTypeTypesTitle => 'Type de segment de ligne';

  @override
  String get mpMainWindow => 'Fenêtre principale';

  @override
  String get mpMarkTextLabel => 'Repère';

  @override
  String get mpModalBarrierSemanticsLabel => 'Arrière-plan de la fenêtre';

  @override
  String get mpMoreActionsTooltip => 'Plus d\'actions';

  @override
  String get mpMoveToMainWindow => 'Déplacer vers la fenêtre principale';

  @override
  String get mpMoveToNewWindow => 'Déplacer vers une nouvelle fenêtre';

  @override
  String get mpMoveToWindow => 'Déplacer vers la fenêtre';

  @override
  String get mpMovingBezierCurveStateBarMessage =>
      'Déplacement d\'une courbe de Bézier';

  @override
  String mpMovingElementsStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  ) {
    return 'Déplacement de $pointsAmount point(s), $linesAmount ligne(s) et $areaAmount aire(s)';
  }

  @override
  String mpMovingEndControlPointsStateBarMessage(Object endPointsAmount) {
    return 'Déplacement de $endPointsAmount points d\'extrémité';
  }

  @override
  String get mpMovingSingleControlPointStateBarMessage =>
      'Déplacement d\'un point de contrôle';

  @override
  String get mpMultipleElementsClickedAllChoice => 'Tous';

  @override
  String get mpMultipleElementsClickedTitle =>
      'Plusieurs éléments sous le clic';

  @override
  String get mpMultipleEndControlPointsClickedTitle =>
      'Plusieurs points sous le clic';

  @override
  String get mpMultipleEndControlPointsControlPoint1 => 'Point de contrôle 1';

  @override
  String get mpMultipleEndControlPointsControlPoint2 => 'Point de contrôle 2';

  @override
  String get mpMultipleEndControlPointsEndPoint => 'Point d\'extrémité';

  @override
  String get mpNameStationLabel => 'Station';

  @override
  String get mpNamedScaleHuge => 'Très grande';

  @override
  String get mpNamedScaleLarge => 'Grande';

  @override
  String get mpNamedScaleNormal => 'Normale';

  @override
  String get mpNamedScaleSmall => 'Petite';

  @override
  String get mpNamedScaleTiny => 'Très petite';

  @override
  String get mpNewScrapDialogCreateNewScrap => 'Créer un scrap';

  @override
  String get mpNewScrapDialogCreateScrapIDHint => 'Entrez l\'ID du scrap';

  @override
  String get mpNewScrapDialogCreateScrapIDLabel => 'ID du scrap';

  @override
  String get mpNoTherionFound => 'Therion est introuvable';

  @override
  String mpNonEmptySelectionStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  ) {
    return '$pointsAmount point(s), $linesAmount ligne(s) et $areaAmount aire(s) sélectionnés';
  }

  @override
  String get mpOptionsEditLineSegmentTypes => 'Types de segments de ligne';

  @override
  String get mpOptionsEditRenameStation => 'Renommer une station…';

  @override
  String get mpOptionsEditTitle => 'Options';

  @override
  String get mpPLATypeAll => 'Tous';

  @override
  String get mpPLATypeAreaTitle => 'Types d\'aire';

  @override
  String get mpPLATypeCurrent => 'Actuel';

  @override
  String get mpPLATypeDropdownSelectATypeLabel => 'Choisissez un type';

  @override
  String get mpPLATypeLastUsed => 'Derniers utilisés';

  @override
  String get mpPLATypeLineTitle => 'Types de ligne';

  @override
  String get mpPLATypeMostUsed => 'Les plus utilisés';

  @override
  String get mpPLATypeNone => 'Aucun';

  @override
  String get mpPLATypePointTitle => 'Types de point';

  @override
  String get mpPLATypeUnknownInvalid => 'Type non valide';

  @override
  String get mpPLATypeUnknownLabel => 'Type';

  @override
  String get mpPLScaleCommandOptionNamed => 'Par nom';

  @override
  String get mpPLScaleCommandOptionNumeric => 'Par nombre';

  @override
  String get mpPLScaleNumericLabel => 'Taille';

  @override
  String get mpPassageHeightCeiling => 'Plafond';

  @override
  String get mpPassageHeightCeilingLabel => 'Plafond';

  @override
  String get mpPassageHeightDepth => 'Profondeur';

  @override
  String get mpPassageHeightDepthLabel => 'Profondeur';

  @override
  String get mpPassageHeightDepthWarning => 'Profondeur non valide';

  @override
  String get mpPassageHeightDistanceBetweenFloorAndCeiling =>
      'Distance du sol au plafond';

  @override
  String get mpPassageHeightDistanceBetweenFloorAndCeilingLabel =>
      'Du sol au plafond';

  @override
  String get mpPassageHeightDistanceToCeilingAndDistanceToFloor =>
      'Distance au plafond et au sol';

  @override
  String get mpPassageHeightDistanceToCeilingAndDistanceToFloorLabel =>
      'Au plafond/au sol';

  @override
  String get mpPassageHeightFloor => 'Sol';

  @override
  String get mpPassageHeightFloorLabel => 'Sol';

  @override
  String get mpPassageHeightHeight => 'Hauteur';

  @override
  String get mpPassageHeightHeightLabel => 'Hauteur';

  @override
  String get mpPassageHeightHeightWarning => 'Hauteur non valide';

  @override
  String get mpPersonNameHint => '\'Prénom Nom\' ou \'Prénoms/Noms\'';

  @override
  String get mpPersonNameInvalidFormatErrorMessage =>
      'Nom de personne non valide';

  @override
  String get mpPersonNameLabel => 'Nom';

  @override
  String get mpPointHeightChimney => 'Cheminée';

  @override
  String get mpPointHeightLengthWarning => 'Longueur non valide';

  @override
  String get mpPointHeightPit => 'Puits';

  @override
  String get mpPointHeightPresumedMinus => 'Moins, présumé (-?)';

  @override
  String get mpPointHeightPresumedPlus => 'Plus, présumé (+?)';

  @override
  String get mpPointHeightStep => 'Ressaut';

  @override
  String get mpPointHeightValueChimneyLabel => 'Hauteur';

  @override
  String get mpPointHeightValueChimneyObservation =>
      'Hauteur de la cheminée (comptée comme positive)';

  @override
  String get mpPointHeightValuePitLabel => 'Profondeur';

  @override
  String get mpPointHeightValuePitObservation =>
      'Profondeur du puits (comptée comme négative)';

  @override
  String get mpPointHeightValueStepLabel => 'Hauteur';

  @override
  String get mpPointHeightValueStepObservation =>
      'Hauteur du ressaut (comptée comme positive)';

  @override
  String get mpProjectionAngleWarning => 'Angle non valide (0 <= angle < 360)';

  @override
  String get mpProjectionElevationAzimuthLabel => 'Azimut';

  @override
  String get mpProjectionIndexLabel => 'Indice (facultatif)';

  @override
  String get mpProjectionModeElevation => 'Coupe projetée';

  @override
  String get mpProjectionModeExtended => 'Coupe développée';

  @override
  String get mpProjectionModeNone => 'Aucune';

  @override
  String get mpProjectionModePlan => 'Plan';

  @override
  String get mpSaveAllTooltip => 'Tout enregistrer';

  @override
  String get mpScrapFreeText => 'Texte libre';

  @override
  String get mpScrapFromFile => 'Depuis un fichier';

  @override
  String get mpScrapLabel => 'ID du scrap';

  @override
  String get mpScrapScale11Label => 'Réel';

  @override
  String get mpScrapScale1ValueLabel => 'Réel pour 1 point';

  @override
  String get mpScrapScale1ValueObservation =>
      'Unités réelles par point du dessin';

  @override
  String get mpScrapScale21Label => 'Dessin';

  @override
  String get mpScrapScale22Label => 'Réel';

  @override
  String get mpScrapScale2ValueObservation =>
      'unités réelles par points du dessin';

  @override
  String get mpScrapScale2ValuesLabel => 'Réel pour plusieurs points';

  @override
  String get mpScrapScale81Label => 'Dessin X1';

  @override
  String get mpScrapScale82Label => 'Dessin Y1';

  @override
  String get mpScrapScale83Label => 'Dessin X2';

  @override
  String get mpScrapScale84Label => 'Dessin Y2';

  @override
  String get mpScrapScale85Label => 'Réel X1';

  @override
  String get mpScrapScale86Label => 'Réel Y1';

  @override
  String get mpScrapScale87Label => 'Réel X2';

  @override
  String get mpScrapScale88Label => 'Réel Y2';

  @override
  String get mpScrapScale8ValueObservation =>
      'Coordonnées réelles pour les coordonnées du dessin';

  @override
  String get mpScrapScale8ValuesLabel => 'Coordonnées réelles et du dessin';

  @override
  String get mpScrapScaleInvalidValueError => 'Référence d\'échelle non valide';

  @override
  String get mpScrapWarning => 'Scrap non défini';

  @override
  String get mpSeconds => 's';

  @override
  String get mpSettingsEnumNewLineCreationMethodMapiahQuadratic =>
      'Mapiah, quadratique';

  @override
  String get mpSettingsEnumNewLineCreationMethodXTherionCubicSmooth =>
      'xTherion, cubique lissée';

  @override
  String get mpSettingsEnumPanMouseButtonMiddle => 'Bouton du milieu';

  @override
  String get mpSettingsEnumPanMouseButtonRight => 'Bouton droit';

  @override
  String get mpSettingsEnumProjectTreeViewFolder => 'By folder';

  @override
  String get mpSettingsEnumProjectTreeViewProjectStructure =>
      'By project structure';

  @override
  String get mpSettingsEnumTextEditorAutocompleteAutomatic => 'Automatique';

  @override
  String mpSettingsEnumTextEditorAutocompleteManual(String shortcut) {
    return 'Seulement avec $shortcut';
  }

  @override
  String get mpSettingsEnumTextEditorAutocompleteOff => 'Désactivée';

  @override
  String get mpSettingsEnumVisualizationMethodMapiahPlaceholder =>
      'Symboles simplifiés de Mapiah';

  @override
  String get mpSettingsEnumVisualizationMethodTherionASF => 'Therion ASF';

  @override
  String get mpSettingsEnumVisualizationMethodTherionAUT => 'Therion AUT';

  @override
  String get mpSettingsEnumVisualizationMethodTherionBCRA => 'Therion BCRA';

  @override
  String get mpSettingsEnumVisualizationMethodTherionDefault =>
      'Therion (par défaut)';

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
    return 'Entrez un nombre entier de $min à $max';
  }

  @override
  String get mpSettingsInvalidInteger => 'Nombre entier non valide';

  @override
  String get mpSettingsInvalidNumber => 'Nombre non valide';

  @override
  String get mpSettingsPageHelpDialogTitle => 'Aide des réglages';

  @override
  String get mpSettingsPageTitle => 'Réglages';

  @override
  String get mpSettingsSectionMain => 'Général';

  @override
  String get mpSettingsSectionProjectTree => 'Arbre du projet';

  @override
  String get mpSettingsSectionTH2Edit => 'Édition TH2';

  @override
  String get mpSettingsSectionTextEditor => 'Éditeur de texte';

  @override
  String get mpSettingsSectionTherion => 'Therion';

  @override
  String get mpSettingsSettingMainAutoSaveIntervalMinutes =>
      'Sauvegarde automatique (minutes)';

  @override
  String get mpSettingsSettingMainLocaleID => 'Langue';

  @override
  String get mpSettingsSettingMainRecentProjectsCount =>
      'Projets/fichiers récents';

  @override
  String get mpSettingsSettingMainTherionExecutablePath =>
      'Chemin du programme Therion';

  @override
  String get mpSettingsSettingMainTherionRunParameters =>
      'Paramètres d\'exécution de Therion';

  @override
  String get mpSettingsSettingProjectTreeDefaultView => 'Show project tree';

  @override
  String get mpSettingsSettingProjectTreeSidebarWidth =>
      'Largeur du panneau de l\'arbre du projet';

  @override
  String get mpSettingsSettingTH2EditAreaPatternOpacityPercent =>
      'Opacité des motifs d\'aire (%)';

  @override
  String get mpSettingsSettingTH2EditAreaSymbolUnit =>
      'Unité des symboles d\'aire';

  @override
  String get mpSettingsSettingTH2EditEnableElementTransforms =>
      'Permettre de transformer les éléments';

  @override
  String get mpSettingsSettingTH2EditEnableSnap => 'Activer l\'aimantation';

  @override
  String get mpSettingsSettingTH2EditEnableSpecialBorderForIDSet =>
      'Signaler par une bordure les éléments qui ont un ID';

  @override
  String
  get mpSettingsSettingTH2EditEnableSpecialBorderForSlopeLineWithoutLSize =>
      'Signaler par une bordure les lignes de talus sans l-size';

  @override
  String get mpSettingsSettingTH2EditEnableSpecialBorderForVisibilityOff =>
      'Signaler par une bordure les éléments non visibles';

  @override
  String get mpSettingsSettingTH2EditExpandScrapsOfSelectedElements =>
      'Déplier dans l\'arbre du projet les scraps des éléments sélectionnés';

  @override
  String get mpSettingsSettingTH2EditKeepJunkLines =>
      'Garder les lignes inutiles';

  @override
  String get mpSettingsSettingTH2EditLineSymbolUnit =>
      'Unité des symboles de ligne';

  @override
  String get mpSettingsSettingTH2EditLineThickness => 'Épaisseur des lignes';

  @override
  String get mpSettingsSettingTH2EditLoupeMagnification =>
      'Grossissement de la loupe';

  @override
  String get mpSettingsSettingTH2EditNewLineCreationMethod =>
      'Méthode de création des lignes';

  @override
  String get mpSettingsSettingTH2EditNudgeFactor =>
      'Pas de déplacement au clavier';

  @override
  String get mpSettingsSettingTH2EditOpenFilesWithWarningsInTextMode =>
      'Ouvrir en mode texte les fichiers avec des avertissements';

  @override
  String get mpSettingsSettingTH2EditPanMouseButton =>
      'Bouton de la souris qui déplace la vue';

  @override
  String get mpSettingsSettingTH2EditPointRadius => 'Rayon des points';

  @override
  String get mpSettingsSettingTH2EditPointSymbolUnit =>
      'Unité des symboles de point';

  @override
  String get mpSettingsSettingTH2EditSelectionTolerance =>
      'Tolérance de sélection';

  @override
  String get mpSettingsSettingTH2EditShowDirectionTicksOnNonSelectedLines =>
      'Afficher le sens des lignes non sélectionnées';

  @override
  String get mpSettingsSettingTH2EditShowLastUsedPLATypeButtons =>
      'Afficher les boutons des derniers types utilisés';

  @override
  String get mpSettingsSettingTH2EditShowLinePoints =>
      'Afficher les points des lignes';

  @override
  String get mpSettingsSettingTH2EditShowLoupe => 'Afficher la loupe';

  @override
  String get mpSettingsSettingTH2EditSnapAngle => 'Angle d\'aimantation';

  @override
  String get mpSettingsSettingTH2EditTwoFingerDragSpeed =>
      'Vitesse du déplacement à deux doigts';

  @override
  String get mpSettingsSettingTH2EditVisualizationMethod =>
      'Mode d\'affichage des symboles';

  @override
  String get mpSettingsSettingTH2EditWriteScrapIDOnEndscrap =>
      'Écrire l\'ID du scrap sur endscrap';

  @override
  String get mpSettingsSettingTextEditorAutocomplete =>
      'Complétion automatique';

  @override
  String get mpSettingsSettingTextEditorAutocompleteBlockEnds =>
      'La complétion ajoute la fin des blocs';

  @override
  String get mpSettingsSettingTextEditorFontFamily => 'Police';

  @override
  String get mpSettingsSettingTextEditorFontSize => 'Taille de la police';

  @override
  String get mpSettingsSettingTherionDebugLog1 => 'Journal de débogage 1';

  @override
  String get mpSettingsTextEditorFontBuiltIn => 'Noto Sans Mono (intégrée)';

  @override
  String get mpSettingsTextEditorFontNotFound =>
      'Cette police est introuvable ; Noto Sans Mono la remplace.';

  @override
  String get mpSettingsTextEditorFontNotMonospaced =>
      'Cette police n\'est pas à chasse fixe ; les colonnes et les retraits ne seront pas alignés.';

  @override
  String get mpSketchAddFromFileButtonLabel => 'Ajouter depuis un fichier…';

  @override
  String get mpSketchAddLoadedImageButtonLabel => 'Ajouter une image chargée';

  @override
  String get mpSketchCoordinateInvalid => 'Coordonnée non valide';

  @override
  String get mpSketchFilenameLabel => 'Nom du fichier';

  @override
  String get mpSketchRemoveButtonLabel => 'Retirer le croquis';

  @override
  String get mpSketchTransformedImageWarning =>
      'Cette image est redimensionnée ou tournée dans Mapiah. Therion ne sait ni redimensionner ni tourner un croquis : il utilisera l\'image à sa taille d\'origine, à partir de son coin inférieur gauche actuel.';

  @override
  String get mpSketchXLabel => 'X';

  @override
  String get mpSketchYLabel => 'Y';

  @override
  String get mpSnapLinePointTargetsLabel => 'Aimantation aux points de ligne';

  @override
  String get mpSnapPointTargetsLabel => 'Aimantation aux points';

  @override
  String get mpSnapTargetLinePoint => 'Points de ligne';

  @override
  String get mpSnapTargetLinePointByType => 'Points de ligne par type de ligne';

  @override
  String get mpSnapTargetNone => 'Aucune';

  @override
  String get mpSnapTargetPoint => 'Points';

  @override
  String get mpSnapTargetPointByType => 'Points par type';

  @override
  String get mpSnapTargetXVIFileGridLine => 'Lignes de la grille';

  @override
  String get mpSnapTargetXVIFileGridLineIntersection =>
      'Intersections de la grille';

  @override
  String get mpSnapTargetXVIFileShot => 'Visées';

  @override
  String get mpSnapTargetXVIFileSketchLine => 'Lignes du croquis';

  @override
  String get mpSnapTargetXVIFileStation => 'Stations';

  @override
  String get mpSnapTargetsWindowTitle => 'Cibles de l\'aimantation';

  @override
  String get mpSnapToInactiveScraps => 'Aimanter aussi aux scraps inactifs';

  @override
  String get mpSnapXVIFileTargetsLabel => 'Aimantation au fichier XVI';

  @override
  String get mpStationNamesPrefixLabel => 'Préfixe';

  @override
  String get mpStationNamesPrefixMessageEmpty => 'Le préfixe est vide';

  @override
  String get mpStationNamesSuffixLabel => 'Suffixe';

  @override
  String get mpStationNamesSuffixMessageEmpty => 'Le suffixe est vide';

  @override
  String get mpStationTypeOptionWarning => 'Station non définie';

  @override
  String get mpStationTypeSurveyInvalidWarning => 'Survey non valide';

  @override
  String get mpStationTypeSurveyLabel => 'Survey';

  @override
  String get mpStationTypeUniqueEmptyWarning => 'Nom de station non défini';

  @override
  String get mpStationTypeUniqueInvalidWarning => 'Nom de station non valide';

  @override
  String get mpStationTypeUniqueLabel => 'Nom de la station';

  @override
  String get mpStationsAddField => 'Ajouter un champ';

  @override
  String get mpStationsNameEmpty => 'Le nom de la station est vide';

  @override
  String get mpStationsNameLabel => 'Station';

  @override
  String mpStatusBarMessageEditLinePointOrientationLSize(
    Object orientation,
    Object forcedOrientation,
    Object lsize,
    Object forcedLSize,
  ) {
    return 'Orientation $orientation°$forcedOrientation, LSize $lsize$forcedLSize';
  }

  @override
  String get mpStatusBarMessageEditLinePointOrientationLSizeForced =>
      ' (imposée)';

  @override
  String mpStatusBarMessageSingleSelectedAreaAreaBordersList(
    Object areaBordersCount,
    Object areaBordersList,
  ) {
    return ' - $areaBordersCount contour(s) d\'aire : $areaBordersList';
  }

  @override
  String get mpStatusBarMessageSingleSelectedAreaNoAreaBorders =>
      ' - aucun contour d\'aire';

  @override
  String mpStatusBarMessageSingleSelectedAreaType(Object areaType) {
    return 'Aire $areaType';
  }

  @override
  String mpStatusBarMessageSingleSelectedElementID(Object elementID) {
    return ', ID : $elementID';
  }

  @override
  String get mpStatusBarMessageSingleSelectedElementSelectedControlPoint =>
      ' - sélection : point de contrôle';

  @override
  String mpStatusBarMessageSingleSelectedElementSelectedEndPoints(
    Object count,
  ) {
    return ' - sélection : $count point(s) d\'extrémité';
  }

  @override
  String mpStatusBarMessageSingleSelectedElementSubtype(Object subtype) {
    return ', sous-type $subtype';
  }

  @override
  String mpStatusBarMessageSingleSelectedLineLineSegmentsCount(
    Object lineSegmentsCount,
    Object straightLineSegmentsCount,
    Object bezierLineSegmentsCount,
  ) {
    return ' - $lineSegmentsCount segments de ligne ($straightLineSegmentsCount droits, $bezierLineSegmentsCount de Bézier)';
  }

  @override
  String get mpStatusBarMessageSingleSelectedLineNoLineSegments =>
      ' - aucun segment de ligne';

  @override
  String mpStatusBarMessageSingleSelectedLineParentArea(Object parentArea) {
    return ' - contour de $parentArea';
  }

  @override
  String mpStatusBarMessageSingleSelectedLineType(Object lineType) {
    return 'Ligne $lineType';
  }

  @override
  String mpStatusBarMessageSingleSelectedPointType(Object pointType) {
    return 'Point $pointType';
  }

  @override
  String mpTH2FileEditPageMousePosition(Object x, Object y) {
    return 'x : $x, y : $y';
  }

  @override
  String get mpTabControllerNotFound => 'Contrôleur introuvable';

  @override
  String get mpTextTextLabel => 'Texte';

  @override
  String get mpTextTypeOptionWarning => 'Texte non défini';

  @override
  String mpTherionCannotExecuteCommand(Object commandLine) {
    return 'Erreur à l\'exécution de la commande : $commandLine';
  }

  @override
  String get mpTherionFailsToRun => 'Therion ne démarre pas';

  @override
  String get mpTherionFailsToRunAdvice =>
      'Mapiah peut utiliser Therion dès qu\'il démarre dans un terminal. Un message sur une bibliothèque partagée absente (.so ou .dll) indique souvent que Therion a été compilé pour d\'anciennes versions des bibliothèques de votre système : réinstallez-le, ou recompilez-le si vous l\'avez compilé vous-même. Pour utiliser un autre programme Therion, indiquez son chemin dans les réglages de Mapiah.';

  @override
  String mpTherionFailsToRunMessage(String executable, int exitCode) {
    return 'Mapiah a trouvé Therion ici : $executable. Mais Therion s\'arrête au démarrage avec le code d\'erreur $exitCode. Son message :';
  }

  @override
  String get mpTherionFailsToRunNoOutput => 'Therion n\'a donné aucun message.';

  @override
  String mpTherionRunNeedsConfigFile(Object fileName) {
    return 'Therion a besoin d\'un fichier de configuration. $fileName a été ouvert sans lancer Therion.';
  }

  @override
  String get mpTitleTextLabel => 'Titre';

  @override
  String mpURLCannotOpen(String url) {
    return 'Impossible d\'ouvrir l\'adresse Internet : $url';
  }

  @override
  String mpURLInvalid(String url) {
    return 'Adresse Internet non valide : $url';
  }

  @override
  String mpURLOpenFailed(String url) {
    return 'Erreur à l\'ouverture de l\'adresse Internet : $url';
  }

  @override
  String get mpUnhandledErrorException => 'Exception non traitée :';

  @override
  String get mpUnhandledErrorStackTrace => 'Pile d\'appels :';

  @override
  String get mpUnhandledErrorTitle => 'Erreur inattendue';

  @override
  String get mpUnrecognizedCommandOptionTextLabel => 'Option non reconnue';

  @override
  String get mpZoomPercentageTooltip =>
      'Cliquez pour entrer un pourcentage de zoom';

  @override
  String get multiWindowSingleWindowDialogTitle =>
      'Affichage sur plusieurs fenêtres indisponible';

  @override
  String get multiWindowSingleWindowNotice =>
      'Mapiah Multiwindow n\'a ici qu\'une seule fenêtre : il faut une session Wayland pour en avoir plusieurs.';

  @override
  String get noCoincidingLineExtremitiesFound =>
      'Aucune extrémité commune entre les lignes sélectionnées';

  @override
  String get noLinesAtCrossingsFound =>
      'Aucun croisement entre les lignes sélectionnées';

  @override
  String openAnotherProjectDialogMessage(
    Object openProject,
    Object newProject,
  ) {
    return 'Le projet $openProject est ouvert dans Mapiah. Que voulez-vous faire avec $newProject ?';
  }

  @override
  String get openAnotherProjectDialogNewWindow =>
      'Ouvrir dans une nouvelle fenêtre Mapiah';

  @override
  String get openAnotherProjectDialogReplace => 'Remplacer le projet ouvert';

  @override
  String get openAnotherProjectDialogTitle => 'Ouvrir un autre projet ?';

  @override
  String openFilesNotFound(Object files) {
    return 'Fichiers introuvables : $files';
  }

  @override
  String openNewMapiahWindowFailed(Object file) {
    return 'Impossible d\'ouvrir une nouvelle fenêtre Mapiah pour $file.';
  }

  @override
  String get parsingErrors => 'Erreurs d\'analyse';

  @override
  String get parsingWarnings => 'Avertissements d\'analyse';

  @override
  String projectFileLeftRenamedMessage(String oldName, String newName) {
    return '$oldName s\'appelle maintenant $newName sur le disque, mais le projet lit encore l\'ancien nom. Redonnez au fichier son ancien nom, en dehors de Mapiah.';
  }

  @override
  String projectRedoDialogAll(int count) {
    return 'Rétablir dans les $count fichiers';
  }

  @override
  String get projectRedoDialogNextChange => 'Rétablir la modification suivante';

  @override
  String projectRedoDialogTitle(String command) {
    return 'Rétablir « $command » dans tous ses fichiers ?';
  }

  @override
  String projectRedoKeepsFileNameMessage(String fileName) {
    return 'Seule la modification du texte de ce fichier a été rétablie : $fileName garde son nom sur le disque.';
  }

  @override
  String projectRedoOnlyHereMessage(String command, String files) {
    return 'La commande « $command » a été rétablie seulement dans ce fichier. Ces fichiers ont changé depuis, ou n\'ont plus leur historique d\'annulation : $files.';
  }

  @override
  String get projectRedoRenameFileDialogButton =>
      'Rétablir le changement de nom';

  @override
  String projectRedoRenameFileDialogTitle(String command) {
    return 'Rétablir « $command » ?';
  }

  @override
  String get projectSearchBackToTreeTooltip => 'Revenir à l\'arbre du projet';

  @override
  String get projectSearchCaseSensitiveTooltip => 'Respecter la casse';

  @override
  String get projectSearchEmptyQuery =>
      'Entrez le texte à chercher dans les fichiers.';

  @override
  String projectSearchFileMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '$count résultat',
    );
    return '$_temp0';
  }

  @override
  String projectSearchMatchLocation(int line, int column) {
    return 'Ligne $line, colonne $column';
  }

  @override
  String get projectSearchNoMatches => 'Aucun résultat.';

  @override
  String get projectSearchNoOpenTabs =>
      'Aucun onglet de texte ouvert où chercher.';

  @override
  String get projectSearchNoProject =>
      'Ouvrez un projet pour chercher dans ses fichiers.';

  @override
  String get projectSearchOpenTooltip => 'Chercher dans les fichiers';

  @override
  String get projectSearchQueryHint => 'Chercher';

  @override
  String projectSearchReadFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers n\'ont pas pu être lus',
      one: '$count fichier n\'a pas pu être lu',
    );
    return '$_temp0.';
  }

  @override
  String get projectSearchRefreshTooltip => 'Relancer la recherche';

  @override
  String get projectSearchReplaceAborted =>
      '« Tout remplacer » a été annulé, car les résultats ou le projet ont changé. Rien n\'a été modifié.';

  @override
  String get projectSearchReplaceAllButton => 'Tout remplacer';

  @override
  String get projectSearchReplaceCancelButton => 'Annuler';

  @override
  String get projectSearchReplaceCompleteCloseButton => 'Fermer';

  @override
  String projectSearchReplaceCompleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers n\'ont pas pu être enregistrés',
      one: '$count fichier n\'a pas pu être enregistré',
    );
    return '$_temp0.';
  }

  @override
  String projectSearchReplaceCompleteIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers n\'ont pas été entièrement enregistrés',
      one: '$count fichier n\'a pas été entièrement enregistré',
    );
    return '$_temp0, à cause de modifications plus récentes ou d\'un changement du projet.';
  }

  @override
  String projectSearchReplaceCompleteMaterialized(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fichiers aux remplacements non enregistrés sont restés ouverts dans des onglets',
      one:
          '$count fichier aux remplacements non enregistrés est resté ouvert dans un onglet',
    );
    return '$_temp0, pour pouvoir les récupérer.';
  }

  @override
  String projectSearchReplaceCompleteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers ont été ignorés',
      one: '$count fichier a été ignoré',
    );
    return '$_temp0, car le contenu ou l\'appartenance au projet a changé.';
  }

  @override
  String projectSearchReplaceCompleteSummary(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount résultats enregistrés',
      one: '$matchCount résultat enregistré',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount fichiers',
      one: '$fileCount fichier',
    );
    return '$_temp0 dans $_temp1.';
  }

  @override
  String get projectSearchReplaceCompleteTitle => 'Remplacement terminé';

  @override
  String projectSearchReplaceConfirmBody(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount résultats',
      one: '$matchCount résultat',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount fichiers',
      one: '$fileCount fichier',
    );
    return 'Remplacer $_temp0 dans $_temp1 ? Les fichiers concernés du projet seront enregistrés. Pour revenir en arrière, utilisez « Annuler » dans l\'un de ces fichiers.';
  }

  @override
  String get projectSearchReplaceConfirmButton => 'Tout remplacer';

  @override
  String projectSearchReplaceConfirmExcluded(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount résultats en recherche seule',
      one: '$matchCount résultat en recherche seule',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount fichiers',
      one: '$fileCount fichier',
    );
    return '$_temp0 dans $_temp1 : aucun changement.';
  }

  @override
  String get projectSearchReplaceConfirmTitle => 'Tout remplacer';

  @override
  String get projectSearchReplaceOnlyStandalone =>
      'Tous les résultats sont dans des fichiers en recherche seule : « Tout remplacer » n\'est pas disponible.';

  @override
  String get projectSearchReplacePreflightFailed =>
      '« Tout remplacer » n\'a pas pu commencer, car au moins un fichier n\'a pas passé les contrôles préalables. Rien n\'a été modifié.';

  @override
  String get projectSearchReplacementHint => 'Remplacer';

  @override
  String get projectSearchReplacing => 'Remplacement…';

  @override
  String get projectSearchScopeLabel => 'Portée';

  @override
  String get projectSearchScopeOpenTabs => 'Onglets de texte ouverts';

  @override
  String get projectSearchScopeProjectFiles => 'Fichiers du projet';

  @override
  String get projectSearchSearching => 'Recherche…';

  @override
  String get projectSearchStandaloneIndicator => 'Recherche seule';

  @override
  String get projectSearchStandaloneTooltip =>
      'Ce fichier ne fait pas partie du projet chargé. Vous pouvez l\'ouvrir et aller aux résultats, mais « Tout remplacer » ne le modifiera pas et ne l\'enregistrera pas.';

  @override
  String projectSearchSummary(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount résultats',
      one: '$matchCount résultat',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount fichiers',
      one: '$fileCount fichier',
    );
    return '$_temp0 dans $_temp1';
  }

  @override
  String get projectSearchTitle => 'Chercher dans les fichiers';

  @override
  String get projectSearchToggleReplaceTooltip =>
      'Afficher ou masquer le remplacement';

  @override
  String get projectTreeCloseProjectTooltip => 'Fermer le projet';

  @override
  String get projectTreeCollapseSidebarTooltip => 'Replier l\'arbre du projet';

  @override
  String get projectTreeCoordinateSystems => 'Systèmes de coordonnées…';

  @override
  String projectTreeCopyPaths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $count paths',
      one: 'Copy path',
    );
    return '$_temp0';
  }

  @override
  String get projectTreeCreateMissingFile => 'Créer le fichier';

  @override
  String projectTreeCreateMissingFileFailed(Object path, Object error) {
    return 'Impossible de créer $path : $error';
  }

  @override
  String get projectTreeEmptyState => 'Aucun projet ouvert';

  @override
  String get projectTreeEquateStations => 'Égaler des stations…';

  @override
  String projectTreeErrorSummary(int count) {
    return 'Erreurs du projet : $count';
  }

  @override
  String projectTreeErrorSummaryLine(String file, String message) {
    return '$file: $message';
  }

  @override
  String get projectTreeExpandSidebarTooltip => 'Déplier l\'arbre du projet';

  @override
  String get projectTreeFixStation => 'Fixer une station…';

  @override
  String projectTreeIncludeAlreadyIncluded(Object file) {
    return '$file est déjà inclus à cet endroit.';
  }

  @override
  String get projectTreeIncludeAnyway => 'Inclure quand même';

  @override
  String get projectTreeIncludeExistingChooseSeveral => 'En choisir plusieurs…';

  @override
  String get projectTreeIncludeExistingFileAfter =>
      'Inclure un fichier existant après';

  @override
  String get projectTreeIncludeExistingFileBefore =>
      'Inclure un fichier existant avant';

  @override
  String get projectTreeIncludeExistingFileInside =>
      'Inclure un fichier existant à l\'intérieur';

  @override
  String get projectTreeIncludeExistingMore => 'Plus…';

  @override
  String get projectTreeIncludeExistingPickerFilterHint => 'Filtrer';

  @override
  String projectTreeIncludeExistingPickerInclude(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inclure $count fichiers',
      one: 'Inclure 1 fichier',
      zero: 'Inclure',
    );
    return '$_temp0';
  }

  @override
  String get projectTreeIncludeExistingPickerSelectAll =>
      'Sélectionner tous les fichiers affichés';

  @override
  String get projectTreeIncludeExistingPickerTitle =>
      'Inclure un fichier existant';

  @override
  String projectTreeIncludeFileMissing(Object file) {
    return '$file n\'existe plus.';
  }

  @override
  String projectTreeIncludeIn(Object file) {
    return 'Inclure dans $file';
  }

  @override
  String get projectTreeIncludeInMenu => 'Inclure dans…';

  @override
  String get projectTreeIncludeNewFileAfter =>
      'Inclure un nouveau fichier après';

  @override
  String get projectTreeIncludeNewFileBefore =>
      'Inclure un nouveau fichier avant';

  @override
  String get projectTreeIncludeNewFileInside =>
      'Inclure un nouveau fichier à l\'intérieur';

  @override
  String projectTreeIncludeNoDefaultPlace(Object file) {
    return '$file n\'a pas d\'emplacement par défaut dans le projet : utilisez « Inclure dans… ».';
  }

  @override
  String projectTreeIncludeScrapClashMessage(Object file, Object ids) {
    return '$file a des scraps dont les ID sont déjà utilisés à l\'endroit où il serait inclus : $ids. Therion signalera une erreur tant qu\'ils ne sont pas renommés. Voulez-vous l\'inclure quand même ?';
  }

  @override
  String get projectTreeIncludeScrapClashTitle => 'ID de scrap déjà utilisés';

  @override
  String projectTreeIncludeSeveralAtDefaultPlaces(int count) {
    return 'Inclure $count fichiers, chacun à son emplacement par défaut';
  }

  @override
  String projectTreeIncludeSeveralIn(int count, Object file) {
    return 'Inclure $count fichiers dans $file';
  }

  @override
  String projectTreeIncludeTargetSurvey(Object survey, Object file) {
    return 'survey $survey ($file)';
  }

  @override
  String get projectTreeJoin => 'Raccorder…';

  @override
  String get projectTreeJoins => 'Raccords…';

  @override
  String get projectTreeNewFileAlreadyIncluded =>
      'Ce fichier est déjà inclus ici.';

  @override
  String get projectTreeNewFileChooseFolderDialogTitle =>
      'Choisissez où créer le fichier';

  @override
  String projectTreeNewFileCreateFailed(Object error) {
    return 'Impossible de créer le fichier : $error';
  }

  @override
  String projectTreeNewFileDialogTitle(Object extension) {
    return 'Nouveau fichier $extension';
  }

  @override
  String get projectTreeNewFileExists =>
      'Un fichier ou un dossier porte déjà ce nom ici.';

  @override
  String get projectTreeNewFileFolderLabel => 'Dossier';

  @override
  String projectTreeNewFileIncludeLine(
    Object line,
    Object file,
    int lineNumber,
  ) {
    return 'Ajoute « $line » dans $file, à la ligne $lineNumber.';
  }

  @override
  String projectTreeNewFileIncludeLineUnsaved(Object file) {
    return 'Vous devrez ensuite enregistrer $file pour que Therion lise le nouveau fichier.';
  }

  @override
  String get projectTreeNewFileNameLabel => 'Nom du fichier';

  @override
  String get projectTreeNewFileNoPlace =>
      'La ligne d\'inclusion ne peut pas aller ici.';

  @override
  String get projectTreeNewFileProjectChanged =>
      'Le projet a changé entre-temps. Réessayez.';

  @override
  String projectTreeNewFileScrapID(Object scrapID) {
    return 'Son scrap : $scrapID';
  }

  @override
  String get projectTreeNewFileToBeCreated => 'Fichier à créer :';

  @override
  String get projectTreeNewProjectBrowse => 'Parcourir…';

  @override
  String get projectTreeNewProjectButton => 'Nouveau projet';

  @override
  String get projectTreeNewProjectChooseLocationDialogTitle =>
      'Choisissez le dossier du projet';

  @override
  String projectTreeNewProjectCreateFailed(Object error) {
    return 'Impossible de créer le projet : $error';
  }

  @override
  String get projectTreeNewProjectCreateFolder => 'Créer un dossier';

  @override
  String projectTreeNewProjectCreateFolderFailed(Object error) {
    return 'Impossible de créer le dossier : $error';
  }

  @override
  String projectTreeNewProjectCreateFolderIn(Object folder) {
    return 'Dans $folder';
  }

  @override
  String get projectTreeNewProjectFilesToBeCreated => 'Fichiers à créer :';

  @override
  String projectTreeNewProjectFolderClashes(Object files) {
    return 'Le dossier contient déjà $files.';
  }

  @override
  String get projectTreeNewProjectFolderLabel => 'Dossier du projet';

  @override
  String get projectTreeNewProjectFolderMissing => 'Le dossier n\'existe pas.';

  @override
  String get projectTreeNewProjectFolderNameHelper =>
      'Le nom du dossier est aussi le nom du projet.';

  @override
  String get projectTreeNewProjectFolderNameLabel => 'Nom du dossier';

  @override
  String get projectTreeNewProjectFolderNameTaken =>
      'Un fichier ou un dossier porte déjà ce nom ici.';

  @override
  String get projectTreeNewProjectNameEmpty => 'Entrez un nom.';

  @override
  String get projectTreeNewProjectNameInvalidCharacters =>
      'Utilisez seulement des lettres sans accent, des chiffres, « _ » et « - ».';

  @override
  String get projectTreeNewProjectNameLabel => 'Nom du projet';

  @override
  String get projectTreeNewProjectNameStartsWithDash =>
      'Le nom ne peut pas commencer par « - ».';

  @override
  String projectTreeNewProjectNameTooLong(Object max) {
    return '$max caractères au maximum.';
  }

  @override
  String get projectTreeNewProjectNoFolder =>
      'Aucun dossier choisi. Choisissez-en un avec « Parcourir… » ou « Créer un dossier ».';

  @override
  String get projectTreeNewTH2File => 'Fichier .th2…';

  @override
  String get projectTreeNewTHFile => 'Fichier .th…';

  @override
  String get projectTreeOpenContainingFolder => 'Open containing folder';

  @override
  String projectTreeOpenContainingFolderFailed(String folder) {
    return 'The folder couldn\'t be opened: $folder';
  }

  @override
  String get projectTreeOpenFolder => 'Open folder';

  @override
  String get projectTreeOpenProjectButton => 'Ouvrir un projet/fichier';

  @override
  String get projectTreeRecentProjectNotFound => 'Introuvable';

  @override
  String get projectTreeRecentProjectsCaption => 'Projets/fichiers récents';

  @override
  String get projectTreeRecentProjectsClear => 'Vider la liste';

  @override
  String get projectTreeRecentProjectsTooltip =>
      'Ouvrir un projet/fichier récent';

  @override
  String projectTreeRedoCommand(String command) {
    return 'Rétablir « $command »';
  }

  @override
  String get projectTreeRefreshProjectTooltip => 'Actualiser le projet';

  @override
  String get projectTreeRemoveFromProject => 'Retirer du projet';

  @override
  String projectTreeRemoveFromProjectMessage(String file) {
    return 'Therion ne lira plus $file. Le fichier reste sur le disque, et sa ligne est mise en commentaire.';
  }

  @override
  String projectTreeRemoveFromProjectMessageWithFiles(String file, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'les $count fichiers qu\'il lit',
      one: 'le fichier qu\'il lit',
    );
    return 'Therion ne lira plus $file, ni $_temp0. Les fichiers restent sur le disque, et la ligne est mise en commentaire.';
  }

  @override
  String get projectTreeRemoveFromProjectNoLine =>
      'Cette entrée n\'a pas de ligne d\'inclusion à mettre en commentaire.';

  @override
  String get projectTreeRemoveFromProjectRemove => 'Retirer';

  @override
  String get projectTreeRemoveFromProjectSaveAndRemove =>
      'Enregistrer et retirer';

  @override
  String projectTreeRemoveFromProjectStillRead(
    String file,
    String includingFile,
    int line,
  ) {
    return '$file est encore lu par $includingFile, ligne $line.';
  }

  @override
  String get projectTreeRemoveFromProjectTitle => 'Retirer du projet ?';

  @override
  String projectTreeRemoveFromProjectUnsaved(String files) {
    return 'Les modifications non enregistrées de $files sont d\'abord enregistrées.';
  }

  @override
  String get projectTreeRenameFile => 'Renommer un fichier…';

  @override
  String get projectTreeRenameScrap => 'Renommer un scrap…';

  @override
  String get projectTreeRenameStation => 'Renommer une station…';

  @override
  String get projectTreeRenameSurvey => 'Renommer un survey…';

  @override
  String get projectTreeRunTherionButton => 'Lancer Therion';

  @override
  String get projectTreeSearchHint => 'Filtrer l\'arbre';

  @override
  String get projectTreeSelectProjectDialogTitle =>
      'Choisissez un projet ou un fichier Therion';

  @override
  String get projectTreeShowByFolder => 'Show project tree by folder';

  @override
  String get projectTreeShowByProjectStructure =>
      'Show project tree by project structure';

  @override
  String get projectTreeTitle => 'Projet';

  @override
  String projectTreeUndoCommand(String command) {
    return 'Annuler « $command »';
  }

  @override
  String projectTreeUnincludedHeader(int count) {
    return 'Non inclus dans le projet ($count)';
  }

  @override
  String get projectTreeUnincludedRefresh => 'Actualiser';

  @override
  String get projectTreeUnincludedTooltip =>
      'Non inclus dans le projet : Therion ne lit pas ce fichier.';

  @override
  String get projectTreeUnincludedTruncated =>
      'Certains dossiers n\'ont pas été parcourus';

  @override
  String projectUndoBlockedMessage(String files) {
    return 'Aucun fichier n\'a été modifié. Ces fichiers ont changé depuis, ou n\'ont plus leur historique d\'annulation : $files.';
  }

  @override
  String projectUndoDialogAll(int count) {
    return 'Annuler dans les $count fichiers';
  }

  @override
  String projectUndoDialogFileRename(String oldName, String newName) {
    return '$oldName sera renommé aussitôt en $newName sur le disque.';
  }

  @override
  String projectUndoDialogFiles(int count) {
    return 'Cette commande a modifié $count fichiers :';
  }

  @override
  String get projectUndoDialogOnlyHere => 'Seulement dans ce fichier';

  @override
  String get projectUndoDialogPreviousChange =>
      'Annuler la modification précédente';

  @override
  String projectUndoDialogTitle(String command) {
    return 'Revenir sur « $command » dans tous ses fichiers ?';
  }

  @override
  String get projectUndoDialogUnsavedFiles =>
      'Ces fichiers changent aussi, sans être enregistrés :';

  @override
  String projectUndoFileKeepsNameMessage(String fileName) {
    return '$fileName garde son nom : un fichier qui le lit a changé depuis, ou son autre nom est déjà pris.';
  }

  @override
  String projectUndoFileNotRenamedMessage(String fileName) {
    return 'Rien n\'a été modifié, car $fileName n\'a pas pu être renommé sur le disque.';
  }

  @override
  String projectUndoKeepsFileNameMessage(String fileName) {
    return 'Seule la modification du texte de ce fichier a été annulée : $fileName garde son nom sur le disque.';
  }

  @override
  String get projectUndoNotNowMessage =>
      'Aucun fichier n\'a été modifié, car un fichier était en cours d\'utilisation. Réessayez.';

  @override
  String projectUndoOnlyHereMessage(String command, String files) {
    return 'La commande « $command » a été annulée seulement dans ce fichier. Ces fichiers ont changé depuis, ou n\'ont plus leur historique d\'annulation : $files.';
  }

  @override
  String get projectUndoRenameFileDialogButton =>
      'Annuler le changement de nom';

  @override
  String projectUndoRenameFileDialogTitle(String command) {
    return 'Revenir sur « $command » ?';
  }

  @override
  String get renameFileBusy =>
      'Le fichier n\'a pas été renommé, car Therion est en cours d\'exécution, ou un fichier est en cours de lecture ou d\'enregistrement. Réessayez ensuite.';

  @override
  String renameFileDialogTitle(String fileName) {
    return 'Renommer $fileName';
  }

  @override
  String get renameFileEmptyName => 'Entrez un nom.';

  @override
  String get renameFileInvalidName => 'Un fichier ne peut pas porter ce nom.';

  @override
  String renameFileLineNotUnderstood(String place) {
    return 'Mapiah ne peut pas modifier la ligne qui lit le fichier : $place.';
  }

  @override
  String get renameFileNameTaken =>
      'Ce dossier, ou le projet, a déjà un fichier ou un dossier de ce nom.';

  @override
  String get renameFileNewNameLabel => 'Nouveau nom';

  @override
  String renameFileNotInEncoding(String place) {
    return 'L\'encodage du fichier qui lit celui-ci ne permet pas d\'écrire ce nom : $place.';
  }

  @override
  String get renameFileNotParsed =>
      'Le fichier n\'a pas été renommé, car le projet n\'a pas pu être lu avec le nouveau nom.';

  @override
  String get renameFileNotRenameable =>
      'Ce fichier ne fait plus partie du projet.';

  @override
  String renameFileNotRenamedOnDisk(String error) {
    return 'Le fichier n\'a pas pu être renommé sur le disque : $error';
  }

  @override
  String get renameFileOtherKind =>
      'Le nom d\'un fichier de configuration ne peut pas finir par .th ou .th2 : Mapiah le prendrait pour un fichier d\'une autre nature.';

  @override
  String renameFileReadsAnotherFile(String place) {
    return 'Avec ce nom, Therion lirait le mauvais fichier dans $place, à cause des dossiers où il cherche.';
  }

  @override
  String get renameFileSameName => 'Le fichier porte déjà ce nom.';

  @override
  String get renameFileUnsaved =>
      'Les fichiers modifiés restent à enregistrer. Enregistrez-les : d\'ici là, le projet sur le disque lit encore l\'ancien nom, et Therion ne trouvera pas le fichier.';

  @override
  String get renameLookingForChanges => 'Recherche des modifications…';

  @override
  String get renameScrapDialogTitle => 'Renommer un scrap';

  @override
  String get renameScrapEndscrapWarning =>
      'Therion n\'accepte pas cet ID sur la ligne endscrap : il en sera retiré. Rien d\'autre n\'en dépend.';

  @override
  String get renameScrapFailed => 'Le scrap n\'a pas pu être renommé.';

  @override
  String renameScrapIDTaken(String kind, String place) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'area': 'Une aire',
      'centreline': 'Une centreline',
      'line': 'Une ligne',
      'map': 'Une map',
      'point': 'Un point',
      'scrap': 'Un scrap',
      'station': 'Une station',
      'survey': 'Un survey',
      'other': 'Un autre objet',
    });
    return '$_temp0 du même survey a déjà cet ID : $place.';
  }

  @override
  String get renameScrapInvalidID =>
      'Therion n\'accepte pas cet ID : utilisez des lettres sans accents, des chiffres, _, - et /, et, après le premier caractère, aussi \', *, +, la virgule et le point.';

  @override
  String get renameScrapNewIDHelper =>
      'Seulement l\'ID du scrap lui-même : le scrap reste à sa place.';

  @override
  String get renameScrapNewIDLabel => 'Nouvel ID';

  @override
  String get renameScrapNoReferences =>
      'Les fichiers du projet ne contiennent pas ce scrap.';

  @override
  String get renameScrapSameID => 'Le scrap a déjà cet ID.';

  @override
  String get renameScrapScrapLabel => 'Scrap';

  @override
  String get renameScrapUnknownScrap => 'Aucun scrap du projet n\'a cet ID.';

  @override
  String get renameStationConfirmMerge => 'Renommer quand même';

  @override
  String get renameStationDialogTitle => 'Renommer une station';

  @override
  String get renameStationFailed => 'La station n\'a pas pu être renommée.';

  @override
  String get renameStationInvalidName =>
      'Therion n\'accepte pas ce nom : utilisez des lettres, des chiffres, _, - et /, et, après le premier caractère, aussi \', *, +, la virgule et le point.';

  @override
  String renameStationMerges(Object station) {
    return '$station existe déjà : avec ce nom, les deux stations n\'en font plus qu\'une.';
  }

  @override
  String get renameStationNewNameHelper =>
      'Sans le survey : la station reste dans son survey.';

  @override
  String get renameStationNewNameLabel => 'Nouveau nom';

  @override
  String get renameStationNoReferences =>
      'Aucun fichier du projet ne cite cette station.';

  @override
  String renameStationPrefixMismatch(Object file) {
    return '$file ajoute un préfixe ou un suffixe station-names que ce nom n\'a pas.';
  }

  @override
  String renameStationPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications :',
      one: '1 modification :',
    );
    return '$_temp0';
  }

  @override
  String get renameStationRenameButton => 'Renommer';

  @override
  String get renameStationSameName => 'La station porte déjà ce nom.';

  @override
  String get renameStationStationLabel => 'Station';

  @override
  String renameStationTH2NotLoaded(Object file) {
    return '$file n\'a pas pu être lu.';
  }

  @override
  String renameStationTH2TextHasProblems(Object file) {
    return '$file est en mode texte et contient des problèmes : corrigez-les, puis renommez de nouveau.';
  }

  @override
  String get renameStationUnknownStation =>
      'Aucune station du projet ne porte ce nom.';

  @override
  String get renameStationUnsaved =>
      'Les fichiers modifiés restent à enregistrer.';

  @override
  String get renameSurveyDialogTitle => 'Renommer un survey';

  @override
  String get renameSurveyFailed => 'Le survey n\'a pas pu être renommé.';

  @override
  String get renameSurveyInvalidName =>
      'Therion n\'accepte pas ce nom : utilisez des lettres sans accents, des chiffres, _ et /, et, après le premier caractère, aussi -.';

  @override
  String get renameSurveyNewNameHelper =>
      'Seulement le nom du survey lui-même : le survey reste à sa place.';

  @override
  String get renameSurveyNoReferences =>
      'Les fichiers du projet ne contiennent pas ce survey.';

  @override
  String get renameSurveySameName => 'Le survey porte déjà ce nom.';

  @override
  String get renameSurveySiblingExists =>
      'Un autre survey au même endroit porte déjà ce nom.';

  @override
  String get renameSurveySurveyLabel => 'Survey';

  @override
  String get renameSurveyUnknownSurvey =>
      'Aucun survey du projet ne porte ce nom.';

  @override
  String get telemetryConsentDialogAccept => 'Oui, participer';

  @override
  String get telemetryConsentDialogBody =>
      'Mapiah peut collecter des données d\'utilisation anonymes et agrégées pour aider à améliorer l\'application. Il ne collecte et ne transmet jamais d\'information personnelle, de contenu de fichier ni de donnée qui permette de vous identifier. Vous pouvez changer ce choix à tout moment dans les réglages.';

  @override
  String get telemetryConsentDialogDecline => 'Non merci';

  @override
  String get telemetryConsentDialogLearnMore =>
      'En savoir plus sur les données collectées';

  @override
  String get telemetryConsentDialogTitle => 'Aider à améliorer Mapiah';

  @override
  String get telemetrySettingsReviewLink =>
      'Revoir le détail de la télémétrie et votre accord';

  @override
  String get telemetrySettingsSectionTitle => 'Télémétrie';

  @override
  String get telemetrySettingsToggleLabel =>
      'Partager des données d\'utilisation anonymes';

  @override
  String get textEditorCompletionKindAreaType => 'type d\'aire';

  @override
  String get textEditorCompletionKindFile => 'fichier';

  @override
  String get textEditorCompletionKindFirstLinePoint => 'premier point';

  @override
  String get textEditorCompletionKindFolder => 'dossier';

  @override
  String get textEditorCompletionKindKeyword => 'mot-clé';

  @override
  String get textEditorCompletionKindLastLinePoint => 'dernier point';

  @override
  String get textEditorCompletionKindLayout => 'layout';

  @override
  String get textEditorCompletionKindLineId => 'ID de ligne';

  @override
  String get textEditorCompletionKindLineMark => 'repère';

  @override
  String get textEditorCompletionKindLineType => 'type de ligne';

  @override
  String get textEditorCompletionKindMap => 'map';

  @override
  String get textEditorCompletionKindOption => 'option';

  @override
  String get textEditorCompletionKindPointId => 'ID de point';

  @override
  String get textEditorCompletionKindPointType => 'type de point';

  @override
  String get textEditorCompletionKindScrap => 'scrap';

  @override
  String get textEditorCompletionKindStation => 'station';

  @override
  String get textEditorCompletionKindSurvey => 'survey';

  @override
  String get textEditorCompletionKindValue => 'valeur';

  @override
  String get textEditorEmptyHint => 'Fichier vide';

  @override
  String get textEditorFindCaseSensitiveTooltip => 'Respecter la casse';

  @override
  String get textEditorFindCloseTooltip => 'Fermer la barre de recherche';

  @override
  String get textEditorFindHint => 'Chercher';

  @override
  String textEditorFindMatchCount(int current, int total) {
    return '$current/$total';
  }

  @override
  String get textEditorFindNextTooltip => 'Résultat suivant';

  @override
  String get textEditorFindPreviousTooltip => 'Résultat précédent';

  @override
  String get textEditorFindToggleReplaceTooltip =>
      'Afficher ou masquer le remplacement';

  @override
  String get textEditorFindTooltip => 'Chercher';

  @override
  String get textEditorRedoTooltip => 'Rétablir';

  @override
  String get textEditorReplaceAllButton => 'Tout remplacer';

  @override
  String get textEditorReplaceButton => 'Remplacer';

  @override
  String get textEditorReplaceHint => 'Remplacer';

  @override
  String get textEditorRevertTooltip =>
      'Abandonner les modifications non enregistrées';

  @override
  String get textEditorSaveTooltip => 'Enregistrer le fichier';

  @override
  String get textEditorTabLoadFailedMessage =>
      'Impossible de charger le fichier';

  @override
  String get textEditorTabSaveAs => 'Enregistrer sous';

  @override
  String get textEditorTabSaveAsDestinationCollision =>
      'Ce chemin est déjà ouvert ou fait déjà partie du projet.';

  @override
  String get textEditorTabSaveAsDialogTitle => 'Enregistrer le fichier sous';

  @override
  String get textEditorToggleComment => 'Mettre en commentaire ou rétablir';

  @override
  String get textEditorUndoTooltip => 'Annuler';

  @override
  String get th2ActiveScrapCantBeHiddenTooltip =>
      'Le scrap actif ne peut pas être masqué';

  @override
  String get th2BrokenFileCopyPath => 'Copier le chemin';

  @override
  String get th2BrokenFileDetails => 'Détails';

  @override
  String get th2BrokenFileEditAsText => 'Modifier comme texte';

  @override
  String get th2BrokenFileEditAsTextTooltip => 'Modifier comme texte';

  @override
  String get th2BrokenFileExplanation =>
      'Ce fichier contient des erreurs de structure ou d\'analyse : Mapiah ne peut pas l\'afficher sur le canevas. Corrigez-le avec « Modifier comme texte », ou dans un autre éditeur de texte, puis rechargez-le.';

  @override
  String th2BrokenFileTextInvalidEncodingMessage(
    String filename,
    String encoding,
  ) {
    return '$filename n\'est pas un texte $encoding valide : il ne peut pas être modifié ici. Dans un autre éditeur, convertissez-le en $encoding, ou ajoutez ou corrigez sa ligne encoding pour qu\'elle indique l\'encodage du fichier, puis rechargez-le.';
  }

  @override
  String th2BrokenFileTextUnknownEncodingMessage(
    String filename,
    String encoding,
  ) {
    return 'Mapiah ne connaît pas l\'encodage $encoding de $filename, et le fichier n\'est pas un texte UTF-8 valide : il ne peut pas être modifié ici. Dans un autre éditeur, indiquez l\'encodage du fichier sur sa ligne encoding, puis rechargez-le.';
  }

  @override
  String th2BrokenFileTextUnreadableMessage(String filename) {
    return 'Mapiah ne peut pas lire $filename comme un texte.';
  }

  @override
  String th2CreateTHIDsDoneMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ID créés.',
      one: '$count ID créé.',
    );
    return '$_temp0';
  }

  @override
  String get th2EditModeCanvasTooltip => 'Canevas';

  @override
  String get th2EditModeTextTooltip => 'Texte';

  @override
  String get th2ElementTreeAddScrap => 'Ajouter un scrap';

  @override
  String get th2ElementTreeBringForward => 'Avancer d\'un plan';

  @override
  String get th2ElementTreeBringToFront => 'Mettre au premier plan';

  @override
  String th2ElementTreeBrokenBadgeTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problèmes',
      one: '$count problème',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeBrokenFile =>
      'Fichier endommagé : corrigez-le avec « Modifier comme texte », ou hors de Mapiah puis rechargez-le';

  @override
  String get th2ElementTreeCopy => 'Copier';

  @override
  String get th2ElementTreeCreateAllTHIDs =>
      'Créer des ID pour tous les éléments';

  @override
  String get th2ElementTreeCreateScrapTHIDs => 'Créer des ID pour les éléments';

  @override
  String get th2ElementTreeCreateTHIDs => 'Créer des ID';

  @override
  String get th2ElementTreeCut => 'Couper';

  @override
  String get th2ElementTreeDelete => 'Supprimer';

  @override
  String th2ElementTreeDragCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeDrawingOrderTooltip =>
      'Les entrées suivent l\'ordre du fichier : comme dans Therion, la première est dessinée en dernier (au-dessus) et la dernière est dessinée en premier (tout en dessous).';

  @override
  String get th2ElementTreeDuplicate => 'Dupliquer';

  @override
  String get th2ElementTreeHide => 'Masquer';

  @override
  String get th2ElementTreeLoadError => 'Impossible de charger ce fichier';

  @override
  String get th2ElementTreeLoading => 'Chargement…';

  @override
  String th2ElementTreeMoreProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…et $count autres',
      one: '…et $count autre',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeMoveToScrap => 'Déplacer vers un scrap';

  @override
  String get th2ElementTreeOutsideProjectHeader =>
      'Fichiers ouverts hors du projet';

  @override
  String th2ElementTreeProblemLine(int lineNumber, String detail) {
    return 'Ligne $lineNumber : $detail';
  }

  @override
  String get th2ElementTreeReload => 'Recharger';

  @override
  String get th2ElementTreeRenameStation => 'Renommer une station…';

  @override
  String get th2ElementTreeScrapContainsSelection =>
      'Contient des éléments sélectionnés';

  @override
  String get th2ElementTreeScrapOptions => 'Options…';

  @override
  String get th2ElementTreeSendBackward => 'Reculer d\'un plan';

  @override
  String get th2ElementTreeSendToBack => 'Mettre à l\'arrière-plan';

  @override
  String get th2ElementTreeShow => 'Afficher';

  @override
  String th2ElementTreeWarningBadgeTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes que Therion lit autrement',
      one: '$count ligne que Therion lit autrement',
    );
    return '$_temp0';
  }

  @override
  String th2ElementTreeWarningLine(String sourceLine, String detail) {
    return '$sourceLine : $detail';
  }

  @override
  String get th2FileEditLoupeGripTooltip =>
      'Faites glisser pour déplacer la loupe. Double-cliquez pour la remettre dans le coin.';

  @override
  String get th2FileEditPageAddArea => 'Ajouter une aire';

  @override
  String th2FileEditPageAddAreaStatusBarMessage(Object type) {
    return 'Sélectionnez une ligne comme contour de la nouvelle aire $type';
  }

  @override
  String get th2FileEditPageAddElementOptions => 'Ajouter un élément';

  @override
  String get th2FileEditPageAddFreehandLine => 'Ajouter une ligne à main levée';

  @override
  String th2FileEditPageAddFreehandLineStatusBarMessage(Object type) {
    return 'Tracez à main levée une ligne $type, faite de segments droits';
  }

  @override
  String get th2FileEditPageAddImageButton => 'Ajouter une image';

  @override
  String get th2FileEditPageAddLine => 'Ajouter une ligne';

  @override
  String get th2FileEditPageAddLineSegments =>
      'Ajouter des segments entre les segments sélectionnés';

  @override
  String th2FileEditPageAddLineStatusBarMessage(Object type) {
    return 'Cliquez pour ajouter une ligne $type';
  }

  @override
  String th2FileEditPageAddLineToAreaStatusBarMessage(Object type) {
    return 'Sélectionnez une ligne comme contour de l\'aire $type sélectionnée';
  }

  @override
  String get th2FileEditPageAddPoint => 'Ajouter un point';

  @override
  String th2FileEditPageAddPointStatusBarMessage(Object type) {
    return 'Cliquez pour ajouter un point $type';
  }

  @override
  String get th2FileEditPageAddScrapButton => 'Ajouter un scrap';

  @override
  String get th2FileEditPageChangeImageTitle => 'Modifier les images';

  @override
  String get th2FileEditPageChangeImageTool => 'Images';

  @override
  String get th2FileEditPageConvertLineSegmentsToBezier =>
      'Convertir les segments en courbes de Bézier';

  @override
  String get th2FileEditPageConvertLineSegmentsToStraight =>
      'Convertir les segments en segments droits';

  @override
  String get th2FileEditPageCopyElements => 'Copier les éléments';

  @override
  String get th2FileEditPageCopyScrapButton => 'Copier le scrap';

  @override
  String get th2FileEditPageCreateMapConnectionLines =>
      'Créer des lignes de raccord de carte';

  @override
  String get th2FileEditPageCutElements => 'Couper les éléments';

  @override
  String get th2FileEditPageCutScrapButton => 'Couper le scrap';

  @override
  String get th2FileEditPageDeselectAllElements =>
      'Désélectionner tous les éléments';

  @override
  String get th2FileEditPageDeselectAllEndPoints =>
      'Désélectionner tous les points de ligne';

  @override
  String get th2FileEditPageDisableImageEditModeButton =>
      'Arrêter de modifier l\'image';

  @override
  String get th2FileEditPageDuplicateElements => 'Dupliquer les éléments';

  @override
  String get th2FileEditPageDuplicateScrapButton => 'Dupliquer le scrap';

  @override
  String get th2FileEditPageElementRotateStatusBarMessage =>
      'Mode rotation d\'éléments';

  @override
  String get th2FileEditPageEmptySelectionStatusBarMessage =>
      'Aucune sélection';

  @override
  String get th2FileEditPageEnableImageEditModeButton => 'Modifier l\'image';

  @override
  String get th2FileEditPageHelpDialogTitle => 'Aide de l\'éditeur de dessin';

  @override
  String get th2FileEditPageHideSelectedElements =>
      'Masquer les éléments sélectionnés';

  @override
  String get th2FileEditPageImageGridVisibilityTooltip =>
      'Afficher ou masquer la grille';

  @override
  String get th2FileEditPageImageMoveOverlayLabel => 'Déplacer';

  @override
  String get th2FileEditPageImageMoveStatusBarMessage =>
      'Mode transformation d\'image';

  @override
  String get th2FileEditPageImageRotateOverlayLabel => 'Tourner';

  @override
  String get th2FileEditPageImageRotateStatusBarMessage =>
      'Mode rotation d\'image';

  @override
  String get th2FileEditPageImageScaleOverlayLabel => 'Redimensionner';

  @override
  String get th2FileEditPageImageScaleStatusBarMessage =>
      'Mode redimensionnement d\'image';

  @override
  String get th2FileEditPageImageVisibilityTooltip =>
      'Afficher ou masquer l\'image';

  @override
  String get th2FileEditPageInteractiveSimplifyLines =>
      'Simplifier des lignes avec aperçu';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesCanvasToleranceLabel =>
      'Tolérance sur le canevas';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesDescription =>
      'Voyez le résultat sur les lignes sélectionnées pendant que vous réglez la méthode et l\'intensité de la simplification.';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesForceBezier =>
      'Imposer des courbes de Bézier';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesForceStraight =>
      'Imposer des segments droits';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesIntensityLabel =>
      'Intensité';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesKeepOriginal =>
      'Garder les types de segments d\'origine';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesMethodLabel => 'Méthode';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesScreenToleranceLabel =>
      'Tolérance équivalente à l\'écran';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusAfterLabel => 'Après';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusBeforeLabel =>
      'Avant';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusBezierLabel =>
      'Bézier';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusLabel =>
      'Nombre de segments';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusStraightLabel =>
      'Droits';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusTotalLabel => 'Total';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesTitle =>
      'Simplifier des lignes avec aperçu';

  @override
  String get th2FileEditPageJoinLinesAtCoincidingExtremities =>
      'Joindre les lignes aux extrémités communes';

  @override
  String get th2FileEditPageLoadImageButton => 'Charger une image';

  @override
  String th2FileEditPageLoadingFile(Object filename) {
    return 'Chargement du fichier $filename…';
  }

  @override
  String get th2FileEditPageMergeAreas => 'Fusionner les aires';

  @override
  String get th2FileEditPageMirrorElementsHorizontally =>
      'Retourner les éléments horizontalement';

  @override
  String get th2FileEditPageMirrorElementsVertically =>
      'Retourner les éléments verticalement';

  @override
  String get th2FileEditPageMirrorImageHorizontally =>
      'Retourner l\'image horizontalement';

  @override
  String get th2FileEditPageMirrorImageVertically =>
      'Retourner l\'image verticalement';

  @override
  String get th2FileEditPageNoRedoAvailable => 'Rien à rétablir';

  @override
  String get th2FileEditPageNoUndoAvailable => 'Rien à annuler';

  @override
  String get th2FileEditPageNodeEditTool => 'Modifier la ligne';

  @override
  String get th2FileEditPageOpenOptionWindow => 'Ouvrir la fenêtre des options';

  @override
  String get th2FileEditPageOptionTool => 'Modifier les options';

  @override
  String get th2FileEditPagePanToOtherLineEnd =>
      'Aller à l\'autre bout de la ligne';

  @override
  String get th2FileEditPagePanTool => 'Déplacer la vue';

  @override
  String get th2FileEditPagePasteElements => 'Coller les éléments';

  @override
  String th2FileEditPageRedo(Object redoDescription) {
    return 'Rétablir « $redoDescription »';
  }

  @override
  String get th2FileEditPageRemoveButton => 'Supprimer';

  @override
  String get th2FileEditPageRemoveImageButton => 'Supprimer l\'image';

  @override
  String get th2FileEditPageRemoveScrapButton => 'Supprimer le scrap';

  @override
  String get th2FileEditPageResetImageButton => 'Réinitialiser l\'image';

  @override
  String get th2FileEditPageReverseLine => 'Inverser le sens de la ligne';

  @override
  String get th2FileEditPageSave => 'Enregistrer';

  @override
  String get th2FileEditPageSaveAs => 'Enregistrer sous';

  @override
  String get th2FileEditPageSaveAsDialogTitle =>
      'Enregistrer le fichier .th2 sous';

  @override
  String get th2FileEditPageSearchSelectAddToSelection =>
      'Ajouter à la sélection';

  @override
  String get th2FileEditPageSearchSelectAll => 'Tous';

  @override
  String get th2FileEditPageSearchSelectAreas => 'Aires';

  @override
  String get th2FileEditPageSearchSelectButton => 'Chercher et sélectionner';

  @override
  String get th2FileEditPageSearchSelectByID => 'Par ID';

  @override
  String get th2FileEditPageSearchSelectByLineSegmentOption =>
      'Par option de segment de ligne';

  @override
  String get th2FileEditPageSearchSelectByOption => 'Par option';

  @override
  String get th2FileEditPageSearchSelectBySubtype => 'Par sous-type';

  @override
  String get th2FileEditPageSearchSelectByType => 'Par type';

  @override
  String get th2FileEditPageSearchSelectCancel => 'Annuler';

  @override
  String get th2FileEditPageSearchSelectLines => 'Lignes';

  @override
  String th2FileEditPageSearchSelectMatchCount(Object count) {
    return 'Éléments trouvés : $count';
  }

  @override
  String get th2FileEditPageSearchSelectOptionSet => 'Définie';

  @override
  String get th2FileEditPageSearchSelectOptionUndefined => 'Indifférent';

  @override
  String get th2FileEditPageSearchSelectOptionUnset => 'Non définie';

  @override
  String get th2FileEditPageSearchSelectPoints => 'Points';

  @override
  String get th2FileEditPageSearchSelectRemoveFromSelection =>
      'Retirer de la sélection';

  @override
  String get th2FileEditPageSearchSelectReset => 'Réinitialiser';

  @override
  String get th2FileEditPageSearchSelectSetSelection =>
      'Remplacer la sélection';

  @override
  String get th2FileEditPageSearchSelectTitle => 'Chercher et sélectionner';

  @override
  String get th2FileEditPageSelectAllElements =>
      'Sélectionner tous les éléments';

  @override
  String get th2FileEditPageSelectAllEndPoints =>
      'Sélectionner tous les points de ligne';

  @override
  String get th2FileEditPageSelectTool => 'Sélectionner';

  @override
  String get th2FileEditPageSelectionWindowZoomStatusBarMessage =>
      'Faites glisser pour tracer le rectangle de zoom';

  @override
  String get th2FileEditPageShowAllHiddenElements =>
      'Afficher tous les éléments masqués';

  @override
  String get th2FileEditPageSimplifyLines => 'Simplifier les lignes';

  @override
  String get th2FileEditPageSimplifyLinesForcingBezier =>
      'Simplifier les lignes en courbes de Bézier';

  @override
  String get th2FileEditPageSimplifyLinesForcingStraight =>
      'Simplifier les lignes en segments droits';

  @override
  String get th2FileEditPageSmoothLineSegments =>
      'Changer l\'option de lissage des segments de ligne';

  @override
  String get th2FileEditPageSnapButton => 'Aimantation';

  @override
  String get th2FileEditPageSplitLineAtSelectedEndPoints =>
      'Couper aux points de ligne sélectionnés';

  @override
  String get th2FileEditPageSplitLinesAtCrossings =>
      'Couper les lignes sélectionnées à leurs croisements';

  @override
  String get th2FileEditPageToggleAllGridsVisibilityHideAllTooltip =>
      'Masquer toutes les grilles';

  @override
  String get th2FileEditPageToggleAllGridsVisibilityShowAllTooltip =>
      'Afficher toutes les grilles';

  @override
  String get th2FileEditPageToggleAllImagesVisibilityHideAllTooltip =>
      'Masquer toutes les images';

  @override
  String get th2FileEditPageToggleAllImagesVisibilityShowAllTooltip =>
      'Afficher toutes les images';

  @override
  String get th2FileEditPageToggleAllScrapsVisibilityHideOthersTooltip =>
      'Masquer tous les scraps sauf l\'actif';

  @override
  String get th2FileEditPageToggleAllScrapsVisibilityShowAllTooltip =>
      'Afficher tous les scraps';

  @override
  String get th2FileEditPageToggleCloseOption =>
      'Changer l\'option de fermeture des lignes sélectionnées';

  @override
  String get th2FileEditPageToggleDirectionTicks =>
      'Afficher ou masquer le sens des lignes non sélectionnées';

  @override
  String get th2FileEditPageToggleLoupe => 'Afficher ou masquer la loupe';

  @override
  String get th2FileEditPageToggleScrapVisibilityTooltip =>
      'Afficher ou masquer le scrap';

  @override
  String get th2FileEditPageToggleSlopeBorderOption =>
      'Changer l\'option de bordure des lignes de talus sélectionnées';

  @override
  String get th2FileEditPageToggleSnap =>
      'Activer ou désactiver l\'aimantation';

  @override
  String get th2FileEditPageToggleVisibilityOption =>
      'Changer l\'option de visibilité des éléments sélectionnés';

  @override
  String th2FileEditPageUndo(Object undoDescription) {
    return 'Annuler « $undoDescription »';
  }

  @override
  String get th2FileEditPageZoomIn => 'Agrandir';

  @override
  String get th2FileEditPageZoomOneToOne => 'Zoom 1:1';

  @override
  String get th2FileEditPageZoomOptions => 'Options de zoom';

  @override
  String get th2FileEditPageZoomOut => 'Réduire';

  @override
  String get th2FileEditPageZoomOutFile => 'Voir tout le fichier';

  @override
  String get th2FileEditPageZoomOutScrap => 'Voir tout le scrap';

  @override
  String get th2FileEditPageZoomToSelection => 'Agrandir la sélection';

  @override
  String get th2FileEditPageZoomToSelectionWindow =>
      'Tracer un rectangle de zoom';

  @override
  String get th2FilePickSVGHeightLabel => 'Hauteur';

  @override
  String get th2FilePickSVGImportErrorTitle =>
      'Impossible d\'importer l\'image SVG';

  @override
  String get th2FilePickSVGInvalidDimensionError =>
      'Entrez une valeur supérieure à zéro';

  @override
  String get th2FilePickSVGMissingMetadataBody =>
      'Ce fichier SVG n\'a ni viewBox ni width/height. Entrez la largeur et la hauteur de l\'image pour continuer l\'importation.';

  @override
  String get th2FilePickSVGMissingMetadataLabel => 'Métadonnées absentes';

  @override
  String get th2FilePickSVGViewBoxLabel => 'viewBox';

  @override
  String get th2FilePickSVGWidthHeightLabel => 'width/height';

  @override
  String get th2FilePickSVGWidthLabel => 'Largeur';

  @override
  String get th2FilePickSelectImageFile => 'Choisissez un fichier image';

  @override
  String get th2FileProblemInvalidBorderReference =>
      'Le contour de l\'aire ne désigne pas une ligne valide';

  @override
  String get th2FileProblemMissingEndarea => 'Aire sans endarea';

  @override
  String get th2FileProblemMissingEndline => 'Ligne sans endline';

  @override
  String get th2FileProblemMissingEndscrap => 'Scrap sans endscrap';

  @override
  String get th2FileProblemParseError =>
      'Contenu TH2 non reconnu ou non valide';

  @override
  String get th2FileProblemPlaOutsideScrap =>
      'Point, ligne ou aire hors d\'un scrap';

  @override
  String get th2FileProblemRepeatedID =>
      'Cet ID est déjà utilisé dans le fichier';

  @override
  String get th2FileProblemScrapInsideScrap =>
      'Scrap à l\'intérieur d\'un autre scrap';

  @override
  String get th2FileProblemStrayEndscrap => 'endscrap sans scrap ouvert';

  @override
  String get th2FilePropertiesPageClose => 'Fermer';

  @override
  String get th2FilePropertiesPageEncodingDescription =>
      'L\'encodage des caractères utilisé pour enregistrer le fichier. Le changer ne convertit pas le contenu existant ; cela change seulement la façon d\'écrire le fichier.';

  @override
  String get th2FilePropertiesPageEncodingLabel => 'Encodage';

  @override
  String get th2FilePropertiesPageTitle => 'Propriétés du fichier';

  @override
  String get th2FileTabsPageCloseTabTooltip => 'Fermer le fichier';

  @override
  String get th2FileTabsPagePropertiesTabTooltip => 'Propriétés du fichier';

  @override
  String get th2FileWarningCommentStart =>
      'Therion lit autrement le commentaire de cette ligne : un commentaire commence seulement à un # placé au début d\'un mot, hors des guillemets et des crochets.';

  @override
  String get th2FileWarningEndscrapID =>
      'Therion n\'accepte pas l\'ID de cette ligne endscrap : ce doit être l\'ID de son scrap, avec seulement des lettres sans accents, des chiffres, _, / et -. Vous pouvez aussi l\'omettre.';

  @override
  String get th2FileWarningNameCase =>
      'Therion reconnaît les commandes et les noms d\'option seulement en minuscules : il n\'en reconnaît pas un sur cette ligne, que Mapiah lit quelle que soit la casse.';

  @override
  String get th2FileWarningNonAsciiSpace =>
      'Pour Therion, une espace insécable, ou une autre espace non ASCII, n\'est pas un séparateur : elle fait partie du mot. Il découpe donc autrement les mots de cette ligne.';

  @override
  String get th2FileWarningQuoteInName =>
      'Therion n\'accepte pas de guillemet double dans un nom de station ni dans une référence de scrap.';

  @override
  String get th2FileWarningValueCase =>
      'Therion reconnaît les valeurs d\'options comme -align, -clip ou smooth seulement en minuscules : il en refuse une sur cette ligne, que Mapiah lit quelle que soit la casse.';

  @override
  String th2MoveRejectedAreaBorderNotLine(String area) {
    return '$area a une référence de contour qui n\'est pas une ligne';
  }

  @override
  String th2MoveRejectedAreaBorderShared(String line, String area) {
    return 'Le contour $line délimite aussi $area ; déplacez ensemble toutes les aires qui utilisent ce contour';
  }

  @override
  String th2MoveRejectedAreaBorderWrongScrap(String line) {
    return 'Le contour $line est dans un autre scrap';
  }

  @override
  String get th2MoveRejectedCrossFile =>
      'Vous pouvez déplacer des éléments seulement à l\'intérieur de leur fichier';

  @override
  String get th2MoveRejectedDrawablePlacement =>
      'Les points, les lignes et les aires doivent être dans un scrap';

  @override
  String get th2MoveRejectedGeneric => 'Impossible de placer ici';

  @override
  String th2MoveRejectedLineBorderShared(String line, String area) {
    return '$line délimite $area ; déplacez ensemble toutes les aires qui utilisent ce contour';
  }

  @override
  String get th2MoveRejectedMixedScrapsAndDrawables =>
      'Vous ne pouvez pas déplacer des scraps avec des points, des lignes ou des aires';

  @override
  String get th2MoveRejectedScrapPlacement =>
      'Vous pouvez placer un scrap seulement parmi d\'autres scraps';

  @override
  String th2SaveAsTargetOpenEmptiedMessage(String filename) {
    return '$filename est ouvert dans un autre onglet : il n\'a pas été remplacé. Mais la fenêtre de choix de fichier l\'a vidé, et Mapiah n\'a pas pu le rétablir.';
  }

  @override
  String th2SaveAsTargetOpenMessage(String filename) {
    return '$filename est ouvert dans un autre onglet : il n\'a pas été remplacé.';
  }

  @override
  String get th2TextCantApplyBanner =>
      'Le texte contient des problèmes et ne peut pas être appliqué. Corrigez les lignes signalées, ou abandonnez les modifications du texte.';

  @override
  String get th2TextDiagnosticAddedEnding =>
      'Un saut de ligne sera ajouté à la fin de cette ligne';

  @override
  String th2TextDiagnosticAddedLine(String text) {
    return 'Du texte sera ajouté près de cette ligne :\n$text';
  }

  @override
  String get th2TextDiagnosticGenericRewrite => 'Ce texte sera écrit autrement';

  @override
  String th2TextDiagnosticMovedSetting(int line) {
    return 'Ce réglage sera déplacé à la ligne $line';
  }

  @override
  String get th2TextDiagnosticRemovedBorderOfShortLine =>
      'Ce contour d\'aire désigne une ligne supprimée : il sera supprimé';

  @override
  String get th2TextDiagnosticRemovedDuplicateLinePoint =>
      'Ce point de ligne en double sera supprimé';

  @override
  String get th2TextDiagnosticRemovedEmptyArea =>
      'Cette aire n\'a pas de contour : elle sera supprimée';

  @override
  String get th2TextDiagnosticRemovedShortLine =>
      'Cette ligne a moins de deux points : elle sera supprimée';

  @override
  String get th2TextDiagnosticRewrittenLine => 'Cette ligne sera réécrite';

  @override
  String th2TextDiagnosticUnencodableCharacter(String encoding) {
    return 'Caractère impossible à écrire dans l\'encodage $encoding';
  }

  @override
  String get th2TextDiagnosticUnreadableText => 'Le texte n\'a pas pu être lu';

  @override
  String get th2TextDiagnosticUnsupportedLineEnding =>
      'Fin de ligne non prise en charge : un retour chariot sans saut de ligne';

  @override
  String get th2TextDiagnosticValidationFailed =>
      'Le texte n\'a pas pu être vérifié';

  @override
  String get th2TextDiscardChangesButton =>
      'Abandonner les modifications du texte';

  @override
  String get th2TextEditorDiscardTooltip =>
      'Abandonner les modifications du texte';

  @override
  String get th2TextEditorReopenFailedMessage =>
      'L\'éditeur de texte n\'a pas pu se rouvrir : Mapiah est revenu au canevas. Rien n\'est perdu ; appuyez sur F2 pour modifier de nouveau le texte.';

  @override
  String get th2TextKeepEditingButton => 'Continuer à modifier';

  @override
  String get th2TextLeaveBrokenFileTooltip => 'Quitter le mode texte';

  @override
  String get th2TextShownByHistoryMessage =>
      'Cette étape du texte contient des erreurs : Mapiah affiche donc le texte au lieu du dessin. Continuez à annuler ou à rétablir : le dessin revient dès que le texte n\'a plus d\'erreurs.';

  @override
  String get th2TextUnsupportedLineEndingMessage =>
      'Ce fichier contient un retour chariot sans saut de ligne, que l\'éditeur de texte ne prend pas en charge.';

  @override
  String get thAreaBedrock => 'Roche-mère';

  @override
  String get thAreaBlocks => 'Blocs';

  @override
  String get thAreaClay => 'Argile';

  @override
  String get thAreaDebris => 'Cailloutis';

  @override
  String get thAreaFlowstone => 'Coulée de calcite';

  @override
  String get thAreaIce => 'Glace';

  @override
  String get thAreaMoonmilk => 'Mondmilch';

  @override
  String get thAreaMudcrack => 'Fentes de dessiccation';

  @override
  String get thAreaPebbles => 'Galets';

  @override
  String get thAreaPillar => 'Colonne';

  @override
  String get thAreaPillarWithCurtains => 'Colonne avec draperies';

  @override
  String get thAreaPillars => 'Colonnes';

  @override
  String get thAreaPillarsWithCurtains => 'Colonnes avec draperies';

  @override
  String get thAreaSand => 'Sable';

  @override
  String get thAreaSnow => 'Neige';

  @override
  String get thAreaStalactite => 'Stalactite';

  @override
  String get thAreaStalactiteStalagmite => 'Stalactite-stalagmite';

  @override
  String get thAreaStalagmite => 'Stalagmite';

  @override
  String get thAreaSump => 'Siphon';

  @override
  String get thAreaU => 'Utilisateur';

  @override
  String get thAreaUnknown => 'Inconnu';

  @override
  String get thAreaWater => 'Eau';

  @override
  String get thCommandOptionAdjust => 'Ajustement';

  @override
  String get thCommandOptionAlign => 'Alignement';

  @override
  String get thCommandOptionAltitude => 'Altitude';

  @override
  String get thCommandOptionAltitudeFix => 'Fixe';

  @override
  String get thCommandOptionAltitudeValue => 'Altitude';

  @override
  String get thCommandOptionAnchors => 'Ancrages';

  @override
  String get thCommandOptionAttr => 'Attribut (personnalisé)';

  @override
  String get thCommandOptionAuthor => 'Auteur';

  @override
  String get thCommandOptionBorder => 'Bordure';

  @override
  String get thCommandOptionCS => 'Système de coordonnées';

  @override
  String get thCommandOptionClip => 'Découpe';

  @override
  String get thCommandOptionClose => 'Fermeture';

  @override
  String get thCommandOptionContext => 'Contexte';

  @override
  String get thCommandOptionCopyright => 'Copyright';

  @override
  String get thCommandOptionDateValue => 'Date';

  @override
  String get thCommandOptionDimensionsValue => 'Dimensions';

  @override
  String get thCommandOptionDist => 'Distance';

  @override
  String get thCommandOptionExplored => 'Exploré';

  @override
  String get thCommandOptionExtend => 'Développement';

  @override
  String get thCommandOptionFlip => 'Retournement';

  @override
  String get thCommandOptionFrom => 'Depuis';

  @override
  String get thCommandOptionHead => 'Pointe';

  @override
  String get thCommandOptionId => 'ID';

  @override
  String get thCommandOptionLSize => 'L-size';

  @override
  String get thCommandOptionLengthUnit => 'Unité';

  @override
  String get thCommandOptionLineDirection => 'Direction';

  @override
  String get thCommandOptionLineGradient => 'Pente';

  @override
  String get thCommandOptionLineHeight => 'Hauteur';

  @override
  String get thCommandOptionLinePointDirection => 'Direction';

  @override
  String get thCommandOptionLinePointGradient => 'Pente';

  @override
  String get thCommandOptionMark => 'Repère';

  @override
  String get thCommandOptionName => 'Station';

  @override
  String get thCommandOptionOrientation => 'Orientation';

  @override
  String get thCommandOptionOutline => 'Contour';

  @override
  String get thCommandOptionPLScale => 'Échelle';

  @override
  String get thCommandOptionPassageHeightValue => 'Hauteur de galerie';

  @override
  String get thCommandOptionPlace => 'Plan de dessin';

  @override
  String get thCommandOptionPointHeightValue => 'Hauteur';

  @override
  String get thCommandOptionProjection => 'Projection';

  @override
  String get thCommandOptionRebelays => 'Fractionnements';

  @override
  String get thCommandOptionReverse => 'Inversion';

  @override
  String get thCommandOptionScrap => 'Scrap';

  @override
  String get thCommandOptionScrapScale => 'Échelle';

  @override
  String get thCommandOptionSketch => 'Croquis';

  @override
  String get thCommandOptionSmooth => 'Lissage';

  @override
  String get thCommandOptionStationNames => 'Noms de stations';

  @override
  String get thCommandOptionStations => 'Stations';

  @override
  String get thCommandOptionSubtype => 'Sous-type';

  @override
  String get thCommandOptionText => 'Texte';

  @override
  String get thCommandOptionTitle => 'Titre';

  @override
  String get thCommandOptionUnrecognized => 'Option de commande non reconnue';

  @override
  String get thCommandOptionVisibility => 'Visibilité';

  @override
  String get thCommandOptionWalls => 'Parois';

  @override
  String get thElementArea => 'Aire';

  @override
  String get thElementAreaBorderTHID => 'ID du contour d\'aire';

  @override
  String get thElementBezierCurveLineSegment => 'Segment de Bézier';

  @override
  String get thElementComment => 'Commentaire';

  @override
  String get thElementEmptyLine => 'Ligne vide';

  @override
  String get thElementEncoding => 'Encodage';

  @override
  String get thElementEndArea => 'Fin d\'aire';

  @override
  String get thElementEndComment => 'Fin de commentaire';

  @override
  String get thElementEndLine => 'Fin de ligne';

  @override
  String get thElementEndScrap => 'Fin de scrap';

  @override
  String get thElementJoin => 'Raccord';

  @override
  String get thElementLine => 'Ligne';

  @override
  String get thElementLineSegment => 'Segment de ligne';

  @override
  String get thElementMultilineComment => 'Commentaire sur plusieurs lignes';

  @override
  String get thElementMultilineCommentContent =>
      'Contenu d\'un commentaire sur plusieurs lignes';

  @override
  String get thElementPoint => 'Point';

  @override
  String get thElementScrap => 'Scrap';

  @override
  String get thElementStraightLineSegment => 'Segment droit';

  @override
  String get thElementUnrecognized => 'Non reconnu ';

  @override
  String get thElementXTherionConfig => 'Configuration XTherion';

  @override
  String get thLineAbyssEntrance => 'Entrée d\'abîme';

  @override
  String get thLineArrow => 'Flèche';

  @override
  String get thLineBorder => 'Bordure';

  @override
  String get thLineCeilingMeander => 'Méandre de voûte';

  @override
  String get thLineCeilingStep => 'Ressaut de voûte';

  @override
  String get thLineChimney => 'Cheminée';

  @override
  String get thLineContour => 'Courbe de niveau';

  @override
  String get thLineDripline => 'Porche d\'entrée';

  @override
  String get thLineFault => 'Faille';

  @override
  String get thLineFixedLadder => 'Échelle fixe';

  @override
  String get thLineFloorMeander => 'Méandre au sol';

  @override
  String get thLineFloorStep => 'Ressaut';

  @override
  String get thLineFlowstone => 'Coulée de calcite';

  @override
  String get thLineGradient => 'Pente';

  @override
  String get thLineHandrail => 'Main courante';

  @override
  String get thLineJoint => 'Joint';

  @override
  String get thLineLabel => 'Texte';

  @override
  String get thLineLowCeiling => 'Plafond bas';

  @override
  String get thLineMapConnection => 'Raccord de carte';

  @override
  String get thLineMoonmilk => 'Mondmilch';

  @override
  String get thLineOverhang => 'Surplomb';

  @override
  String get thLinePit => 'Puits';

  @override
  String get thLinePitChimney => 'Puits-cheminée';

  @override
  String get thLinePitch => 'Puits (pitch)';

  @override
  String get thLineRimstoneDam => 'Barrage de gour';

  @override
  String get thLineRimstonePool => 'Gour';

  @override
  String get thLineRockBorder => 'Bordure de bloc';

  @override
  String get thLineRockEdge => 'Arête de bloc';

  @override
  String get thLineRope => 'Corde';

  @override
  String get thLineRopeLadder => 'Échelle souple';

  @override
  String get thLineSection => 'Section';

  @override
  String get thLineSlope => 'Talus';

  @override
  String get thLineSteps => 'Marches';

  @override
  String get thLineSurvey => 'Visée topo';

  @override
  String get thLineU => 'Utilisateur';

  @override
  String get thLineUnknown => 'Inconnu';

  @override
  String get thLineViaFerrata => 'Via ferrata';

  @override
  String get thLineWalkWay => 'Cheminement';

  @override
  String get thLineWall => 'Paroi';

  @override
  String get thLineWaterFlow => 'Écoulement';

  @override
  String get thMultipleChoiceAdjustHorizontal => 'Horizontal';

  @override
  String get thMultipleChoiceAdjustVertical => 'Vertical';

  @override
  String get thMultipleChoiceAlignBottom => 'Bas';

  @override
  String get thMultipleChoiceAlignBottomLeft => 'En bas à gauche';

  @override
  String get thMultipleChoiceAlignBottomRight => 'En bas à droite';

  @override
  String get thMultipleChoiceAlignCenter => 'Centre';

  @override
  String get thMultipleChoiceAlignLeft => 'Gauche';

  @override
  String get thMultipleChoiceAlignRight => 'Droite';

  @override
  String get thMultipleChoiceAlignTop => 'Haut';

  @override
  String get thMultipleChoiceAlignTopLeft => 'En haut à gauche';

  @override
  String get thMultipleChoiceAlignTopRight => 'En haut à droite';

  @override
  String get thMultipleChoiceArrowPositionBegin => 'Début';

  @override
  String get thMultipleChoiceArrowPositionBoth => 'Les deux';

  @override
  String get thMultipleChoiceArrowPositionEnd => 'Fin';

  @override
  String get thMultipleChoiceFlipNone => 'Aucun';

  @override
  String get thMultipleChoiceLinePointGradientPoint => 'Point';

  @override
  String get thMultipleChoiceOnOffAutoAuto => 'Automatique';

  @override
  String get thMultipleChoiceOnOffOff => 'Non';

  @override
  String get thMultipleChoiceOnOffOn => 'Oui';

  @override
  String get thMultipleChoiceOutlineIn => 'Intérieur';

  @override
  String get thMultipleChoiceOutlineOut => 'Extérieur';

  @override
  String get thMultipleChoicePlaceDefault => 'Par défaut';

  @override
  String get thPointAirDraught => 'Courant d\'air';

  @override
  String get thPointAltar => 'Autel';

  @override
  String get thPointAltitude => 'Altitude';

  @override
  String get thPointAnastomosis => 'Anastomose';

  @override
  String get thPointAnchor => 'Ancrage';

  @override
  String get thPointAragonite => 'Aragonite';

  @override
  String get thPointArcheoExcavation => 'Fouille archéologique';

  @override
  String get thPointArcheoMaterial => 'Matériel archéologique';

  @override
  String get thPointAudio => 'Audio';

  @override
  String get thPointBat => 'Chauve-souris';

  @override
  String get thPointBedrock => 'Roche-mère';

  @override
  String get thPointBlocks => 'Blocs';

  @override
  String get thPointBones => 'Ossements';

  @override
  String get thPointBorehole => 'Forage';

  @override
  String get thPointBreakdownChoke => 'Arrêt sur trémie';

  @override
  String get thPointBridge => 'Pont';

  @override
  String get thPointCamp => 'Bivouac';

  @override
  String get thPointCavePearl => 'Perle des cavernes';

  @override
  String get thPointClay => 'Argile';

  @override
  String get thPointClayChoke => 'Bouchon d\'argile';

  @override
  String get thPointClayTree => 'Sapin d\'argile';

  @override
  String get thPointContinuation => 'Suite possible';

  @override
  String get thPointCrystal => 'Cristal';

  @override
  String get thPointCurtain => 'Draperie';

  @override
  String get thPointCurtains => 'Draperies';

  @override
  String get thPointDanger => 'Danger';

  @override
  String get thPointDate => 'Date';

  @override
  String get thPointDebris => 'Cailloutis';

  @override
  String get thPointDig => 'Désobstruction';

  @override
  String get thPointDimensions => 'Dimensions';

  @override
  String get thPointDiscPillar => 'Disque sur colonne';

  @override
  String get thPointDiscPillars => 'Disques sur colonnes';

  @override
  String get thPointDiscStalactite => 'Disque sur stalactite';

  @override
  String get thPointDiscStalactites => 'Disques sur stalactites';

  @override
  String get thPointDiscStalagmite => 'Disque sur stalagmite';

  @override
  String get thPointDiscStalagmites => 'Disques sur stalagmites';

  @override
  String get thPointDisk => 'Disque';

  @override
  String get thPointElectricLight => 'Éclairage électrique';

  @override
  String get thPointEntrance => 'Entrée';

  @override
  String get thPointExVoto => 'Ex-voto';

  @override
  String get thPointExtra => 'Extra';

  @override
  String get thPointFixedLadder => 'Échelle fixe';

  @override
  String get thPointFlowstone => 'Coulée de calcite';

  @override
  String get thPointFlowstoneChoke => 'Arrêt sur coulée de calcite';

  @override
  String get thPointFlute => 'Cannelure';

  @override
  String get thPointGate => 'Porte';

  @override
  String get thPointGradient => 'Pente';

  @override
  String get thPointGuano => 'Guano';

  @override
  String get thPointGypsum => 'Gypse';

  @override
  String get thPointGypsumFlower => 'Fleur de gypse';

  @override
  String get thPointHandrail => 'Main courante';

  @override
  String get thPointHeight => 'Hauteur';

  @override
  String get thPointHelictite => 'Excentrique';

  @override
  String get thPointHelictites => 'Excentriques';

  @override
  String get thPointHumanBones => 'Ossements humains';

  @override
  String get thPointIce => 'Glace';

  @override
  String get thPointIcePillar => 'Colonne de glace';

  @override
  String get thPointIceStalactite => 'Stalactite de glace';

  @override
  String get thPointIceStalagmite => 'Stalagmite de glace';

  @override
  String get thPointKarren => 'Lapiaz';

  @override
  String get thPointLabel => 'Texte';

  @override
  String get thPointLowEnd => 'Arrêt sur laminoir';

  @override
  String get thPointMapConnection => 'Raccord de carte';

  @override
  String get thPointMasonry => 'Maçonnerie';

  @override
  String get thPointMoonmilk => 'Mondmilch';

  @override
  String get thPointMud => 'Boue';

  @override
  String get thPointMudcrack => 'Fentes de dessiccation';

  @override
  String get thPointNameplate => 'Plaque signalétique';

  @override
  String get thPointNarrowEnd => 'Arrêt sur étroiture';

  @override
  String get thPointNoEquipment => 'Pas d\'équipement';

  @override
  String get thPointNoWheelchair => 'Non accessible en fauteuil roulant';

  @override
  String get thPointPaleoMaterial => 'Matériel paléontologique';

  @override
  String get thPointPassageHeight => 'Hauteur de galerie';

  @override
  String get thPointPebbles => 'Galets';

  @override
  String get thPointPendant => 'Pendeloque';

  @override
  String get thPointPhoto => 'Photo';

  @override
  String get thPointPillar => 'Colonne';

  @override
  String get thPointPillarWithCurtains => 'Colonne avec draperies';

  @override
  String get thPointPillars => 'Colonnes';

  @override
  String get thPointPillarsWithCurtains => 'Colonnes avec draperies';

  @override
  String get thPointPopcorn => 'Choux-fleurs';

  @override
  String get thPointRaft => 'Calcite flottante';

  @override
  String get thPointRaftCone => 'Cône de calcite';

  @override
  String get thPointRemark => 'Remarque';

  @override
  String get thPointRimstoneDam => 'Barrage de gour';

  @override
  String get thPointRimstonePool => 'Gour';

  @override
  String get thPointRoot => 'Racine';

  @override
  String get thPointRope => 'Corde';

  @override
  String get thPointRopeLadder => 'Échelle souple';

  @override
  String get thPointSand => 'Sable';

  @override
  String get thPointScallop => 'Vagues d\'érosion';

  @override
  String get thPointSection => 'Section';

  @override
  String get thPointSeedGermination => 'Graine germée';

  @override
  String get thPointSink => 'Perte';

  @override
  String get thPointSnow => 'Neige';

  @override
  String get thPointSodaStraw => 'Fistuleuse';

  @override
  String get thPointSpring => 'Source';

  @override
  String get thPointStalactite => 'Stalactite';

  @override
  String get thPointStalactiteStalagmite => 'Stalactite-stalagmite';

  @override
  String get thPointStalactites => 'Stalactites';

  @override
  String get thPointStalactitesStalagmites => 'Stalactites-stalagmites';

  @override
  String get thPointStalagmite => 'Stalagmite';

  @override
  String get thPointStalagmites => 'Stalagmites';

  @override
  String get thPointStation => 'Station';

  @override
  String get thPointStationName => 'Nom de station';

  @override
  String get thPointSteps => 'Marches';

  @override
  String get thPointTraverse => 'Traversée';

  @override
  String get thPointTreeTrunk => 'Tronc d\'arbre';

  @override
  String get thPointU => 'Utilisateur';

  @override
  String get thPointUnknown => 'Inconnu';

  @override
  String get thPointVegetableDebris => 'Débris végétaux';

  @override
  String get thPointViaFerrata => 'Via ferrata';

  @override
  String get thPointVolcano => 'Volcan';

  @override
  String get thPointWalkway => 'Cheminement';

  @override
  String get thPointWallCalcite => 'Paroi calcitée';

  @override
  String get thPointWater => 'Eau';

  @override
  String get thPointWaterDrip => 'Goutte d\'eau';

  @override
  String get thPointWaterFlow => 'Écoulement';

  @override
  String get thPointWheelchair => 'Accessible en fauteuil roulant';

  @override
  String thProjectOpenFailed(Object error) {
    return 'Impossible d\'ouvrir le projet : $error';
  }

  @override
  String thProjectParseCommandCase(String command, String lowercase) {
    return 'Therion reconnaît les commandes seulement en minuscules : il ne reconnaît pas « $command » et s\'arrête sur une erreur à cette ligne. Mapiah lit « $lowercase ».';
  }

  @override
  String thProjectParseCycleDetected(String fileName) {
    return 'Boucle détectée : « $fileName » est déjà chargé.';
  }

  @override
  String thProjectParseExtraArguments(String command, String argument) {
    return '« $argument » est un argument de trop pour « $command » : Therion le lit comme une option inconnue et s\'arrête sur une erreur à cette ligne.';
  }

  @override
  String thProjectParseFileNotFound(String path) {
    return 'Fichier introuvable : $path';
  }

  @override
  String thProjectParseImportFileNotFound(String path) {
    return 'Fichier à importer introuvable : $path';
  }

  @override
  String thProjectParseInvalidEncoding(String encoding) {
    return 'Le fichier n\'est pas un texte $encoding valide. Ses octets non valides sont affichés par des caractères de remplacement et enregistrés sans changement. Ajoutez une ligne « encoding » qui indique son véritable encodage.';
  }

  @override
  String thProjectParseMissingArguments(String command, String count) {
    return '« $command » n\'a pas les arguments que Therion exige (au moins $count) : Therion s\'arrête sur une erreur à cette ligne.';
  }

  @override
  String thProjectParsePathEndsInNonAscii(String path) {
    return 'Le chemin « $path » termine sa ligne par un caractère non ASCII. Therion supprime ce caractère sous Linux x86-64, Windows et macOS, mais le garde sous Linux ARM : le chemin désigne donc un fichier différent selon la machine. Mettez le chemin entre guillemets, ou ajoutez un commentaire après lui.';
  }

  @override
  String thProjectParseSyntaxError(String line, String detail) {
    return 'Erreur de syntaxe à la ligne $line : $detail';
  }

  @override
  String thProjectParseWrongArgumentCount(String command) {
    return '« $command » n\'est pas suivi du seul nom de fichier que Therion attend : Therion s\'arrête sur une erreur à cette ligne.';
  }

  @override
  String thProjectReloadFailed(Object error) {
    return 'Impossible de recharger le projet : $error';
  }

  @override
  String thProjectSaveAsFailed(Object path, Object destination, Object error) {
    return 'Impossible d\'enregistrer $path sous $destination : $error';
  }

  @override
  String thProjectSaveFailed(Object path, Object error) {
    return 'Impossible d\'enregistrer $path : $error';
  }

  @override
  String get thProjectTreeDirtyDotTooltip => 'Unsaved changes';

  @override
  String thProjectTreeErrorDotLine(int lineNumber, String detail) {
    return 'Ligne $lineNumber : $detail';
  }

  @override
  String thProjectTreeErrorDotMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…et $count autres',
      one: '…et $count autre',
    );
    return '$_temp0';
  }

  @override
  String thProjectTreeErrorDotTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problèmes',
      one: '$count problème',
    );
    return '$_temp0';
  }

  @override
  String get thProjectTreeMissingFileCreateHint =>
      'Pour le créer, faites un clic droit sur son entrée dans l\'arbre du projet et choisissez « Créer le fichier ».';

  @override
  String thProjectTreeMissingFileMessage(
    String path,
    String includingFile,
    int line,
  ) {
    return '$path n\'existe pas. $includingFile le cite à la ligne $line.';
  }

  @override
  String thProjectTreeMissingRootMessage(String path) {
    return '$path n\'existe pas.';
  }

  @override
  String get thProjection => 'Projection';

  @override
  String get thSubtypeEmpty => 'Le sous-type est vide';

  @override
  String get thSubtypeLabel => 'Sous-type';

  @override
  String get thSubtypeLineBorderInvisible => 'Invisible';

  @override
  String get thSubtypeLineBorderPresumed => 'Présumée';

  @override
  String get thSubtypeLineBorderTemporary => 'Temporaire';

  @override
  String get thSubtypeLineBorderVisible => 'Visible';

  @override
  String get thSubtypeLineSurveyCave => 'Cavité';

  @override
  String get thSubtypeLineSurveySurface => 'Surface';

  @override
  String get thSubtypeLineWallBedrock => 'Roche-mère';

  @override
  String get thSubtypeLineWallBlocks => 'Blocs';

  @override
  String get thSubtypeLineWallClay => 'Argile';

  @override
  String get thSubtypeLineWallDebris => 'Cailloutis';

  @override
  String get thSubtypeLineWallFlowstone => 'Calcite';

  @override
  String get thSubtypeLineWallIce => 'Glace';

  @override
  String get thSubtypeLineWallInvisible => 'Invisible';

  @override
  String get thSubtypeLineWallMoonmilk => 'Mondmilch';

  @override
  String get thSubtypeLineWallOverlying => 'Supérieure';

  @override
  String get thSubtypeLineWallPebbles => 'Galets';

  @override
  String get thSubtypeLineWallPit => 'Puits';

  @override
  String get thSubtypeLineWallPresumed => 'Présumée';

  @override
  String get thSubtypeLineWallSand => 'Sable';

  @override
  String get thSubtypeLineWallUnderlying => 'Inférieure';

  @override
  String get thSubtypeLineWallUnsurveyed => 'Non topographiée';

  @override
  String get thSubtypeLineWaterFlowConjectural => 'Supposé';

  @override
  String get thSubtypeLineWaterFlowIntermittent => 'Intermittent';

  @override
  String get thSubtypeLineWaterFlowPermanent => 'Permanent';

  @override
  String get thSubtypePointAirDraughtSummer => 'Été';

  @override
  String get thSubtypePointAirDraughtUndefined => 'Non défini';

  @override
  String get thSubtypePointAirDraughtWinter => 'Hiver';

  @override
  String get thSubtypePointStationFixed => 'Fixe';

  @override
  String get thSubtypePointStationNatural => 'Naturelle';

  @override
  String get thSubtypePointStationPainted => 'Peinte';

  @override
  String get thSubtypePointStationTemporary => 'Temporaire';

  @override
  String get thSubtypePointWaterFlowIntermittent => 'Intermittent';

  @override
  String get thSubtypePointWaterFlowPaleo => 'Fossile';

  @override
  String get thSubtypePointWaterFlowPermanent => 'Permanent';

  @override
  String get unsavedChangesDialogDontSave => 'Ne pas enregistrer';

  @override
  String get unsavedChangesDialogMessage =>
      'Vos modifications seront perdues si vous ne les enregistrez pas.';

  @override
  String get unsavedChangesDialogSaveAll => 'Tout enregistrer';

  @override
  String unsavedChangesDialogTitle(Object fileName) {
    return 'Enregistrer les modifications de « $fileName » ?';
  }

  @override
  String unsavedChangesSaveFailedMessage(Object fileName) {
    return 'Impossible d\'enregistrer « $fileName ». Ses modifications sont conservées, et rien n\'a été fermé ni rechargé.';
  }

  @override
  String updateAvailableBody(
    Object currentVersion,
    Object latestVersion,
    Object tagName,
    Object releaseUrl,
  ) {
    return 'Une version plus récente est disponible.\n\nActuelle : $currentVersion\nDernière : $latestVersion ($tagName)\n\nTéléchargement : $releaseUrl';
  }

  @override
  String updateAvailableInstalledVersionAge(int commitCount, int dayCount) {
    String _temp0 = intl.Intl.pluralLogic(
      commitCount,
      locale: localeName,
      other: '$commitCount modifications',
      one: '$commitCount modification',
    );
    String _temp1 = intl.Intl.pluralLogic(
      dayCount,
      locale: localeName,
      other: '$dayCount jours',
      one: '$dayCount jour',
    );
    return 'La version installée a $_temp0 et $_temp1 de retard sur la dernière version.';
  }

  @override
  String get updateAvailableTitle => 'Mise à jour disponible';

  @override
  String updateAvailableTitleWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versions plus récentes de Mapiah sont disponibles',
      one: '$count version plus récente de Mapiah est disponible',
    );
    return '$_temp0';
  }

  @override
  String updateCheckFailedHttpStatusBody(Object statusCode) {
    return 'Le serveur de mise à jour a répondu HTTP $statusCode.';
  }

  @override
  String get updateCheckFailedNoAnswerBody =>
      'Impossible de chercher les mises à jour : le serveur n\'a pas répondu. Êtes-vous connecté à Internet ?';

  @override
  String get updateCheckFailedParsingBody =>
      'Impossible de lire la dernière version sur le serveur de mise à jour.';

  @override
  String updateCheckFailedParsingWithTagBody(Object tagName) {
    return 'Impossible d\'interpréter l\'étiquette de la dernière version : $tagName';
  }

  @override
  String get updateCheckFailedTitle => 'Échec de la recherche de mise à jour';
}
