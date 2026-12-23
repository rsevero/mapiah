<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Cette page permet de configurer Mapiah. Les réglages sont regroupés en sections, affichées dans des cadres.

_Note : pour Mapiah, les touches Ctrl et Meta (Commande sous macOS) sont équivalentes. Ci-dessous, les raccourcis indiquent « Ctrl » pour faire court._

## Sommaire
- [Sommaire](#sommaire)
- [Utiliser les réglages](#utiliser-les-réglages)
  - [Réinitialiser un seul réglage](#réinitialiser-un-seul-réglage)
  - [Boutons](#boutons)
- [Section Général](#section-général)
  - [Sauvegarde automatique (minutes)](#sauvegarde-automatique-minutes)
  - [Langue](#langue)
  - [Projets/fichiers récents](#projetsfichiers-récents)
- [Section Éditeur de texte](#section-éditeur-de-texte)
  - [Complétion automatique](#complétion-automatique)
  - [La complétion ajoute la fin des blocs](#la-complétion-ajoute-la-fin-des-blocs)
  - [Police](#police)
  - [Taille de la police](#taille-de-la-police)
- [Section Édition TH2](#section-édition-th2)
  - [Opacité des motifs d'aire (%)](#opacité-des-motifs-daire-)
  - [Unité des symboles d'aire](#unité-des-symboles-daire)
  - [Permettre de transformer les éléments](#permettre-de-transformer-les-éléments)
  - [Signaler par une bordure les éléments qui ont un ID](#signaler-par-une-bordure-les-éléments-qui-ont-un-id)
  - [Signaler par une bordure les lignes de talus sans l-size](#signaler-par-une-bordure-les-lignes-de-talus-sans-l-size)
  - [Signaler par une bordure les éléments non visibles](#signaler-par-une-bordure-les-éléments-non-visibles)
  - [Déplier dans l'arbre du projet les scraps des éléments sélectionnés](#déplier-dans-larbre-du-projet-les-scraps-des-éléments-sélectionnés)
  - [Unité des symboles de ligne](#unité-des-symboles-de-ligne)
  - [Épaisseur des lignes](#épaisseur-des-lignes)
  - [Grossissement de la loupe](#grossissement-de-la-loupe)
  - [Bouton de la souris qui déplace la vue](#bouton-de-la-souris-qui-déplace-la-vue)
  - [Méthode de création des lignes](#méthode-de-création-des-lignes)
  - [Ouvrir en mode texte les fichiers avec des avertissements](#ouvrir-en-mode-texte-les-fichiers-avec-des-avertissements)
  - [Rayon des points](#rayon-des-points)
  - [Unité des symboles de point](#unité-des-symboles-de-point)
  - [Tolérance de sélection](#tolérance-de-sélection)
  - [Afficher le sens des lignes non sélectionnées](#afficher-le-sens-des-lignes-non-sélectionnées)
  - [Afficher les points des lignes](#afficher-les-points-des-lignes)
  - [Afficher la loupe](#afficher-la-loupe)
  - [Angle d'aimantation](#angle-daimantation)
  - [Vitesse du déplacement à deux doigts](#vitesse-du-déplacement-à-deux-doigts)
  - [Mode d'affichage des symboles](#mode-daffichage-des-symboles)
- [Section Therion](#section-therion)
  - [Journal de débogage 1](#journal-de-débogage-1)
  - [Chemin du programme Therion](#chemin-du-programme-therion)
  - [Paramètres d'exécution de Therion](#paramètres-dexécution-de-therion)

## Utiliser les réglages

Les changements faits dans cette page ne s'appliquent pas aussitôt. Ils restent en attente jusqu'à ce que vous les enregistriez ou les appliquiez.

### Réinitialiser un seul réglage
Chaque réglage a un bouton de réinitialisation (↺) à sa droite. Il remet ce réglage à sa valeur par défaut, en attente, sans l'enregistrer.

### Boutons
* **Enregistrer et fermer** : applique tous les changements et ferme la page. Si un champ contient une valeur non valide, rien n'est enregistré et les champs concernés sont signalés.
* **Appliquer** : applique tous les changements et laisse la page ouverte.
* **Annuler** : abandonne tous les changements et ferme la page.
* **Réinitialiser tous les réglages** : remet tous les réglages à leur valeur par défaut, en attente, sans les enregistrer.

## Section Général

### Sauvegarde automatique (minutes)
Indique à quel intervalle Mapiah sauvegarde les fichiers qui ont des modifications non enregistrées, de 0 à 60 minutes. La valeur par défaut est 2 ; avec 0, il n'y a pas de sauvegarde. Dans ce champ, comme dans _Projets/fichiers récents_, entrez le nombre, ou changez-le de un en un avec ses boutons, ou, quand le champ est actif, avec les flèches haut et bas ou la molette de la souris. Les boutons s'arrêtent aux limites. Chaque sauvegarde contient le travail non enregistré d'un fichier : vous ne le perdez pas si Mapiah ou l'ordinateur s'arrête brutalement (plantage, coupure de courant). Les sauvegardes vont dans un dossier propre à Mapiah, jamais par-dessus vos fichiers : seul « Enregistrer » écrit dans vos fichiers. Voir **Récupération après un arrêt brutal** dans l'aide de la page principale, pour savoir où est ce dossier et comment récupérer les sauvegardes. Mapiah sauvegarde seulement les fichiers qui ont changé depuis leur dernière sauvegarde, et attend la fin d'un déplacement en cours sur le dessin. La sauvegarde d'un fichier est supprimée quand vous enregistrez le fichier, quand ses modifications sont annulées ou abandonnées, et quand son onglet ou son projet se ferme. Toutes sont supprimées quand Mapiah se ferme normalement ou quand ce réglage passe à 0.

### Langue
Choisit la langue de toute l'interface. Par défaut, Mapiah suit la langue du système. Le changement prend effet après l'avoir appliqué et après avoir rouvert les pages déjà ouvertes.

### Projets/fichiers récents
Indique combien de projets et de fichiers la liste des projets/fichiers récents conserve, de 1 à 20 ; la valeur par défaut est 5. Entrez le nombre, ou changez-le de un en un avec les boutons du champ, ou, quand le champ est actif, avec les flèches haut et bas ou la molette de la souris. Si vous le diminuez, les entrées les plus anciennes disparaissent de la liste quand les réglages s'appliquent ; l'augmenter ensuite ne les fait pas revenir. Voir **Projets/fichiers récents** dans l'aide de la page principale.

## Section Éditeur de texte

### Complétion automatique
Indique quand la liste de complétion s'ouvre dans les éditeurs de texte `.th` et `thconfig` : _Automatique_ (par défaut), pendant que vous écrivez et avec _Ctrl+Espace_ ; _Seulement avec Ctrl+Espace_ ; ou _Désactivée_, jamais. Voir **Éditeur de texte du projet** dans l'aide de l'édition TH2.

### La complétion ajoute la fin des blocs
Quand ce réglage est activé (par défaut), choisir dans la liste de complétion un mot qui ouvre un bloc, comme `survey`, `scrap`, `line` ou `layout`, ajoute aussi en dessous le `end…` qui le ferme, comme `endsurvey`. Désactivez-le pour ajouter seulement le mot. Ce réglage ne peut pas changer quand _Complétion automatique_ est _Désactivée_.

### Police
Choisit la police du texte dans les éditeurs des fichiers `.th`, `thconfig` et `.th2`. Les numéros de ligne et le reste de Mapiah gardent la police intégrée. La valeur par défaut est _Noto Sans Mono (intégrée)_, la police fournie avec Mapiah.

Le champ est une liste dans laquelle vous pouvez aussi écrire. Sa flèche montre les polices à chasse fixe installées sur l'ordinateur et que Mapiah trouve ; écrire réduit la liste. Sous Linux, ce sont celles que le système indique. Sur tous les systèmes, la liste contient aussi des polices courantes, comme _Consolas_, _Menlo_, _DejaVu Sans Mono_ ou _JetBrains Mono_, si elles sont installées. Vous pouvez aussi écrire le nom de toute police installée, même absente de la liste. Sous le champ, une ligne montre un exemple de texte dans la police et la taille choisies.

Un avertissement apparaît sous le champ, sans vous empêcher d'appliquer le choix, quand :
* la police est introuvable : l'éditeur utilise alors _Noto Sans Mono_ ;
* la police n'est pas à chasse fixe : vous pouvez écrire, mais les colonnes et les retraits ne seront pas alignés.

Le changement prend effet dans les éditeurs ouverts dès que vous l'appliquez.

### Taille de la police
Règle la taille du texte (en pixels) dans les éditeurs des fichiers `.th`, `thconfig` et `.th2`, et celle de leurs numéros de ligne. La valeur par défaut est `13`. Les valeurs vont de `6` à `48`. Le changement prend effet dans les éditeurs ouverts dès que vous l'appliquez.

## Section Édition TH2

### Opacité des motifs d'aire (%)
Règle l'opacité du remplissage de chaque aire avec un mode d'affichage Therion, de 0 à 100 pour cent ; la valeur par défaut est 35. Le remplissage est tout ce qui est à l'intérieur du contour de l'aire : son motif, le fond que certaines aires effacent sous leur motif (comme l'eau et le siphon) et les formes qui remplissent certaines aires (comme les stalagmites et les colonnes de SBE). En dessous de 100, ce qui est sous l'aire, comme d'autres aires, des lignes ou des images, se voit au travers. Le contour est toujours opaque. Le champ fonctionne comme _Projets/fichiers récents_. Ce réglage ne change pas le mode **Symboles simplifiés de Mapiah**, dont les aires ont toujours une couleur légère, ni les aires sélectionnées, remplies d'un vert transparent. Il change seulement l'affichage, pas les données du fichier TH2.

### Unité des symboles d'aire
Règle la taille (en pixels) de `u` dans les motifs et les remplissages d'aire de Therion, comme l'eau de UIS, l'argile de SKBB, les fentes de dessiccation et les colonnes de SBE. Elle est distincte de **Unité des symboles de point** et de **Unité des symboles de ligne** : les motifs d'aire peuvent rester fins, et les points et les lignes rester lisibles. Elle agit sur le canevas seulement avec un mode d'affichage Therion. Ce réglage change seulement l'affichage, pas les données du fichier TH2. La valeur par défaut est de 20 pixels.

### Permettre de transformer les éléments
Quand ce réglage est activé, vous pouvez redimensionner, tourner et retourner les éléments sélectionnés en mode sélection. Faites glisser les poignées de la sélection pour redimensionner ; cliquez sur les éléments sélectionnés pour passer en mode rotation ; dans ce mode, _H_ et _V_ retournent la sélection. Il est désactivé par défaut (`false`).

### Signaler par une bordure les éléments qui ont un ID
Quand ce réglage est activé (par défaut), les éléments qui ont un THID/ID ont une bordure particulière sur le canevas. Désactivez-le pour leur laisser seulement l'apparence normale de leur symbole.

### Signaler par une bordure les lignes de talus sans l-size
Quand ce réglage est activé (par défaut), les lignes de talus (`slope`) dont aucun segment ne définit `l-size` ont une bordure particulière sur le canevas. Vous repérez ainsi les lignes de talus auxquelles il manque `l-size`.

### Signaler par une bordure les éléments non visibles
Quand ce réglage est activé (par défaut), les éléments avec `visibility off` ont une bordure particulière sur le canevas. Désactivez-le si vous ne voulez pas les mettre en évidence pendant que vous dessinez.

### Déplier dans l'arbre du projet les scraps des éléments sélectionnés
Quand ce réglage est activé (par défaut), sélectionner un point, une ligne ou une aire sur le canevas déplie son scrap dans l'arbre du projet, pour montrer l'entrée de l'élément.

Quand il est désactivé, un scrap replié le reste. Une icône de sélection sur son entrée indique qu'il contient des éléments sélectionnés. Vous pouvez toujours le déplier avec sa flèche ou avec _Maj+K_.

### Unité des symboles de ligne
Règle la taille (en pixels) de `u` dans les symboles de ligne de Therion, comme les traits des puits et des parois et le cheminement de SBE. Les points utilisent **Unité des symboles de point** et les remplissages d'aire **Unité des symboles d'aire** : chacun a sa propre taille. Elle agit sur le canevas seulement avec un mode d'affichage Therion (pas **Symboles simplifiés de Mapiah**). Ce réglage change seulement l'affichage, pas les données du fichier TH2. La valeur par défaut est de 40 pixels.

### Épaisseur des lignes
Règle l'épaisseur (en pixels) des lignes sur le canevas. Ce réglage change seulement l'affichage, pas les données du fichier TH2.

### Grossissement de la loupe
Règle le grossissement de la loupe (voir **Afficher la loupe**) par rapport au zoom actuel : avec 4, la loupe montre le dessin 4 fois plus grand que la zone de dessin, quel que soit le zoom. De 2 à 10 ; la valeur par défaut est 4.

### Bouton de la souris qui déplace la vue
Choisit le bouton de la souris qui déplace la vue quand vous faites glisser le dessin : **Bouton droit** (par défaut) ou **Bouton du milieu**. L'autre bouton ne la déplace alors pas. Un clic droit sans glisser fonctionne comme avant, quel que soit le choix.

### Méthode de création des lignes
Indique ce qui se passe quand vous créez un segment de ligne en cliquant puis en faisant glisser la souris :
* **Mapiah, quadratique** : la position de la souris est le seul point de contrôle d'une courbe de Bézier quadratique approchée. Maintenez _Maj_ pendant le glisser pour limiter ce point de contrôle au multiple le plus proche de l'angle d'aimantation, par rapport au nœud commun.
* **xTherion, cubique lissée** : la position de la souris devient le point de contrôle du segment suivant ; l'autre point de contrôle du segment actuel est son symétrique par rapport à l'extrémité commune. Maintenez _Ctrl_ pendant le glisser pour garder ce point symétrique à une distance fixe. Maintenez _Maj_ pendant le glisser pour limiter le futur point de contrôle au multiple le plus proche de l'angle d'aimantation, par rapport au nœud commun. Maintenez _Maj_ quand vous posez un nœud pour le limiter au multiple le plus proche de l'angle d'aimantation, par rapport au nœud précédent. Maintenez _Alt_ après le début du glisser pour redéfinir seulement le point de contrôle du segment suivant. Dans ce mode, vous pouvez combiner _Maj_ et _Alt_. Cette méthode cherche à reproduire le comportement de XTherion.

Avec les deux méthodes, vous pouvez aussi déplacer un peu le dernier nœud créé avec _Flèche_, _Maj+Flèche_, _Alt+Flèche_ et _Alt+Maj+Flèche_.

### Ouvrir en mode texte les fichiers avec des avertissements
Quand ce réglage est activé, un fichier TH2 avec des avertissements (des lignes que Therion lit autrement que Mapiah, voir l'aide de l'édition TH2) s'ouvre en mode texte, où des marques signalent ces lignes, au lieu de s'ouvrir comme un dessin. Cela arrive une fois à chaque chargement du fichier : quitter le mode texte montre le dessin, comme d'habitude. Il est désactivé par défaut (`false`).

### Rayon des points
Règle le rayon (en pixels) des points sur le canevas. Ce réglage change seulement l'affichage, pas les données du fichier TH2.

### Unité des symboles de point
Règle la taille (en pixels) de `u` dans les symboles de point de Therion et dans le texte des étiquettes de Therion. Les lignes utilisent **Unité des symboles de ligne** et les remplissages d'aire **Unité des symboles d'aire** : chacun a sa propre taille. Elle agit sur le canevas seulement avec un mode d'affichage Therion (pas **Symboles simplifiés de Mapiah**). Ce réglage change seulement l'affichage, pas les données du fichier TH2. La valeur par défaut est de 25 pixels.

### Tolérance de sélection
Indique à quelle distance d'un élément (en pixels) le pointeur doit être pour qu'un clic le sélectionne. Une valeur plus grande rend les éléments plus faciles à cliquer.

### Afficher le sens des lignes non sélectionnées
Quand ce réglage est activé, des petits traits indiquent le sens de toutes les lignes du scrap actif, sélectionnées ou non. Quand il est désactivé (par défaut), seules les lignes sélectionnées les montrent. Vous pouvez aussi le changer avec **Ctrl+Alt+R**.

### Afficher les points des lignes
Quand ce réglage est activé (par défaut), chaque point de ligne est un cercle noir, dont le diamètre est 1,5 fois l'épaisseur des lignes. Les points restent visibles sur les lignes sélectionnées ou non, y compris dans les scraps inactifs. Désactivez-le pour dessiner les lignes sans ces points.

### Afficher la loupe
Quand ce réglage est activé (par défaut), une loupe apparaît dans le coin inférieur gauche de la zone de dessin, au-dessus de la barre d'échelle, dès que le dessin est affiché. C'est une petite fenêtre qui montre le dessin agrandi autour du pointeur, toujours en son centre et marqué d'une petite croix. Elle suit le pointeur, même quand vous faites glisser un élément. Avant la première arrivée de la souris sur la zone de dessin, elle montre le milieu de cette zone ; quand la souris en sort, elle continue de montrer la dernière position du pointeur. La loupe elle-même ne bouge pas quand le pointeur bouge. Pour la déplacer, faites glisser l'onglet sur son bord supérieur : elle peut aller partout dans la zone de dessin, et garde cette place dans tous les fichiers et après un redémarrage. Double-cliquez sur l'onglet pour la remettre dans le coin. Les clics et les glissers sur la loupe agissent sur le dessin qui est dessous. La loupe n'apparaît pas en mode texte, ni quand la zone de dessin est trop petite. Vous pouvez aussi changer ce réglage avec **Ctrl+Alt+Z**. Voir **Grossissement de la loupe**.

### Angle d'aimantation
Règle le pas d'angle (en degrés) utilisé pour tourner une image et pour dessiner une ligne. Quand vous tournez une image, maintenez _Ctrl_ pour limiter l'angle aux multiples de cette valeur. Quand vous dessinez une ligne, maintenez _Maj_ pour limiter un nouveau nœud ou un point de contrôle à ces multiples. Avec `0`, l'aimantation est désactivée, même si vous maintenez la touche.

### Vitesse du déplacement à deux doigts
Indique de combien un glisser à deux doigts sur un pavé tactile déplace la vue, par rapport au mouvement des doigts : avec `1`, la valeur par défaut, le dessin suit les doigts ; avec `0.5`, il va deux fois moins loin, et avec `2`, deux fois plus loin. Les valeurs vont de `0.1` à `10`. Ce réglage agit aussi sur le mouvement du dessin après un geste rapide sous macOS. Il ne change ni les boutons ni la molette de la souris.

### Mode d'affichage des symboles
Choisit la façon de dessiner les symboles des points, des lignes et des aires TH2. **Therion (par défaut)** dessine exactement ce que produit Therion sans l'option de layout `symbol-set` (la table de traduction par défaut `thTrans.mp` de Therion). C'est le mode d'une nouvelle installation et d'une réinitialisation. **Therion UIS**, **Therion SKBB**, **Therion AUT**, **Therion BCRA**, **Therion NSS** et **Therion NZSS** correspondent à l'option de layout `symbol-set` de Therion avec ce jeu (UIS, le jeu slovaque SKBB, l'autrichien AUT, le britannique BCRA, l'américain NSS et le néo-zélandais NZSS). Chacun dessine le symbole du jeu choisi partout où ce jeu en définit un, et garde ailleurs celui de `thTrans.mp`. Les jeux dont **Therion (par défaut)** dessine déjà tous les symboles, comme SBE et ASF, ne sont pas proposés, car le résultat serait le même. **Symboles simplifiés de Mapiah** garde le dessin géométrique de Mapiah, sans aucun jeu de symboles de Therion.

## Section Therion

### Journal de débogage 1
Quand ce réglage est activé, Mapiah affiche plus d'informations de diagnostic sur le démarrage et l'exécution de Therion. Il est désactivé par défaut (`false`).

### Chemin du programme Therion
Le chemin complet du programme Therion sur votre système. Il est nécessaire pour _Lancer Therion_. Cliquez sur l'icône de dossier ou dans le champ pour ouvrir une fenêtre de choix de fichier, et allez jusqu'au programme Therion.

### Paramètres d'exécution de Therion
Options facultatives de ligne de commande, données à Therion à chaque exécution (par exemple `-d` pour le mode débogage, `-q` pour le mode silencieux). Séparez plusieurs options par des espaces. Vous pouvez aussi changer cette valeur dans la fenêtre d'exécution de Therion, ou la définir avec l'argument de ligne de commande `--therion_run_parameters` de Mapiah. Par défaut, il n'y a aucune option supplémentaire.
