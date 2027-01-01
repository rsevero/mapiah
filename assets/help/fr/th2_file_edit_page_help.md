<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
C'est ici que vous modifiez vos dessins, les fichiers `.th2`.

<!-- keys-note -->

_Note : sous macOS, utilisez Commande (⌘) partout où « Ctrl » est écrit ci-dessous. Quelques raccourcis y ont d'autres touches : l'aide affichée dans Mapiah les montre._

<!-- /keys-note -->

Sous macOS, Contrôle+clic fait la même chose qu'un clic droit, partout dans Mapiah. Pour sélectionner plusieurs entrées, utilisez Commande+clic.

## Sommaire
- [Sommaire](#sommaire)
- [Barre du haut](#barre-du-haut)
- [Onglets des fichiers](#onglets-des-fichiers)
  - [Onglets dans leur propre fenêtre](#onglets-dans-leur-propre-fenêtre)
- [Éditeur de texte du projet](#éditeur-de-texte-du-projet)
  - [Annuler et abandonner les modifications](#annuler-et-abandonner-les-modifications)
  - [Chercher et remplacer](#chercher-et-remplacer)
  - [Complétion automatique](#complétion-automatique)
  - [Mettre des lignes en commentaire](#mettre-des-lignes-en-commentaire)
  - [Problèmes dans le texte](#problèmes-dans-le-texte)
  - [Règle d'aperçu](#règle-daperçu)
- [Ordre de dessin et arbre des éléments](#ordre-de-dessin-et-arbre-des-éléments)
  - [Ce que montrent les entrées](#ce-que-montrent-les-entrées)
  - [Sélectionner des éléments dans l'arbre](#sélectionner-des-éléments-dans-larbre)
  - [Comment fonctionne l'ordre](#comment-fonctionne-lordre)
  - [Changer l'ordre](#changer-lordre)
- [Fichiers endommagés](#fichiers-endommagés)
  - [Trouver les erreurs](#trouver-les-erreurs)
  - [Corriger le fichier dans Mapiah](#corriger-le-fichier-dans-mapiah)
  - [Corriger le fichier dans un autre programme](#corriger-le-fichier-dans-un-autre-programme)
  - [Fichiers endommagés et Therion](#fichiers-endommagés-et-therion)
  - [Fichiers avec des avertissements](#fichiers-avec-des-avertissements)
- [Mode texte](#mode-texte)
  - [Si le texte a des problèmes](#si-le-texte-a-des-problèmes)
  - [Marques](#marques)
  - [Curseur et sélection](#curseur-et-sélection)
  - [Annuler et enregistrer](#annuler-et-enregistrer)
  - [Recherche, commentaires et autres outils](#recherche-commentaires-et-autres-outils)
  - [Complétion automatique en mode texte](#complétion-automatique-en-mode-texte)
  - [L'arbre du projet en mode texte](#larbre-du-projet-en-mode-texte)
  - [Détails](#détails)
- [Zone de dessin](#zone-de-dessin)
  - [Coin supérieur droit](#coin-supérieur-droit)
  - [Coin inférieur droit](#coin-inférieur-droit)
  - [Édition de ligne](#édition-de-ligne)
  - [Loupe](#loupe)
- [Dessiner des lignes](#dessiner-des-lignes)
  - [Comment le glisser forme une courbe](#comment-le-glisser-forme-une-courbe)
  - [Raccord de carte](#raccord-de-carte)
- [Sélectionner des éléments](#sélectionner-des-éléments)
  - [Les aires et leurs lignes de contour](#les-aires-et-leurs-lignes-de-contour)
- [Opérations sur les éléments](#opérations-sur-les-éléments)
  - [Copier et coller](#copier-et-coller)
  - [Couper](#couper)
  - [Dupliquer](#dupliquer)
  - [Créer des ID](#créer-des-id)
- [Options des éléments](#options-des-éléments)
  - [Fermer une ligne](#fermer-une-ligne)
  - [Croquis d'un scrap](#croquis-dun-scrap)
  - [Options dans leur propre fenêtre](#options-dans-leur-propre-fenêtre)
- [Options par défaut](#options-par-défaut)
- [Enregistrer](#enregistrer)
  - [Format du fichier d'origine](#format-du-fichier-dorigine)
  - [Lignes inutiles](#lignes-inutiles)
- [Images](#images)
  - [La liste des images](#la-liste-des-images)
  - [Visibilité d'une image](#visibilité-dune-image)
  - [Visibilité de la grille](#visibilité-de-la-grille)
  - [Contours de galerie](#contours-de-galerie)
  - [Mode de transformation d'une image](#mode-de-transformation-dune-image)
  - [Déplacer une image](#déplacer-une-image)
  - [Redimensionner une image](#redimensionner-une-image)
  - [Tourner une image](#tourner-une-image)
  - [Changer l'ordre des images](#changer-lordre-des-images)
  - [Fichiers SVG](#fichiers-svg)
- [Touches pendant un glisser](#touches-pendant-un-glisser)
  - [Déplacer avec la souris](#déplacer-avec-la-souris)
  - [Déplacer avec le clavier](#déplacer-avec-le-clavier)
  - [Redimensionner, tourner et retourner des éléments](#redimensionner-tourner-et-retourner-des-éléments)
- [Scraps](#scraps)
  - [Visibilité d'un scrap](#visibilité-dun-scrap)
  - [Changer l'ordre des scraps](#changer-lordre-des-scraps)
- [Simplifier des lignes](#simplifier-des-lignes)
  - [Méthodes de simplification](#méthodes-de-simplification)
  - [Simplifier avec un aperçu](#simplifier-avec-un-aperçu)
  - [Comment les lignes sont simplifiées](#comment-les-lignes-sont-simplifiées)
- [Convertir des segments de ligne](#convertir-des-segments-de-ligne)
- [Couper une ligne aux points sélectionnés](#couper-une-ligne-aux-points-sélectionnés)
- [Couper des lignes à leurs croisements](#couper-des-lignes-à-leurs-croisements)
- [Joindre des lignes aux extrémités communes](#joindre-des-lignes-aux-extrémités-communes)
- [Raccorder](#raccorder)
- [Fusionner des aires](#fusionner-des-aires)
- [Masquer des éléments](#masquer-des-éléments)
- [Chercher et sélectionner](#chercher-et-sélectionner)
  - [Critères](#critères)
- [Aimantation](#aimantation)
- [Zoom et déplacement de la vue](#zoom-et-déplacement-de-la-vue)
  - [Entrer le pourcentage de zoom](#entrer-le-pourcentage-de-zoom)
  - [Aller à l'autre bout d'une ligne](#aller-à-lautre-bout-dune-ligne)
  - [Utiliser un pavé tactile](#utiliser-un-pavé-tactile)

## Barre du haut

* ![Icône Enregistrer](assets/help/images/iconSave.png "Enregistrer") _Enregistrer_ (Ctrl+S) : enregistre le fichier de l'onglet actif. Le bouton est actif seulement s'il y a des modifications à enregistrer.
* ![Icône Enregistrer sous](assets/help/images/iconSaveAs.png "Enregistrer sous") _Enregistrer sous_ (Ctrl+Maj+S) : enregistre le fichier actif sous un autre nom.
* _Tout enregistrer_ (Ctrl+Maj+E) : enregistre tous les fichiers qui ont des modifications non enregistrées. Le bouton apparaît seulement s'il y en a.
* ![Icône Lancer Therion](assets/help/images/iconRunTherion.png "Lancer Therion") _Lancer Therion_ (T) : lance Therion sur le projet ouvert. Le bouton est désactivé sans projet qui a un fichier de configuration, et quand l'onglet actif est un fichier hors du projet.
* ![Icône Réglages](assets/help/images/iconSettings.png "Réglages") _Réglages_ (Ctrl+,) : ouvre les réglages de Mapiah.
* ![Icône Raccourcis clavier](assets/help/images/iconKeyboardShortcuts.png "Raccourcis clavier") _Raccourcis clavier_ (Ctrl+K) : affiche les raccourcis de l'éditeur de dessin ou, si aucun fichier n'est ouvert, ceux de la page principale.
* ![Icône Aide](assets/help/images/iconHelp.png "Aide") _Aide_ (F1) : affiche cette page ou, si aucun fichier n'est ouvert, l'aide de la page principale.
* ![Icône À propos](assets/help/images/iconAbout.png "À propos de Mapiah") _À propos de Mapiah_ : affiche la version de Mapiah et d'autres informations.

Dans une fenêtre étroite, toutes ces commandes sont dans le menu _Plus d'actions_.

Pour afficher Mapiah en plein écran, appuyez sur F11<!-- macos: ⌃⌘F -->. Appuyez de nouveau pour revenir.

Pour chercher un texte dans cette page, ou dans une autre page d'aide, appuyez sur Ctrl+F.

Pour ouvrir un projet ou un fichier, appuyez sur Ctrl+O. Quand aucun projet n'est ouvert, vous pouvez aussi utiliser les boutons de l'arbre du projet.

## Onglets des fichiers

Chaque fichier ouvert a un onglet en haut de la fenêtre. L'onglet actif est mis en évidence.

* **Passer d'un fichier à l'autre** : cliquez sur l'onglet voulu, ou appuyez sur Ctrl+Tab<!-- macos: ⌃Tab --> pour le suivant et sur Ctrl+Maj+Tab<!-- macos: ⌃⇧Tab --> pour le précédent. Chaque fichier garde son état : vous pouvez passer de l'un à l'autre sans perdre votre travail.
* **Fermer un fichier** : cliquez sur le **X** de son onglet, ou appuyez sur Ctrl+W pour fermer le fichier actif.
* **Changer l'encodage d'un fichier `.th2`** : cliquez sur le bouton _Propriétés du fichier_ de son onglet.
* **Faire défiler les onglets** : faites-les glisser horizontalement, quand ils sont trop nombreux pour la largeur de la fenêtre.
* **Voir le chemin complet d'un fichier** : passez le pointeur sur son nom.

L'icône devant le nom indique la nature du fichier, comme dans l'arbre du projet :

* un crayon : un fichier `.th2`, un dessin ;
* une feuille de texte : un fichier `.th` ;
* un engrenage : un fichier de configuration, comme `thconfig`.

Quand vous fermez un fichier qui a des modifications non enregistrées, Mapiah demande d'abord quoi faire :

* _Enregistrer_ enregistre les modifications et ferme l'onglet. Pour un nouveau fichier, vous choisissez son nom.
* _Ne pas enregistrer_ abandonne les modifications et ferme l'onglet.
* _Annuler_ garde l'onglet ouvert.

Si l'enregistrement échoue, ou si vous renoncez à choisir un nom, l'onglet reste ouvert.

### Onglets dans leur propre fenêtre

Cette fonction existe seulement dans Mapiah Multiwindow, une version expérimentale qui s'installe à côté du Mapiah habituel.

Pour déplacer un onglet vers une nouvelle fenêtre, faites un clic droit sur l'onglet et choisissez _Déplacer vers une nouvelle fenêtre_, ou faites-le glisser hors de la fenêtre.

Le même menu déplace un onglet entre des fenêtres déjà ouvertes :

* _Déplacer vers la fenêtre principale_ le ramène dans la fenêtre principale.
* _Déplacer vers la fenêtre ▸_ donne la liste des autres fenêtres.

Fermer une fenêtre secondaire ferme ses onglets. Mapiah demande d'abord quoi faire des fichiers qui ont des modifications non enregistrées. Fermer la fenêtre principale quitte Mapiah.

Sous Linux, il faut une session Wayland. Sous X11, Mapiah Multiwindow fonctionne avec une seule fenêtre.

## Éditeur de texte du projet

Les fichiers de configuration et les fichiers `.th` s'ouvrent dans des onglets de texte. L'éditeur met en couleur les commandes de Therion. Il peut aussi replier des blocs pour faciliter la lecture du fichier.

Quand vous faites une pause dans la saisie, Mapiah relit le texte et met à jour l'arbre du projet. Le fichier a des modifications non enregistrées tant que son texte diffère de celui du disque.

### Annuler et abandonner les modifications

* _Ctrl+Z_ annule et _Ctrl+Maj+Z_ rétablit. Le texte qui a changé est sélectionné. Les boutons _Annuler_ et _Rétablir_ de la barre d'outils de l'éditeur font la même chose.
* Le bouton _Abandonner les modifications non enregistrées_ les abandonne toutes en une fois.

Si vous annulez jusqu'au texte enregistré, le fichier n'a plus de modifications non enregistrées.

Le texte écrit sans pause s'annule en une seule étape. Chaque commande est aussi une étape, comme _Mettre en commentaire ou rétablir_, un mot inséré par la complétion automatique ou un remplacement. C'est aussi le cas d'une modification faite dans le fichier par une commande de projet, comme _Fixer une station…_, même si le fichier n'était pas ouvert dans un onglet.

Quand une commande de projet a modifié plusieurs fichiers, comme _Renommer une station…_, Mapiah demande s'il faut l'annuler dans tous ces fichiers ou seulement dans celui-ci. L'aide de la page principale l'explique, dans _Annuler une commande de projet_.

Chaque fichier garde son historique d'annulation tant que le projet est ouvert, même après l'enregistrement du fichier ou la fermeture de son onglet. Fermer ou actualiser le projet efface cet historique.

### Chercher et remplacer

**Dans le fichier actif**, appuyez sur _Ctrl+F_ ou cliquez sur la loupe de la barre d'outils de l'éditeur. Mapiah cherche quand vous faites une pause dans la saisie, ou tout de suite si vous appuyez sur _Entrée_.

**Dans tous les fichiers du projet**, appuyez sur _Ctrl+Maj+F_ ou cliquez sur la loupe en haut de l'arbre du projet. Cette recherche ne lit pas les fichiers `.th2`. Échap revient à l'arbre du projet.

Pour remplacer, cliquez sur _Afficher ou masquer le remplacement_ au début de la barre de recherche. Dans le fichier actif, vous pouvez utiliser _Remplacer_ ou _Tout remplacer_. Dans tous les fichiers, seulement _Tout remplacer_.

### Complétion automatique

Pendant que vous écrivez, une liste à côté du curseur propose les mots possibles à cet endroit. Elle propose seulement les mots qui commencent par ce que vous avez écrit.

* _Entrée_, _Tab_ ou un clic insère le mot en surbrillance.
* _Haut_ et _Bas_ changent de mot, _Page préc._ et _Page suiv._ avancent ou reculent d'une page.
* _Échap_ ferme la liste. Un second _Échap_ ferme la barre de recherche.
* _Maj+Entrée_ ferme la liste et passe à la ligne.
* _Ctrl+Espace<!-- macos: ⌥Échap -->_ ouvre la liste à tout moment, même avant d'écrire.
* _Ctrl+Z_ annule en une étape l'insertion d'un mot.

Écrire une espace, faire défiler le texte ou déplacer le curseur ailleurs ferme aussi la liste. Après une commande ou une option dont le mot suivant a des propositions, comme `data` ou `-format`, la liste s'ouvre de nouveau pour ce mot.

Avec le réglage _Complétion automatique_, la liste peut s'ouvrir seulement avec _Ctrl+Espace<!-- macos: ⌥Échap -->_, ou jamais.

La complétion automatique fonctionne aussi pour les fichiers `.th2` en mode texte (voir [Mode texte](#mode-texte)).

#### Commandes, options et valeurs

La liste propose :

* les commandes du bloc où se trouve le curseur, avec d'abord le `end…` qui ferme ce bloc ;
* les options d'une commande, après `-` ;
* les valeurs d'une option ;
* les valeurs des arguments, comme les styles et les mesures de `data`, `units`, `flags`, ou les types et les formats de `export`.

#### Noms du projet

La liste propose aussi des noms, ceux du projet tel que Mapiah l'a lu en dernier :

* **Après `input` et `source`** : les fichiers et les dossiers voisins du fichier, avec d'abord les fichiers `.th`, `.th2` et `thconfig`. Écrivez un dossier, comme `caves/`, pour voir son contenu. Les fichiers peuvent mettre un instant à apparaître.
* **Après `select` et `unselect`** : les surveys, les maps et les scraps, par leur nom complet, comme `first.main` ou `s1@first.main`.
* **Après `equate`** : les stations, nommées depuis le survey où se trouve le curseur, comme `3@deep`.
* **Après `join`** : les scraps, les lignes et les points, nommés de la même façon.
* **Après `fix`, `station`, `extend` et `mark`, dans une `centreline`** : les stations de ses lignes de données et celles du projet.
* **Dans un bloc `map`** : les maps et les scraps.
* **Après `-layout`** : les layouts.

Pour `join`, la liste suit ce que Therion accepte :

* Elle propose seulement les lignes et les points qui ont un ID, car un `join` ne peut pas nommer les autres.
* Après un scrap, elle propose seulement des scraps. Après une ligne ou un point, elle propose seulement des lignes et des points.
* Chaque ligne est suivie de son premier point (`:0`), de son dernier point (`:end`) et de ses repères. Le premier et le dernier suivent l'ordre du fichier. Écrivez `:` après le nom de la ligne pour les voir de nouveau.

#### Fins de bloc

Quand vous insérez un mot qui ouvre un bloc, Mapiah ajoute aussi le `end…` qui le ferme, sous une ligne vide. Le curseur reste après le mot. Cela fonctionne pour des mots comme `survey`, `centreline`, `map`, `scrap`, `surface`, `layout` et `code`.

Mapiah n'ajoute pas de `end…` si le bloc est déjà fermé plus bas. Il n'en ajoute pas non plus pour `source`, qui désigne le plus souvent un fichier.

_Ctrl+Z_ supprime ensemble le mot et son `end…`. Pour désactiver les fins de bloc, utilisez le réglage _La complétion ajoute la fin des blocs_.

### Mettre des lignes en commentaire

Appuyez sur _Ctrl+/_, ou choisissez _Mettre en commentaire ou rétablir_ dans le menu du clic droit du texte, pour mettre en commentaire les lignes sélectionnées ou les rétablir. Sans sélection, la commande agit sur la ligne du curseur.

* Si toutes les lignes sont en commentaire, chacune perd son premier `#`.
* Sinon, chacune reçoit un `#` au début. Une ligne déjà en commentaire en reçoit un second.

Un seul _Ctrl+Z_ annule l'action.

Quelques précisions :

* La ligne entière est mise en commentaire, même si une partie seulement est sélectionnée.
* Une sélection qui finit au début d'une ligne ne comprend pas cette ligne.
* Les lignes vides, ou qui contiennent seulement des espaces ou des tabulations, ne changent pas.
* Seul un `#` placé tout au début de la ligne compte. Une ligne comme `  # note` n'est pas considérée comme un commentaire.

La commande n'est pas proposée si le texte ne peut pas être modifié, ou si toutes les lignes sont vides.

### Problèmes dans le texte

Un point dans la marge, à côté du numéro de ligne, signale une ligne qui a un problème. Passez le pointeur sur le point ou sur le numéro pour lire les messages.

Les problèmes ont deux origines :

* **Mapiah** les trouve quand il lit le fichier, puis pendant que vous le modifiez.
* **Therion** les signale pendant son exécution.

L'arbre du projet montre aussi les uns et les autres. Pour aller à un problème, cliquez dessus : le fichier s'ouvre à la bonne ligne. Certains problèmes signalés par Therion n'ont ni fichier ni ligne. Ils sont seulement dans la sortie de l'exécution.

### Règle d'aperçu

La bande étroite au bord droit du texte représente tout le fichier, de la première ligne en haut à la dernière en bas. Cliquez ou faites glisser sur cette bande pour faire défiler le texte jusqu'à cet endroit. Le cadre ombré est la partie visible à l'écran.

Des traits de couleur montrent où se trouvent les choses :

* à gauche, les modifications depuis le dernier enregistrement du fichier : **vert** pour les lignes ajoutées, **bleu** pour les lignes modifiées, et un trait **rouge** fin là où des lignes ont été supprimées ;
* au milieu, **orange** pour les résultats, tant que la barre de recherche est ouverte, et **gris** pour les lignes sélectionnées. Le résultat actuel est plus foncé ;
* à droite, les lignes qui ont des problèmes, dans la couleur de leur point dans la marge : **rouge** pour les erreurs, **ambre** pour les avertissements et **bleu** pour les informations.

Les mêmes couleurs marquent les lignes elles-mêmes, dans une bande entre les numéros de ligne et le texte. Les problèmes y ont seulement leur point. Quand des marques se superposent dans cette bande, la sélection est au-dessus, puis viennent les résultats et les modifications.

## Ordre de dessin et arbre des éléments

L'arbre du projet montre aussi le contenu de chaque fichier `.th2` : ses scraps et, dans chaque scrap, ses points, ses lignes et ses aires. Vous pouvez y sélectionner des éléments et choisir lesquels sont dessinés par-dessus les autres.

Cliquez sur la flèche d'un fichier pour le déplier. Cela n'ouvre aucun onglet et ne change rien. Mapiah lit seulement les fichiers que vous dépliez ou ouvrez, et affiche _Chargement…_ pendant ce temps.

L'arbre ne montre pas les commentaires, les lignes vides, les réglages, les images ni les points de ligne. Ils restent à leur place dans le fichier.

### Ce que montrent les entrées

Chaque entrée montre, dans cet ordre :

* une icône, avec un petit aperçu du type ;
* la nature de l'élément, son type et son sous-type ;
* en italique, le nom d'une station, ou le texte d'une étiquette ou d'une remarque. Passez le pointeur dessus pour voir un texte de plusieurs lignes ;
* l'ID, s'il y en a un.

L'aperçu suit le réglage _Mode d'affichage des symboles_. Il dépend seulement du type et du sous-type, pas de la forme, des options, du zoom ni de la taille des symboles. Les lignes et les aires sont dessinées sur une forme d'exemple. L'aperçu d'une aire ne montre pas les symboles de ses lignes de contour, et une étiquette montre la marque de son point, pas son texte.

Au départ, les scraps sont repliés. Un scrap replié montre une icône de sélection quand l'un de ses éléments est sélectionné. Pour déplier ou replier des scraps au clavier :

* _Maj+K_ : le scrap actif ;
* _Alt+Maj+K_ : tous les scraps du fichier actif.

Ces raccourcis sont sans effet quand l'arbre est filtré.

Le champ _Filtrer l'arbre_ trouve aussi les scraps et les éléments, par n'importe quel texte de leur entrée. Il cherche seulement dans les fichiers déjà chargés et non endommagés.

Si vous fermez l'onglet d'un fichier déplié, ses éléments restent dans l'arbre, sauf si vous avez choisi _Ne pas enregistrer_ pour ses modifications.

### Sélectionner des éléments dans l'arbre

* **Cliquez sur un point, une ligne ou une aire** pour sélectionner cet élément.
* **Cliquez sur un scrap** pour le rendre actif.
* **Double-cliquez sur un élément** pour agrandir aussi la vue sur lui.
* **Ctrl+clic sur des éléments** les ajoute à la sélection, ou les en retire.
* **Maj+clic** sélectionne du dernier élément cliqué jusqu'à celui-ci.
* **Ctrl+clic sur des scraps** en sélectionne plusieurs, pour changer leur ordre. Le scrap actif ne change pas.

Une sélection ne peut pas contenir des éléments de plusieurs scraps.

Cliquer sur une entrée ouvre l'onglet de son fichier, si besoin. Un clic droit ne l'ouvre pas.

Le canevas se déplace pour montrer la sélection, ou tout le scrap. Il se déplace seulement autant que nécessaire, et réduit le zoom seulement si la sélection ne tient pas. Seul un double-clic agrandit la vue.

**L'arbre suit le canevas** : les entrées des éléments sélectionnés et du scrap actif sont en surbrillance. L'arbre se déplie et défile pour montrer la première, et ne replie jamais rien. Une entrée masquée par le filtre reste masquée.

Pour garder repliés les scraps repliés, désactivez le réglage _Déplier dans l'arbre du projet les scraps des éléments sélectionnés_.

### Comment fonctionne l'ordre

Comme dans Therion, **la première entrée est dessinée par-dessus toutes les autres**, et la dernière est tout en dessous. Les entrées suivent l'ordre du fichier, comme dans XTherion.

**Les nouveaux éléments** vont juste au-dessus de l'élément sélectionné. Si rien n'est sélectionné, ils vont au-dessus du dernier élément dessiné ou collé : chacun se place donc par-dessus le précédent.

Pour choisir la place des nouveaux éléments, sélectionnez l'élément au-dessus duquel ils doivent aller, puis l'outil de dessin. Quelques cas particuliers :

* Si plusieurs éléments sont sélectionnés, ils vont au-dessus du premier dans le fichier.
* Si l'élément a été supprimé, ils vont à sa place.
* Juste après l'ouverture d'un fichier ou l'activation d'un scrap, ils vont par-dessus tout le contenu du scrap.

**Aires** : le remplissage d'une aire est dessiné avec sa ligne de contour. Pour changer la place du remplissage, déplacez l'entrée de la ligne de contour. Déplacer seulement l'entrée de l'aire peut ne rien changer sur le canevas.

**Sur la carte, Therion peut suivre un autre ordre :**

* Dans un scrap, il regroupe d'abord les symboles selon leurs options `-place` (`bottom`, `default`, `top`) et `-clip`. L'ordre du fichier compte à l'intérieur de chaque groupe.
* Entre les scraps, il suit l'ordre du fichier seulement avec `scrap-sort off` dans le fichier de configuration. Par défaut, il suit l'altitude moyenne de leurs stations, la plus haute au-dessus.

Le canevas suit toujours l'ordre du fichier. La seule exception est la sélection : elle est dessinée par-dessus le reste tant qu'elle est sélectionnée.

### Changer l'ordre

Vous pouvez changer l'ordre de trois façons :

* **Faites glisser** les entrées sélectionnées vers leur nouvelle place.
* **Faites un clic droit** sur un élément et choisissez _Avancer d'un plan_, _Reculer d'un plan_, _Mettre au premier plan_ ou _Mettre à l'arrière-plan_. Les points, les lignes et les aires ont aussi _Déplacer vers un scrap_.
* **Utilisez le clavier** : Ctrl+] avance d'un plan, Ctrl+[ recule d'un plan, Ctrl+Maj+] met au premier plan et Ctrl+Maj+[ met à l'arrière-plan.

Page préc. fait la même chose que Ctrl+], et Page suiv. la même chose que Ctrl+[, y compris avec Maj. Ces touches sont plus faciles sur les claviers où il faut AltGr pour écrire les crochets, comme le clavier français. Sur un clavier qui n'a pas ces touches, comme celui d'un MacBook, utilisez Fn avec les flèches haut et bas.

Ctrl+Z annule le changement. Si le fichier n'a pas d'onglet, Mapiah en ouvre un. L'ordre ne peut pas être changé en mode texte (voir [Mode texte](#mode-texte)).

**Quand vous faites glisser :**

* Sur un élément, la moitié supérieure de l'entrée veut dire avant lui, et la moitié inférieure après lui.
* Sur un scrap, les éléments vont à son début ou à sa fin. Les scraps vont avant ou après lui.
* Sur un fichier, les moitiés désignent le début et la fin de sa liste de scraps.
* Un scrap replié se déplie si vous attendez dessus. L'arbre défile quand vous approchez de son bord.
* Vous ne pouvez pas faire glisser les entrées quand l'arbre est filtré.

**Déplacements impossibles :**

* des scraps et des éléments ensemble ;
* d'un fichier à un autre ;
* un déplacement qui laisserait une aire et l'une de ses lignes de contour dans des scraps différents. Une aire emporte ses lignes de contour.

Les entrées que vous faites glisser montrent pourquoi un déplacement est impossible. Les scraps désactivés dans _Déplacer vers un scrap_ le montrent aussi.

**Au clavier**, les raccourcis agissent sur les éléments sélectionnés sur le canevas, ou sur les scraps sélectionnés dans l'arbre. Le canevas doit avoir le focus du clavier.

Les menus du clic droit des fichiers, des scraps et des éléments peuvent aussi créer des ID (voir [Créer des ID](#créer-des-id)).

## Fichiers endommagés

Un fichier `.th2` est endommagé quand il a des erreurs qui empêchent Mapiah de l'afficher sur le canevas. L'arbre ne montre pas non plus ses éléments, tant que vous ne l'avez pas corrigé.

Exemples d'erreurs :

* un point, une ligne ou une aire hors d'un scrap ;
* un scrap dans un autre scrap ;
* un `endscrap` sans scrap ouvert, ou un `endline`, un `endarea` ou un `endscrap` manquant ;
* un contour d'aire qui ne désigne pas une ligne valide ;
* un ID répété : deux éléments ou scraps du fichier ont le même ;
* une commande mal écrite, une commande inconnue ou une option inconnue.

Un type inconnu de point, de ligne ou d'aire n'est pas une erreur.

### Trouver les erreurs

* **Dans l'arbre du projet**, une pastille sur le fichier montre le nombre d'erreurs. Passez le pointeur dessus pour voir les premières.
* **Dans un onglet**, une page donne la liste de toutes les erreurs, avec le numéro et le texte de chaque ligne. _Détails_ montre le message d'origine, utile pour signaler un problème. _Copier le chemin_ copie le chemin du fichier.

### Corriger le fichier dans Mapiah

1. Ouvrez le fichier.
2. Cliquez sur _Modifier comme texte_, ou appuyez sur F2. Le curseur va à la première erreur.
3. Corrigez les lignes marquées.
4. Enregistrez le fichier.

Le canevas est disponible dès que le texte n'a plus d'erreur et qu'il est appliqué, c'est-à-dire quand vous enregistrez ou quittez le mode texte. Après cela, l'annulation ne peut plus ramener le fichier endommagé.

Si vous quittez le mode texte sans enregistrer, la correction est une modification non enregistrée.

Si vous quittez le mode texte (avec _Quitter le mode texte_ ou F2) alors qu'il reste des erreurs, la suite dépend du texte :

* Si vous l'avez modifié, Mapiah dit que le texte ne peut pas être appliqué, et vous laisse continuer à le modifier ou abandonner les modifications.
* Si vous ne l'avez pas modifié, la page des erreurs revient.

Un fichier qui ne peut pas être lu comme du texte, ou qui n'est pas valide dans son encodage, ne peut pas s'ouvrir ainsi. Un message dit quoi corriger.

### Corriger le fichier dans un autre programme

1. Corrigez le fichier dans l'autre programme et enregistrez-le.
2. Dans Mapiah, cliquez sur _Recharger_ sur la page du fichier, ou faites un clic droit sur son entrée dans l'arbre du projet et choisissez _Recharger_.

Si le fichier a des modifications non enregistrées dans Mapiah, Mapiah demande d'abord quoi faire. _Enregistrer_ les enregistre et recharge, _Ne pas enregistrer_ les abandonne et recharge, et _Annuler_ ne recharge pas.

_Recharger_ existe aussi dans l'arbre du projet pour un fichier dont le chargement a échoué pour une autre raison.

### Fichiers endommagés et Therion

Therion peut échouer à cause d'un fichier endommagé. La fenêtre d'exécution de Therion vous avertit des fichiers endommagés du projet, mais l'exécution démarre quand même.

Therion lit les fichiers sur le disque : une correction qui n'est pas encore enregistrée ne compte donc pas. L'avertissement l'indique par « (correction non enregistrée) ».

L'avertissement porte seulement sur les fichiers que Mapiah a chargés. Si vous enregistrez une correction sous un nouveau nom avec _Enregistrer sous_, le fichier d'origine est toujours endommagé, et Mapiah peut ne pas vous en avertir.

### Fichiers avec des avertissements

Certaines lignes conviennent à Mapiah, mais Therion les lit autrement et signale le plus souvent une erreur. Elles ne rendent pas le fichier endommagé. Mapiah vous en avertit :

* **Dans l'arbre du projet**, une pastille d'avertissement montre le nombre de ces lignes. Passez le pointeur dessus pour voir les premières.
* **En mode texte**, chacune de ces lignes a une marque d'avertissement.

Les avertissements se mettent à jour pendant vos modifications. Pour ouvrir directement en mode texte les fichiers qui en ont, activez le réglage _Ouvrir en mode texte les fichiers avec des avertissements_.

Ces lignes reçoivent un avertissement :

* **Un `#` dans un mot**, comme dans `point 1 2 station#x`. Pour Therion, il ne commence pas un commentaire.
* **Un `#` à la place d'une valeur**, comme dans `-text #b`. Pour Therion, il commence un commentaire, et `-text` n'a donc pas de valeur.
* **Une espace insécable**, ou une autre espace spéciale, entre deux mots. Therion les lit comme un seul mot.
* **Un guillemet double dans le nom d'une station ou d'un scrap**, comme dans `-name "c""d"`. Therion le refuse.
* **Un ID de `endscrap` qui n'est pas celui de son scrap**, ou qui a d'autres caractères que des lettres sans accent, des chiffres, `_`, `/` et `-`, comme dans `endscrap x.s`. Therion le refuse, même quand `scrap x.s` est correct. Vous pouvez omettre l'ID : `endscrap`.
* **Une commande ou une option qui n'est pas en minuscules**, comme dans `POINT 1 2 station`, `-Text` ou `Smooth off`. C'est la même chose pour les valeurs d'options comme `-align`, `-clip` ou `smooth`, par exemple dans `-align TOP`.

## Mode texte

Vous pouvez modifier un fichier `.th2` comme du texte, dans son propre onglet.

1. Cliquez sur _Texte_ dans le coin supérieur droit du canevas, ou appuyez sur F2.
2. Modifiez le texte.
3. Cliquez sur _Canevas_, ou appuyez sur F2, pour revenir au dessin.

Revenir au dessin lui applique vos modifications. Enregistrer en mode texte les applique aussi.

Les boutons du canevas et la barre d'état sont masqués en mode texte.

### Si le texte a des problèmes

Mapiah n'applique et n'enregistre jamais un texte qui a des problèmes. Les lignes sont marquées, et Mapiah vous laisse choisir :

* _Continuer à modifier_, pour les corriger ;
* _Abandonner les modifications du texte_, pour revenir au canevas avec le fichier tel qu'il était. Ce bouton est aussi dans la barre d'outils du texte.

En plus des erreurs des [fichiers endommagés](#fichiers-endommagés), ce sont aussi des problèmes : un caractère que l'encodage du fichier n'a pas, et un texte que Mapiah ne peut pas lire.

### Marques

D'autres marques apparaissent pendant vos modifications. Elles n'empêchent pas d'appliquer le texte.

**Les marques d'information** montrent ce que l'enregistrement changera :

* les lignes qui seront réécrites ;
* les lignes inutiles qui seront supprimées, sauf si le réglage _Garder les lignes inutiles_ est activé ;
* les réglages qui remonteront au début du fichier, et à quelle ligne ;
* les lignes ou les fins de ligne qui seront ajoutées.

**Les marques d'avertissement** montrent les lignes que Therion lit autrement (voir [Fichiers avec des avertissements](#fichiers-avec-des-avertissements)).

### Curseur et sélection

Au départ, le curseur est sur le premier élément sélectionné ou, si rien n'est sélectionné, sur le scrap actif. Le texte défile pour montrer cette ligne, avec jusqu'à 5 lignes avant et après elle.

Quand vous revenez au canevas, la ligne du curseur décide de ce qui est sélectionné :

* un point, une ligne ou une aire : cet élément ;
* un point de ligne : ce point, avec la ligne ouverte en édition ;
* un scrap : rien, mais ce scrap devient le scrap actif ;
* une ligne hors des scraps : rien.

Le canevas se déplace pour montrer la sélection. Il réduit le zoom seulement si elle ne tient pas.

### Annuler et enregistrer

* **En mode texte**, Ctrl+Z et Ctrl+Maj+Z annulent et rétablissent vos modifications du texte une par une, comme dans l'[éditeur de texte du projet](#annuler-et-abandonner-les-modifications).
* **Quand il n'y a plus de modification du texte à annuler**, Ctrl+Z continue avec les modifications faites avant elles sur le canevas, et le texte suit.
* **De retour sur le canevas**, ces raccourcis parcourent aussi vos modifications du texte une par une.

Les boutons _Annuler_ et _Rétablir_ de la barre d'outils de l'éditeur de texte font la même chose.

Sur le canevas, une étape peut mener à un texte qui a des erreurs, comme une ligne que vous n'aviez pas fini d'écrire. Mapiah montre alors le texte à la place du dessin, à la ligne qui a changé et avec les erreurs marquées. Continuez à annuler ou à rétablir : le dessin revient dès que le texte n'a plus d'erreur.

Si vous écrivez dans ce texte, vous restez en mode texte jusqu'à ce que vous le quittiez.

Si vous annulez des modifications du texte puis écrivez, les modifications annulées sont perdues, comme dans l'éditeur de texte du projet. Si vous aviez aussi annulé des modifications faites sur le canevas, rien n'est perdu.

L'historique d'annulation est gardé quand vous enregistrez, et quand vous quittez le mode texte puis y revenez.

_Enregistrer sous_ vérifie le texte avant de demander le nom. Si vous renoncez, rien ne change.

Après un enregistrement, une annulation ou un rétablissement, il arrive que Mapiah ne puisse pas rouvrir le texte. Il revient alors au canevas et affiche un message. Rien n'est perdu : appuyez sur F2 pour ouvrir le texte.

### Recherche, commentaires et autres outils

Ces outils fonctionnent comme dans l'[éditeur de texte du projet](#éditeur-de-texte-du-projet) :

* **Chercher** (Ctrl+F) et **remplacer** (Ctrl+H<!-- macos: ⌥⌘F -->). F3<!-- macos: ⌘G --> va au résultat suivant, et Maj+F3<!-- macos: ⇧⌘G --> au résultat précédent. La recherche dans tous les fichiers ne comprend pas les fichiers `.th2`.
* **Mettre en commentaire ou rétablir** (Ctrl+/). Si vous rétablissez une ligne `##XTHERION##`, elle devient `#XTHERION##`, que XTherion ne lit plus.
* **Règle d'aperçu**. Les lignes modifiées sont celles qui diffèrent du fichier tel qu'il a été enregistré en dernier. Elles comprennent les modifications faites sur le canevas et par des commandes comme _Renommer une station…_. Dans un dessin jamais enregistré, ce sont celles qui ont changé depuis votre passage en mode texte.

### Complétion automatique en mode texte

Elle fonctionne comme dans l'éditeur de texte du projet (voir [Complétion automatique](#complétion-automatique)), et propose ce qui convient dans un fichier `.th2` :

* **Hors d'un scrap** : `scrap`, `join` et `encoding`.
* **Dans un scrap** : `point`, `line`, `area` et `join`.
* **Types** : les types de point, de ligne et d'aire. Après `type:`, leurs sous-types, comme dans `wall:blocks`.
* **Options** : après `-`, les options de ce type qui ne sont pas encore sur la ligne, puis leurs valeurs.
* **Dans un bloc `line`** : les options de point de ligne pour ce type, comme `smooth`, `l-size` ou `altitude`, et leurs valeurs.
* **Dans un bloc `area`** : les ID des lignes du scrap que l'aire n'a pas encore.
* **Stations** : après `-name` dans un point `station`, et après `-from` dans un point `extra`.
* **Scraps** : après `-scrap` dans un point `section`.
* **Après `join`** : la même chose que dans un fichier `.th`, avec aussi les éléments du texte que vous modifiez.

`scrap`, `line` et `area` reçoivent aussi le `end…` qui les ferme.

Les stations et les scraps sont nommés depuis le survey qui lit le fichier. Les coordonnées ne sont pas proposées.

### L'arbre du projet en mode texte

* **Cliquez sur une entrée** pour placer le curseur sur cet élément ou ce scrap. La sélection du canevas et le scrap actif ne changent pas.
* _Copier_, dans le menu du clic droit d'un élément, copie son texte, que vous pouvez ensuite coller. L'ID est copié aussi. Si vous collez le texte dans le même fichier, changez l'ID, car il ne peut pas être en double.
* **La visibilité des scraps** peut être changée, comme sur le canevas.

Ces actions sont désactivées : faire glisser, changer l'ordre, _Déplacer vers un scrap_, _Couper_, _Dupliquer_, _Supprimer_, _Ajouter un scrap_, _Options…_ et le bouton _Propriétés du fichier_ de l'onglet. Revenez au canevas pour les utiliser.

Pour changer l'encodage, modifiez la ligne `encoding`.

### Détails

* **Réglages du fichier** : les réglages trouvés plus bas remontent auprès de ceux du début du fichier. Les commentaires et les lignes vides placés entre ceux-ci sont gardés. Cela arrive aussi quand vous enregistrez depuis le canevas (voir [Format du fichier d'origine](#format-du-fichier-dorigine)).
* **Fins de ligne** : un fichier qui a un retour chariot sans saut de ligne ne peut pas s'ouvrir en mode texte. Corrigez ses fins de ligne dans un autre éditeur, puis rechargez-le.
* **Images** : si une image est en cours d'insertion, Mapiah attend la fin avant de passer en mode texte.
* Pendant que Mapiah applique ou enregistre le texte, les clics dans l'arbre du projet sont sans effet et la complétion automatique ne propose rien.

## Zone de dessin

Le canevas montre le dessin. Ses boutons sont dans les coins supérieur droit et inférieur droit. D'autres boutons apparaissent selon la sélection ou l'outil en cours, comme _Simplifier les lignes_ quand une ligne est sélectionnée.

### Coin supérieur droit

La première rangée contient les actions sur le dessin :

* ![Bouton Chercher](assets/help/images/buttonSearch.png "Chercher") _Chercher et sélectionner_ : trouve des éléments selon leurs caractéristiques (voir [Chercher et sélectionner](#chercher-et-sélectionner)).
* ![Bouton Supprimer](assets/help/images/buttonDelete.png "Supprimer") _Supprimer_ (Suppr ou Retour arrière) : supprime les éléments sélectionnés.
* ![Bouton Annuler](assets/help/images/buttonUndo.png "Annuler") _Annuler_ (Ctrl+Z) : annule la dernière modification.
* ![Bouton Rétablir](assets/help/images/buttonRedo.png "Rétablir") _Rétablir_ (Ctrl+Maj+Z) : rétablit la dernière modification annulée.

La seconde rangée contient les boutons d'affichage et les aides au dessin :

* _Texte_ (F2) : montre le fichier comme du texte (voir [Mode texte](#mode-texte)).
* ![Bouton Loupe](assets/help/images/buttonLoupe.png "Loupe") _Afficher ou masquer la loupe_ (Z) : affiche ou masque la loupe (voir [Loupe](#loupe)).
* _Afficher ou masquer le sens des lignes non sélectionnées_ (D) : affiche ou masque les traits qui indiquent le sens des lignes non sélectionnées. Ce bouton fait la même chose que le réglage _Afficher le sens des lignes non sélectionnées_.
* ![Bouton Aimantation](assets/help/images/buttonSnap.png "Aimantation") _Aimantation_ : ouvre les options d'aimantation (voir [Aimantation](#aimantation)).
* _Options par défaut_ (O, quand rien n'est sélectionné) : définit les options que reçoivent les nouveaux éléments (voir [Options par défaut](#options-par-défaut)).

**L'annulation ne perd jamais de modifications.** Si vous annulez des modifications, puis en faites une nouvelle, les modifications annulées ne sont pas perdues : continuez d'appuyer sur Ctrl+Z pour les retrouver aussi.

**Annuler et rétablir sélectionnent ce qui a changé**, y compris les éléments qui reviennent. Si le changement est dans un autre scrap, ce scrap devient le scrap actif. Les éléments masqués ne sont pas sélectionnés.

Pendant l'édition d'une ligne, vous restez dans l'édition de cette ligne si elle seule a changé. Les points de ligne qui ont changé sont sélectionnés.

**Les modifications du texte s'annulent aussi ici**, une par une (voir [Annuler et enregistrer](#annuler-et-enregistrer)).

**Les commandes de projet peuvent être annulées dans tous leurs fichiers.** Quand Ctrl+Z arrive à une commande qui a modifié plusieurs fichiers, comme _Renommer une station…_, Mapiah demande s'il faut l'annuler dans tous ces fichiers ou seulement dans celui-ci.

**Enregistrer garde l'historique d'annulation.** Vous pouvez annuler des modifications faites avant l'enregistrement. Le fichier a alors des modifications non enregistrées, jusqu'à ce que vous les rétablissiez ou que vous l'enregistriez de nouveau.

**Recharger le fichier ou fermer son onglet efface son historique d'annulation.** Dans un projet, fermer l'onglet garde l'historique si le fichier n'a pas de modifications non enregistrées et si son entrée est dépliée dans l'arbre du projet.

### Coin inférieur droit

* ![Bouton Images](assets/help/images/buttonImages.png "Images") _Images_ (Alt+I) : ouvre la liste des images (voir [Images](#images)).
* ![Bouton Sélectionner un élément](assets/help/images/buttonSelectElement.png "Sélectionner un élément") _Sélectionner_ (C) : sélectionne des éléments (voir [Sélectionner des éléments](#sélectionner-des-éléments)).
* ![Bouton Édition de ligne](assets/help/images/buttonLineEdit.png "Édition de ligne") _Modifier la ligne_ (N) : modifie les points d'une ligne (voir [Édition de ligne](#édition-de-ligne)).
* ![Bouton Ajouter un élément](assets/help/images/buttonAddElement.png "Ajouter un élément") _Ajouter un élément_ : passez le pointeur dessus pour voir les boutons ci-dessous.
  * ![Bouton Ajouter un point](assets/help/images/buttonAddPoint.png "Ajouter un point") _Ajouter un point_ (P).
  * ![Bouton Ajouter une ligne](assets/help/images/buttonAddLine.png "Ajouter une ligne") _Ajouter une ligne_ (L) : voir [Dessiner des lignes](#dessiner-des-lignes).
  * ![Bouton Ajouter une ligne à main levée](assets/help/images/buttonAddFreehandLine.png "Ajouter une ligne à main levée") _Ajouter une ligne à main levée_ (F) : faites glisser le pointeur pour dessiner. La ligne est simplifiée et faite de segments droits.
  * ![Bouton Ajouter une aire](assets/help/images/buttonAddArea.png "Ajouter une aire") _Ajouter une aire_ (A) : cliquez sur les lignes qui forment le contour de l'aire, puis appuyez sur Entrée pour terminer.
  * _Ajouter une image_ (I) et _Ajouter un scrap_ (K).
* ![Bouton Options de zoom](assets/help/images/buttonZoomOptions.png "Options de zoom") _Options de zoom_ : passez le pointeur dessus pour voir les boutons de zoom (voir [Zoom et déplacement de la vue](#zoom-et-déplacement-de-la-vue)).

Les derniers types que vous avez utilisés ont aussi leurs propres boutons. Cliquez sur l'un d'eux pour ajouter un élément de ce type. Pour masquer ces boutons, désactivez le réglage _Afficher les boutons des derniers types utilisés_.

### Édition de ligne

L'édition de ligne sert à modifier les points et la forme d'une seule ligne.

**Pour y entrer**, double-cliquez sur une ligne avec l'outil _Sélectionner_, ou sélectionnez une ligne et appuyez sur N.

**Pour en sortir**, appuyez sur Échap. Si des points de ligne sont sélectionnés, le premier appui sur Échap les désélectionne seulement. La ligne reste sélectionnée.

**Pour sélectionner un point de ligne ou un point de contrôle**, cliquez dessus. Au-dessus d'un de ces points, le pointeur en forme de croix devient une main au doigt pointé.

**Pour ajouter un point de ligne à la sélection, ou l'en retirer**, faites Ctrl+clic dessus. Faites Ctrl+clic sur un segment de ligne pour faire de même avec ses deux points d'extrémité. Pour ajouter plusieurs points à la fois, gardez Ctrl appuyée pendant que vous tracez une fenêtre de sélection.

**Pour plier une courbe de Bézier**, faites-la glisser par un point de la courbe elle-même :

* Le point saisi suit le pointeur, et les points d'extrémité du segment restent en place.
* Les points de ligne lissés restent lissés.
* À la fin, les points d'extrémité du segment sont sélectionnés.
* Gardez Ctrl appuyée pour déplacer seulement à l'horizontale ou à la verticale, ou Maj pour désactiver l'aimantation un moment.

Faire glisser un segment droit ne le plie pas : cela trace une fenêtre de sélection.

**Pour changer `l-size` ou `orientation` d'un point d'une ligne de talus**, faites glisser sa flèche rouge. Il n'est pas nécessaire de sélectionner d'abord le point. La flèche apparaît quand le point a au moins une de ces deux options. Elle devient jaune sous le pointeur.

* La longueur de la flèche est la valeur de `l-size`, à l'échelle du dessin : sa pointe est là où finissent les traits du talus. Sans `l-size`, la flèche a toujours la même longueur à l'écran.
* La direction de la flèche est la valeur de `orientation`. Sans cette option, la flèche est perpendiculaire à la ligne.
* Faire glisser la flèche change seulement les options que le point a déjà. Gardez Alt appuyée pour définir aussi `l-size`, ou Ctrl pour définir aussi `orientation`.
* Tous les points de la ligne qui ont une de ces options montrent leur flèche. Un clic sur une flèche, ou son glissement, sélectionne son point, et seulement celui-là.
* Pendant que la fenêtre de l'option `l-size` ou `orientation` est ouverte, vous pouvez faire glisser seulement la flèche du point sélectionné.

Pour donner sa première flèche à un point, définissez `l-size` ou `orientation` dans ses options (O).

### Loupe

La loupe montre le dessin agrandi autour du pointeur, quand le pointeur est sur le canevas. Au départ, elle est dans le coin inférieur gauche, au-dessus de la barre d'échelle.

* **La déplacer** : faites glisser l'onglet de son bord supérieur. Mapiah retient cette place.
* **La remettre dans le coin** : double-cliquez sur son onglet.
* **L'afficher ou la masquer** : appuyez sur Z, ou cliquez sur son bouton dans le coin supérieur droit.

Les clics et les glissers sur la loupe agissent sur le dessin qui est dessous.

Deux réglages la contrôlent aussi : _Afficher la loupe_ et _Grossissement de la loupe_.

## Dessiner des lignes

1. Appuyez sur L, ou cliquez sur _Ajouter une ligne_.
2. Cliquez là où la ligne commence, puis à la place de chaque point de ligne suivant.
3. Appuyez sur Entrée pour terminer la ligne.

Chaque clic crée un segment droit. **Pour faire une courbe**, ne relâchez pas le bouton de la souris après avoir appuyé : faites glisser, et le segment se plie.

**Pendant le dessin**, vous pouvez utiliser ces touches :

* **Maj**, quand vous placez un point de ligne : garde la direction depuis le point de ligne précédent à un multiple de l'angle d'aimantation.
* **Retour arrière ou Suppr** : supprime le dernier point de ligne. Si la ligne avait un seul segment, vous continuez depuis son point de départ.
* **Échap** : supprime toute la ligne en cours, pour que vous puissiez en commencer une autre.
* **Maj+L** : rend droit le dernier segment.
* **Maj+U** : fait du dernier segment une courbe, avec les points de contrôle au tiers et aux deux tiers du trajet.
* **Touches fléchées** : déplacent le dernier point de ligne (voir [Déplacer avec le clavier](#déplacer-avec-le-clavier)).

Le réglage _Angle d'aimantation_ définit l'angle d'aimantation.

### Comment le glisser forme une courbe

Dans Therion, et donc dans Mapiah, les courbes sont des courbes de Bézier cubiques : chaque segment de ligne a deux points de contrôle. Le réglage _Méthode de création des lignes_ choisit comment le glisser les place.

**Mapiah, quadratique** : le pointeur est le seul point de contrôle, comme dans une courbe quadratique. Mapiah le transforme en deux points de contrôle d'une courbe cubique.

* Gardez Maj appuyée pour garder le point de contrôle à un multiple de l'angle d'aimantation, mesuré depuis le point de ligne.

**xTherion, cubique lissée** : le pointeur est le premier point de contrôle du segment suivant. Le second point de contrôle du segment actuel est son symétrique, de l'autre côté du point de ligne : la ligne est donc lisse à cet endroit.

* Gardez Maj appuyée pour garder le point de contrôle à un multiple de l'angle d'aimantation, mesuré depuis le point de ligne.
* Gardez Ctrl appuyée pour garder le point de contrôle symétrique à la même distance du point de ligne.
* Gardez Alt appuyée pour faire un angle. Le segment actuel reste tel quel, et vous changez seulement le suivant. Commencez à faire glisser sans Alt, puis appuyez dessus avant de relâcher le bouton de la souris.
* Vous pouvez utiliser Maj et Alt ensemble.

### Raccord de carte

Un raccord de carte est une ligne qui relie une section transversale à sa station. Mapiah peut le dessiner pour vous, si les sections sont nommées comme le fait TopoDroid.

1. Sélectionnez un ou plusieurs points du type _Section_.
2. Appuyez sur M, ou cliquez sur _Créer des lignes de raccord de carte_.

L'option `-scrap` de chaque point doit finir par `-xs-` et le nom de la station, comme dans `cave-xs-12`. Le scrap actif doit avoir un point `station` de ce nom. Si les deux existent, Mapiah dessine une ligne du type _Raccord de carte_ entre les deux points.

## Sélectionner des éléments

Avec l'outil _Sélectionner_ (C) :

* **Sélectionner un élément** : cliquez dessus. Ce qui était sélectionné avant ne l'est plus.
* **Ajouter un élément à la sélection, ou l'en retirer** : faites Ctrl+clic dessus.
* **Tout sélectionner** : appuyez sur Ctrl+A.
* **Tout désélectionner** : appuyez sur Échap, ou cliquez sur une partie vide du canevas.
* **Sélectionner plusieurs éléments à la fois** : faites glisser depuis une partie vide du canevas pour tracer une fenêtre de sélection. Gardez Ctrl appuyée pour ajouter à la sélection.

La fenêtre de sélection sélectionne les points et les lignes qui sont entièrement à l'intérieur. Elle ne sélectionne pas les aires.

Le pointeur devient une main au doigt pointé là où un clic sélectionne un élément : sur un point ou une ligne, ou sur la ligne de contour d'une aire.

S'il y a plusieurs éléments là où vous cliquez, la fenêtre _Plusieurs éléments sous le clic_ vous laisse en choisir un ou les choisir tous. Le pointeur revient ensuite là où vous avez cliqué, sur ce que vous avez choisi : vous pouvez donc le faire glisser aussitôt. Sous Linux avec Wayland, cela dépend du bureau.

### Les aires et leurs lignes de contour

Cliquez sur la ligne de contour d'une aire pour sélectionner l'aire, la ligne ou les deux. Le résultat dépend des touches que vous gardez appuyées :

* **Aucune touche** : la fenêtre _Plusieurs éléments sous le clic_ vous laisse choisir.
* **Ctrl** : la même chose, mais votre choix est ajouté à la sélection ou en est retiré.
* **Maj** : sélectionne l'aire, sans fenêtre. Cliquez de nouveau pour sélectionner à la place ses lignes de contour.
* **Ctrl+Maj** : la même chose que Maj, mais les autres éléments sélectionnés le restent.

Gardez Maj appuyée et cliquez de nouveau pour parcourir les choix :

1. L'aire.
2. Toutes ses lignes de contour.
3. Si elle en a plusieurs, chaque ligne de contour, dans leur ordre dans l'aire.

Puis le parcours recommence par l'aire. Si vous cliquez là où se rencontrent les lignes de contour de plusieurs aires, les choix de chaque aire viennent les uns après les autres.

## Opérations sur les éléments

Ces opérations agissent sur les éléments sélectionnés. Ctrl+Z annule chacune d'elles en une seule étape.

### Copier et coller

1. Sélectionnez les éléments et appuyez sur Ctrl+C.
2. Pour les coller dans un autre fichier, allez à son onglet.
3. Appuyez sur Ctrl+V.

Les éléments vont dans le scrap actif et deviennent la sélection. Tout ce qu'ils contiennent va avec eux, comme les points de ligne. Une aire emporte ses lignes de contour.

Si un ID existe déjà dans le fichier, l'élément collé en reçoit un nouveau. Les références à cet élément, comme celles des contours d'aire, suivent le nouvel ID.

### Couper

Appuyez sur Ctrl+X pour copier les éléments sélectionnés et les retirer du fichier. Vous pouvez ensuite les coller dans le même fichier ou dans un autre.

### Dupliquer

Appuyez sur Ctrl+D pour dupliquer les éléments sélectionnés. Les copies sont à la même place que les originaux et deviennent la sélection. Elles ont leurs propres ID.

### Créer des ID

Des commandes de Therion, comme `join` et les contours d'aire, désignent les éléments par leur ID. Cette commande donne un ID (l'option `-id`) à chaque point, ligne et aire qui n'en a pas. Les ID qui existent ne changent pas.

Faites un clic droit sur une entrée de l'arbre du projet et choisissez :

* sur un fichier `.th2`, _Créer des ID pour tous les éléments_ : pour tous ses scraps, même masqués ;
* sur un scrap, _Créer des ID pour les éléments_ : pour les scraps sélectionnés ;
* sur un point, une ligne ou une aire, _Créer des ID_ : pour les éléments sélectionnés.

Si le scrap ou l'élément sur lequel vous cliquez n'est pas sélectionné, la commande agit seulement sur lui.

Un message dit combien d'ID ont été créés. La commande est désactivée quand aucun élément n'a besoin d'un ID, en mode texte et pour les fichiers endommagés.

**Les nouveaux ID** sont formés de l'ID du scrap, de la nature de l'élément et d'un numéro, comme dans `cave-scrap1-line3`. Chaque nature a ses propres numéros, dans l'ordre du fichier. Les numéros déjà utilisés sont sautés.

Ils commencent par l'ID du scrap pour être uniques dans tout le survey, comme Therion l'exige.

## Options des éléments

Faites un clic droit sur un élément sélectionné, ou appuyez sur O, pour ouvrir les options des éléments sélectionnés. Les options dépendent des types des éléments.

Dans un nombre à virgule, entrez une virgule ou un point. Mapiah change la virgule en point, comme Therion l'exige.

Deux options ont aussi leurs propres boutons et raccourcis :

* _Changer l'option de bordure des lignes de talus sélectionnées_ (Ctrl+B) : active ou désactive `border`. Les lignes d'autres types ne changent pas.
* _Changer l'option de visibilité des éléments sélectionnés_ (V) : désactive ou active `visibility`.

Pour modifier les options d'un scrap, faites un clic droit sur son entrée dans l'arbre du projet et choisissez _Options…_.

Dans un projet, _Renommer un scrap…_, dans la même fenêtre, change l'ID du scrap et toutes les références à cet ID.

### Fermer une ligne

Mettez l'option _Fermeture_ d'une ligne sur _Oui_ pour fermer la ligne. Si son début et sa fin ne sont pas à la même place, Mapiah ajoute un segment de ligne qui les relie :

* un segment droit, si le premier et le dernier segment de la ligne sont droits ;
* une courbe de Bézier dans les autres cas.

Cette courbe prolonge sans angle une autre courbe de Bézier. Avec un segment droit, elle forme un angle.

Pour faire passer _Fermeture_ de _Oui_ à _Non_, ou l'inverse, sans ouvrir les options, sélectionnez les lignes et appuyez sur Maj+C. Si l'option n'est pas sur _Oui_ dans toutes les lignes, elle passe à _Oui_ dans toutes.

Ctrl+Z annule ensemble l'option et le nouveau segment.

Si _Fermeture_ est sur _Oui_ dans les [options par défaut](#options-par-défaut), chaque nouvelle ligne est fermée de la même façon quand vous finissez de la dessiner.

Mettre ensuite l'option sur _Non_ ou _Automatique_, ou la retirer, ne supprime pas le segment.

### Croquis d'un scrap

L'option _Croquis_ d'un scrap définit les images que Therion dessine sous lui. Therion les dessine quand le layout contient `sketches on`.

Choisissez _Définie_ pour voir les croquis du scrap. Pour chacun, vous pouvez modifier le nom du fichier et les coordonnées de son coin inférieur gauche.

* _Ajouter une image chargée_ ajoute une image qui est déjà dans le dessin, et remplit son nom de fichier et ses coordonnées.
* _Ajouter depuis un fichier…_ ajoute une image du disque. Entrez ses coordonnées, car elle n'a pas de place sur le canevas.
* _Retirer le croquis_ retire un croquis.

Le chemin de l'image est enregistré par rapport au fichier `.th2`.

Therion ne redimensionne pas et ne tourne pas les croquis. Mapiah vous avertit si l'image est redimensionnée ou tournée sur le canevas.

### Options dans leur propre fenêtre

Dans la version Mapiah Multiwindow, ces fenêtres s'ouvrent toujours séparément, hors du canevas :

* les options des éléments, des scraps et des segments de ligne, et les options par défaut ;
* les types de point, de ligne et d'aire, et les types de segment de ligne ;
* les images et les cibles de l'aimantation ;
* les listes _Plusieurs éléments sous le clic_ et _Plusieurs points sous le clic_, affichées quand un clic en touche plusieurs.

La fenêtre _Simplifier des lignes avec aperçu_ fait de même : voir [Simplifier avec un aperçu](#simplifier-avec-un-aperçu).

Vous pouvez déplacer une telle fenêtre n'importe où, même sur un autre écran. Faites glisser son titre pour la déplacer, et ses bords pour changer sa taille.

Elle s'ouvre là où elle s'ouvrirait sur le canevas. Sous Linux, le bureau choisit la place.

_Fermer_, Échap ou Ctrl+W la ferme. Elle se ferme aussi d'elle-même, par exemple quand vous cliquez sur le canevas.

Les touches de zoom, de déplacement de la vue et d'annulation y agissent sur le dessin, mais pas Suppr ni Retour arrière.

Les choix d'une option, et les types ouverts depuis celle-ci, s'ouvrent à côté de l'entrée cliquée.

La version ordinaire de Mapiah et Linux X11 gardent toutes les fenêtres d'options sur le canevas.

## Options par défaut

Chaque nouveau point, ligne ou aire reçoit les options par défaut. Elles vous évitent de définir sans cesse la même option.

1. Appuyez sur O quand rien n'est sélectionné, ou cliquez sur _Options par défaut_ dans le coin supérieur droit.
2. Choisissez l'onglet _Points_, _Lignes_ ou _Aires_.
3. Définissez les options, comme pour un élément.

Elles servent jusqu'à ce que vous les changiez. Pour en retirer une, choisissez _Non définie_. Pour retirer toutes celles de l'onglet affiché, cliquez sur _Réinitialiser_.

Un nouvel élément reçoit seulement les options que son type accepte. Par exemple, une option `clip` par défaut pour les lignes sert seulement aux types de ligne qui ont cette option.

## Enregistrer

Appuyez sur Ctrl+S pour enregistrer le fichier, ou sur Ctrl+Maj+S pour l'enregistrer sous un autre nom.

### Format du fichier d'origine

Mapiah garde autant que possible le texte d'origine du fichier. Les lignes que vous n'avez pas modifiées sont enregistrées telles quelles.

Pourtant, la lecture du fichier corrige certaines choses, et ces corrections sont enregistrées avec lui :

* **Les contours d'aire qui n'existent pas** sont supprimés : ceux dont aucune ligne du fichier n'a l'ID.
* **Les options de ligne placées parmi les points de ligne** passent sur la première ligne de la commande `line`. Les options des points de ligne restent où elles sont.
* **Un sous-type défini avant le premier point de ligne, ou sur celui-ci**, devient le sous-type de la ligne.
* **Les réglages trouvés plus bas** remontent parmi les réglages du début du fichier.

Les réglages du début vont de la ligne `encoding` au premier élément qui n'est ni un réglage, ni un commentaire, ni une ligne vide. Les commentaires et les lignes vides entre les réglages sont gardés. Les réglages qui remontent vont avant les dernières lignes vides de cette partie. Rien d'autre ne bouge.

### Lignes inutiles

Les lignes inutiles sont des parties du fichier qui n'ajoutent rien au dessin :

* les lignes de moins de deux points de ligne ;
* les aires sans contour ;
* les points de ligne répétés : des points de ligne consécutifs à la même place.

Mapiah les supprime quand il lit le fichier. Pour les garder, activez le réglage _Garder les lignes inutiles_ avant d'ouvrir le fichier.

Quand elles sont gardées, leur texte reste dans le fichier, à la même place :

* **Les lignes et les aires** n'apparaissent pas sur le canevas et ne peuvent pas y être sélectionnées. Pour les voir ou les modifier, utilisez le [mode texte](#mode-texte). Leurs ID ne peuvent pas être donnés à d'autres éléments.
* **Les points de ligne répétés** apparaissent en général comme un seul point. Si vous déplacez ou supprimez ce point, les points qui le répètent sont supprimés du fichier.

## Images

Vous pouvez mettre des images sous le dessin, pour dessiner par-dessus :

* **XVI** : des topographies exportées par Therion et d'autres programmes, avec des visées, des stations et une grille ;
* **des images matricielles**, comme des croquis numérisés ;
* **des images SVG**. Elles s'affichent seulement dans Mapiah, car XTherion ne les connaît pas.

Pour en ajouter une, appuyez sur I, ou cliquez sur _Ajouter une image_ dans la liste des images. Mapiah change alors le zoom pour montrer tout le dessin, avec la nouvelle image.

### La liste des images

Appuyez sur Alt+I, ou cliquez sur _Images_ dans le coin inférieur droit. Chaque image a :

* une case pour l'afficher ou la masquer ;
* une case pour afficher ou masquer sa grille, pour les images XVI seulement ;
* le nom de son fichier ;
* un bouton _Modifier l'image_, pour la déplacer, la redimensionner ou la tourner sur le canevas ;
* un bouton _Réinitialiser l'image_ ;
* un bouton _Supprimer l'image_ ;
* une poignée (⣿), pour changer sa place dans la liste.

Au-dessus de la liste, deux boutons agissent sur toutes les images : l'un les affiche ou les masque (Ctrl+I), l'autre affiche ou masque leurs grilles (Ctrl+G<!-- macos: ⌥⌘G -->). S'il y en a une de masquée, le bouton les affiche toutes.

### Visibilité d'une image

Une image masquée n'est pas dessinée, mais elle reste dans le fichier.

### Visibilité de la grille

Quand vous masquez la grille d'une image XVI, ses visées, ses stations, ses contours de galerie et les lignes de son croquis restent sur le canevas. Ce choix n'est pas enregistré : la grille est de nouveau affichée quand vous rouvrez le fichier.

### Contours de galerie

Les images XVI montrent le contour de la galerie autour de chaque visée qui a des dimensions gauche, droite, haut et bas. Ces contours sont en gris clair, sous les visées.

### Mode de transformation d'une image

1. Cliquez sur le bouton _Modifier l'image_ de l'image.
2. Déplacez, redimensionnez, tournez ou retournez l'image, comme décrit ci-dessous.
3. Appuyez sur Échap pour terminer.

L'image a de petites poignées noires dans les coins et au milieu de chaque côté. Cliquez sur l'image pour passer du redimensionnement à la rotation, et inversement.

Pour annuler tout ce que vous avez fait à l'image, cliquez sur _Réinitialiser l'image_. L'image reprend sa taille et son angle d'origine, revient aux coordonnées 0, 0 et redevient visible, avec sa grille. La racine XVI ne change pas.

### Déplacer une image

Faites glisser l'image, ou utilisez les touches fléchées. [Touches pendant un glisser](#touches-pendant-un-glisser) décrit les touches que vous pouvez garder appuyées. Avec Alt, vous pouvez commencer à faire glisser n'importe où sur le canevas.

### Redimensionner une image

Faites glisser une poignée noire. Pendant le glisser, vous pouvez garder appuyée :

* **Maj**, pour garder les proportions ;
* **Alt**, pour redimensionner des deux côtés à partir du centre ;
* **Ctrl**, pour un réglage plus fin.

Sous Linux, certains bureaux utilisent Alt+glisser pour déplacer les fenêtres. Si c'est le cas du vôtre, choisissez une autre touche pour cela dans les réglages de votre système.

**Pour retourner l'image**, appuyez sur Alt+M (horizontalement) ou Ctrl+M<!-- macos: ⇧⌘M --> (verticalement), ou utilisez les deux boutons à gauche du canevas.

### Tourner une image

1. Cliquez sur l'image en mode de transformation. Les poignées des coins deviennent courbes, et une marque montre le centre de rotation.
2. Faites glisser une poignée courbe pour tourner l'image.

L'image tourne autour du centre de rotation. Faites glisser la marque pour le changer. Dans les images XVI qui ont une racine XVI, vous ne pouvez pas déplacer le centre de rotation.

Pendant la rotation, vous pouvez garder appuyée :

* **Ctrl**, pour tourner par pas de l'angle d'aimantation ;
* **Maj**, pour garder en place le coin opposé.

### Changer l'ordre des images

Faites glisser la poignée (⣿) d'une image vers sa nouvelle place dans la liste. Une barre de couleur montre où elle ira. Ctrl+Z annule le changement.

Les images du haut de la liste sont dessinées sous les autres. C'est l'inverse de l'arbre du projet.

### Fichiers SVG

Un fichier SVG doit avoir un `viewBox`, ou une largeur `width` et une hauteur `height` en nombres. Sinon, Mapiah affiche une erreur et n'ajoute pas l'image.

## Touches pendant un glisser

Les mêmes touches servent quand vous déplacez des images, des éléments sélectionnés et des points sélectionnés d'une ligne. Vous pouvez les combiner.

### Déplacer avec la souris

Faites glisser ce qui est sélectionné. Le pointeur devient une main ouverte là où vous pouvez commencer à faire glisser : sur un point ou une ligne sélectionnés, ou sur la ligne de contour d'une aire sélectionnée. Sous Windows, il devient plutôt une croix de quatre flèches.

Pendant le glisser, vous pouvez garder appuyée :

* **Alt**, pour commencer à faire glisser n'importe où sur le canevas. La sélection ne change pas ;
* **Ctrl**, pour déplacer seulement à l'horizontale ou à la verticale ;
* **Maj**, pour désactiver l'aimantation un moment.

### Déplacer avec le clavier

* **Flèche** : déplace de la valeur du réglage _Pas de déplacement au clavier_, en unités du dessin.
* **Maj+Flèche** : déplace de dix fois cette valeur.
* **Alt+Flèche** : déplace de 1 pixel de l'écran.
* **Alt+Maj+Flèche** : déplace de 10 pixels de l'écran.

Ces touches déplacent aussi le dernier point de ligne d'une ligne que vous dessinez.

### Redimensionner, tourner et retourner des éléments

Il faut pour cela activer le réglage _Permettre de transformer les éléments_. La sélection a alors des poignées.

**Pour redimensionner**, faites glisser une poignée. Pendant le glisser, vous pouvez garder appuyée :

* **Maj**, pour garder les proportions ;
* **Alt**, pour redimensionner des deux côtés à partir du centre ;
* **Ctrl**, pour un réglage plus fin.

Sous Linux, certains bureaux utilisent Alt+glisser pour déplacer les fenêtres. Si c'est le cas du vôtre, choisissez une autre touche pour cela dans les réglages de votre système.

**Pour tourner**, cliquez sur les éléments sélectionnés, puis faites glisser une poignée de coin. Pendant le glisser, vous pouvez garder appuyée :

* **Ctrl**, pour tourner par pas de l'angle d'aimantation ;
* **Maj**, pour garder en place le coin opposé.

**Pour retourner**, appuyez sur Alt+M (horizontalement) ou Ctrl+M<!-- macos: ⇧⌘M --> (verticalement). Pendant une rotation, utilisez plutôt H et V.

## Scraps

L'arbre du projet donne la liste des scraps de chaque fichier `.th2`. Cliquez sur la flèche d'un fichier pour les voir. Comme dans Therion, le scrap du haut est dessiné par-dessus les autres.

Les fichiers ouverts qui ne sont pas dans le projet sont sous _Fichiers ouverts hors du projet_, même quand aucun projet n'est ouvert.

**Pour rendre un scrap actif**, choisissez une de ces façons :

* cliquez sur son entrée dans l'arbre du projet ;
* faites Alt+clic dessus sur le canevas ;
* appuyez sur Alt+K pour passer au suivant.

**Pour ajouter un scrap**, appuyez sur K, ou faites un clic droit sur l'entrée du fichier et choisissez _Ajouter un scrap_.

**Pour les autres actions**, faites un clic droit sur l'entrée d'un scrap. Vous pouvez le copier, le couper, le dupliquer, le supprimer, le masquer ou l'afficher, ouvrir ses options, changer sa place et, dans un projet, le renommer. Si plusieurs scraps sont sélectionnés, l'action s'applique à tous. Ctrl+clic en sélectionne plusieurs.

Ctrl+V colle les scraps copiés et coupés. Ctrl+Z annule ces modifications.

### Visibilité d'un scrap

Cliquez sur l'icône d'œil dans l'entrée d'un scrap pour l'afficher ou le masquer. Cela n'ouvre pas l'onglet du fichier. L'entrée d'un scrap masqué est atténuée, mais ses éléments restent dans l'arbre.

* Vous ne pouvez pas masquer le scrap actif. Rendez d'abord actif un autre scrap.
* Rendre actif un scrap masqué l'affiche. En mode texte, cliquer sur son entrée déplace seulement le curseur.
* Il n'y a pas d'icône d'œil dans un fichier qui a un seul scrap.

Pour agir sur tous les scraps à la fois, faites un clic droit sur l'entrée du fichier et choisissez _Masquer tous les scraps sauf l'actif_ ou _Afficher tous les scraps_.

### Changer l'ordre des scraps

Faites glisser l'entrée du scrap, ou utilisez son menu du clic droit ou les raccourcis (voir [Changer l'ordre](#changer-lordre)).

Un scrap nouveau, collé ou dupliqué va juste après le scrap actif. Pour savoir comment Therion ordonne les scraps sur la carte, voir [Comment fonctionne l'ordre](#comment-fonctionne-lordre).

## Simplifier des lignes

Simplifier une ligne supprime les points de ligne dont elle peut se passer, et garde presque la même forme.

1. Sélectionnez les lignes. Les points et les aires qui sont aussi sélectionnés ne changent pas.
2. Appuyez sur Ctrl+L.
3. Appuyez de nouveau pour simplifier davantage.

### Méthodes de simplification

* **Simplifier les lignes** (Ctrl+L) : chaque segment garde son type, droit ou courbe de Bézier.
* **Simplifier les lignes en courbes de Bézier** (B) : tout devient d'abord des courbes de Bézier.
* **Simplifier les lignes en segments droits** (Maj+B) : tout devient d'abord des segments droits.

### Simplifier avec un aperçu

_Simplifier des lignes avec aperçu_ (Ctrl+Maj+I) montre le résultat pendant que vous choisissez la méthode et l'intensité.

* **Pour garder le résultat**, cliquez sur _Enregistrer_ ou _Fermer_, ou cliquez en dehors de la fenêtre. Ctrl+Z l'annule en une seule étape.
* **Pour y renoncer**, cliquez sur le bouton _Annuler_ ou appuyez sur Échap. Les lignes restent comme avant.

Dans la version Mapiah Multiwindow, cet aperçu s'ouvre dans [sa propre fenêtre](#options-dans-leur-propre-fenêtre), que vous pouvez déplacer sur un autre écran. Pendant qu'elle est ouverte, vous pouvez zoomer et déplacer la vue du dessin avec la souris, le pavé tactile et les touches de zoom, pour voir le résultat de près. Le zoom ne change pas le résultat : la tolérance reste celle du zoom au moment de l'ouverture.

Tout le reste de la fenêtre du dessin attend que vous la fermiez. Un clic dans la fenêtre du dessin la ferme et garde le résultat.

### Comment les lignes sont simplifiées

* **Tolérance** : de combien la ligne peut s'écarter de sa forme d'origine. Elle commence à 1 pixel de l'écran, et augmente d'autant chaque fois que vous répétez la commande. Comme elle est mesurée à l'écran, réduire la vue simplifie davantage.
* **Les segments droits** utilisent l'[algorithme de Ramer-Douglas-Peucker](https://fr.wikipedia.org/wiki/Algorithme_de_Douglas-Peucker).
* **Les courbes de Bézier** utilisent leur propre algorithme.
* **Les lignes mixtes** sont traitées par parties : chaque suite de segments du même type est simplifiée séparément.

## Convertir des segments de ligne

Vous pouvez changer des segments droits en courbes de Bézier, et inversement :

* **J**, ou _Convertir les segments en courbes de Bézier_ ;
* **Maj+J**, ou _Convertir les segments en segments droits_.

Ce qui est converti dépend de l'endroit où vous êtes :

* **Avec des lignes sélectionnées** : tous leurs segments.
* **Dans l'[édition de ligne](#édition-de-ligne)** : les segments qui finissent aux points de ligne sélectionnés. Aucun segment ne finit au premier point d'une ligne : sélectionner seulement ce point ne suffit donc pas.

Les segments qui ont déjà ce type ne changent pas. La sélection reste la même, et Ctrl+Z annule la conversion.

## Couper une ligne aux points sélectionnés

1. Dans l'[édition de ligne](#édition-de-ligne), sélectionnez un ou plusieurs points de ligne, mais pas les extrémités de la ligne.
2. Appuyez sur Ctrl+P.

La ligne est coupée à chacun de ces points, et les nouvelles lignes sont sélectionnées. Ctrl+Z annule la coupe.

Si la ligne avait un ID, comme `wall1`, les nouvelles lignes sont `wall1-1`, `wall1-2`, etc.

Vous ne pouvez pas couper une ligne qui sert de contour à une aire. Mapiah affiche un message.

## Couper des lignes à leurs croisements

1. Sélectionnez deux lignes ou plus du même scrap.
2. Appuyez sur Ctrl+Maj+X.

Chaque ligne est coupée partout où elle croise une autre ligne sélectionnée, et les nouvelles lignes sont sélectionnées. Elles gardent les options de la ligne d'origine. Ctrl+Z annule la coupe.

Pour les ID et les contours d'aire, tout se passe comme dans [Couper une ligne aux points sélectionnés](#couper-une-ligne-aux-points-sélectionnés).

## Joindre des lignes aux extrémités communes

Cette commande réunit en une seule ligne les lignes dont les extrémités se touchent.

1. Sélectionnez deux lignes ou plus.
2. Appuyez sur Ctrl+J<!-- macos: ⇧⌘J -->, ou cliquez sur _Joindre les lignes aux extrémités communes_.

Les lignes jointes sont sélectionnées, et Ctrl+Z annule le changement.

* Deux extrémités se touchent quand elles sont à 3 pixels de l'écran au plus l'une de l'autre. Réduire la vue aide à joindre des lignes un peu écartées.
* Si les lignes forment des groupes séparés, chaque groupe devient une ligne.
* La nouvelle ligne a le type et les options de la première ligne sélectionnée de son groupe.
* Mapiah inverse le sens des lignes si besoin. Le dessin ne change pas de forme.

Si aucune extrémité n'en touche une autre, Mapiah affiche un message et ne change rien.

## Raccorder

_Raccorder…_ écrit une ligne `join`. Elle dit à Therion que les points et les lignes sélectionnés se raccordent à d'autres, le plus souvent d'autres scraps.

Le dessin ne change pas : Therion raccorde les éléments quand il fait la carte. Pour réunir des lignes en une seule, utilisez [Joindre des lignes aux extrémités communes](#joindre-des-lignes-aux-extrémités-communes).

1. Sélectionnez un ou plusieurs points et lignes, et rien d'autre. Le fichier doit faire partie du projet ouvert.
2. Cliquez sur _Raccorder…_.
3. Ajoutez les autres éléments par leur ID, comme une ligne d'un autre scrap.

Les éléments sans ID en reçoivent un quand vous les raccordez. La ligne `join` est une modification non enregistrée d'un fichier `.th`. Ctrl+Z demande s'il faut annuler les ID et la ligne ensemble, ou seulement les ID.

L'aide de la page principale décrit le reste de la fenêtre, dans _Raccorder_.

## Fusionner des aires

Cette commande remplace les aires sélectionnées par une seule, avec aussi peu de lignes de contour que possible.

1. Sélectionnez les aires, ou leurs lignes de contour.
2. Appuyez sur Ctrl+Maj+A, ou cliquez sur _Fusionner les aires_.

Ensemble, les aires doivent avoir au moins deux lignes de contour. Une seule aire qui a plusieurs lignes de contour convient aussi.

Pour sélectionner une aire sans passer par la fenêtre, faites Maj+clic sur sa ligne de contour (voir [Les aires et leurs lignes de contour](#les-aires-et-leurs-lignes-de-contour)).

La nouvelle aire est sélectionnée, et Ctrl+Z annule la fusion.

**Ce que deviennent les lignes de contour :**

* Les lignes qui ne sont pas fermées le sont par un segment droit.
* Les lignes qui se croisent, ou qui ont un segment en commun, deviennent une seule ligne qui suit leur contour extérieur.
* Les lignes qui n'en touchent aucune autre restent séparées, comme contours de la nouvelle aire.

**Options et ID :**

* La nouvelle aire a le type, les options et l'ID de la première aire sélectionnée.
* Chaque nouvelle ligne a les options et l'ID de la première ligne de son groupe.
* Les aires et les lignes sans ID en reçoivent un, car les contours d'aire en ont besoin.

Si une partie d'une ligne devait rester en dehors du contour extérieur, Mapiah affiche une erreur et ne change rien.

## Masquer des éléments

Masquez des éléments un moment pour travailler sur ce qui est dessous. Ctrl+H<!-- macos: ⇧⌘H --> fait une de ces deux choses :

* **Si des éléments sont sélectionnés**, il les masque. Le bouton est _Masquer les éléments sélectionnés_.
* **Si rien n'est sélectionné**, il affiche de nouveau tous les éléments masqués. Le bouton est _Afficher tous les éléments masqués_.

Les éléments masqués ne sont pas dessinés, et vous ne pouvez pas cliquer dessus. Ils restent dans le fichier, et sont de nouveau affichés quand vous le rouvrez.

Ce n'est pas l'option `visibility`, qui masque des éléments sur la carte faite par Therion.

## Chercher et sélectionner

Cette fenêtre trouve des éléments du scrap actif selon leurs caractéristiques, par exemple tous les points d'un type.

1. Cliquez sur ![Bouton Chercher](assets/help/images/buttonSearch.png "Chercher et sélectionner") dans le coin supérieur droit.
2. Cochez _Points_, _Lignes_ ou _Aires_. Vous pouvez en cocher plusieurs.
3. Choisissez les critères. Le bas de la fenêtre donne le nombre d'éléments trouvés.
4. Cliquez sur _Remplacer la sélection_ pour sélectionner seulement ces éléments. Ou utilisez _Ajouter à la sélection_ ou _Retirer de la sélection_.

_Réinitialiser_ efface les critères. Le bouton _Annuler_ ferme la fenêtre, et la sélection ne change pas.

### Critères

* _Tous_ : tous les éléments de cette nature. Ce choix désactive les autres critères.
* _Par ID_ : l'ID contient le texte que vous entrez. Majuscules et minuscules ne comptent pas.
* _Par type_ : un ou plusieurs types. La liste contient aussi les types inconnus trouvés dans le scrap.
* _Par sous-type_ : un ou plusieurs sous-types. Vous pouvez aussi en entrer un qui n'est pas dans la liste. Pour les points et les lignes seulement.
* _Par option_ : l'élément a une option (_Définie_) ou ne l'a pas (_Non définie_). _Indifférent_ ne tient pas compte de l'option.
* _Par option de segment de ligne_ : la même chose, pour les options des segments de ligne. Avec _Définie_, au moins un segment a l'option. Avec _Non définie_, aucun ne l'a. Pour les lignes seulement.

Un élément doit remplir **tous** les critères choisis pour sa nature. Les résultats de _Points_, _Lignes_ et _Aires_ s'ajoutent.

## Aimantation

Avec l'aimantation, ce que vous dessinez ou déplacez saute vers les cibles proches, comme une station ou un point de ligne. Pour la désactiver un moment, gardez Maj appuyée pendant que vous faites glisser.

**Pour désactiver ou activer toute l'aimantation**, appuyez sur Maj+S, même pendant que vous dessinez une ligne. Ce choix vaut pour tous les fichiers, et reste après un redémarrage de Mapiah. Les cibles que vous avez choisies sont gardées. Quand l'aimantation est désactivée, le bouton _Aimantation_ est gris.

_Activer l'aimantation_, en haut des options d'aimantation et dans les réglages, fait la même chose.

Cliquez sur ![Bouton Aimantation](assets/help/images/buttonSnap.png "Aimantation") dans le coin supérieur droit pour choisir les cibles.

**Aimantation aux points** (un seul choix) :

* _Aucune_ ;
* _Points_ : tous les points ;
* _Points par type_ : seulement les points des types que vous choisissez.

**Aimantation aux points de ligne** (un seul choix) :

* _Aucune_ ;
* _Points de ligne_ : les points de ligne de toutes les lignes ;
* _Points de ligne par type de ligne_ : seulement ceux des types de ligne que vous choisissez.

Dans les deux cas, _Aimanter aussi aux scraps inactifs_ ajoute les cibles des scraps inactifs qui sont visibles.

**Aimantation au fichier XVI** (autant de choix que vous voulez) :

* _Lignes de la grille_ ;
* _Intersections de la grille_ ;
* _Visées_ : le début et la fin de chaque visée ;
* _Lignes du croquis_ : les points de ligne du croquis ;
* _Stations_.

## Zoom et déplacement de la vue

**Pour zoomer**, tournez la molette de la souris, ou passez le pointeur sur _Options de zoom_ et cliquez sur un bouton :

* ![Bouton Agrandir](assets/help/images/buttonZoomIn.png "Agrandir") _Agrandir_ (=, + ou Ctrl++).
* ![Bouton Zoom 1:1](assets/help/images/buttonZoomOneToOne.png "Zoom 1:1") _Zoom 1:1_ (1 ou Ctrl+0) : une unité du dessin est un pixel de l'écran.
* ![Bouton Agrandir la sélection](assets/help/images/buttonZoomSelection.png "Agrandir la sélection") _Agrandir la sélection_ (2) : montre les éléments sélectionnés.
* ![Bouton Voir tout le scrap](assets/help/images/buttonZoomScrap.png "Voir tout le scrap") _Voir tout le scrap_ (3) : montre le scrap actif.
* ![Bouton Voir tout le fichier](assets/help/images/buttonZoomFile.png "Voir tout le fichier") _Voir tout le fichier_ (4) : montre tout le dessin.
* ![Bouton Tracer un rectangle de zoom](assets/help/images/buttonZoomSelectionWindow.png "Tracer un rectangle de zoom") _Tracer un rectangle de zoom_ (5) : faites glisser sur le canevas pour tracer un rectangle. Mapiah montre la partie du dessin qui est à l'intérieur.
* ![Bouton Réduire](assets/help/images/buttonZoomOut.png "Réduire") _Réduire_ (-, _ ou Ctrl+-).

**Pour déplacer la vue**, faites glisser avec le bouton droit de la souris. Pour utiliser plutôt le bouton du milieu (la molette), changez le réglage _Bouton de la souris qui déplace la vue_. Ctrl+molette de la souris déplace la vue verticalement, et Maj+molette de la souris la déplace horizontalement.

### Entrer le pourcentage de zoom

1. Cliquez sur le pourcentage, à droite de la barre d'état.
2. Entrez le nouveau zoom, comme 150 ou 12.5.
3. Appuyez sur Entrée, ou cliquez ailleurs. Échap annule.

Comme _Zoom 1:1_, ce zoom se fait autour de la sélection ou, si rien n'est sélectionné, autour du milieu du canevas.

### Aller à l'autre bout d'une ligne

Quand une seule ligne est sélectionnée, appuyez sur E, ou cliquez sur _Aller à l'autre bout de la ligne_. Le zoom ne change pas. Appuyez de nouveau pour revenir.

* Si un seul bout de la ligne est à l'écran, la vue se centre sur l'autre.
* Si aucun bout n'est à l'écran, la vue se centre sur le début de la ligne.
* Si les deux sont à l'écran, rien ne change.

Un bout très proche du bord de l'écran compte comme en dehors.

### Utiliser un pavé tactile

* **Déplacer la vue** : faites glisser deux doigts. Avec le réglage _Vitesse du déplacement à deux doigts_, le dessin se déplace plus ou moins que vos doigts. Sous macOS, le dessin continue de bouger un instant après un geste rapide.
* **Zoomer** : écartez les deux doigts pour agrandir la vue, et rapprochez-les pour la réduire. Le zoom se fait autour de la sélection, qui reste en place à l'écran. Si rien n'est sélectionné, il se fait autour du milieu du canevas, où que soit le pointeur.

Un même geste peut faire les deux. Le zoom commence seulement quand l'écart entre vos doigts change un peu : un simple glisser ne change donc pas le zoom.
