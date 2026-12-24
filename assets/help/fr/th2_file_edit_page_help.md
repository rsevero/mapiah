<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
C'est ici que vous modifiez les fichiers TH2.

_Note : pour Mapiah, les touches Ctrl et Meta (Commande sous macOS) sont équivalentes. Ci-dessous, les raccourcis indiquent « Ctrl » pour faire court._

Sous macOS, Ctrl+clic sur une entrée de l'arbre du projet ou sur un onglet ouvre plutôt son menu du clic droit. Pour sélectionner plusieurs entrées, utilisez Commande+clic.

## Sommaire
- [Sommaire](#sommaire)
- [Barre du haut](#barre-du-haut)
- [Onglets des fichiers](#onglets-des-fichiers)
- [Éditeur de texte du projet](#éditeur-de-texte-du-projet)
- [Ordre de dessin et arbre des éléments](#ordre-de-dessin-et-arbre-des-éléments)
- [Fichiers endommagés](#fichiers-endommagés)
- [Mode texte](#mode-texte)
- [Zone de dessin](#zone-de-dessin)
  - [Coin supérieur droit](#coin-supérieur-droit)
  - [Coin inférieur droit](#coin-inférieur-droit)
  - [Loupe](#loupe)
- [Dessiner des lignes](#dessiner-des-lignes)
  - [Liaison de carte](#liaison-de-carte)
- [Sélectionner des éléments](#sélectionner-des-éléments)
- [Opérations sur les éléments](#opérations-sur-les-éléments)
  - [Copier et coller](#copier-et-coller)
  - [Couper](#couper)
  - [Dupliquer](#dupliquer)
  - [Créer des ID](#créer-des-id)
- [Options des éléments](#options-des-éléments)
- [Options par défaut](#options-par-défaut)
- [Enregistrer](#enregistrer)
  - [Format du fichier d'origine](#format-du-fichier-dorigine)
- [Images](#images)
  - [Visibilité d'une image](#visibilité-dune-image)
  - [Mode de transformation d'une image](#mode-de-transformation-dune-image)
  - [Déplacer une image](#déplacer-une-image)
  - [Redimensionner une image](#redimensionner-une-image)
  - [Tourner une image](#tourner-une-image)
  - [Visibilité de la grille](#visibilité-de-la-grille)
  - [Contours de galerie](#contours-de-galerie)
  - [Changer l'ordre des images](#changer-lordre-des-images)
- [Touches pendant un glisser](#touches-pendant-un-glisser)
  - [Éléments sélectionnés](#éléments-sélectionnés)
  - [Extrémités et points de contrôle d'une ligne](#extrémités-et-points-de-contrôle-dune-ligne)
- [Scraps](#scraps)
  - [Visibilité d'un scrap](#visibilité-dun-scrap)
  - [Changer l'ordre des scraps](#changer-lordre-des-scraps)
- [Simplifier des lignes](#simplifier-des-lignes)
  - [Méthodes de simplification](#méthodes-de-simplification)
  - [Segments en courbe de Bézier](#segments-en-courbe-de-bézier)
  - [Segments mélangés](#segments-mélangés)
  - [Segments droits](#segments-droits)
- [Convertir des segments de ligne](#convertir-des-segments-de-ligne)
- [Couper une ligne aux points sélectionnés](#couper-une-ligne-aux-points-sélectionnés)
- [Couper des lignes à leurs croisements](#couper-des-lignes-à-leurs-croisements)
- [Joindre des lignes aux extrémités communes](#joindre-des-lignes-aux-extrémités-communes)
- [Raccorder](#raccorder)
- [Fusionner des aires](#fusionner-des-aires)
- [Masquer des éléments](#masquer-des-éléments)
- [Chercher et sélectionner](#chercher-et-sélectionner)
- [Aimantation](#aimantation)
- [Zoom et déplacement de la vue](#zoom-et-déplacement-de-la-vue)

## Barre du haut
* À droite :
  * ![Icône Enregistrer](assets/help/images/iconSave.png "Enregistrer")  _Enregistrer_ : enregistre les modifications dans le même fichier. Disponible seulement s'il y a des modifications à enregistrer. (Ctrl+S)
  * ![Icône Enregistrer sous](assets/help/images/iconSaveAs.png "Enregistrer sous")  _Enregistrer sous_ : enregistre les modifications dans un nouveau fichier. (Maj+Ctrl+S)
  * ![Icône Lancer Therion](assets/help/images/iconRunTherion.png "Lancer Therion")  _Lancer Therion_ : si aucun projet n'est chargé, ouvre un projet et l'exécute ; sinon, relance le projet chargé.
  * ![Icône Aide](assets/help/images/iconHelp.png "Aide")  _Aide_ : affiche cette fenêtre.

## Onglets des fichiers

Quand plusieurs fichiers sont ouverts, chacun a un onglet en haut de l'éditeur. L'onglet montre le nom du fichier et un bouton **X** pour le fermer.

L'icône devant le nom indique la nature du fichier, comme dans l'arbre du projet :
* un crayon : un fichier `.th2`, un dessin ;
* une feuille de texte : un fichier `.th` ;
* un engrenage : un fichier de configuration, comme `thconfig`.

Laissez le pointeur sur le nom pour voir le chemin complet du fichier, avec son extension.

**Ce que vous pouvez faire :**
* **Passer d'un fichier à l'autre** : cliquez sur l'onglet du fichier voulu.
* **Fermer un fichier** : cliquez sur le bouton **X** de l'onglet. Si le fichier a des modifications non enregistrées, Mapiah demande d'abord quoi faire. _Enregistrer_ les enregistre (un nouveau fichier ouvre la fenêtre _Enregistrer sous_) et ferme l'onglet. _Ne pas enregistrer_ les abandonne et ferme l'onglet. _Annuler_ garde l'onglet ouvert. Si l'enregistrement échoue, ou si vous annulez _Enregistrer sous_, l'onglet reste ouvert.
* **Faire défiler les onglets** : si beaucoup de fichiers sont ouverts, cliquez sur les onglets et faites glisser horizontalement.
* **Ouvrir plusieurs fichiers** : le bouton d'ouverture de la barre du haut permet de choisir et d'ouvrir plusieurs fichiers à la fois.

L'onglet du fichier actif est mis en évidence. Chaque fichier ouvert garde son état : vous pouvez passer de l'un à l'autre sans perdre votre travail.

## Éditeur de texte du projet

Les fichiers `thconfig` et `.th` du projet s'ouvrent dans des onglets de texte. La coloration et le repli des blocs facilitent la lecture. Pendant que vous écrivez, Mapiah attend une pause avant d'analyser le texte et d'actualiser l'arbre du projet. L'onglet est marqué comme modifié tant que son texte diffère du fichier sur le disque.

_Ctrl+Z_ annule et _Ctrl+Maj+Z_ rétablit les modifications du texte, comme sur le canevas, et sélectionne ce qui a changé. Les boutons _Annuler_ et _Rétablir_ de la barre d'outils de l'éditeur font de même ; ils sont actifs quand il y a quelque chose à annuler ou à rétablir. Le bouton _Abandonner les modifications non enregistrées_, placé avant eux, abandonne toutes les modifications non enregistrées en une fois. Chaque fichier garde son propre historique tant que le projet est ouvert, même après la fermeture de son onglet ou son enregistrement. Le texte écrit sans pause est une seule étape. Chaque commande est une étape : _Mettre en commentaire ou rétablir_, un mot complété, _Remplacer_, _Abandonner les modifications non enregistrées_, ou un changement fait par une commande de projet comme _Fixer une station…_, _Renommer une station…_ ou _Renommer un survey…_, même si le fichier n'avait pas d'onglet ouvert. Si vous annulez jusqu'au texte enregistré, l'onglet n'est plus marqué comme modifié. Fermer ou actualiser le projet efface les historiques.

_Ctrl+F_, ou le bouton en forme de loupe de la barre d'outils de l'éditeur, cherche dans le fichier actif dès que vous faites une pause dans le champ de recherche, ou tout de suite avec _Entrée_. _Afficher ou masquer le remplacement_, au début de la barre de recherche, montre le champ de remplacement, avec _Remplacer_ et _Tout remplacer_. _Ctrl+Maj+F_, ou le bouton en forme de loupe en haut de l'arbre du projet, cherche dans tous les fichiers du projet ; son bouton _Afficher ou masquer le remplacement_ propose _Tout remplacer_ dans tous ces fichiers.

_Complétion automatique_ : pendant que vous écrivez, une liste à côté du curseur propose les mots possibles à cet endroit. Elle propose les commandes du bloc où se trouve le curseur, avec d'abord le `end…` qui le ferme ; les options d'une commande après `-` ; les valeurs d'une option ; et les valeurs d'arguments comme les styles et les mesures de `data`, `units`, `flags`, ou les types et les formats de `export`.

La liste propose aussi des noms, ceux du projet tel que Mapiah l'a lu en dernier :
* après `input` et `source`, les fichiers et les dossiers voisins du fichier, d'abord les `.th`, les `.th2` et les `thconfig` (écrivez un dossier, comme `caves/`, pour voir son contenu) ; ils apparaissent un instant après l'ouverture de la liste ;
* après `select` et `unselect`, les surveys, les maps et les scraps du projet par leur nom complet, comme `first.main` ou `s1@first.main` ;
* après `equate`, les stations, nommées depuis le survey où se trouve le curseur, comme `3@deep` ;
* après `join`, les scraps, les lignes et les points, nommés de la même façon (voir ci-dessous) ;
* dans un bloc `map`, les maps et les scraps ;
* dans une `centreline`, après `fix`, `station`, `extend` et `mark`, les stations de ses lignes de données et celles du projet ;
* après `-layout`, les layouts.

Après `join`, la liste propose seulement les lignes et les points qui ont un ID, car un `join` ne peut pas nommer les autres. Après un scrap, elle propose seulement des scraps ; après une ligne ou un point, seulement des lignes et des points. Chaque ligne est suivie de son premier point, `:0`, de son dernier point, `:end`, dans l'ordre de son fichier, et de ses repères. Écrire `:` après le nom de la ligne les propose de nouveau.

La liste propose seulement les mots qui commencent par ce que vous avez écrit. _Entrée_, _Tab_ ou un clic insère le mot en surbrillance ; _Haut_ et _Bas_ changent de mot, _Page précédente_ et _Page suivante_ avancent d'une page. _Maj+Entrée_ ferme la liste et passe à la ligne. _Échap_ ferme la liste ; un second _Échap_ ferme la barre de recherche. Déplacer le curseur ailleurs, faire défiler le texte ou écrire une espace ferme aussi la liste. _Ctrl+Espace_ l'ouvre à la demande, même avant d'écrire. Après une commande ou une option dont le mot suivant a des propositions, comme `data` ou `-format`, la liste s'ouvre de nouveau. Avec le réglage _Complétion automatique_, la liste peut s'ouvrir seulement avec _Ctrl+Espace_, ou jamais.

Un mot qui ouvre un bloc, comme `survey`, `centreline`, `map`, `scrap`, `surface`, `layout` ou `code`, reçoit aussi le `end…` qui le ferme, sous une ligne vide. Le curseur reste après le mot. Mapiah n'ajoute rien si le bloc est déjà fermé plus bas, ni pour `source`, qui désigne le plus souvent un fichier. Le réglage _La complétion ajoute la fin des blocs_ permet de le désactiver. Un seul _Ctrl+Z_ annule le mot inséré, avec son `end…`. Les fichiers `.th2` en mode texte ont aussi la complétion (voir [Mode texte](#mode-texte)).

_Mettre en commentaire ou rétablir_, dans le menu du clic droit du texte, ou _Ctrl+/_, agit sur les lignes que touche le curseur ou la sélection, en entier même si une partie seulement est sélectionnée. Une ligne est en commentaire si son premier caractère est `#`. Si toutes ces lignes sont en commentaire, chacune perd son premier `#`. Sinon, chacune reçoit un `#` au début : une ligne déjà en commentaire en reçoit donc un second. Les lignes vides, ou qui contiennent seulement des espaces ou des tabulations, ne changent jamais et ne comptent pas. Une sélection qui finit au début d'une ligne ne comprend pas cette ligne. Un `#` après des espaces, comme dans `  # note`, ne suffit pas pour que la ligne soit en commentaire. L'entrée n'est pas proposée si le texte ne peut pas être modifié ou si toutes ces lignes sont vides. Un seul _Ctrl+Z_ annule l'action.

Mapiah signale les erreurs qu'il trouve en chargeant ou en analysant le texte, dans l'éditeur et dans l'arbre du projet. Therion signale les siennes pendant son exécution. Les deux sortes peuvent exister ensemble. Dans l'éditeur, une ligne concernée a un point dans la marge des numéros de ligne ; passez le pointeur sur le point ou sur le numéro pour lire ses messages. Si un message donne un fichier et une ligne, choisissez-le pour y aller. Un message sans ligne reste dans la sortie de l'exécution et ne mène à aucune ligne de l'arbre.

La bande étroite au bord droit du texte, la _règle d'aperçu_, représente tout le fichier, quelle que soit sa longueur : sa première ligne en haut, sa dernière en bas. Des traits de couleur y montrent où se trouvent les choses :
* en violet, les lignes modifiées depuis le dernier enregistrement du fichier (un trait violet fin là où des lignes ont été supprimées) ;
* en gris, les lignes sélectionnées ;
* en bleu-vert, les résultats de la recherche tant que la barre de recherche est ouverte (un bleu-vert plus foncé pour le résultat actuel) ;
* dans les couleurs des points de la marge, les lignes qui ont des messages.

Quand des traits se superposent, les messages sont dessinés au-dessus, puis la sélection, puis les résultats de la recherche, puis les modifications. Un cadre ombré montre la partie du fichier visible à l'écran. Cliquez ou faites glisser sur la règle pour faire défiler le texte jusqu'à cet endroit.

## Ordre de dessin et arbre des éléments

Dans l'arbre du projet, chaque fichier `.th2` a une flèche. La déplier charge le fichier et montre ses scraps puis, sous chaque scrap, ses points, ses lignes et ses aires. Les commentaires, les lignes vides, les réglages du fichier, les images et les points de ligne n'ont pas d'entrée ; ils restent à leur place dans le fichier.

* **Charger sans ouvrir d'onglet** : déplier un fichier le lit en arrière-plan. L'arbre affiche _Chargement…_ jusqu'à la fin. Aucun onglet ne s'ouvre et rien ne change. Seuls les fichiers dépliés sont lus ; une recherche ne suffit pas pour lire un fichier.
* **Ordre de dessin** : les entrées suivent l'ordre du fichier, qui est aussi celui de XTherion. Comme dans Therion, la première entrée est dessinée en dernier, par-dessus celles qui la suivent, et la dernière est tout en dessous. Comme dans XTherion, les points, les lignes et les aires dessinés, collés ou dupliqués vont juste au-dessus de l'élément sélectionné ou, si rien n'est sélectionné, du dernier élément dessiné ou collé : chacun se place donc par-dessus le précédent. Pour choisir la place des nouveaux éléments, sélectionnez celui au-dessus duquel ils doivent aller avant de choisir un outil de dessin. Si plusieurs éléments sont sélectionnés, ils vont au-dessus du premier dans le fichier. Si cet élément a été supprimé, ils vont à sa place. Juste après l'ouverture d'un fichier ou l'activation d'un scrap, ils vont au début du scrap, tout au-dessus. Dans un scrap, Therion regroupe d'abord les symboles selon leurs options `-place` (`bottom`, `default`, `top`) et `-clip`, puis suit l'ordre du fichier dans chaque groupe. Entre les scraps, Therion suit l'ordre du fichier seulement avec `scrap-sort off` dans le thconfig ; par défaut, il empile les scraps selon l'altitude moyenne de leurs stations, la plus haute au-dessus. Le canevas de Mapiah suit toujours l'ordre du fichier. Il dessine temporairement les éléments sélectionnés par-dessus les autres.
* **Aires** : le remplissage d'une aire est dessiné avec sa ligne de contour. Changer seulement la place de l'aire peut donc n'avoir aucun effet visible sur le canevas. Déplacez l'entrée de la ligne de contour pour changer le niveau du remplissage.
* **Libellés** : chaque entrée montre la nature de l'élément et son type (avec son sous-type, s'il en a un), puis, en italique, le nom d'une station ou le texte d'une étiquette ou d'une remarque, puis son ID Therion, s'il en a un, écrit comme dans le fichier. Passez le pointeur sur une étiquette ou une remarque de plusieurs lignes pour la lire en entier.
* **Icônes des types** : l'icône de chaque point, ligne ou aire est un petit aperçu de son type et de son sous-type, dessiné comme sur le canevas avec le réglage _Mode d'affichage des symboles_, sur la couleur de fond du canevas. Les lignes et les aires sont dans un petit cadre, avec une forme d'exemple toujours identique. L'aperçu d'une aire montre seulement son remplissage et son contour, pas les symboles de ses lignes de contour. Les icônes dépendent seulement du type et du sous-type : le zoom, la taille des symboles, l'échelle du scrap, les autres options et la forme de l'élément ne les changent pas. Un point étiquette montre sa marque, pas son texte.
* **Scraps** : les scraps sont d'abord repliés : déplier un fichier montre donc seulement ses scraps. Cliquez sur la flèche d'un scrap pour le replier ou le déplier. Un scrap replié montre une icône de sélection quand l'un de ses éléments est sélectionné.
* **Déplier les scraps au clavier** : _Maj+K_ déplie ou replie le scrap actif. _Alt+Maj+K_ déplie tous les scraps du fichier actif ou, s'ils sont tous dépliés, les replie. Ces raccourcis sont sans effet quand le filtre est actif.
* **Sélectionner** : cliquer sur un point, une ligne ou une aire le sélectionne, comme l'outil de sélection suivi d'un clic sur l'élément. Cliquer sur un point, une ligne, une aire ou un scrap ouvre aussi l'onglet du fichier s'il n'en a pas, et met cet onglet au premier plan. Un clic droit n'ouvre pas l'onglet. Cliquer sur un scrap le rend actif. Le canevas se déplace alors pour montrer la sélection, ou tout le scrap : il se déplace seulement autant que nécessaire, et réduit le zoom seulement si la sélection ne tient pas. Il n'agrandit jamais.
* **Sélectionner plusieurs entrées** : Ctrl+clic sur un point, une ligne ou une aire l'ajoute à la sélection du scrap actif ou l'en retire. Maj+clic étend la sélection depuis la dernière entrée cliquée. Ctrl+clic sur des scraps en sélectionne plusieurs pour changer leur ordre, sans changer le scrap actif ; un simple clic sur un scrap le rend seulement actif. Une sélection ne peut pas contenir des éléments de plusieurs scraps.
* **Double-clic** : double-cliquer sur un élément agrandit aussi la vue sur la sélection.
* **La sélection suit le canevas** : les entrées des éléments sélectionnés sur le canevas sont en surbrillance, ainsi que celle du scrap actif. Quand la sélection change, ou quand un autre onglet devient actif, l'arbre déplie si besoin le scrap et le fichier des éléments sélectionnés, sans jamais rien replier, et défile seulement autant que nécessaire pour montrer la première entrée sélectionnée. Pour garder repliés les scraps repliés, désactivez _Déplier dans l'arbre du projet les scraps des éléments sélectionnés_ dans les réglages. Une entrée masquée par le filtre reste masquée. Si l'arbre est masqué, il défile quand il réapparaît.
* **Faire glisser** : faites glisser les entrées sélectionnées pour les déplacer ensemble dans le fichier. Sur un point, une ligne ou une aire, la moitié supérieure les place avant, et la moitié inférieure après. Sur un scrap, les points, les lignes et les aires vont au début ou à la fin de ce scrap ; les scraps vont avant ou après tout le scrap. Les moitiés supérieure et inférieure d'un fichier désignent le début et la fin de sa liste de scraps. Un scrap replié se déplie si vous restez un instant dessus. L'arbre défile quand vous approchez de son bord. Vous ne pouvez pas faire glisser les entrées quand le filtre est actif.
* **Déplacements refusés** : Mapiah refuse de déplacer ensemble des scraps et des éléments de dessin, et de déplacer un élément d'un fichier à un autre. Déplacer une aire dans un autre scrap emporte ses lignes de contour ; Mapiah refuse un déplacement qui laisserait une ligne de contour dans un autre scrap qu'une aire qui l'utilise. L'aperçu du glisser dit pourquoi Mapiah refuse. Dans _Déplacer vers un scrap_, la raison est sous le nom des scraps non disponibles.
* **Menu d'ordre** : faites un clic droit sur un élément pour choisir _Avancer d'un plan_, _Reculer d'un plan_, _Mettre au premier plan_ ou _Mettre à l'arrière-plan_. Les points, les lignes et les aires ont aussi _Déplacer vers un scrap_. Un clic droit sélectionne un élément de dessin non sélectionné ; une entrée déjà sélectionnée garde la sélection. Ces actions déplacent des éléments entiers, avec le contenu d'une ligne ou d'une aire.
* **Créer des ID** : le menu du clic droit des fichiers, des scraps et des éléments donne un ID aux points, aux lignes et aux aires qui n'en ont pas (voir [Créer des ID](#créer-des-id)).
* **Raccourcis d'ordre** : Ctrl+] avance la sélection d'un plan, Ctrl+[ la recule d'un plan, Ctrl+Maj+] la met au premier plan et Ctrl+Maj+[ à l'arrière-plan (Cmd au lieu de Ctrl sous macOS). Ils agissent dans l'onglet de canevas actif sur les éléments sélectionnés, ou sur les scraps sélectionnés dans l'arbre, quand cet onglet a le focus du clavier. Ils sont sans effet si Alt est enfoncée.
* **Annuler** : chaque modification faite dans l'arbre ouvre si besoin l'onglet du fichier, et Ctrl+Z l'annule. Ces modifications sont désactivées en mode texte (voir [Mode texte](#mode-texte)).
* **Filtrer** : le champ _Filtrer l'arbre_ cherche aussi dans les libellés complets des scraps et des éléments des fichiers déjà chargés et valides, avec les noms des stations et le texte des étiquettes et des remarques. Les entrées trouvées apparaissent avec leur scrap et leur fichier.
* **Fermer un onglet** : si le fichier est déplié dans l'arbre, fermer son onglet garde ses éléments dans l'arbre, sauf s'il avait des modifications non enregistrées et que vous avez choisi _Ne pas enregistrer_.

## Fichiers endommagés

Quand un fichier `.th2` a un problème de lecture ou de structure, Mapiah le marque comme endommagé. Ses éléments et son canevas ne sont pas disponibles. Corrigez-le avec _Modifier comme texte_ (ou F2) sur sa page, ou dans un autre éditeur de texte, puis rechargez-le.

Exemples de problèmes :
* un point, une ligne ou une aire hors d'un scrap ;
* un scrap dans un autre scrap ;
* un `endscrap` sans scrap ouvert, ou un `endline`, un `endarea` ou un `endscrap` manquant ;
* un contour d'aire qui ne désigne pas une ligne valide ;
* une commande mal écrite, ou une commande ou une option inconnue.

Un type de point, de ligne ou d'aire inconnu est accepté ; une option inconnue est une erreur.

* **Dans l'arbre du projet** : l'entrée du fichier porte une pastille avec le nombre de ses problèmes. Passez le pointeur dessus pour voir la ligne et la nature des premiers. Déplier l'entrée montre une seule ligne : elle explique qu'il faut corriger le fichier avec _Modifier comme texte_, ou hors de Mapiah puis le recharger.
* **Dans un onglet** : ouvrir un fichier endommagé, depuis le projet ou seul, montre une page à la place du canevas. Elle explique la situation, donne le chemin du fichier avec un bouton _Copier le chemin_, et la liste des problèmes, avec la ligne, la nature du problème et le texte de la ligne. _Détails_ montre le message d'origine, utile pour signaler un problème.
* **Modifier comme texte** : montre le texte du fichier tel qu'il est sur le disque, avec les problèmes marqués sur leurs lignes et le curseur sur le premier. Un fichier qui ne peut pas être lu comme un texte, ou qui n'est pas valide dans son encodage, ne s'ouvre pas ainsi ; le message dit quoi corriger. Voir [Mode texte](#mode-texte).
* **Appliquer la correction** : quand le texte n'a plus de problème, l'appliquer (en quittant le mode texte ou en enregistrant) rend le canevas disponible. Cette première application n'est pas une étape d'annulation : vous ne pouvez pas revenir au fichier endommagé. La correction reste à enregistrer ; fermer ou recharger l'onglet demande d'abord s'il faut l'enregistrer, comme pour une modification du canevas.
* **Quitter le mode texte** : si le texte corrige le fichier, vous voyez le canevas. Si le texte modifié a encore des problèmes, un bandeau dit qu'il ne peut pas être appliqué. Si vous n'avez rien changé, vous revenez à la page du fichier endommagé. Tant que le fichier est endommagé, le bouton s'appelle _Quitter le mode texte_.
* **Recharger** : après avoir corrigé le fichier hors de Mapiah, utilisez le bouton _Recharger_ de cette page, ou faites un clic droit sur l'entrée du fichier, ou sur la ligne d'explication, et choisissez _Recharger_. Mapiah relit le fichier du disque. Si le fichier a des modifications non enregistrées, Mapiah demande d'abord quoi faire, comme à la fermeture de l'onglet : _Enregistrer_ les enregistre puis recharge, _Ne pas enregistrer_ les abandonne et recharge, _Annuler_ ne recharge pas. Ce choix existe aussi pour un fichier dont le chargement a échoué pour une raison imprévue.
* **Lancer Therion** : quand vous exécutez le projet chargé, la fenêtre d'exécution vous avertit des fichiers chargés du projet qui sont endommagés sur le disque, car Therion peut échouer à cause d'eux. L'exécution démarre quand même. Un fichier corrigé en mode texte mais pas encore enregistré compte encore comme endommagé, car Therion lit le disque ; l'avertissement l'indique avec « (correction non enregistrée) ». L'avertissement porte seulement sur les fichiers chargés : si vous enregistrez la correction sous un nouveau nom, avec _Enregistrer sous_, le fichier d'origine, toujours endommagé sur le disque, peut faire échouer l'exécution sans avertissement.

Certaines lignes ne sont pas un problème pour Mapiah, mais Therion les lit autrement et signale le plus souvent une erreur :
* un commentaire que Therion ne voit pas au même endroit : dans `point 1 2 station#x`, il n'y a pas de commentaire pour Therion, car un `#` dans un mot en fait partie ; dans `-text #b`, il y en a un, et `-text` n'a donc pas de valeur ;
* une espace insécable, ou une autre espace hors ASCII, dans un mot, comme dans `point 1 2 station -id p1` avec une espace insécable après `-id` : pour Therion, c'est un seul mot, car seuls les caractères jusqu'à l'espace ordinaire séparent les mots ;
* un guillemet double dans le nom d'une station ou dans la référence d'un scrap, comme `-name "c""d"`, que Therion refuse ;
* une commande ou une option qui n'est pas en minuscules, comme `POINT 1 2 station`, `-Text` ou `Smooth off` dans une ligne, ou une valeur d'option comme `-align TOP` : Therion les reconnaît seulement en minuscules, comme les valeurs de `-align`, `-clip` ou `smooth`.

Elles ne rendent pas le fichier endommagé ; Mapiah affiche un avertissement :

* **Dans l'arbre du projet** : l'entrée du fichier porte une pastille d'avertissement avec le nombre de ces lignes. Passez le pointeur dessus pour voir les premières, avec ce que Therion lit autrement. La pastille se met à jour après chaque modification, annulation et rétablissement.
* **En mode texte** : ces lignes ont des marques d'avertissement, dès l'ouverture du mode texte et pendant que vous écrivez. Avec le réglage _Ouvrir en mode texte les fichiers avec des avertissements_, un tel fichier s'ouvre directement en mode texte.

## Mode texte

Un onglet `.th2` peut montrer son fichier comme du texte Therion, que vous pouvez modifier.

* **Changer de mode** : le bouton _Texte_ du coin supérieur droit, ou F2, montre le texte du fichier ; le bouton _Canevas_ de la vue texte, ou F2, revient au canevas. En mode texte, les boutons du canevas, les derniers types utilisés et la barre d'état sont masqués. Passer à un onglet en mode texte place le curseur dans le texte. Si une image est en cours d'insertion, Mapiah attend la fin. Un fichier avec un retour chariot qui n'est pas suivi d'un saut de ligne ne peut pas s'ouvrir en mode texte : corrigez ses fins de ligne dans un autre éditeur, puis rechargez-le.
* **Sélection** : passer en mode texte place le curseur sur le premier élément sélectionné, dans l'ordre du fichier. Si rien n'est sélectionné, il va sur la ligne `scrap` du scrap actif : si vous ne le déplacez pas, ce scrap reste actif au retour. Quitter le mode texte sélectionne l'élément de la ligne du curseur : un point, une ligne ou une aire est sélectionné ; un point de ligne ouvre l'édition de la ligne avec ce point sélectionné ; une ligne de scrap rend ce scrap actif ; une ligne de premier niveau vide la sélection. Le canevas se déplace pour montrer la sélection, seulement autant que nécessaire, et réduit le zoom seulement si elle ne tient pas.
* **Appliquer** : quitter le mode texte ou enregistrer vérifie le texte modifié et, s'il n'a pas de problème, l'applique au dessin en une seule étape d'annulation. S'il a des problèmes, rien ne s'applique, les lignes concernées sont marquées, et un bandeau propose _Continuer à modifier_ et _Abandonner les modifications du texte_. Les caractères que l'encodage du fichier ne peut pas contenir, un texte que Mapiah ne peut pas lire et des ID en double sont aussi des problèmes. _Abandonner les modifications du texte_, dans le bandeau ou la barre d'outils du texte, revient au canevas sans changer le fichier.
* **Marques** : pendant que vous écrivez, des marques d'information montrent les lignes que l'enregistrement récrira ou supprimera (points de ligne en double, lignes de moins de deux points, aires sans contour), les réglages qui remonteront au début du fichier (la marque dit à quelle ligne), et les lignes ou fins de ligne ajoutées. Des marques d'avertissement montrent les lignes que Therion lit autrement que Mapiah (voir [Fichiers endommagés](#fichiers-endommagés)). Aucune n'empêche d'appliquer le texte.
* **Annuler** : avant votre première modification du texte, Ctrl+Z et Ctrl+Maj+Z annulent et rétablissent les modifications du canevas, et le texte suit. À partir de la première modification du texte, ils agissent seulement sur le texte, comme dans les onglets de texte : le texte écrit sans pause est une étape, chaque commande est une étape, et ce qui a changé est sélectionné. Vous ne pouvez plus annuler les modifications du canevas avant de quitter le mode texte. L'historique du texte recommence à chaque passage en mode texte. Écrire n'efface jamais l'historique du canevas. Chaque application est une étape d'annulation du canevas.
* **Enregistrer** : _Enregistrer_ vérifie et applique d'abord le texte ; un texte avec des problèmes n'est jamais écrit. Après l'enregistrement, le texte montre exactement ce qui a été écrit, et son historique recommence. _Enregistrer sous_ vérifie le texte avant d'ouvrir la fenêtre de choix du fichier, et l'applique quand vous avez choisi un nom ; annuler ne change rien, et vous ne pouvez pas modifier le texte tant que la fenêtre est ouverte. Si l'éditeur de texte ne peut pas se rouvrir après un enregistrement, ou après une annulation ou un rétablissement du canevas, Mapiah revient au canevas avec un message ; rien n'est perdu, et F2 rouvre le texte.
* **Réglages du fichier** : Mapiah garde les commentaires et les lignes vides entre les réglages du début du fichier. Les réglages trouvés plus bas remontent dans cette partie, avant ses dernières lignes vides. L'enregistrement depuis le canevas suit la même règle (voir [Format du fichier d'origine](#format-du-fichier-dorigine)).
* **L'arbre du projet** : un clic ou un clic droit sur une entrée place le curseur du texte sur cet élément ou ce scrap, même après vos modifications, sans changer la sélection du canevas ni le scrap actif. Le glisser-déposer, l'ordre de dessin, _Déplacer vers un scrap_, _Couper_, _Dupliquer_, _Supprimer_, _Ajouter un scrap_, _Options…_ et les propriétés de l'onglet sont désactivés ; revenez au canevas pour les utiliser. L'encodage se change sur la ligne `encoding`. _Copier_ existe aussi pour les points, les lignes et les aires : il copie leur texte TH2, que vous pouvez coller dans le texte. Les ID sont copiés tels quels : coller dans le même fichier donne des ID en double, à corriger. La visibilité des scraps fonctionne comme sur le canevas. Pendant que Mapiah applique ou enregistre le texte, les clics dans l'arbre sont sans effet.
* **Chercher** : Ctrl+F cherche et remplace dans le texte, comme dans les onglets `thconfig` et `.th`. La recherche dans plusieurs fichiers ne comprend pas les `.th2`.
* **Complétion automatique** : fonctionne comme dans les onglets `thconfig` et `.th` (voir [Éditeur de texte du projet](#éditeur-de-texte-du-projet)). Elle propose `scrap`, `join` et `encoding` hors d'un scrap ; `point`, `line`, `area` et `join` dans un scrap ; les types de point, de ligne et d'aire et, après `type:`, leurs sous-types, comme `wall:blocks` ; après `-`, les options de ce type, sauf celles déjà sur la ligne ; les valeurs d'options comme `-visibility`, `-align`, `-place`, `-outline`, `-subtype` ou `-projection` ; dans un bloc `line`, les options de point de ligne de son type, comme `smooth`, `l-size` ou `altitude`, avec leurs valeurs ; et le `end…` du bloc où se trouve le curseur. `scrap`, `line` et `area` reçoivent aussi leur `end…`, comme dans les autres onglets. Dans un bloc `area`, elle propose les ID des lignes du scrap que l'aire ne cite pas encore. Après `-name` d'un point `station` et `-from` d'un point `extra`, elle propose les stations du projet, et après `-scrap` d'un point `section`, ses scraps, nommés depuis le survey qui lit le fichier. Après `join`, elle propose la même chose que dans un onglet `.th`, avec les objets du texte en cours de modification, même ceux qui ne sont pas encore appliqués au dessin. Elle ne propose pas de coordonnées, et rien pendant que Mapiah applique ou enregistre le texte.
* **Mettre en commentaire** : _Mettre en commentaire ou rétablir_, dans le menu du clic droit, et Ctrl+/ fonctionnent comme dans les onglets `thconfig` et `.th` (voir [Éditeur de texte du projet](#éditeur-de-texte-du-projet)). Les lignes `##XTHERION##` n'ont pas de traitement particulier : si vous en rétablissez une, elle devient `#XTHERION##…`, que XTherion ne lit plus.
* **Règle d'aperçu** : fonctionne comme dans les onglets `thconfig` et `.th` (voir [Éditeur de texte du projet](#éditeur-de-texte-du-projet)). Les lignes modifiées sont celles qui diffèrent du texte à l'ouverture du mode texte ou au dernier enregistrement.

## Zone de dessin

### Coin supérieur droit
Les boutons sont sur deux rangées. Première rangée :
* ![Bouton Chercher](assets/help/images/buttonSearch.png "Chercher")  _Chercher_ : ouvre la fenêtre de recherche et de sélection. (Voir [Chercher et sélectionner](#chercher-et-sélectionner))
* ![Bouton Supprimer](assets/help/images/buttonDelete.png "Supprimer")  _Supprimer_ : supprime les éléments sélectionnés. Disponible seulement si un élément au moins est sélectionné. (Suppr ou Retour arrière)
* ![Bouton Annuler](assets/help/images/buttonUndo.png "Annuler")  _Annuler_ : annule la dernière modification. Disponible seulement s'il y a une modification à annuler. (Ctrl+Z)
* ![Bouton Rétablir](assets/help/images/buttonRedo.png "Rétablir")  _Rétablir_ : rétablit la dernière modification annulée. Disponible seulement s'il y a une modification à rétablir. (Ctrl+Maj+Z)

Seconde rangée, avec les aides à la vue et au dessin :
* _Texte_ : montre le fichier comme du texte (voir [Mode texte](#mode-texte)). (F2)
* ![Bouton Loupe](assets/help/images/buttonLoupe.png "Loupe")  _Loupe_ : affiche ou masque la loupe. Le bouton paraît enfoncé quand la loupe est affichée. (Voir [Loupe](#loupe)) (Ctrl+Alt+Z)
* _Sens des lignes_ : affiche ou masque les traits qui indiquent le sens des lignes non sélectionnées, comme le réglage _Afficher le sens des lignes non sélectionnées_. Le bouton paraît enfoncé quand ils sont affichés. (Ctrl+Alt+R)
* ![Bouton Aimantation](assets/help/images/buttonSnap.png "Aimantation")  _Aimantation_ : affiche ou masque la fenêtre des options d'aimantation. (Voir [Aimantation](#aimantation))
* _Options par défaut_ : ouvre la fenêtre où vous choisissez les valeurs par défaut des options des nouveaux points, lignes et aires. (O, si aucun élément n'est sélectionné)

Si vous faites une nouvelle modification alors que des modifications annulées peuvent encore être rétablies, Mapiah les garde dans l'historique d'annulation : vous pouvez toujours les retrouver.

### Coin inférieur droit
* ![Bouton Images](assets/help/images/buttonImages.png "Images")  _Images_ : ouvre la fenêtre des images, avec toutes les images du fichier. Chaque image a une case de visibilité, une case de visibilité de la grille (images XVI seulement), un bouton de suppression et une poignée pour changer l'ordre. La fenêtre a aussi un bouton pour ajouter une image (I). (Alt+I)
* ![Bouton de sélection](assets/help/images/buttonSelectElement.png "Sélectionner un élément")  _Sélectionner un élément_ : permet de sélectionner des éléments du fichier TH2. (C)
* ![Bouton d'édition de ligne](assets/help/images/buttonLineEdit.png "Édition de ligne")  _Édition de ligne_ : permet de modifier une ligne du fichier TH2. (N)
  * Avec l'outil de sélection, double-cliquer sur une ligne ou sur l'un de ses segments visibles passe aussi à l'édition de cette ligne.
  * _Échap_ désélectionne les points de ligne sélectionnés ; si aucun n'est sélectionné, _Échap_ quitte l'édition de ligne, et la ligne reste sélectionnée.
  * Faites glisser une courbe de Bézier par un point de la courbe pour la plier : les extrémités restent en place et le point saisi suit le pointeur. Les jonctions lissées restent lissées. Les extrémités du segment sont ensuite sélectionnées. Maintenez _Ctrl_ pour limiter le mouvement à l'horizontale ou à la verticale, ou _Maj_ pour désactiver l'aimantation un moment. Faire glisser un segment droit dessine toujours une fenêtre de sélection.
* ![Bouton Ajouter un élément](assets/help/images/buttonAddElement.png "Ajouter un élément")  _Ajouter un élément_ : permet d'ajouter des éléments au fichier TH2. Au passage de la souris, ces boutons apparaissent :
  * ![Bouton Ajouter un point](assets/help/images/buttonAddPoint.png "Ajouter un point")  _Ajouter un point_ : ajoute un point. (P)
  * ![Bouton Ajouter une ligne](assets/help/images/buttonAddLine.png "Ajouter une ligne")  _Ajouter une ligne_ : ajoute une ligne. (L)
  * ![Bouton de ligne à main levée](assets/help/images/buttonAddFreehandLine.png "Ajouter une ligne à main levée")  _Ajouter une ligne à main levée_ : dessine une ligne en faisant glisser le pointeur ; le tracé est simplifié et enregistré en une suite de segments droits. (F)
  * ![Bouton Ajouter une aire](assets/help/images/buttonAddArea.png "Ajouter une aire")  _Ajouter une aire_ : ajoute une aire. (A)
* ![Bouton Options de zoom](assets/help/images/buttonZoomOptions.png "Options de zoom")  _Options de zoom_ : présente les options de zoom. Au passage de la souris, ces boutons apparaissent :
  * ![Bouton Agrandir](assets/help/images/buttonZoomIn.png "Agrandir")  _Agrandir_ : agrandit la vue. (= ou +)
  * ![Bouton Zoom 1:1](assets/help/images/buttonZoomOneToOne.png "Zoom 1:1")  _Zoom 1:1_ : montre les éléments à leur taille d'origine : chaque point TH2 correspond à un pixel de l'écran. (1)
  * ![Bouton Agrandir la sélection](assets/help/images/buttonZoomSelection.png "Agrandir la sélection")  _Agrandir la sélection_ : montre les éléments sélectionnés. (2)
  * ![Bouton Voir tout le scrap](assets/help/images/buttonZoomScrap.png "Voir tout le scrap")  _Voir tout le scrap_ : montre tout le scrap actif. (3)
  * ![Bouton Voir tout le fichier](assets/help/images/buttonZoomFile.png "Voir tout le fichier")  _Voir tout le fichier_ : montre tous les éléments du fichier. (4)
  * ![Bouton Agrandir une zone](assets/help/images/buttonZoomSelectionWindow.png "Agrandir une zone")  _Agrandir une zone_ : montre la zone que vous tracez avec la souris. (5)
  * ![Bouton Réduire](assets/help/images/buttonZoomOut.png "Réduire")  _Réduire_ : réduit la vue. (- ou _)

### Loupe
Quand la souris est sur la zone de dessin, une loupe s'affiche dans le coin inférieur gauche, au-dessus de la barre d'échelle. Elle montre le dessin agrandi autour du pointeur, et le suit quand il se déplace sur le canevas.

Faites glisser l'onglet sur son bord supérieur pour la placer où vous voulez dans la zone de dessin. Mapiah retient cette place. Un double-clic sur l'onglet remet la loupe dans le coin. Les clics et les glissers sur la loupe agissent sur le dessin qui est dessous.

**Ctrl+Alt+Z**, ou le bouton ![Bouton Loupe](assets/help/images/buttonLoupe.png "Loupe") du coin supérieur droit, l'affiche ou la masque. Les réglages _Afficher la loupe_ et _Grossissement de la loupe_, dans la section Édition TH2 des réglages, la contrôlent.

## Dessiner des lignes
Quand vous dessinez une ligne, chaque nouveau segment est d'abord droit. Pour en faire une courbe de Bézier, ne relâchez pas le bouton de la souris et faites glisser. La position de la souris est alors le seul point de contrôle d'une courbe de Bézier quadratique.

Le comportement exact dépend du réglage _Méthode de création des lignes_ :
* **Mapiah, quadratique** suit la description ci-dessus. Maintenez _Maj_ pendant le glisser pour limiter le point de contrôle au multiple le plus proche de l'angle d'aimantation, par rapport au nœud commun.
* **xTherion, cubique lissée** utilise la position de la souris comme futur point de contrôle du segment suivant, et place l'autre point de contrôle du segment actuel à l'opposé de l'extrémité commune. Maintenez _Ctrl_ pendant le glisser pour garder ce point symétrique à une distance fixe. Maintenez _Maj_ pour limiter le point de contrôle au multiple le plus proche de l'angle d'aimantation, par rapport au nœud commun. Vous pouvez combiner _Maj_ et _Alt_.

Avec les deux méthodes, maintenez _Maj_ quand vous posez un nœud pour le limiter au multiple le plus proche de l'angle d'aimantation, par rapport au nœud précédent.

Avec « xTherion, cubique lissée », vous pouvez aussi faire du nœud commun un angle, en séparant les deux points de contrôle. Commencez le glisser normalement pour définir le point de contrôle du segment actuel. Puis, sans relâcher le bouton de la souris, maintenez _Alt_ et continuez de glisser pour redéfinir seulement le futur point de contrôle du segment suivant. La poignée du segment actuel ne bouge plus.

Avec les deux méthodes, pendant le dessin :
* _Retour arrière_ ou _Suppr_ supprime le dernier nœud créé. Si c'était le seul segment terminé, Mapiah revient au nœud de départ, et vous pouvez continuer.
* _Échap_ supprime toute la ligne en cours, pour en commencer une autre.
* _Maj+L_ convertit le dernier segment (en cours) de courbe de Bézier en segment droit, et _Maj+U_ de segment droit en courbe de Bézier. Les points de contrôle se placent alors au tiers et aux deux tiers du segment.

Pendant le dessin d'une ligne, vous pouvez aussi déplacer le dernier nœud créé au clavier :
* une touche _Flèche_ le déplace du pas réglé (`TH2Edit_NudgeFactor`), en pixels du canevas ;
* _Maj+Flèche_ le déplace de dix fois ce pas ;
* _Alt+Flèche_ le déplace de 1 pixel de l'écran ;
* _Alt+Maj+Flèche_ le déplace de 10 pixels de l'écran.

Dans Therion, et donc dans Mapiah, les courbes de Bézier sont cubiques : chaque segment a 2 points de contrôle. À la création du segment seulement, Mapiah fait comme si la courbe était quadratique, avec un seul point de contrôle, pour faciliter le tracé. La courbe créée est bien une courbe cubique, avec ses deux points de contrôle.

### Liaison de carte
Sélectionnez des points de section transversale (`section`) et appuyez sur Ctrl+Alt+X. Mapiah cherche, dans l'option `scrap` de chaque point, un nom qui finit par « -xs-STATION », où STATION est la station où la section a été levée. Il cherche ensuite un point de type `station` dont l'option `name` est STATION. S'il trouve les deux, il crée une ligne de type `map-connection` entre le point de section et le point station.

## Sélectionner des éléments
Pour sélectionner un élément, cliquez dessus avec l'outil de sélection. Pour en sélectionner plusieurs, maintenez _Maj_ et cliquez sur chacun. Pour désélectionner un élément, maintenez _Maj_ et cliquez dessus. Pour sélectionner tous les éléments, utilisez le choix correspondant de l'outil de sélection ou le raccourci _Ctrl+A_.

Vous pouvez aussi tracer une fenêtre de sélection. Cliquez avec le bouton gauche sur une partie vide du canevas, maintenez le bouton et faites glisser la souris. Tous les éléments situés en tout ou partie dans la fenêtre sont sélectionnés. Pour les ajouter à la sélection, maintenez _Maj_ pendant le glisser.

Quand vous cliquez sur une ligne qui fait partie du contour d'une aire, le résultat dépend des touches maintenues :

1. **Aucune touche (ou une autre combinaison que les suivantes)** : l'aire et la ligne peuvent toutes deux être sélectionnées. Si une seule est déjà sélectionnée, l'autre s'ajoute. Sinon, une fenêtre vous demande quels éléments ajouter à la sélection.
2. **Ctrl+clic (sans Alt ni Maj)** : seules les lignes de contour s'ajoutent à la sélection, sans fenêtre. Si l'aire a plusieurs lignes de contour, le premier clic les sélectionne toutes. Si vous gardez Ctrl enfoncée, les clics suivants passent d'une ligne de contour à l'autre, dans leur ordre dans l'aire, puis les sélectionnent toutes de nouveau.
3. **Ctrl+Alt+clic (sans Maj)** : seule l'aire s'ajoute à la sélection, sans fenêtre.

## Opérations sur les éléments

### Copier et coller
Vous pouvez copier les éléments sélectionnés, puis les coller dans le fichier actuel ou dans un autre fichier ouvert.

**Pour copier :**
- Sélectionnez un élément au moins.
- Appuyez sur _Ctrl+C_.

**Pour coller :**
- Appuyez sur _Ctrl+V_.
- Les éléments collés apparaissent dans le scrap actif.
- Ce qu'ils contiennent (segments de ligne, contours d'aire, etc.) est collé avec eux.
- Si l'ID d'un élément collé existe déjà dans le fichier, Mapiah en crée un nouveau et met les références à jour.
- Les éléments collés deviennent la sélection : vous pouvez aussitôt les modifier ou les déplacer.
- _Ctrl+Z_ annule le collage.

**D'un fichier à l'autre :**
Quand plusieurs fichiers sont ouverts, copiez les éléments dans l'un, passez à l'onglet de l'autre et appuyez sur _Ctrl+V_.

### Couper
Couper copie les éléments sélectionnés, puis les retire du fichier.

**Pour couper :**
- Sélectionnez un élément au moins.
- Appuyez sur _Ctrl+X_.
- Les éléments sont copiés, puis retirés du fichier.
- Vous pouvez les coller avec _Ctrl+V_ dans le même fichier ou dans un autre fichier ouvert.
- _Ctrl+Z_ annule l'action et remet les éléments à leur place.

### Dupliquer
Vous pouvez dupliquer sur place les éléments sélectionnés.

**Pour dupliquer :**
- Appuyez sur _Ctrl+D_.
- Tous les éléments sélectionnés et leur contenu sont dupliqués.
- Les copies sont à la même position que les originaux.
- Chaque copie reçoit un nouvel ID unique.
- Les copies deviennent la sélection.
- _Ctrl+Z_ annule l'action.

### Créer des ID
Donne un ID Therion (`-id`) à chaque point, ligne et aire qui n'en a pas, pour que d'autres commandes de Therion (contours d'aire, `join`, liaisons de carte) puissent les citer. Les éléments qui ont déjà un ID le gardent.

**Où la trouver** (clic droit dans l'arbre du projet) :
- Sur un fichier `.th2` : _Créer des ID pour tous les éléments_, pour tous les scraps du fichier, même masqués.
- Sur un scrap : _Créer des ID pour les éléments_, pour les scraps sélectionnés, ou seulement pour le scrap cliqué s'il n'est pas sélectionné.
- Sur un point, une ligne ou une aire : _Créer des ID_, pour les éléments sélectionnés, ou seulement pour l'élément cliqué s'il n'est pas sélectionné.

**Les ID :**
- Leur forme est `<ID du scrap>-point<n>`, `<ID du scrap>-line<n>` ou `<ID du scrap>-area<n>`, par exemple `cave-scrap1-line3`.
- Chaque sorte d'élément a sa propre numérotation, dans l'ordre du fichier, sans reprendre un ID déjà présent.
- L'ID du scrap, au début, les garde uniques dans tous les fichiers d'un survey : Therion cherche les ID dans un survey, et les ID de scrap doivent déjà y être uniques.

**Remarques :**
- Un message dit combien d'ID ont été créés.
- C'est une seule étape : _Ctrl+Z_ l'annule.
- L'entrée est désactivée si tous les éléments concernés ont déjà un ID, en mode texte et pour les fichiers endommagés.

## Options des éléments
Un clic droit sur un élément sélectionné ouvre la fenêtre des options des éléments sélectionnés. La touche O l'ouvre aussi quand un élément au moins est sélectionné.
Les options proposées dépendent du type de l'élément.

Deux options ont aussi leur bouton, avec les autres boutons des éléments sélectionnés et dans l'édition de ligne :
* _Changer l'option de bordure_ : active ou désactive l'option `border` des lignes de talus sélectionnées. Les lignes d'autres types ne changent pas. (B)
* _Changer l'option de visibilité_ : désactive ou active l'option `visibility` des éléments sélectionnés. (V)

Pour modifier les options d'un scrap, faites un clic droit sur son entrée dans l'arbre du projet et choisissez **Options…**.

L'option _Croquis_ d'un scrap définit les images de fond que Therion dessine sous le scrap quand le layout contient `sketches on`. Après avoir choisi _Définie_, vous voyez la liste des croquis du scrap, avec leur nom de fichier et les coordonnées de leur coin inférieur gauche, que vous pouvez modifier ; _Retirer le croquis_ en retire un. _Ajouter une image chargée_ ajoute un croquis à partir d'une image déjà chargée dans le fichier, et remplit son nom et ses coordonnées. _Ajouter depuis un fichier…_ ajoute un croquis à partir d'une image du disque ; comme elle n'est pas placée sur le canevas, entrez les coordonnées de son coin inférieur gauche. Les chemins des fichiers sont enregistrés par rapport au fichier TH2. Therion ne redimensionne pas et ne tourne pas les croquis : Mapiah vous avertit si l'image chargée est redimensionnée ou tournée.

## Options par défaut

Les options par défaut s'appliquent automatiquement aux nouveaux points, lignes et aires des types concernés. Vous les définissez une fois, et elles servent jusqu'à ce que vous les changiez ou les retiriez.

Pour ouvrir leur fenêtre :
* appuyez sur O quand aucun élément n'est sélectionné, ou
* cliquez sur le bouton _Options par défaut_ (icône de curseurs de réglage) du coin supérieur droit.

La fenêtre a trois onglets : **Points**, **Lignes** et **Aires**. Choisissez l'onglet de la catégorie voulue.

Dans chaque onglet, les options fonctionnent comme dans la fenêtre des options d'un élément. Définir une option l'enregistre comme valeur par défaut de cette catégorie. Ne plus la définir la retire.

Seules les options permises pour le type du nouvel élément s'appliquent. Par exemple, une option `clip` par défaut pour les lignes s'applique seulement aux types de ligne qui acceptent `clip`.

Le bouton **Réinitialiser**, en haut de la fenêtre, efface toutes les options par défaut de l'onglet affiché. Il est désactivé si cette catégorie n'en a aucune.

## Enregistrer

### Format du fichier d'origine
À l'enregistrement, Mapiah garde autant que possible la mise en forme du fichier d'origine. La lecture du fichier fait pourtant quelques changements, qui apparaissent dans le fichier enregistré même si vous n'avez rien modifié :
* Les points de ligne consécutifs à la même position sont réunis en un seul.
* Les lignes sans point, ou avec un seul point, sont supprimées.
* Les références de contour d'aire sans objet sont supprimées : l'aire cite un ID, mais aucune ligne du fichier n'a cet ID.
* Les aires sans référence de contour sont supprimées.
* Les options de ligne écrites dans la partie [LINE DATA] passent sur la définition de la ligne. Les options de point de ligne de la partie [LINE DATA], elles, y restent.
* Les options de sous-type écrites avant le premier point de ligne, ou sur celui-ci, deviennent le sous-type de la ligne.
* La partie des réglages va de la ligne `encoding` au premier élément qui n'est ni un réglage, ni un commentaire, ni une ligne vide. Les commentaires et les lignes vides entre les réglages sont gardés. Les réglages trouvés plus bas remontent dans cette partie, avant ses dernières lignes vides ; rien d'autre ne bouge.

## Images
Le bouton ![Bouton Images](assets/help/images/buttonImages.png "Images") (Alt+I), dans le coin inférieur droit, ouvre la fenêtre des images. Elle donne la liste de toutes les images du fichier : fonds topographiques XVI, images matricielles, et images SVG, propres à Mapiah.

Les images SVG sont toujours enregistrées comme des images propres à Mapiah. Pour importer un SVG, le fichier doit définir un `viewBox`, ou une largeur `width` et une hauteur `height` en nombres. Sinon, Mapiah affiche une erreur et n'insère pas l'image.

Si le fichier a des images, un bouton au-dessus de la liste agit sur toutes. Son infobulle et son icône disent ce qu'il va faire :
* _Masquer toutes les images_ (icône d'œil barré), si toutes les images sont visibles ;
* _Afficher toutes les images_ (icône d'œil), si une image au moins est masquée.

Chaque image a :
* une case de visibilité, pour afficher ou masquer l'image sur le canevas ;
* une case de visibilité de la grille (images XVI seulement), pour afficher ou masquer la grille sans toucher à l'image ;
* le nom du fichier de l'image ;
* un bouton de modification, pour passer en mode de transformation sur le canevas ;
* un bouton de réinitialisation, pour remettre la position, l'échelle et la rotation à leurs valeurs par défaut ;
* un bouton de suppression ;
* une poignée (⣿) pour changer l'ordre des images.

### Visibilité d'une image
Cliquez sur la case de visibilité pour afficher ou masquer l'image sur le canevas. Une image masquée reste dans le fichier.

### Mode de transformation d'une image
Cliquez sur le bouton de modification d'une image pour passer en mode de transformation. Un cadre entoure l'image sur le canevas, avec de petites poignées noires dans les coins et au milieu des côtés. Cliquez de nouveau sur l'image pour passer en mode rotation : les poignées des coins deviennent courbes, et une marque montre le centre de rotation.

En mode de transformation :
* Faites glisser l'image pour la déplacer.
* Faites glisser une poignée noire pour la redimensionner.
* Cliquez sur l'image pour passer du mode déplacement et échelle au mode rotation, et inversement.
* Appuyez sur _Alt+M_ pour retourner l'image horizontalement.
* Appuyez sur _Ctrl+M_ pour retourner l'image verticalement.
* Utilisez les deux boutons de retournement, à gauche du canevas, pour faire de même à la souris.
* Appuyez sur _Échap_ pour quitter ce mode.

Le bouton de réinitialisation d'une image remet `xx`, `yy` et l'angle de rotation à `0`, `xScale` et `yScale` à `1`, et rend visibles l'image et sa grille XVI. La racine XVI ne change pas.

### Déplacer une image
En mode de transformation, faites glisser l'image sélectionnée pour la déplacer.

Au clavier :
* une touche _Flèche_ déplace l'image du pas réglé (`TH2Edit_NudgeFactor`), en pixels du canevas ;
* _Maj+Flèche_ la déplace de dix fois ce pas ;
* _Alt+Flèche_ la déplace de 1 pixel de l'écran ;
* _Alt+Maj+Flèche_ la déplace de 10 pixels de l'écran.

Vous pouvez combiner ces touches pendant le déplacement :
* maintenez _Alt_ et faites glisser n'importe où sur le canevas pour déplacer l'image sans la saisir ;
* maintenez _Ctrl_ pour limiter le mouvement à l'horizontale ou à la verticale ;
* maintenez _Maj_ pour désactiver l'aimantation un moment.

### Redimensionner une image
En mode de transformation, faites glisser une poignée noire pour redimensionner l'image.

Vous pouvez aussi retourner l'image sans la faire glisser :
* _Alt+M_ inverse le signe de `xScale` ;
* _Ctrl+M_ inverse le signe de `yScale` ;
* _Ctrl+Z_ annule ces actions.

Touches pendant le redimensionnement :
* maintenez _Ctrl_ pour garder les proportions de l'image ;
* maintenez _Maj_ pour redimensionner de façon symétrique autour du centre de l'image ;
* maintenez _Alt_ pour redimensionner plus lentement et plus finement.

### Tourner une image
En mode de transformation, cliquez sur l'image sélectionnée pour passer en mode rotation. Les poignées des coins deviennent courbes, et la marque du centre de rotation apparaît.

En mode rotation :
* Faites glisser une poignée courbe pour tourner l'image.
* Faites glisser la marque pour changer le centre de rotation.
* Maintenez _Ctrl_ pour limiter l'angle aux multiples de l'angle d'aimantation.
* Maintenez _Maj_ pour garder fixe le coin opposé.

Pour une image XVI qui a un `xviRoot`, la marque du centre est visible, mais vous ne pouvez pas la déplacer.

### Visibilité de la grille
Pour un fond topographique XVI, une seconde case affiche ou masque la grille. Les visées, les contours de galerie, les stations et les lignes du croquis restent visibles. Mapiah garde ce choix avec la session.

### Contours de galerie
Une image XVI montre le contour de la galerie autour de chaque visée qui a des dimensions gauche, droite, haut et bas. Ces contours sont en gris clair, sous les visées.

### Changer l'ordre des images
Faites glisser la poignée (⣿) d'une image pour changer sa place dans la liste. L'ordre de la liste est l'ordre de dessin : les premières images sont sous les suivantes. _Ctrl+Z_ annule le changement.

Pendant le glisser :
* L'image disparaît de la liste, et un aperçu à demi transparent suit le pointeur.
* Une barre de couleur montre où l'image sera placée.

## Touches pendant un glisser
Les mêmes touches servent à déplacer les images de fond, les éléments sélectionnés, et les extrémités et points de contrôle sélectionnés dans l'édition de ligne. Vous pouvez les combiner.

### Éléments sélectionnés
Quand un ou plusieurs éléments sont sélectionnés, en mode sélection :
* une touche _Flèche_ les déplace du pas réglé (`TH2Edit_NudgeFactor`), en pixels du canevas ;
* _Maj+Flèche_ les déplace de dix fois ce pas ;
* _Alt+Flèche_ les déplace de 1 pixel de l'écran ;
* _Alt+Maj+Flèche_ les déplace de 10 pixels de l'écran ;
* faites glisser les éléments sélectionnés pour les déplacer normalement ;
* maintenez _Alt_ et faites glisser n'importe où sur le canevas pour déplacer la sélection sans la changer ;
* maintenez _Ctrl_ pour limiter le mouvement à l'horizontale ou à la verticale ;
* maintenez _Maj_ pour désactiver l'aimantation un moment.

Si le réglage _Permettre de transformer les éléments_ (`TH2Edit_EnableElementTransforms`) est activé, vous pouvez aussi redimensionner, tourner et retourner la sélection :
* faites glisser une poignée de la sélection pour la redimensionner ;
* maintenez _Ctrl_ pour garder les proportions ;
* maintenez _Maj_ pour redimensionner de façon symétrique autour du centre de la sélection ;
* maintenez _Alt_ pour redimensionner plus lentement et plus finement ;
* cliquez sur les éléments sélectionnés pour passer du mode sélection au mode rotation ;
* en mode rotation, faites glisser une poignée de coin pour tourner la sélection ;
* en mode rotation, maintenez _Ctrl_ pour limiter l'angle aux multiples de l'angle d'aimantation ;
* en mode rotation, maintenez _Maj_ pour garder fixe le coin opposé ;
* appuyez sur _Alt+M_ pour retourner la sélection horizontalement ;
* appuyez sur _Ctrl+M_ pour retourner la sélection verticalement.

### Extrémités et points de contrôle d'une ligne
Quand des extrémités ou des points de contrôle sont sélectionnés, dans l'édition de ligne :
* une touche _Flèche_ les déplace du pas réglé (`TH2Edit_NudgeFactor`), en pixels du canevas ;
* _Maj+Flèche_ les déplace de dix fois ce pas ;
* _Alt+Flèche_ les déplace de 1 pixel de l'écran ;
* _Alt+Maj+Flèche_ les déplace de 10 pixels de l'écran ;
* faites glisser les points sélectionnés pour les déplacer normalement ;
* maintenez _Alt_ et faites glisser n'importe où sur le canevas pour les déplacer sans changer la sélection ;
* maintenez _Ctrl_ pour limiter le mouvement à l'horizontale ou à la verticale ;
* maintenez _Maj_ pour désactiver l'aimantation un moment.

## Scraps
L'arbre du projet donne la liste des scraps de chaque fichier `.th2`, dans l'ordre du fichier : comme dans Therion, la première entrée est dessinée en dernier, par-dessus les scraps qui la suivent. L'ancienne fenêtre des scraps les montrait dans l'ordre inverse. Dépliez un fichier avec son chevron pour voir ses scraps. Les onglets de canevas hors du projet chargé apparaissent sous **Fichiers ouverts hors du projet**, même si aucun projet n'est ouvert.

Cliquez sur un scrap pour le rendre actif. Vous pouvez aussi faire _Alt+clic_ sur un scrap inactif du canevas, ou appuyer sur _Alt+K_ pour passer d'un scrap à l'autre. Faites un clic droit sur un scrap pour le **copier**, le **couper**, le **dupliquer**, le **supprimer**, l'**afficher ou le masquer**, ouvrir ses **Options…** ou changer son ordre de dessin. Le menu d'un scrap sélectionné agit sur tous les scraps sélectionnés ; _Ctrl+clic_ en sélectionne plusieurs. Copier les met dans le presse-papiers, pour _Ctrl+V_. Couper les retire en une seule étape d'annulation. Dupliquer les copie dans le fichier en une seule étape d'annulation. Vous pouvez aussi annuler une suppression.

### Visibilité d'un scrap
Cliquez sur l'icône d'œil d'un scrap pour l'afficher ou le masquer sans ouvrir son onglet. Le nom d'un scrap masqué est en gris, mais ses éléments restent dans l'arbre. L'icône n'apparaît pas s'il y a un seul scrap. Vous ne pouvez pas masquer le dernier scrap visible. Vous ne pouvez pas non plus masquer le scrap actif : son icône est désactivée tant qu'un autre scrap n'est pas actif. Rendre actif un scrap masqué l'affiche. En mode texte, cliquer sur un scrap déplace seulement le curseur du texte, sans rendre le scrap actif.

Faites un clic droit sur un fichier pour choisir **Masquer tous les scraps sauf l'actif** ou **Afficher tous les scraps**, et **Ajouter un scrap**. Changer la visibilité n'ouvre pas d'onglet.

### Changer l'ordre des scraps
Faites glisser un scrap, ou utilisez son menu ou les raccourcis d'ordre de dessin, pour le déplacer dans la pile. _Ctrl+Z_ annule le changement. Un scrap nouveau, collé ou dupliqué va juste après le scrap actif. Voir [Ordre de dessin et arbre des éléments](#ordre-de-dessin-et-arbre-des-éléments) pour savoir comment Therion empile les scraps.

## Simplifier des lignes
Mapiah ne simplifie pas de la même façon les courbes de Bézier et les segments droits. Sélectionnez d'abord les lignes à simplifier. La sélection peut contenir des points et des aires : ils ne changent pas.

### Méthodes de simplification
Il y a trois méthodes :
* __Garder les types d'origine (Ctrl+L)__ : chaque segment est simplifié selon son propre type.
* __Imposer des courbes de Bézier (Ctrl+Alt+L)__ : tous les segments sont convertis si besoin en courbes de Bézier, puis simplifiés comme des courbes.
* __Imposer des segments droits (Ctrl+Maj+L)__ : tous les segments sont convertis si besoin en segments droits, puis simplifiés comme des segments droits.

La fenêtre __Simplifier des lignes avec aperçu (Ctrl+Alt+Maj+L)__ montre le résultat pendant que vous changez ces choix. Utilisez-la pour passer d'une méthode à l'autre et régler l'intensité avant de valider. Fermer la fenêtre, l'enregistrer ou cliquer en dehors garde le résultat affiché, en une seule étape d'annulation. Annuler remet les lignes d'origine, sans créer d'étape d'annulation.

### Segments en courbe de Bézier
Chaque appui sur _Ctrl+[Alt]+L_ fait une passe de simplification. Mapiah utilise un algorithme itératif, dans l'espace du canevas. La tolérance de départ (epsilon) vaut 1,5 pixel de l'écran, converti en coordonnées du canevas. Elle augmente de cette même valeur à chaque passe.

### Segments mélangés
Quand une ligne contient des courbes de Bézier et des segments droits, Mapiah traite chaque partie séparément : les parties en courbes de Bézier comme des courbes, les parties droites comme des segments droits.

### Segments droits
Chaque appui sur _Ctrl+[Maj]+L_ fait une passe de simplification. Mapiah utilise une version itérative (non récursive) de l'[algorithme de Douglas-Peucker](https://fr.wikipedia.org/wiki/Algorithme_de_Douglas-Peucker), dans l'espace du canevas. La tolérance de départ (epsilon) vaut 1,5 pixel de l'écran, converti en coordonnées du canevas. Elle augmente de cette même valeur à chaque passe.

## Convertir des segments de ligne

Mapiah peut convertir des segments droits en courbes de Bézier, et inversement, sans changer la sélection des lignes.

**Raccourcis et boutons :**
- Appuyez sur `J` ou cliquez sur **Convertir les segments en courbes de Bézier**.
- Appuyez sur `Maj+J` ou cliquez sur **Convertir les segments en segments droits**.

**Quand l'action est disponible :**
- Dans l'édition de ligne (_N_), quand un point sélectionné au moins n'est pas le point de départ de la ligne.
- En mode sélection (_C_), quand une ligne au moins est sélectionnée.

**Ce qui se passe :**
- Dans l'édition de ligne, Mapiah convertit seulement les segments sélectionnés, sauf le point de départ.
- En mode sélection, Mapiah convertit tous les segments de toutes les lignes sélectionnées.
- Les segments qui ont déjà le type voulu ne changent pas.
- Vous pouvez convertir dans les deux sens une ligne aux segments mélangés.
- _Ctrl+Z_ annule l'action.

## Couper une ligne aux points sélectionnés

Dans l'édition de ligne (_N_), sélectionnez un ou plusieurs points intérieurs de la ligne et appuyez sur _Ctrl+P_ pour la couper en plusieurs lignes à ces points.

**Ce qui se passe :**
- La première ligne contient tous les segments depuis le départ de la ligne d'origine jusqu'au premier point sélectionné, inclus.
- Chaque ligne suivante commence à la position du dernier point de coupe, puis contient les segments d'origine jusqu'au point de coupe suivant, ou jusqu'à la fin de la ligne.
- Toutes les lignes créées sont sélectionnées.
- _Ctrl+Z_ annule l'action.

**ID :** si la ligne d'origine avait une option `-id` (par exemple `wall1`), chaque nouvelle ligne reçoit un ID dérivé : `wall1-1`, `wall1-2`, etc.

**Limite :** vous ne pouvez pas couper une ligne qui fait partie du contour d'une aire. Un message le dit si vous essayez.

## Couper des lignes à leurs croisements

Appuyez sur `Ctrl+Maj+X` pour couper les lignes sélectionnées à chaque croisement avec une autre ligne sélectionnée du même scrap.

**Ce qui se passe :**
- Pour chaque ligne sélectionnée, Mapiah calcule ses croisements avec les autres lignes sélectionnées.
- Chaque croisement devient un point de coupe, et donne plusieurs lignes.
- Les nouvelles lignes gardent les options de la ligne d'origine. Si elle avait une option `-id` (par exemple `wall1`), chaque nouvelle ligne reçoit un ID dérivé : `wall1-1`, `wall1-2`, etc.
- Toutes les lignes créées sont sélectionnées.
- `Ctrl+Z` annule l'action.
- **Limite :** vous ne pouvez pas couper une ligne qui fait partie du contour d'une aire. Un message le dit si vous essayez.

## Joindre des lignes aux extrémités communes

Appuyez sur `Ctrl+J` (ou cliquez sur **Joindre les lignes aux extrémités communes**) pour joindre les lignes sélectionnées dont les extrémités coïncident.

**Quand l'action est disponible :**
Quand deux lignes au moins sont sélectionnées.

**Ce qui se passe :**
- Mapiah cherche les extrémités qui coïncident, avec une tolérance de 3 pixels de l'écran, convertie en coordonnées du canevas selon le zoom actuel.
- Une seule action peut donner plusieurs lignes, si les lignes sélectionnées forment plusieurs groupes séparés.
- Chaque ligne obtenue garde le type et les options de la première ligne sélectionnée de son groupe.
- Mapiah change si besoin le sens des segments pour que le tracé soit continu ; les courbes de Bézier gardent leur forme.
- Les lignes obtenues sont sélectionnées.
- _Ctrl+Z_ annule l'action.

Si aucune extrémité ne coïncide, Mapiah affiche un message et ne change rien.

## Raccorder

Cliquez sur le bouton **Raccorder…** pour écrire une ligne `join`. Cette ligne dit à Therion que les points et les lignes sélectionnés se raccordent à d'autres, souvent d'autres scraps. Le dessin lui-même ne change pas : Therion raccorde les éléments quand il fait la carte. Pour réunir les lignes sélectionnées en une seule, utilisez plutôt [Joindre des lignes aux extrémités communes](#joindre-des-lignes-aux-extrémités-communes).

**Quand l'action est disponible :**
Quand la sélection contient seulement des points et des lignes, un au moins, et que le fichier fait partie du projet ouvert.

**Ce qui se passe :**
- La fenêtre contient déjà les éléments sélectionnés. Ajoutez les autres par leur ID, par exemple une ligne d'un autre scrap.
- Les éléments sans ID en reçoivent un quand vous cliquez sur _Raccorder_. _Ctrl+Z_ retire les nouveaux ID, mais pas la ligne `join`, qui est une modification non enregistrée d'un fichier `.th`.
- L'aide de la page principale décrit le reste de la fenêtre, dans _Raccorder…_.

## Fusionner des aires

Appuyez sur _Ctrl+Alt+M_ (ou cliquez sur **Fusionner les aires**) pour réunir les lignes de contour des aires sélectionnées en aussi peu de lignes fermées que possible, et remplacer ces aires par une seule.

**Quand l'action est disponible :**
Quand les aires sélectionnées ont en tout deux lignes de contour différentes au moins. Vous pouvez sélectionner les aires, ou une ou plusieurs de leurs lignes de contour. Deux cas sont courants :
- une aire qui a déjà plusieurs lignes de contour (`THAreaBorderTHID`) ;
- deux aires ou plus, sélectionnées directement ou par leurs lignes de contour.

**Ce qui se passe :**
1. Mapiah réunit les aires sélectionnées et celles qui utilisent les lignes de contour sélectionnées, puis toutes leurs lignes de contour.
2. Il ferme par un segment droit chaque ligne de contour qui n'est pas déjà fermée (dernier point différent du premier).
3. Il groupe les lignes qui peuvent fusionner : celles qui se croisent ou qui ont un segment identique. Une ligne isolée forme un groupe à elle seule.
4. Pour chaque groupe de plusieurs lignes, il construit une seule ligne qui suit le contour extérieur.
5. Il crée une seule aire, dont le contour est formé de toutes les lignes obtenues.
6. L'aire obtenue est sélectionnée.
7. _Ctrl+Z_ annule l'action.

**Options et ID :**
- La nouvelle aire garde toutes les options (type, sous-type, etc.) de la première aire sélectionnée.
- Chaque ligne obtenue garde toutes les options de la première ligne de son groupe.
- Les ID Therion (`-id`) de l'aire et de la ligne de référence d'un groupe sont conservés. Les lignes et les aires sans ID en reçoivent un, pour servir de contour d'aire.

Si Mapiah trouve des segments hors du contour extérieur pendant la fusion, il affiche un message d'erreur et ne change rien.

## Masquer des éléments
Appuyez sur _Ctrl+H_ pour masquer un moment des éléments du canevas, sans les retirer du fichier. Deux boutons font de même : l'un masque les éléments sélectionnés et apparaît quand il y en a ; l'autre affiche tous les éléments masqués et apparaît quand rien n'est sélectionné.

**Si des éléments sont sélectionnés :**
* Ils sont ajoutés à la liste des éléments masqués, et désélectionnés.
* Le canevas ne les dessine plus ; vous ne pouvez ni cliquer dessus ni les sélectionner.

**Si aucun élément n'est sélectionné :**
* Tous les éléments masqués redeviennent visibles.

Cet état est temporaire et propre au canevas : il n'est pas enregistré dans le fichier, et tous les éléments sont visibles quand vous rouvrez le fichier.

## Chercher et sélectionner
Cette fenêtre permet de trouver et de sélectionner des éléments du scrap actif selon leurs caractéristiques. Ouvrez-la avec le bouton ![Bouton Chercher](assets/help/images/buttonSearch.png "Chercher et sélectionner") du coin supérieur droit.

La fenêtre a trois sections que vous pouvez replier : **Points**, **Lignes** et **Aires**. Cochez la case d'une section pour l'activer. Chaque section active propose des critères :

* **Tous** : sélectionne tous les éléments de cette sorte du scrap actif. Les autres critères sont alors désactivés.
* **Par ID** : garde les éléments dont l'ID Therion contient le texte entré, sans tenir compte des majuscules.
* **Par sous-type** : garde les éléments selon leur sous-type. Choisissez des sous-types connus, ou écrivez un sous-type inconnu. Pour les points et les lignes seulement.
* **Par type** : garde les éléments selon leur type. Choisissez un ou plusieurs types. Les types inconnus trouvés dans le scrap actif sont aussi dans la liste.
* **Par option** : garde les éléments selon leurs options. Chaque option peut être _Indifférent_ (sans effet), _Définie_ (l'élément doit avoir l'option) ou _Non définie_ (l'élément ne doit pas l'avoir).
* **Par option de segment de ligne** _(lignes seulement)_ : garde les lignes selon les options de leurs segments. Chaque option peut être _Indifférent_ (sans effet), _Définie_ (un segment au moins doit avoir l'option) ou _Non définie_ (aucun segment ne doit l'avoir).

Si plusieurs critères sont actifs dans une section, un élément doit les remplir **tous**. Si plusieurs sections sont actives, les éléments trouvés dans chacune s'ajoutent.

En bas de la fenêtre, une barre donne le nombre d'éléments trouvés, mis à jour à chaque changement.

**Boutons :**
* **Remplacer la sélection** : remplace la sélection par les éléments trouvés.
* **Ajouter à la sélection** : ajoute les éléments trouvés à la sélection.
* **Retirer de la sélection** : retire les éléments trouvés de la sélection.
* **Annuler** : ferme la fenêtre sans changer la sélection.
* **Réinitialiser** : efface tous les critères sans fermer la fenêtre.

## Aimantation
L'aimantation attire le pointeur vers des repères. Ses options sont dans la fenêtre qui s'ouvre avec le bouton ![Bouton Aimantation](assets/help/images/buttonSnap.png "Aimantation") :

* Aimantation au fichier XVI (aucun, un ou plusieurs choix) :
  * __Lignes de la grille__ : les lignes de la grille.
  * __Intersections de la grille__ : les intersections de la grille du fichier XVI.
  * __Visées__ : le début et la fin des visées du fichier XVI.
  * __Lignes du croquis__ : les points des lignes du croquis du fichier XVI.
  * __Stations__ : les stations du fichier XVI.
* Aimantation aux points (un seul choix) :
  * __Aucune__ : aucun point du fichier TH2.
  * __Points__ : tous les points du fichier TH2.
  * __Points par type__ : seulement les points des types choisis.
  * __Aimanter aussi aux scraps inactifs__ : ajoute les points correspondants des scraps inactifs visibles.
* Aimantation aux points de ligne (un seul choix) :
  * __Aucune__ : aucun point de ligne.
  * __Points de ligne__ : tous les points de ligne du fichier TH2.
  * __Points de ligne par type de ligne__ : seulement les points des lignes des types choisis.
  * __Aimanter aussi aux scraps inactifs__ : ajoute les points de ligne correspondants des scraps inactifs visibles.

## Zoom et déplacement de la vue
Agrandissez ou réduisez la vue avec les boutons de zoom ou la molette de la souris.

Les boutons de zoom apparaissent au passage de la souris sur _Options de zoom_, dans l'ordre de leurs raccourcis clavier :
* _Agrandir_ (= ou +)
* _Zoom 1:1_ (1)
* _Agrandir la sélection_ (2)
* _Voir tout le scrap_ (3)
* _Voir tout le fichier_ (4)
* _Agrandir une zone_ (5)
* _Réduire_ (- ou _)

Le zoom actuel, en pourcentage, est dans le coin inférieur droit de la barre d'état. Cliquez dessus pour entrer un autre pourcentage, comme 150 ou 12.5, puis appuyez sur Entrée, ou cliquez ailleurs, pour l'appliquer ; Échap annule. Comme avec _Zoom 1:1_, le zoom se fait autour de la sélection s'il y en a une, sinon autour du milieu de la zone de dessin.

Pour déplacer la vue, faites glisser la souris avec le bouton droit, ou avec le bouton du milieu (molette), selon le réglage _Bouton de la souris qui déplace la vue_ (bouton droit par défaut). _Ctrl+molette_ déplace la vue verticalement, _Maj+molette_ horizontalement.

Quand une seule ligne est sélectionnée, la touche __E__, ou son bouton, montre l'autre bout de la ligne sans changer le zoom. Si un seul bout est à l'écran, la vue se centre sur l'autre. Si aucun n'y est, elle se centre sur le début de la ligne. Si les deux y sont, rien ne change. Un bout très proche du bord de l'écran ne compte pas comme visible. Un second appui revient au premier bout.

Sur un pavé tactile, faire glisser deux doigts déplace la vue : le dessin suit les doigts. Avec le réglage _Vitesse du déplacement à deux doigts_, il va plus ou moins loin que les doigts. Écarter les deux doigts agrandit, les rapprocher réduit, autour du milieu de la zone de dessin, quelle que soit la position du pointeur. Si des éléments sont sélectionnés, le zoom se fait autour de la sélection, qui reste à sa place à l'écran. Un même geste peut déplacer la vue et changer le zoom. Le zoom commence seulement quand l'écart entre les doigts change un peu : un simple glisser à deux doigts ne change donc pas le zoom. Sous macOS, le dessin continue de bouger un instant après un geste rapide.
