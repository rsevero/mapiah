<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Note : sous macOS, utilisez Commande (⌘) partout où « Ctrl » est écrit ci-dessous. Quelques raccourcis y ont d'autres touches : l'aide affichée dans Mapiah les montre._

<!-- /keys-note -->

_Les menus affichent le raccourci de chaque entrée à sa droite._

Sous macOS, Contrôle+clic fait la même chose qu'un clic droit, partout dans Mapiah. Pour sélectionner plusieurs entrées, utilisez Commande+clic.

## Sommaire
- [Projets et fichiers](#projets-et-fichiers)
- [Commandes de projet](#commandes-de-projet)
- [Annuler des commandes de projet](#annuler-des-commandes-de-projet)
- [Éditeur de texte](#éditeur-de-texte)
- [Fenêtres](#fenêtres)
- [Fenêtres des commandes de projet](#fenêtres-des-commandes-de-projet)
- [Fichiers non inclus dans le projet](#fichiers-non-inclus-dans-le-projet)
- [Fenêtre d'exécution de Therion](#fenêtre-dexécution-de-therion)

## Projets et fichiers

| Fonction                                                              | Raccourci                                                                                                          |
| --------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| Aide                                                                  | F1<!-- macos: F1 ou ⌘? -->                                                                                         |
| Aller à l'onglet précédent                                            | Ctrl+Maj+Tab<!-- macos: ⌃⇧Tab -->                                                                                  |
| Aller à l'onglet suivant                                              | Ctrl+Tab<!-- macos: ⌃Tab -->                                                                                       |
| Aller à la partie précédente de la fenêtre                            | Maj+F6                                                                                                             |
| Aller à la partie suivante de la fenêtre                              | F6                                                                                                                 |
| Chercher dans la page d'aide affichée                                 | Ctrl+F                                                                                                             |
| Chercher dans tous les fichiers du projet                             | Ctrl+Maj+F                                                                                                         |
| Enregistrer le fichier actif                                          | Ctrl+S                                                                                                             |
| Enregistrer le fichier actif sous un autre nom                        | Ctrl+Maj+S                                                                                                         |
| Enregistrer tous les fichiers avec des modifications non enregistrées | Ctrl+Maj+E                                                                                                         |
| Fermer _Chercher dans les fichiers_                                   | Échap                                                                                                              |
| Fermer l'onglet actif                                                 | Ctrl+W<!-- windows: Ctrl+W ou Ctrl+F4 -->                                                                          |
| Lancer Therion sur le projet ouvert                                   | T                                                                                                                  |
| Nouveau projet                                                        | Ctrl+N                                                                                                             |
| Ouvrir le menu du clic droit                                          | Maj+F10<!-- linux: Maj+F10 ou la touche Menu --><!-- windows: Maj+F10 ou la touche Menu --><!-- macos: ⌃Retour --> |
| Ouvrir le menu _Plus d'actions_                                       | F10<!-- macos: — -->                                                                                               |
| Ouvrir les réglages                                                   | Ctrl+,                                                                                                             |
| Ouvrir un projet et lancer Therion, quand aucun projet n'est ouvert   | Ctrl+T                                                                                                             |
| Ouvrir un projet/fichier                                              | Ctrl+O ou Ctrl+Maj+O                                                                                               |
| Passer en plein écran, ou en sortir                                   | F11<!-- macos: ⌃⌘F -->                                                                                             |
| Quitter Mapiah                                                        | Ctrl+Q                                                                                                             |
| Raccourcis clavier                                                    | Ctrl+K<!-- linux: Ctrl+K ou Ctrl+? -->                                                                             |

### Sans la souris

**F6** passe d'une partie de la fenêtre à la suivante : l'arbre du projet, le dessin ou le texte de l'onglet actif, et les fenêtres d'options ouvertes dans la zone de dessin. **Maj+F6** revient en arrière.

Dans l'arbre du projet, choisissez une entrée avec les touches fléchées et appuyez sur Entrée pour l'ouvrir.

**Maj+F10<!-- macos: ⌃Retour -->** fait la même chose qu'un clic droit : il ouvre le menu d'une entrée de l'arbre ou d'un texte, et les options dans la zone de dessin. Choisissez une commande avec les touches fléchées et Entrée, ou appuyez sur Échap pour fermer le menu.

## Commandes de projet

Ces raccourcis fonctionnent partout dans la fenêtre, même pendant que vous modifiez un texte ou un dessin. Ils ont besoin d'un projet ouvert.

Chacun ouvre la fenêtre de la commande. Ce qui est déjà rempli, ou proposé en premier, dépend de l'endroit où vous êtes :

* **Dans l'arbre du projet**, quand il a le focus : l'entrée qui a le focus.
* **Dans un dessin :** les éléments ou les scraps sélectionnés.
* **Dans le texte d'un fichier `.th` :** le survey, la centreline ou le scrap autour du curseur.

Dans la fenêtre, vous pouvez toujours choisir autre chose.

* _Raccorder_ commence avec les points et les lignes sélectionnés, ou avec les scraps sélectionnés.
* _Renommer une station_ commence avec la station du point sélectionné.
* _Renommer un scrap_, dans un dessin, commence avec le scrap sélectionné ou, s'il n'y en a pas, avec le scrap actif.
* _Renommer un fichier_ renomme le fichier de l'entrée qui a le focus ou, s'il n'y en a pas, celui de l'onglet actif. Le fichier doit faire partie du projet.
* _Raccords_ et _Systèmes de coordonnées_ concernent toujours tout le projet.

| Fonction                | Raccourci                     |
| ----------------------- | ----------------------------- |
| Égaler des stations     | Ctrl+E                        |
| Fixer une station       | Ctrl+Maj+D                    |
| Raccorder               | Ctrl+Maj+J<!-- macos: ⌥⌘J --> |
| Raccords                | Ctrl+Maj+K                    |
| Renommer un fichier     | Ctrl+Maj+N                    |
| Renommer un scrap       | Ctrl+Maj+P                    |
| Renommer un survey      | Ctrl+Maj+Y                    |
| Renommer une station    | Ctrl+Maj+R                    |
| Systèmes de coordonnées | Ctrl+Maj+C                    |

## Annuler des commandes de projet

Ces raccourcis fonctionnent quand l'arbre du projet a le focus, ou quand aucun fichier n'est ouvert.

| Fonction                                | Raccourci            |
| --------------------------------------- | -------------------- |
| Annuler la dernière commande de projet  | Ctrl+Z               |
| Rétablir la dernière commande de projet | Ctrl+Maj+Z ou Ctrl+Y |

## Éditeur de texte

Ces raccourcis fonctionnent dans le texte d'un fichier de configuration, d'un fichier `.th` ou d'un fichier `.th2` en mode texte.

| Fonction                                                        | Raccourci                         |
| --------------------------------------------------------------- | --------------------------------- |
| Afficher les propositions de complétion                         | Ctrl+Espace<!-- macos: ⌥Échap --> |
| Aller au résultat précédent                                     | Maj+F3<!-- macos: ⇧⌘G -->         |
| Aller au résultat suivant                                       | F3<!-- macos: ⌘G -->              |
| Aller au résultat suivant, dans le champ de recherche           | Entrée                            |
| Annuler la dernière modification du texte                       | Ctrl+Z                            |
| Augmenter le retrait des lignes sélectionnées                   | Tab                               |
| Chercher dans le fichier texte actif                            | Ctrl+F                            |
| Diminuer le retrait des lignes sélectionnées                    | Maj+Tab                           |
| Enregistrer le fichier texte actif                              | Ctrl+S                            |
| Fermer la barre de recherche                                    | Échap                             |
| Insérer la proposition de complétion en surbrillance            | Entrée ou Tab                     |
| Mettre en commentaire les lignes sélectionnées, ou les rétablir | Ctrl+/                            |
| Remplacer dans le fichier texte actif                           | Ctrl+H<!-- macos: ⌥⌘F -->         |
| Rétablir la dernière modification annulée du texte              | Ctrl+Maj+Z ou Ctrl+Y              |

## Fenêtres

Ces raccourcis fonctionnent dans toutes les fenêtres de dialogue, dans les réglages et dans les fenêtres d'options de la zone de dessin.

| Fonction                     | Raccourci                        |
| ---------------------------- | -------------------------------- |
| Activer le bouton par défaut | Entrée                           |
| Annuler                      | Échap<!-- macos: Échap ou ⌘. --> |

Le bouton par défaut est le bouton principal, comme _Enregistrer_ ou _Créer_. C'est un autre bouton seulement quand le bouton principal fait une action définitive. Dans la fenêtre _Tout remplacer_, par exemple, c'est _Annuler_.

Si un autre bouton a le focus, Entrée active ce bouton.

## Fenêtres des commandes de projet

Ces raccourcis fonctionnent dans les fenêtres _Égaler des stations_, _Fixer une station_, _Raccorder_, _Raccords_, _Renommer un fichier_, _Renommer un scrap_, _Renommer une station_, _Renommer un survey_ et _Systèmes de coordonnées_.

| Fonction                                             | Raccourci   |
| ---------------------------------------------------- | ----------- |
| Aller à la proposition suivante ou précédente        | Bas ou Haut |
| Choisir la proposition en surbrillance               | Entrée      |
| Fermer la fenêtre                                    | Échap       |
| Renommer, dans le champ _Nouveau nom_ ou _Nouvel ID_ | Entrée      |

## Fichiers non inclus dans le projet

Ces raccourcis fonctionnent dans l'arbre du projet.

| Fonction                                           | Raccourci |
| -------------------------------------------------- | --------- |
| Ajouter un fichier à la sélection, ou l'en retirer | Ctrl+clic |
| Sélectionner une suite de fichiers                 | Maj+clic  |

## Fenêtre d'exécution de Therion

| Fonction                     | Raccourci |
| ---------------------------- | --------- |
| Fermer la fenêtre            | Échap     |
| Ouvrir les fichiers produits | O         |
| Relancer Therion             | T         |
