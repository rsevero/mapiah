<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# French translation glossary

The French texts of Mapiah (`lib/l10n/intl_fr.arb` and the French help pages) use one French term for each concept. Add a term here before using it, and change it everywhere at once.

## Rules

* Address the user as _vous_. Prefer short sentences and everyday words: many users are cavers who know surveying, not computing.
* Buttons, menu entries and undo descriptions use the infinitive: _Ajouter un point_.
* Use sentence case: _Enregistrer sous_, not _Enregistrer Sous_.
* Therion keywords, file names, file extensions and option values stay as they are in the files: `survey`, `scrap`, `centreline`, `equate`, `fix`, `cs`, `thconfig`, `l-size`.
* A label quoted in a help page is the label of the interface, character by character.
* Symbol names follow Therion's own French legend (`src/therion-lang/texts.txt` in the Therion repository), so the interface and the printed map agree. The table below lists the exceptions.
* Typography: quotes are « … »; a non-breaking space goes before `:`, `;`, `!`, `?` and `»`, and after `«`.
* Keys are named as on a French keyboard: _Maj_ (Shift), _Échap_ (Esc), _Suppr_ (Del), _Espace_ (Space), _Entrée_ (Enter). _Ctrl_ and _Alt_ don't change.
* In plurals, French uses the `one` form for 0 and 1, so it shows `{count}`, never a fixed `1`.

## Surveying and Therion

| English | French | Note |
|---|---|---|
| area | aire | |
| area border | contour d'aire | not _bordure_, which is the `border` line |
| centreline | centreline | Therion keyword, feminine |
| connection (of a join) | raccord | the _number of connections_ is the _nombre de raccords_ |
| equate (stations) | égaler (des stations) | |
| extended elevation | coupe développée | |
| fix (a station) | fixer (une station) | |
| flipped (scrap) | retourné | |
| item (of a join) | élément | a scrap, a point or a line |
| join (command) | raccorder, raccord | the `join` command, which makes scraps, points or lines meet on the map; `join` when it means the line in the file |
| join (lines into one) | joindre | _Joindre les lignes aux extrémités communes_ (Ctrl+J), which turns several lines into one; never for the `join` command |
| left, right, up and down | gauche, droite, haut et bas | the passage dimensions of a shot |
| line | ligne | |
| line mark | repère | the `mark` option of a line point |
| line point, end point | point de ligne, point d'extrémité | |
| map (Therion object) | map | Therion keyword, feminine; _carte_ for the drawn map |
| nearest end (of a line) | extrémité la plus proche | _Extrémité proche_ in the _Raccorder_ dialog, where the full term is cut off |
| passage | galerie | |
| passage outline | contour de galerie | drawn around the shots of a `.xvi` sketch |
| plan | plan | |
| point | point | |
| projected elevation | coupe projetée | |
| reversed (line) | inversé | the `reverse` option |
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
| commit (git), uncommitted | commit, non commité | in _About Mapiah_ |
| development build | version de développement | |
| discard | abandonner | |
| encoding | encodage | |
| expand, collapse | déplier, replier | in the project tree and in the text editor |
| freehand line | ligne à main levée | |
| installer | programme d'installation | |
| kind (of file, of element) | nature | |
| loupe, magnifier | loupe | |
| main page | page principale | the page shown when no file is open |
| main window, new window | fenêtre principale, nouvelle fenêtre | of Mapiah Multiwindow, whose name stays in English |
| move to (a window) | déplacer vers | for a file tab |
| overview ruler | règle d'aperçu | strip at the right edge of the text editor |
| pan | déplacer la vue | |
| platform | plateforme | |
| project tree | arbre du projet | |
| redo | rétablir | |
| release | version | |
| reverse (a line) | inverser le sens | |
| run (Therion) | lancer, exécution | |
| save | enregistrer | |
| settings | réglages | |
| snap | aimantation, aimanter | |
| text mode | mode texte | |
| toggle | afficher ou masquer, changer | |
| undo | annuler | _annuler_ is also the Cancel button |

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
