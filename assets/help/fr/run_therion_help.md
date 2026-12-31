<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Note : sous macOS, utilisez Commande (⌘) partout où « Ctrl » est écrit ci-dessous._

<!-- /keys-note -->

Cette fenêtre lance Therion sur le projet ouvert, et affiche sa sortie pendant l'exécution. Elle utilise le fichier de configuration du projet.

1. Attendez que l'_État_ ne soit plus _en cours_.
2. S'il y a des erreurs ou des avertissements, cliquez sur l'un d'eux dans la liste sous la sortie pour le voir dans la sortie.
3. Pour voir les résultats, cliquez sur _Ouvrir les fichiers produits_.

Après avoir corrigé un problème et enregistré le fichier, lancez de nouveau Therion avec _Relancer Therion_.

## État

* _en cours_ : Therion travaille.
* _réussi_ : Therion a terminé, sans avertissement ni erreur.
* _avertissement_ : Therion a terminé, avec un ou plusieurs avertissements.
* _erreur_ : Therion a terminé avec des erreurs, ou n'a pas pu démarrer.

## Paramètres d'exécution

Ce sont des options de la ligne de commande de Therion. Par exemple, `-d` sert au débogage. Par défaut, il n'y en a aucune.

Ce que vous entrez est enregistré pour les exécutions suivantes, et sert dès que vous cliquez de nouveau sur _Relancer Therion_. C'est la même chose que le réglage _Paramètres d'exécution de Therion_.

Vous pouvez aussi les définir avec l'option `--therion_run_parameters` quand vous démarrez Mapiah.

## Sortie

C'est le texte que Therion écrit. À la fin de l'exécution, Mapiah ajoute à la suite le journal de Therion. Les heures de début et de fin sont aussi affichées.

Les erreurs et les avertissements sont en couleur. Vous pouvez sélectionner et copier le texte.

## Erreurs et avertissements

La liste sous la sortie contient les erreurs et les avertissements de l'exécution. Elle apparaît seulement s'il y en a. Cliquez sur l'un d'eux pour le voir dans la sortie.

Ils sont aussi dans l'arbre du projet. Là, cliquez sur l'un d'eux pour ouvrir le fichier à sa ligne. Certains n'ont ni fichier ni ligne : ils sont donc seulement ici.

Ils restent dans l'arbre du projet jusqu'à ce que vous lanciez de nouveau Therion, même si vous avez déjà corrigé le fichier.

## Temps écoulé

La durée de l'exécution. Elle s'arrête quand Therion a terminé.

## Ouvrir les fichiers produits

_Ouvrir les fichiers produits_ ouvre les fichiers que Therion a écrits pendant cette exécution. Chacun s'ouvre dans le programme que votre ordinateur utilise pour son type, comme votre lecteur PDF pour une carte ou Loch pour un modèle `.lox`.

Le bouton est désactivé pendant que Therion travaille, et quand l'exécution n'a écrit aucun fichier. Passez le pointeur sur le bouton pour voir quels fichiers il ouvre.

Quelques détails :

* S'il y a plus de 5 fichiers, Mapiah affiche la liste et demande confirmation avant de les ouvrir.
* Les fichiers qui restent d'exécutions précédentes ne sont pas ouverts, ni ceux que cette exécution n'a pas réussi à écrire.
* Les journaux et les dossiers ne sont jamais ouverts. Une exportation en shapefile est un dossier.
* Si votre ordinateur ne peut pas ouvrir un fichier, un message le dit. Les autres s'ouvrent quand même.

**De quels fichiers il s'agit** : ceux des commandes `export` du fichier de configuration, et des fichiers qu'il lit avec `input`. Le nom de chacun est dans son option `-o` ou `-output`. Sans elle, Therion utilise des noms comme `cave.pdf` pour une carte et `cave.lox` pour un modèle.

## Avertissement sur les fichiers endommagés

Therion peut échouer à cause d'un fichier `.th2` endommagé. Si le projet en contient, un avertissement au-dessus de la sortie donne leurs chemins. L'exécution démarre quand même.

Pour les corriger, voir _Fichiers endommagés_ dans l'aide de l'éditeur de dessin.

Quelques détails :

* Therion lit les fichiers du disque. Un fichier que vous avez corrigé sans l'enregistrer est encore dans la liste, avec la mention « (correction non enregistrée) ».
* Mapiah connaît seulement les fichiers qu'il a chargés : ceux que vous avez dépliés dans l'arbre du projet ou ouverts dans un onglet.
* La liste est établie à l'ouverture de la fenêtre. Un fichier que vous corrigez et enregistrez en disparaît à l'exécution suivante.
* Il n'y a pas d'avertissement quand vous venez de choisir le projet à exécuter, car il n'est pas encore chargé. Il n'y en a pas non plus quand vous exécutez un fichier de configuration qui n'est pas le projet ouvert.

## Boutons et raccourcis clavier

* _Ouvrir les fichiers produits_ (O) : ouvre les fichiers de la dernière exécution.
* _Relancer Therion_ (T) : lance de nouveau Therion, avec le même fichier de configuration et les paramètres d'exécution actuels. Ce bouton est désactivé pendant que Therion travaille.
* _Fermer_ (Échap) : ferme la fenêtre. Si Therion travaille encore, il est arrêté.

Quand aucun projet n'est ouvert, appuyez sur Ctrl+T dans la fenêtre principale pour choisir un projet et lancer Therion sur ce projet.
