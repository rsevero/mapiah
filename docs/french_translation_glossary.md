<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# French translation glossary

The French texts of Mapiah (`lib/l10n/intl_fr.arb`, the French help pages, `README.fr.md` and `auxiliary/install_instructions/installation_fr.md`) use one French term for each concept. Add a term here before using it, and change it everywhere at once.

## Rules

* Address the user as _vous_. Prefer short sentences and everyday words: many users are cavers who know surveying, not computing.
* Buttons, menu entries and undo descriptions use the infinitive: _Ajouter un point_.
* A command has the same label everywhere: menu, project tree, button and tooltip. It ends with `…` only where the English label does.
* The menus of the menu bar are named by a noun: _Fichier_, _Dessin_. On macOS, a menu or an item that every program has takes Apple's French name, such as _Présentation_ (View), _Réduire_ (Minimize) and _Tout ramener au premier plan_ (Bring all to front).
* Use sentence case: _Enregistrer sous_, not _Enregistrer Sous_.
* Therion keywords, file names, file extensions and option values stay as they are in the files: `survey`, `scrap`, `centreline`, `equate`, `fix`, `cs`, `thconfig`, `l-size`.
* A label quoted in a help page is the label of the interface, character by character.
* Symbol names follow Therion's own French legend (`src/therion-lang/texts.txt` in the Therion repository), so the interface and the printed map agree. The table below lists the exceptions.
* Typography: quotes are « … »; a non-breaking space goes before `:`, `;`, `!`, `?` and `»`, and after `«`.
* Keys are named as on a French keyboard: _Maj_ (Shift), _Échap_ (Esc), _Suppr_ (Del, Delete), _Retour arrière_ (Backspace), _Espace_ (Space), _Entrée_ (Enter), _Page préc._ (Page Up), _Page suiv._ (Page Down), _Haut_, _Bas_, _Gauche_, _Droite_ (Up, Down, Left, Right), _Flèche_ (Arrow, in a combination), _touches fléchées_ (arrow keys), _touche Menu_ (Menu key). _Ctrl_, _Alt_, _AltGr_, _Tab_, _Fn_ and _F1_ to _F12_ don't change. On a Mac, _Commande_ is Command, _Contrôle_ is Control and _Retour_ is Return.
* Mouse gestures: _clic_, _clic droit_, _double-clic_, _glisser_ (the drag), _molette de la souris_. In a sentence, _faire glisser_ is the verb.
* In plurals, French uses the `one` form for 0 and 1, so it shows `{count}`, never a fixed `1`.

## Surveying and Therion

| English | French | Note |
|---|---|---|
| area | aire | |
| area border | contour d'aire | not _bordure_, which is the `border` line |
| centreline | centreline | Therion keyword, feminine |
| configuration file | fichier de configuration | `thconfig` only for a file with that name |
| connection (of a join) | raccord | the _number of connections_ is the _nombre de raccords_ |
| control point | point de contrôle | |
| end point | point d'extrémité | a line point, only where it is told apart from the control points of its segment |
| equate (stations) | égaler (des stations) | |
| extended elevation | coupe développée | |
| extremity (of a line) | extrémité | the first or the last point of a whole line; never _point d'extrémité_ |
| fix (a station) | fixer (une station) | |
| flipped (scrap) | retourné | |
| ID | ID | plural _des ID_; not _identifiant_, except for the number of a coordinate system: _Identifiant EPSG_ |
| item (of a join) | élément | a scrap, a point or a line |
| join (command) | raccorder, raccord | the `join` command, which makes scraps, points or lines meet on the map; `join` when it means the line in the file |
| join (lines into one) | joindre | _Joindre les lignes aux extrémités communes_ (Ctrl+J), which turns several lines into one; never for the `join` command |
| left, right, up and down | gauche, droite, haut et bas | the passage dimensions of a shot |
| line | ligne | |
| line mark | repère | the `mark` option of a line point |
| line point | point de ligne | any point a line goes through |
| map (Therion object) | map | Therion keyword, feminine; _carte_ for the drawn map |
| nearest end (of a line) | extrémité la plus proche | _Extrémité proche_ in the _Raccorder_ dialog, where the full term is cut off |
| passage | galerie | |
| passage outline | contour de galerie | drawn around the shots of a `.xvi` sketch |
| plan | plan | |
| point | point | |
| projected elevation | coupe projetée | |
| reversed (line) | inversé | the `reverse` option |
| root file | fichier racine | the file a project is opened from |
| scrap | scrap | Therion keyword, masculine |
| shot | visée | |
| sketch | croquis | |
| smooth | lisser, lissé | the `smooth` option |
| station | station | |
| step | ressaut | |
| survey | survey | Therion keyword, masculine |
| survey path | chemin du survey | the surveys that contain it, as in `1@main.cave` |
| to survey, surveyed | topographier, topographié | |

## Mapiah

| English | French | Note |
|---|---|---|
| autocomplete | complétion automatique | |
| backup | sauvegarde | _enregistrer_ is for saving a file |
| branch (git) | branche | in _About Mapiah_ |
| broken file | fichier endommagé | |
| build mode | mode de compilation | Flutter's _debug_, _profile_ and _release_ stay in English |
| canvas | canevas | |
| change image (button) | images | _Images_ opens the list of images; _Modifier l'image_ (Edit image) is the button that transforms one of them |
| close option | option de fermeture | the `close` option of a line |
| commit (git), uncommitted | commit, non commité | in _About Mapiah_ |
| compass | boussole | sets an azimuth |
| default button | bouton par défaut | the button of a dialog that Enter presses |
| development build | version de développement | |
| dialog | fenêtre | |
| direction ticks | sens des lignes | |
| discard | abandonner | |
| Draw (menu) | Dessin | |
| drawing | dessin | |
| drawing editor | éditeur de dessin | |
| encoding | encodage | |
| expand, collapse | déplier, replier | in the project tree and in the text editor |
| find next, find previous | résultat suivant, résultat précédent | same label as the buttons of the find bar |
| freehand line | ligne à main levée | |
| full screen | plein écran | |
| installer | programme d'installation | |
| junk lines | lignes inutiles | the parts of a `.th2` file that add nothing to the drawing; areas and line points too |
| kind (of file, of element) | nature | |
| line edit | édition de ligne | the mode; its command is _Modifier la ligne_ |
| loupe, magnifier | loupe | |
| main page | page principale | the page shown when no file is open |
| main window, new window | fenêtre principale, nouvelle fenêtre | of Mapiah Multiwindow, whose name stays in English |
| match (of a search) | résultat | |
| menu bar | barre de menus | |
| Minimize | Réduire | |
| mirror | retourner | |
| move to (a window) | déplacer vers | for a file tab |
| nudge factor | pas de déplacement | _Pas de déplacement au clavier_ in the settings |
| overview ruler | règle d'aperçu | strip at the right edge of the text editor |
| pan | déplacer la vue | |
| part of the window | partie de la fenêtre | what F6 goes through |
| platform | plateforme | |
| pointer | pointeur | the mouse's; _curseur_ is the text cursor |
| project command | commande de projet | |
| project tree | arbre du projet | |
| redo | rétablir | |
| release | version | |
| reset | réinitialiser | never _annuler_, which is undo: _Réinitialiser l'image_ (Reset image transform) |
| rename a file | renommer un fichier | _Renommer un fichier…_, like _Renommer un scrap…_; _the rename_, as a noun, is _le changement de nom_ |
| rename a station | renommer une station | _Renommer une station…_, also on a station point |
| reverse (a line) | inverser le sens | |
| right-click, right-click menu | clic droit, menu du clic droit | |
| row (of the project tree) | entrée | |
| run (Therion) | lancer, exécution | |
| save | enregistrer | |
| settings | réglages | |
| snap | aimantation, aimanter | _Activer ou désactiver l'aimantation_ (toggle snap) |
| status bar | barre d'état | |
| text mode | mode texte | |
| toggle | afficher ou masquer, activer ou désactiver, changer | _afficher ou masquer_ for what is seen, _activer ou désactiver_ for a feature such as the snap, _changer l'option de…_ for an option of the elements |
| undo | annuler | _annuler_ is also the Cancel button. So the question that undoes a project command says _Revenir sur « … »_, and its button _Annuler dans les {count} fichiers_, or _Annuler le changement de nom_ for the rename of a file |
| undo history | historique d'annulation | |
| unsaved changes | modifications non enregistrées | |
| View (menu) | Présentation | |
| zoom rectangle | rectangle de zoom | _Tracer un rectangle de zoom_; the _fenêtre de sélection_ is the one that selects |

## Symbols that differ from Therion's French legend

| Symbol | Therion | Mapiah | Reason |
|---|---|---|---|
| `area pillar` | pillier | colonne | spelling; `point pillar` is _colonne_ |
| `line floor-step` | escarpement | ressaut | everyday term of French cavers |
| `line ceiling-step` | escarpement en voûte | ressaut de voûte | same |
| `line water-flow`, `conjectural` | écoulement conjoncturel | écoulement supposé | _conjoncturel_ has another meaning |
| `point bat` | chiroptère | chauve-souris | everyday word |
| `point flute` | marmites | cannelure | a flute is a dissolution groove |
| `point popcorn` | choux-fleur | choux-fleurs | spelling |
| `wall:pit` | puits d'entrée | puits | not only entrance pits |
| `point wheelchair`, `point no-wheelchair` | (non) accessible aux personnes à mobilité réduite | (non) accessible en fauteuil roulant | length |
