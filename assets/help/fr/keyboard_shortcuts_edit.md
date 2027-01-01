<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Note : sous macOS, utilisez Commande (⌘) partout où « Ctrl » est écrit ci-dessous. Quelques raccourcis y ont d'autres touches : l'aide affichée dans Mapiah les montre._

<!-- /keys-note -->

Sous macOS, Contrôle+clic fait la même chose qu'un clic droit, partout dans Mapiah. Pour sélectionner plusieurs entrées, utilisez Commande+clic.

## Sommaire
- [Fichiers, aide et annulation](#fichiers-aide-et-annulation)
- [Zoom, déplacement de la vue et affichage](#zoom-déplacement-de-la-vue-et-affichage)
- [Sélectionner](#sélectionner)
- [Dessiner](#dessiner)
- [Pendant que vous dessinez une ligne](#pendant-que-vous-dessinez-une-ligne)
- [Modifier la sélection](#modifier-la-sélection)
- [Ordre de dessin](#ordre-de-dessin)
- [Options](#options)
- [Déplacer](#déplacer)
- [Redimensionner, tourner et retourner](#redimensionner-tourner-et-retourner)
- [Lignes et points de ligne](#lignes-et-points-de-ligne)
- [Scraps](#scraps)
- [Images](#images)
- [Arbre du projet](#arbre-du-projet)
- [Commandes de projet](#commandes-de-projet)
- [Annuler des commandes de projet](#annuler-des-commandes-de-projet)
- [Mode texte](#mode-texte)
- [Recherche dans les fichiers texte](#recherche-dans-les-fichiers-texte)

## Fichiers, aide et annulation

| Fonction                                                              | Raccourci                                                                                                          |
| --------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| Aide                                                                  | F1<!-- macos: F1 ou ⌘? -->                                                                                         |
| Aller à l'onglet précédent                                            | Ctrl+Maj+Tab<!-- macos: ⌃⇧Tab -->                                                                                  |
| Aller à l'onglet suivant                                              | Ctrl+Tab<!-- macos: ⌃Tab -->                                                                                       |
| Aller à la partie précédente de la fenêtre                            | Maj+F6                                                                                                             |
| Aller à la partie suivante de la fenêtre                              | F6                                                                                                                 |
| Annuler                                                               | Ctrl+Z                                                                                                             |
| Chercher dans la page d'aide affichée                                 | Ctrl+F                                                                                                             |
| Enregistrer le fichier                                                | Ctrl+S                                                                                                             |
| Enregistrer le fichier sous                                           | Ctrl+Maj+S                                                                                                         |
| Enregistrer tous les fichiers avec des modifications non enregistrées | Ctrl+Maj+E                                                                                                         |
| Fermer _Chercher dans les fichiers_                                   | Échap                                                                                                              |
| Fermer l'onglet actif                                                 | Ctrl+W<!-- windows: Ctrl+W ou Ctrl+F4 -->                                                                          |
| Lancer Therion                                                        | T                                                                                                                  |
| Nouveau projet                                                        | Ctrl+N                                                                                                             |
| Ouvrir le menu du clic droit                                          | Maj+F10<!-- linux: Maj+F10 ou la touche Menu --><!-- windows: Maj+F10 ou la touche Menu --><!-- macos: ⌃Retour --> |
| Ouvrir le menu _Plus d'actions_                                       | F10<!-- macos: — -->                                                                                               |
| Ouvrir les réglages                                                   | Ctrl+,                                                                                                             |
| Ouvrir un projet et lancer Therion, quand aucun projet n'est ouvert   | Ctrl+T                                                                                                             |
| Ouvrir un projet/fichier                                              | Ctrl+O ou Ctrl+Maj+O                                                                                               |
| Passer du canevas au mode texte, et inversement (`.th2`)              | F2                                                                                                                 |
| Passer en plein écran, ou en sortir                                   | F11<!-- macos: ⌃⌘F -->                                                                                             |
| Quitter Mapiah                                                        | Ctrl+Q                                                                                                             |
| Raccourcis clavier                                                    | Ctrl+K<!-- linux: Ctrl+K ou Ctrl+? -->                                                                             |
| Rétablir                                                              | Ctrl+Maj+Z ou Ctrl+Y                                                                                               |

Vous pouvez garder appuyées les touches de certaines commandes pour les répéter : annuler, rétablir, agrandir, réduire, avancer d'un plan, reculer d'un plan, onglet suivant et précédent, et résultat suivant et précédent dans un texte. Les touches fléchées qui déplacent la sélection se répètent aussi. Pendant que vous dessinez une ligne, gardez Retour arrière appuyée pour supprimer ses derniers points un par un. Les réglages de votre système fixent la vitesse de répétition des touches.

### Sans la souris

**F6** passe d'une partie de la fenêtre à la suivante : l'arbre du projet, le dessin ou le texte de l'onglet actif, et les fenêtres d'options ouvertes dans la zone de dessin. **Maj+F6** revient en arrière.

Dans l'arbre du projet, choisissez une entrée avec les touches fléchées et appuyez sur Entrée pour l'ouvrir.

**Maj+F10<!-- macos: ⌃Retour -->** fait la même chose qu'un clic droit : il ouvre le menu d'une entrée de l'arbre ou d'un texte, et les options dans la zone de dessin. Choisissez une commande avec les touches fléchées et Entrée, ou appuyez sur Échap pour fermer le menu.

## Zoom, déplacement de la vue et affichage

| Fonction                                                                 | Raccourci                 |
| ------------------------------------------------------------------------ | ------------------------- |
| Activer ou désactiver l'aimantation                                      | Maj+S                     |
| Afficher ou masquer la loupe                                             | Z                         |
| Afficher ou masquer le sens des lignes non sélectionnées                 | D                         |
| Agrandir                                                                 | =, + ou Ctrl++            |
| Agrandir la sélection                                                    | 2                         |
| Agrandir ou réduire                                                      | Molette de la souris      |
| Aller à l'autre bout de la ligne sélectionnée                            | E                         |
| Déplacer la vue horizontalement                                          | Maj+molette de la souris  |
| Déplacer la vue verticalement                                            | Ctrl+molette de la souris |
| Masquer les éléments sélectionnés, ou afficher tous les éléments masqués | Ctrl+H<!-- macos: ⇧⌘H --> |
| Réduire                                                                  | -, _ ou Ctrl+-            |
| Tracer un rectangle de zoom                                              | 5                         |
| Voir tout le fichier                                                     | 4                         |
| Voir tout le scrap                                                       | 3                         |
| Zoom 1:1                                                                 | 1 ou Ctrl+0               |

## Sélectionner

| Fonction                                                                                           | Raccourci     |
| -------------------------------------------------------------------------------------------------- | ------------- |
| Ajouter à la sélection ce qui est dans une fenêtre de sélection                                    | Ctrl+glisser  |
| Ajouter un élément ou un point de ligne à la sélection, ou l'en retirer                            | Ctrl+clic     |
| Cliquer sur une ligne de contour d'aire : faire la même chose, en gardant le reste de la sélection | Ctrl+Maj+clic |
| Cliquer sur une ligne de contour d'aire : sélectionner l'aire, puis ses lignes de contour          | Maj+clic      |
| Outil de sélection                                                                                 | C             |
| Tout désélectionner                                                                                | Échap         |
| Tout sélectionner                                                                                  | Ctrl+A        |

## Dessiner

| Fonction                                                                       | Raccourci |
| ------------------------------------------------------------------------------ | --------- |
| Abandonner la ligne à main levée, pendant que vous faites glisser              | Échap     |
| Créer des lignes de raccord de carte depuis les points de section sélectionnés | M         |
| Créer un point                                                                 | P         |
| Créer une aire                                                                 | A         |
| Créer une ligne                                                                | L         |
| Créer une ligne à main levée                                                   | F         |
| Terminer l'aire                                                                | Entrée    |

## Pendant que vous dessinez une ligne

| Fonction                                                                               | Raccourci                      |
| -------------------------------------------------------------------------------------- | ------------------------------ |
| Convertir le dernier segment de ligne en courbe                                        | Maj+U                          |
| Convertir le dernier segment de ligne en segment droit                                 | Maj+L                          |
| Déplacer le dernier point de ligne de 1 pixel de l'écran                               | Alt+Flèche                     |
| Déplacer le dernier point de ligne de 10 fois le pas de déplacement                    | Maj+Flèche                     |
| Déplacer le dernier point de ligne de 10 pixels de l'écran                             | Alt+Maj+Flèche                 |
| Déplacer le dernier point de ligne du pas de déplacement                               | Flèche                         |
| Garder le point de contrôle symétrique à la même distance (_xTherion, cubique lissée_) | Ctrl+glisser                   |
| Garder un point de contrôle à un multiple de l'angle d'aimantation                     | Maj+glisser                    |
| Garder un point de ligne à un multiple de l'angle d'aimantation                        | Maj+clic                       |
| Régler séparément le point de contrôle suivant (_xTherion, cubique lissée_)            | Alt, après le début du glisser |
| Supprimer la ligne inachevée                                                           | Échap                          |
| Supprimer le dernier point de ligne                                                    | Suppr ou Retour arrière        |
| Terminer la ligne                                                                      | Entrée                         |

## Modifier la sélection

| Fonction                                                   | Raccourci               |
| ---------------------------------------------------------- | ----------------------- |
| Coller les éléments                                        | Ctrl+V                  |
| Copier les éléments sélectionnés                           | Ctrl+C                  |
| Couper les éléments sélectionnés                           | Ctrl+X                  |
| Dupliquer les éléments sélectionnés                        | Ctrl+D                  |
| Fusionner les aires                                        | Ctrl+Maj+A              |
| Supprimer les éléments ou les points de ligne sélectionnés | Suppr ou Retour arrière |

## Ordre de dessin

| Fonction                                          | Raccourci                    |
| ------------------------------------------------- | ---------------------------- |
| Avancer d'un plan les éléments sélectionnés       | Ctrl+] ou Page préc.         |
| Mettre à l'arrière-plan les éléments sélectionnés | Ctrl+Maj+[ ou Maj+Page suiv. |
| Mettre au premier plan les éléments sélectionnés  | Ctrl+Maj+] ou Maj+Page préc. |
| Reculer d'un plan les éléments sélectionnés       | Ctrl+[ ou Page suiv.         |

## Options

| Fonction                                                      | Raccourci                           |
| ------------------------------------------------------------- | ----------------------------------- |
| Changer l'option d'inversion des lignes sélectionnées         | R                                   |
| Changer l'option de bordure des lignes de talus sélectionnées | Ctrl+B                              |
| Changer l'option de fermeture des lignes sélectionnées        | Maj+C                               |
| Changer l'option de visibilité                                | V                                   |
| Fermer les fenêtres d'options                                 | Échap                               |
| Imposer une option aussi aux types qui ne l'acceptent pas     | Ctrl+clic sur la valeur de l'option |
| Ouvrir les options des éléments sélectionnés                  | O                                   |
| Ouvrir les options par défaut, quand rien n'est sélectionné   | O                                   |
| Régler l'azimut par pas de 15°, sur la boussole               | Ctrl+clic ou Ctrl+glisser           |

## Déplacer

Ces raccourcis déplacent les éléments, les points de ligne, les points de contrôle ou l'image sélectionnés.

| Fonction                                             | Raccourci      |
| ---------------------------------------------------- | -------------- |
| Déplacer de 1 pixel de l'écran                       | Alt+Flèche     |
| Déplacer de 10 fois le pas de déplacement            | Maj+Flèche     |
| Déplacer de 10 pixels de l'écran                     | Alt+Maj+Flèche |
| Déplacer depuis n'importe où sur le canevas          | Alt+glisser    |
| Déplacer du pas de déplacement                       | Flèche         |
| Déplacer sans aimantation                            | Maj+glisser    |
| Déplacer seulement à l'horizontale ou à la verticale | Ctrl+glisser   |

## Redimensionner, tourner et retourner

Ces raccourcis agissent sur une image en mode de transformation. Ils agissent aussi sur les éléments sélectionnés, quand le réglage _Permettre de transformer les éléments_ est activé.

Pour tourner, cliquez d'abord sur l'image ou sur les éléments sélectionnés.

| Fonction                                                         | Raccourci                         |
| ---------------------------------------------------------------- | --------------------------------- |
| Redimensionner                                                   | Faire glisser une poignée         |
| Redimensionner des deux côtés à partir du centre                 | Alt+glisser une poignée           |
| Redimensionner en gardant les proportions                        | Maj+glisser une poignée           |
| Redimensionner plus finement                                     | Ctrl+glisser une poignée          |
| Retourner horizontalement                                        | Alt+M                             |
| Retourner horizontalement, pendant que vous tournez des éléments | H                                 |
| Retourner verticalement                                          | Ctrl+M<!-- macos: ⇧⌘M -->         |
| Retourner verticalement, pendant que vous tournez des éléments   | V                                 |
| Tourner                                                          | Faire glisser une poignée de coin |
| Tourner en gardant fixe le coin opposé                           | Maj+glisser une poignée de coin   |
| Tourner par pas de l'angle d'aimantation                         | Ctrl+glisser une poignée de coin  |

## Lignes et points de ligne

| Fonction                                                                                           | Raccourci                 |
| -------------------------------------------------------------------------------------------------- | ------------------------- |
| Ajouter un point de ligne entre les points sélectionnés                                            | /                         |
| Changer l'option de lissage                                                                        | S                         |
| Convertir les segments en courbes de Bézier                                                        | J                         |
| Convertir les segments en segments droits                                                          | Maj+J                     |
| Couper les lignes aux points de ligne sélectionnés                                                 | Ctrl+P                    |
| Couper les lignes sélectionnées à leurs croisements                                                | Ctrl+Maj+X                |
| Désélectionner tous les points de ligne, en édition de ligne                                       | Échap                     |
| Joindre les lignes aux extrémités communes                                                         | Ctrl+J<!-- macos: ⇧⌘J --> |
| Modifier la ligne sélectionnée                                                                     | N                         |
| Modifier la ligne sur laquelle vous double-cliquez                                                 | Double-clic               |
| Plier un segment de Bézier, en édition de ligne                                                    | Faire glisser la courbe   |
| Quitter l'édition de ligne, quand aucun point de ligne n'est sélectionné                           | Échap                     |
| Régler aussi `l-size`, pendant que vous faites glisser la flèche d'un point de ligne de talus      | Alt+glisser               |
| Régler aussi `orientation`, pendant que vous faites glisser la flèche d'un point de ligne de talus | Ctrl+glisser              |
| Simplifier des lignes avec aperçu                                                                  | Ctrl+Maj+I                |
| Simplifier les lignes                                                                              | Ctrl+L                    |
| Simplifier les lignes en courbes de Bézier                                                         | B                         |
| Simplifier les lignes en segments droits                                                           | Maj+B                     |

## Scraps

| Fonction                     | Raccourci |
| ---------------------------- | --------- |
| Aller au scrap suivant       | Alt+K     |
| Créer un scrap               | K         |
| Rendre actif le scrap cliqué | Alt+clic  |

## Images

| Fonction                               | Raccourci                 |
| -------------------------------------- | ------------------------- |
| Afficher ou masquer toutes les grilles | Ctrl+G<!-- macos: ⌥⌘G --> |
| Afficher ou masquer toutes les images  | Ctrl+I                    |
| Ajouter une image                      | I                         |
| Ouvrir la liste des images             | Alt+I                     |

## Arbre du projet

| Fonction                                              | Raccourci |
| ----------------------------------------------------- | --------- |
| Déplier ou replier le scrap actif                     | Maj+K     |
| Déplier ou replier tous les scraps du fichier actif   | Alt+Maj+K |
| Sélectionner ou désélectionner un élément ou un scrap | Ctrl+clic |
| Sélectionner une suite d'éléments                     | Maj+clic  |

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

## Mode texte

Ces raccourcis fonctionnent dans le texte d'un fichier de configuration, d'un fichier `.th` ou d'un fichier `.th2` en mode texte.

Dans un fichier `.th2`, Ctrl+Z et Ctrl+Maj+Z annulent et rétablissent vos modifications du texte, puis continuent avec les changements faits sur le canevas. Sur le canevas, ils parcourent aussi vos modifications du texte.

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

## Recherche dans les fichiers texte

* **Ctrl+F** cherche dans le texte de l'onglet actif, y compris un fichier `.th2` en mode texte. F3<!-- macos: ⌘G --> et Maj+F3<!-- macos: ⇧⌘G --> vont au résultat suivant et au résultat précédent.
* **Ctrl+H<!-- macos: ⌥⌘F -->** ouvre aussi le champ du nouveau texte. Dans la zone de dessin, Ctrl+H<!-- macos: ⇧⌘H --> masque des éléments.
* **Ctrl+Maj+F** ouvre _Chercher dans les fichiers_ dans l'arbre du projet, pour chercher dans plusieurs fichiers à la fois. Cette recherche ne comprend jamais les fichiers `.th2`, même en mode texte. Échap revient à l'arbre du projet.

### Quels fichiers sont parcourus

* _Onglets de texte ouverts_ : les fichiers de configuration et les fichiers `.th` ouverts dans des onglets.
* _Fichiers du projet_ : tous les fichiers de configuration et tous les fichiers `.th` du projet que Mapiah peut écrire, ouverts ou non.

Cliquez sur un résultat pour ouvrir son fichier, avec le résultat sélectionné. Si le fichier a changé depuis la recherche, Mapiah cherche de nouveau et sélectionne le résultat le plus proche.

### Remplacer dans plusieurs fichiers

_Tout remplacer_ montre combien de résultats et de fichiers vont changer, et demande confirmation avant de commencer. Mapiah remplace ensuite le texte et enregistre les fichiers.

Pour annuler ce remplacement, appuyez sur Ctrl+Z dans l'un des fichiers. Mapiah demande s'il faut l'annuler dans tous les fichiers ou seulement dans celui-là. Les fichiers concernés ont alors des modifications non enregistrées : enregistrez-les pour terminer.

Un fichier ouvert qui ne fait pas partie du projet porte la mention _Recherche seule_. Vous pouvez aller à ses résultats, mais _Tout remplacer_ ne le modifie et ne l'enregistre jamais.
