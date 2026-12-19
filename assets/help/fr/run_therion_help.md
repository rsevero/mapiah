<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Cette fenêtre lance Therion avec le fichier de configuration principal du projet chargé, et affiche sa sortie en temps réel.

## État

Indique où en est l'exécution de Therion :

* **En cours** : Therion travaille.
* **Réussi** : Therion a terminé sans avertissement ni erreur.
* **Avertissement** : Therion a terminé, avec un ou plusieurs avertissements.
* **Erreur** : Therion a terminé avec une ou plusieurs erreurs, ou n'a pas pu démarrer.

## Paramètres d'exécution de Therion

Options facultatives de ligne de commande, données à Therion à chaque exécution (par exemple `-d` pour le mode débogage). La valeur est enregistrée dans les réglages. Vous pouvez aussi la définir :

* dans la **page des réglages** (champ _Paramètres d'exécution de Therion_, `Therion_RunParameters`) ;
* avec l'argument de ligne de commande `--therion_run_parameters` de Mapiah (voir l'[aide de la page principale](mapiah_home_help)).

## Avertissement sur les fichiers endommagés

Therion lit les fichiers du disque. Si des fichiers `.th2` du projet, déjà chargés par Mapiah, sont endommagés sur le disque, un avertissement au-dessus de la sortie donne leurs chemins. Therion peut échouer à cause d'eux, mais l'exécution démarre quand même. Vous pouvez sélectionner le texte des chemins, et une longue liste défile.

* La liste contient seulement des fichiers du projet exécuté, et seulement ceux déjà chargés, parce que vous les avez dépliés dans l'arbre du projet ou ouverts dans un onglet. Mapiah ne lit pas les autres fichiers pour y chercher des problèmes.
* Aucun avertissement n'apparaît si vous exécutez un fichier de configuration qui n'est pas celui du projet chargé, ni juste après le choix d'un projet à exécuter, avant son chargement.
* Un fichier corrigé en mode texte mais pas encore enregistré reste dans la liste, avec la mention « (correction non enregistrée) ».
* La liste est établie à l'ouverture de la fenêtre. Quand la correction est enregistrée, ou quand vous avez corrigé le fichier ailleurs puis l'avez rechargé, l'exécution suivante ne le cite plus.

## Sortie

Le texte complet que Therion produit pendant l'exécution. À la fin, Mapiah ajoute le journal de Therion, puis les heures de début et de fin.

* Les mots **Warning** (avertissement) et **Error** (erreur) sont en couleur.
* La zone de sortie défile, et vous pouvez sélectionner son texte.
* Un clic sur un élément de la liste des problèmes (voir plus bas) fait défiler la sortie jusqu'à la ligne correspondante.
* Si un message cite un fichier reconnu du projet et une ligne, il peut ouvrir l'onglet de texte à cette ligne. Les messages sans fichier ni ligne restent visibles ici, mais ne peuvent pas être reliés à une entrée de l'arbre.

## Temps écoulé

Le temps passé depuis le début de l'exécution. Il avance chaque seconde tant que Therion travaille, puis s'arrête à la fin.

## Liste des problèmes

Les avertissements et les erreurs de Therion apparaissent dans une liste, sous la zone de sortie. Un clic sur un élément fait défiler la sortie jusqu'à cette ligne.

## Ouvrir les fichiers produits

Après une exécution, **Ouvrir les fichiers produits** ouvre les fichiers que cette exécution a écrits, chacun avec l'application par défaut de votre système : la carte PDF dans votre lecteur PDF, le modèle `.lox` dans Loch, etc.

* Ce sont les sorties des commandes `export` du fichier de configuration exécuté, et des fichiers de configuration qu'il lit avec `input` : le fichier de l'option `-o`/`-output`, ou le nom par défaut de Therion (`cave.pdf` pour une carte, `cave.lox` pour un modèle…) si cette option est absente.
* Mapiah ouvre seulement les fichiers écrits ou réécrits par cette exécution. Il n'ouvre pas un fichier qui reste d'une exécution précédente, ni un fichier que Therion n'a pas réussi à écrire.
* Mapiah n'ouvre jamais les journaux, comme `therion.log`, ni les dossiers, comme une exportation en shapefile.
* S'il y a plus de 5 fichiers, Mapiah en donne la liste et vous demande confirmation avant de les ouvrir.
* Si le système ne peut pas ouvrir un fichier, par exemple parce qu'aucune application n'est définie pour son type, un message le dit en bas de la fenêtre. Les autres fichiers s'ouvrent quand même.
* Le bouton est désactivé pendant que Therion travaille, et après une exécution qui n'a écrit aucun fichier. Son infobulle donne la liste des fichiers à ouvrir.

## Boutons et raccourcis clavier

* **Ouvrir les fichiers produits** (touche **O**) : ouvre les fichiers écrits par la dernière exécution, comme expliqué ci-dessus.
* **Relancer Therion** (touche **T**) : lance de nouveau Therion avec le même fichier THConfig et les paramètres actuels. Disponible seulement quand Therion ne travaille pas.
* **Fermer** (touche **Échap**) : arrête l'exécution en cours et ferme la fenêtre.
* **Ctrl/Cmd+T** : quand aucun projet n'est chargé, ouvre un projet et lance Therion. Ce raccourci ne sert pas à changer de projet quand un projet est chargé, et il est désactivé quand cette fenêtre est ouverte.

Les messages de Therion restent affichés jusqu'à l'exécution suivante. Modifier un fichier ne prouve pas que l'erreur est corrigée.
