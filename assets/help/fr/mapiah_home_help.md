<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Voici la page principale de Mapiah. L'arbre du projet est à gauche, et les fichiers ouverts sont dans des onglets à côté.

Vous découvrez Mapiah ? Commencez par [Ouvrir un projet ou un fichier](#ouvrir-un-projet-ou-un-fichier) ou [Nouveau projet](#nouveau-projet).

<!-- keys-note -->

_Note : sous macOS, utilisez Commande (⌘) partout où « Ctrl » est écrit ci-dessous. Quelques raccourcis y ont d'autres touches : l'aide affichée dans Mapiah les montre._

<!-- /keys-note -->

Sous macOS, Contrôle+clic fait la même chose qu'un clic droit, partout dans Mapiah. Pour sélectionner plusieurs entrées, utilisez Commande+clic.

La documentation complète à imprimer, avec les instructions d'installation, les pages d'aide et les raccourcis clavier, est dans `Mapiah-Guide_utilisateur-fr.pdf`, à la racine du [dépôt de Mapiah](https://github.com/rsevero/mapiah). Une copie est jointe à chaque version.

## Sommaire
- [Sommaire](#sommaire)
- [Ouvrir des fichiers](#ouvrir-des-fichiers)
  - [Ouvrir un projet ou un fichier](#ouvrir-un-projet-ou-un-fichier)
  - [Projets et fichiers récents](#projets-et-fichiers-récents)
- [Nouveau projet](#nouveau-projet)
- [Arbre du projet](#arbre-du-projet)
  - [Ouvrir des fichiers depuis l'arbre](#ouvrir-des-fichiers-depuis-larbre)
  - [Trouver une entrée](#trouver-une-entrée)
  - [Erreurs et avertissements](#erreurs-et-avertissements)
  - [Où Mapiah cherche les fichiers](#où-mapiah-cherche-les-fichiers)
- [Fichiers du projet](#fichiers-du-projet)
  - [Ajouter un nouveau fichier](#ajouter-un-nouveau-fichier)
  - [Créer un fichier manquant](#créer-un-fichier-manquant)
  - [Fichiers non inclus dans le projet](#fichiers-non-inclus-dans-le-projet)
  - [Inclure plusieurs fichiers à la fois](#inclure-plusieurs-fichiers-à-la-fois)
  - [Retirer un fichier du projet](#retirer-un-fichier-du-projet)
- [Commandes de projet](#commandes-de-projet)
  - [Égaler des stations](#égaler-des-stations)
  - [Fixer une station](#fixer-une-station)
  - [Systèmes de coordonnées](#systèmes-de-coordonnées)
  - [Raccorder](#raccorder)
  - [Voir et modifier les raccords](#voir-et-modifier-les-raccords)
  - [Renommer une station](#renommer-une-station)
  - [Renommer un scrap](#renommer-un-scrap)
  - [Renommer un survey](#renommer-un-survey)
  - [Renommer un fichier](#renommer-un-fichier)
  - [Annuler une commande de projet](#annuler-une-commande-de-projet)
- [Lancer Therion](#lancer-therion)
- [Enregistrer, actualiser et fermer](#enregistrer-actualiser-et-fermer)
  - [Tout enregistrer](#tout-enregistrer)
  - [Actualiser le projet](#actualiser-le-projet)
  - [Modifications non enregistrées](#modifications-non-enregistrées)
- [Barre du haut](#barre-du-haut)
  - [Chercher dans une page d'aide](#chercher-dans-une-page-daide)
- [Taille et position de la fenêtre](#taille-et-position-de-la-fenêtre)
- [Récupération après un arrêt brutal](#récupération-après-un-arrêt-brutal)
  - [Comment retrouver le travail](#comment-retrouver-le-travail)
  - [Plusieurs projets](#plusieurs-projets)
  - [Où sont les sauvegardes](#où-sont-les-sauvegardes)
- [Ouvrir des fichiers depuis le gestionnaire de fichiers](#ouvrir-des-fichiers-depuis-le-gestionnaire-de-fichiers)
- [Arguments de ligne de commande](#arguments-de-ligne-de-commande)
  - [Arguments de position](#arguments-de-position)
  - [Arguments nommés](#arguments-nommés)

## Ouvrir des fichiers

### Ouvrir un projet ou un fichier

Pour ouvrir un projet Therion, appuyez sur Ctrl+O et choisissez son fichier de configuration. Quand aucun projet n'est ouvert, vous pouvez aussi cliquer sur _Ouvrir un projet/fichier_ dans l'arbre du projet. Mapiah charge ce fichier et tous les fichiers qu'il lit, et les montre dans l'arbre du projet.

Ce qui s'ouvre dépend du fichier :

* **Un fichier `.th2`** s'ouvre dans un onglet de dessin. Le projet ouvert reste ouvert. Un fichier qui n'en fait pas partie apparaît sous _Fichiers ouverts hors du projet_.
* **Un fichier `.th`** s'ouvre comme un projet sans fichier de configuration. L'arbre du projet montre ses surveys, ses centrelines et les fichiers qu'il lit avec `input`.
* **Tout autre fichier** s'ouvre comme le fichier de configuration d'un projet, quels que soient son nom et son extension.

Un seul projet peut être ouvert. Ouvrir un autre projet le remplace.

Therion a besoin d'un fichier de configuration. _Lancer Therion_ est donc désactivé dans un projet ouvert depuis un fichier `.th`. Il l'est aussi quand l'onglet actif est un fichier `.th2` hors du projet.

### Projets et fichiers récents

Mapiah se souvient des projets et des fichiers que vous ouvrez, du plus récent au plus ancien. Sous macOS, ils sont aussi dans _Fichier → Ouvrir un projet/fichier récent_, dans la barre de menus.

* **Quand aucun projet n'est ouvert**, leur liste est dans l'arbre du projet, sous ses boutons.
* **Quand un projet est ouvert**, cliquez sur _Ouvrir un projet/fichier récent_ (icône d'horloge), en haut de l'arbre du projet.

L'icône indique la nature de chacun : une horloge pour un projet, une feuille de texte pour un fichier `.th` et un stylo pour un fichier `.th2`.

Le projet ouvert est marqué et ne peut pas être choisi. Un fichier `.th2` ouvert peut l'être : son onglet s'affiche alors.

Ouvrir un projet ou un fichier `.th` récent demande d'abord quoi faire des modifications non enregistrées du projet ouvert. Ouvrir un fichier `.th2` ne le demande pas, car le projet ouvert reste ouvert.

Un fichier introuvable, par exemple sur un disque non connecté, reste dans la liste. Il est désactivé, avec « Introuvable » sous son nom.

Mapiah ne retient pas :

* un fichier `.th2` ouvert depuis l'arbre du projet, car c'est son projet qui est retenu ;
* un projet qui ne peut pas être chargé ;
* un fichier qui n'existe pas.

Le réglage _Projets/fichiers récents_ donne le nombre de projets et de fichiers retenus (5 par défaut). Pour vider la liste, choisissez _Vider la liste_ à la fin du menu du bouton.

Sous Linux et macOS, Mapiah les ajoute aussi aux fichiers récents du système. _Vider la liste_ ne vide pas cette liste-là.

## Nouveau projet

Crée un petit projet Therion et l'ouvre. Le bouton est dans l'arbre du projet quand aucun projet n'est ouvert.

Ctrl+N fonctionne aussi quand un projet est ouvert. Le nouveau projet prend alors sa place, et Mapiah demande d'abord quoi faire des modifications non enregistrées.

1. Cliquez sur _Nouveau projet_, ou appuyez sur Ctrl+N.
2. Cliquez sur _Parcourir…_ pour choisir un dossier existant, ou sur _Créer un dossier_ pour en créer un.
3. Vérifiez le nom du projet et la liste des fichiers.
4. Cliquez sur _Créer_.

_Créer un dossier_ crée le nouveau dossier dans le dossier choisi. Si aucun n'est encore choisi, Mapiah le crée dans le dernier dossier que vous avez utilisé.

Le nom du dossier est le nom du projet. C'est aussi l'ID du survey. Il doit donc suivre les règles de Therion :

* seulement des lettres sans accent, des chiffres, `_` et `-` ;
* pas de `-` au début ;
* 64 caractères au maximum.

Mapiah crée deux fichiers, qui commencent tous deux par `encoding UTF-8` :

* `<nom>.thconfig`, avec `source <nom>.th` et `export map -output <nom>.pdf` ;
* `<nom>.th`, avec le survey vide `<nom>`.

Le dossier peut déjà contenir d'autres fichiers : ils sont conservés. Mapiah ne remplace jamais un fichier. Si le dossier contient déjà un élément du même nom que l'un des deux fichiers, la fenêtre le dit et vous devez choisir un autre dossier.

Pour commencer à dessiner, ajoutez un fichier `.th2` : faites un clic droit sur le survey dans l'arbre du projet et choisissez _Inclure un nouveau fichier à l'intérieur_ › _Fichier .th2…_ (voir [Ajouter un nouveau fichier](#ajouter-un-nouveau-fichier)). Vous pouvez lancer Therion sur le projet dès qu'il a un dessin avec du contenu.

## Arbre du projet

L'arbre du projet montre les fichiers du projet (fichiers de configuration, `.th` et `.th2`). Dans ces fichiers, il montre leurs surveys, leurs centrelines, leurs maps et leurs scraps.

Cliquez sur la flèche d'une entrée pour la déplier ou la replier. Vous pouvez changer la largeur de l'arbre, et Mapiah la retient. L'arbre est toujours affiché au démarrage de Mapiah, même si vous l'aviez replié.

Une marque sur un fichier signale qu'il a des modifications non enregistrées.

### Ouvrir des fichiers depuis l'arbre

* Cliquez sur un fichier `.th2` pour ouvrir son dessin.
* Cliquez sur un fichier de configuration ou un fichier `.th` pour ouvrir son texte.
* Cliquez sur un survey, une centreline, une map ou un scrap pour aller à sa place dans son fichier.

L'entrée d'un fichier `.th2` contient la liste de ses scraps et de ses éléments, dans l'ordre de dessin. Déplier l'entrée charge la liste sans ouvrir d'onglet. Seuls les fichiers que vous dépliez ou ouvrez sont chargés.

Ouvrir un fichier `.th2` déplie aussi son entrée. Les scraps déjà dépliés le restent.

Pour en savoir plus, voir _Ordre de dessin et arbre des éléments_ et _Fichiers endommagés_ dans l'aide de la page d'édition des fichiers `.th2`.

### Trouver une entrée

Écrivez dans _Filtrer l'arbre_ pour garder seulement les entrées dont le nom contient le texte. Le champ s'affiche quand un projet ou un fichier `.th2` est ouvert.

Le filtre ne cherche pas dans les fichiers. Pour cela, utilisez _Chercher dans les fichiers_ (Ctrl+Maj+F).

### Erreurs et avertissements

Un point sur un fichier signale qu'il a des problèmes. Mapiah les a trouvés en lisant le fichier, ou Therion pendant son exécution.

* Passez le pointeur sur le point pour voir les premiers problèmes, avec leurs lignes.
* Cliquez sur le point pour ouvrir le fichier au premier problème. Si Therion en a signalé, le fichier s'ouvre au premier problème de Therion.

Les problèmes trouvés par Therion restent affichés jusqu'à l'exécution suivante, même si vous modifiez le fichier.

Les fichiers manquants et les références circulaires sont des erreurs du projet. L'erreur d'un fichier manquant est sur le fichier dont la ligne `source` ou `input` le cite. Cliquez sur le fichier manquant pour voir, sur le canevas, quelle ligne le cite.

Mapiah affiche aussi un avertissement sur les lignes que Therion refuserait ou lirait mal :

* une ligne `source`, `input` ou `import` qui n'a pas exactement un nom de fichier, comme `input a b` ou `input` seul. Therion s'y arrête, et le fichier n'est pas dans l'arbre ;
* une ligne `survey`, `map` ou `scrap` sans son ID ;
* une ligne `survey`, `map` ou `scrap` avec, après son ID, un mot qui n'est pas une option ;
* une ligne `surface` ou `centreline` avec un mot qui n'est pas une option ;
* une ligne `equate` ou `join` avec moins de deux stations ou éléments ;
* une ligne `endsurvey` avec autre chose en plus d'un ID. Mapiah ne la lit pas comme la fin du survey ;
* une commande qui n'est pas en minuscules, comme `INPUT cave.th`.

### Où Mapiah cherche les fichiers

Cette section est utile seulement quand un fichier existe, mais que l'arbre le montre comme manquant. Mapiah suit les règles de Therion.

Une ligne `source` désigne son fichier à partir du dossier du fichier de configuration avec lequel Therion est lancé.

Quand un fichier n'est pas à l'endroit indiqué par sa ligne, Mapiah le cherche dans ces endroits, dans cet ordre :

1. Le dossier `.therion` de votre dossier personnel (`~/.therion` sous Linux et macOS).
2. Les dossiers système de Therion.
3. Le dossier de chaque fichier de configuration qui a une ligne `source` et qui est inclus par un `input` dont le chemin contient un dossier.

Cela vaut pour toutes les lignes `source`, et pour les lignes `input` des fichiers `.th`. Mapiah ne suit pas le `source-path` de `therion.ini`.

Un chemin absolu dans une ligne `input` est suivi tel qu'il est écrit à une condition : depuis le fichier de configuration, chaque fichier du parcours est cité sans dossier, comme dans `source cave.th`. Sinon, le fichier est cherché à partir du dossier du fichier qui l'inclut.

## Fichiers du projet

Therion lit un fichier seulement quand une ligne `source` ou `input` le cite. Mapiah écrit ces lignes pour vous.

Chacune est une **modification non enregistrée du fichier qui inclut**, c'est-à-dire du fichier qui contient la ligne. Enregistrez ce fichier pour que Therion voie la modification.

### Ajouter un nouveau fichier

Crée un fichier `.th` ou `.th2` et ajoute la ligne qui le fait lire par Therion.

1. Dans l'arbre du projet, faites un clic droit sur l'entrée où le nouveau fichier doit aller.
2. Choisissez _Inclure un nouveau fichier avant_, _Inclure un nouveau fichier à l'intérieur_ ou _Inclure un nouveau fichier après_.
3. Choisissez _Fichier .th…_ ou _Fichier .th2…_.
4. Entrez le nom du fichier, sans extension.
5. Pour utiliser un autre dossier, cliquez sur _Parcourir…_.
6. Vérifiez le fichier et la ligne à ajouter.
7. Cliquez sur _Créer_.
8. Enregistrez le fichier qui inclut.

Le nouveau fichier est écrit aussitôt et s'ouvre. Mapiah ne remplace jamais un fichier existant.

**Avant, à l'intérieur ou après**

* _À l'intérieur_ place le nouveau fichier dans l'élément de l'entrée : il en fait partie. Ce choix existe pour les fichiers de configuration, les fichiers `.th` et les surveys.
* _Avant_ et _après_ placent le nouveau fichier à côté de l'élément de l'entrée, au même niveau. Ces choix existent pour chaque entrée qui correspond à une ligne d'un fichier de configuration ou d'un fichier `.th`.

Certains choix peuvent manquer dans le menu :

* Un fichier de configuration ne peut pas lire un fichier `.th2`. Le menu ne propose donc pas _Fichier .th2…_ là où la ligne irait dans un fichier de configuration.
* Un bloc sans ligne de fin, comme un survey sans `endsurvey`, propose seulement _avant_.

**Le nom et le contenu**

Le nom est aussi un ID. Il suit donc les mêmes règles que dans [Nouveau projet](#nouveau-projet). Le dossier est d'abord celui du fichier qui inclut.

* Un nouveau fichier `.th` contient le survey `<nom>`.
* Un nouveau fichier `.th2` contient un scrap vide, `<nom>-s1`. Si le survey a déjà un scrap avec cet ID, Mapiah prend le premier ID libre qui suit, comme `<nom>-s2`.

Les deux commencent par `encoding UTF-8`.

**Où va la ligne**

La ligne est `source <chemin>` dans un fichier de configuration et `input <chemin>` dans un fichier `.th`. Le chemin part du dossier depuis lequel Therion lit le fichier.

Avec _à l'intérieur_, la ligne va juste après la dernière ligne `source` ou `input` de l'élément. S'il n'y en a pas, elle va au début :

* dans un survey, juste après la ligne `survey` ;
* dans un fichier, après sa ligne `encoding`, que Therion exige en premier ;
* dans un fichier `.th` qui contient un seul survey, à l'intérieur de ce survey.

### Créer un fichier manquant

Un fichier manquant est un fichier cité par une ligne `source` ou `input`, mais qui n'existe pas. Pour le créer, faites un clic droit sur son entrée et choisissez _Créer le fichier_.

Le fichier reçoit le même contenu de départ qu'un nouveau fichier. Mapiah crée aussi les dossiers qui manquent sur son chemin. Aucun autre fichier n'est modifié.

### Fichiers non inclus dans le projet

Les fichiers `.th` et `.th2` qui sont dans le dossier du projet, mais que le projet ne lit pas, apparaissent à la fin de l'arbre, sous _Non inclus dans le projet_. Therion les ignore.

Cliquez sur un fichier `.th2` de cette liste pour ouvrir son dessin. Un fichier `.th` s'ouvre seulement quand vous l'avez inclus.

**Pour inclure un fichier à son emplacement par défaut**, passez le pointeur sur son entrée et cliquez sur le bouton _+_. _Inclure dans <fichier>_, dans son menu du clic droit, fait la même chose et montre d'abord le nom du fichier qui inclut. L'emplacement par défaut est :

* pour un fichier `.th2`, le fichier `.th` du projet situé dans le même dossier ;
* sinon, le fichier `.th` du dossier parent le plus proche ;
* s'il n'y en a pas, le fichier de configuration. Cela vaut seulement pour les fichiers `.th` : un fichier `.th2` n'a alors pas d'emplacement par défaut.

**Pour choisir l'emplacement**, faites un clic droit sur le fichier et choisissez _Inclure dans…_. Ce menu donne la liste de tous les autres fichiers et surveys où il peut aller.

**Pour partir de l'emplacement**, faites un clic droit sur une entrée du projet et choisissez _Inclure un fichier existant avant_, _Inclure un fichier existant à l'intérieur_ ou _Inclure un fichier existant après_. Choisissez ensuite le fichier. Pour en inclure plusieurs, utilisez _En choisir plusieurs…_ (ou _Plus…_, quand la liste est raccourcie), cochez les fichiers et cliquez sur _Inclure_. Vous pouvez filtrer cette liste, et cocher à la fois tous les fichiers affichés.

Mapiah ajoute seulement la ligne : le fichier lui-même n'est pas modifié.

Si un fichier `.th2` a un ID de scrap déjà utilisé à l'endroit où il irait, Mapiah demande d'abord confirmation. Therion signale une erreur tant que l'un des scraps n'est pas renommé.

**Ce que montre la liste**

Les fichiers sont affichés avec leur chemin depuis le dossier du projet, en gris et en italique. Cliquez sur le titre pour replier ou déplier la liste.

Mapiah ne cherche pas dans :

* les dossiers dont le nom commence par `.`, comme `.git` ;
* les liens vers des dossiers ;
* les dossiers hors du dossier du projet.

Les fichiers créés par d'autres programmes apparaissent au changement suivant du projet. Pour les voir aussitôt, faites un clic droit sur le titre et choisissez _Actualiser_.

Dans un très grand dossier, Mapiah s'arrête après 10 000 éléments et affiche _Certains dossiers n'ont pas été parcourus_.

### Inclure plusieurs fichiers à la fois

1. Sous _Non inclus dans le projet_, faites Ctrl+clic sur chaque fichier pour le sélectionner.
2. Cliquez sur le bouton _+_ d'une entrée sélectionnée, ou faites un clic droit sur elle et choisissez où inclure les fichiers.

Faites Ctrl+clic sur un fichier sélectionné pour le retirer de la sélection. Maj+clic sélectionne toutes les entrées depuis la dernière cliquée. Aucun des deux n'ouvre de fichier.

Le menu du clic droit propose alors :

* _Inclure 2 fichiers dans <fichier>_, quand tous les fichiers ont le même emplacement par défaut ;
* _Inclure 2 fichiers, chacun à son emplacement par défaut_, quand ils ne l'ont pas. Ce choix cite les fichiers qui n'en ont pas ;
* _Inclure dans…_, avec les endroits où tous les fichiers sélectionnés peuvent aller.

Les fichiers qui vont au même endroit sont inclus en une seule modification : il suffit donc d'annuler une fois pour tous les retirer. Le menu d'une entrée hors de la sélection agit seulement sur cette entrée.

### Retirer un fichier du projet

1. Faites un clic droit sur le fichier dans l'arbre du projet.
2. Choisissez _Retirer du projet_.
3. Enregistrez le fichier qui inclut.

Cela fonctionne aussi pour un fichier manquant.

Le fichier reste sur le disque et passe dans _Non inclus dans le projet_. Mapiah met seulement en commentaire la ligne qui le lit, avec `#` au début.

Pour annuler, appuyez sur Ctrl+Z dans l'onglet du fichier qui inclut. Vous pouvez aussi utiliser _Mettre en commentaire ou rétablir_ (Ctrl+/) sur la ligne.

Retirer un fichier `.th` retire aussi les fichiers que lui seul lit. Mapiah demande d'abord confirmation et dit combien. Si l'un d'eux a des modifications non enregistrées, _Enregistrer et retirer_ les enregistre avant.

Si une autre ligne lit encore le fichier, Mapiah dit où elle est.

## Commandes de projet

Ces commandes écrivent des commandes Therion dans vos fichiers, ou les modifient. Elles sont dans les menus du clic droit de l'arbre du projet. Chaque fenêtre montre ce qui sera écrit avant toute modification.

Les modifications restent non enregistrées tant que vous n'enregistrez pas les fichiers. Therion les voit seulement ensuite.

### Égaler des stations

Dit à Therion que deux stations ou plus sont le même point, en général là où des surveys différents se rejoignent. Mapiah écrit la ligne `equate` pour vous.

1. Dans l'arbre du projet, faites un clic droit sur un survey, une centreline, un fichier `.th` ou le fichier racine.
2. Choisissez _Égaler des stations…_.
3. Entrez ou choisissez une station dans chaque champ.
4. Vérifiez la ligne et l'endroit où elle va, affichés sous les champs.
5. Cliquez sur _Égaler_.
6. Enregistrez le fichier modifié.

Pour égaler plus de deux stations, cliquez sur _Ajouter une station_ pour chaque champ de plus. La même station ne peut pas servir deux fois dans la même commande `equate`.

La ligne est une modification non enregistrée de son fichier tant que vous ne l'enregistrez pas. Therion la lit seulement ensuite.

#### Choisir les stations

Chaque champ propose les stations du projet, avec leur fichier et leur ligne. Elles sont affichées avec leur nom complet, comme `2@first.main`.

* **Champ vide** : donne la liste des stations possibles. Celles des surveys pas encore cités viennent d'abord.
* **Pendant que vous écrivez** : les stations dont le nom est exactement le texte entré viennent d'abord, puis celles du survey sur lequel vous avez fait le clic droit. Pour un fichier `.th`, c'est son premier survey.
* **Une partie du nom** : suffit quand une seule station correspond.
* **Clavier** : _Haut_ et _Bas_ parcourent les propositions, et _Entrée_ choisit celle en surbrillance. _Échap_ ferme la liste, et un second _Échap_ ferme la fenêtre.

Quand vous avez choisi une station, le curseur passe au champ suivant. Après le dernier champ, il passe à _Égaler_, si ce bouton est actif.

Un nom qui ne correspond à aucune station du projet est écrit tel que vous l'avez entré, avec un avertissement. Mapiah le lit comme un nom complet : la ligne va donc au premier niveau d'un fichier `.th`.

#### Où va la ligne

Mapiah choisit l'endroit :

* Si le survey sur lequel vous avez fait le clic droit contient toutes les stations, la ligne va dans ce survey.
* Sinon, elle va dans le survey le plus profond qui les contient toutes.
* Si les stations sont dans des surveys de premier niveau différents, elle va au premier niveau du fichier `.th` qui les lit tous.

Dans un survey, la ligne va juste avant son `endsurvey`. Les stations sont nommées par rapport à ce survey, comme dans `equate 2@first 1@second` à l'intérieur de `main`. Au premier niveau, elles ont leur nom complet.

Pour utiliser un autre endroit, choisissez-le dans _Emplacement_. Ce champ donne la liste des autres surveys qui contiennent les stations, et le premier niveau des autres fichiers `.th`.

### Fixer une station

Donne ses coordonnées à une station, avec une ligne `fix`. Mapiah écrit aussi le système de coordonnées (`cs`) sur la ligne précédente.

1. Faites un clic droit sur un survey, une centreline, un fichier `.th` ou le fichier racine.
2. Choisissez _Fixer une station…_.
3. Entrez ou choisissez la station.
4. Remplissez _X (est)_, _Y (nord)_ et _Z (altitude)_.
5. Vérifiez le _Système de coordonnées_.
6. Cliquez sur _Fixer_.
7. Enregistrez le fichier modifié.

La station doit exister dans le projet. Les propositions fonctionnent comme dans [Égaler des stations](#égaler-des-stations). Quand vous en avez choisi une, le curseur passe à _X (est)_.

Les coordonnées sont dans l'unité de longueur de la centreline : en mètres, sauf si sa commande `units` en indique une autre.

**Le système de coordonnées** ne peut pas rester vide. Le champ contient d'abord le premier de ceux-ci qui existe :

1. le `cs` déjà en vigueur là où va la ligne ;
2. celui que partagent toutes les lignes `fix` du projet ;
3. `local`.

**Si la station est déjà fixée**, la fenêtre dit où, et remplit les champs avec ses valeurs. _Mettre à jour_ modifie alors cette ligne `fix` et le `cs` qui la précède. Les écarts types et le commentaire de la ligne sont conservés. Un `fix` placé après elle garde son propre système de coordonnées. Si la station a plusieurs lignes `fix`, c'est la première qui est modifiée.

**Sinon**, les lignes vont juste après le dernier `fix` de la centreline qui contient la station. S'il n'y en a pas, elles vont avant sa première ligne de données. Mapiah écrit toujours le `cs`, même s'il répète celui en vigueur.

La fenêtre vous avertit quand d'autres lignes `fix` n'ont pas de `cs`, ou quand des systèmes locaux et géographiques sont mélangés.

### Systèmes de coordonnées

Montre et définit au même endroit les systèmes de coordonnées (`cs`) de tout le projet.

1. Faites un clic droit sur le fichier racine du projet.
2. Choisissez _Systèmes de coordonnées…_.
3. Définissez le _Système de coordonnées de sortie_ et celui de chaque centreline.
4. Cliquez sur _Appliquer_.
5. Enregistrez les fichiers modifiés.

* _Système de coordonnées de sortie_ est celui dans lequel Therion écrit ses cartes. S'il est vide, Therion utilise le premier système d'entrée qu'il trouve. Il est affiché seulement quand le fichier racine est un fichier de configuration.
* **Chaque centreline avec des lignes `fix`** a une entrée. Elle montre les stations fixées, l'endroit du premier `fix` et le système de coordonnées utilisé. Vide signifie _local_ : aucun système de coordonnées.
* _Choisir pour tous_ remplit toutes les centrelines à la fois.

Les champs proposent les systèmes que Therion connaît, comme `UTM33S`, `EPSG:32733`, `lat-long` ou `OSGB:SK`. Mapiah refuse les autres. Pour la sortie, il refuse aussi ceux dans lesquels Therion ne peut pas écrire : `lat-long`, `long-lat`, `ETRS`, `JTSK` et `JTSK03`.

Les `cs` des layouts, des surfaces et des importations sont affichés, mais vous ne pouvez pas les modifier ici.

La fenêtre vous avertit quand :

* certaines données de position ont un `cs` et d'autres non, ce que Therion refuse ;
* le fichier de configuration a plusieurs lignes `cs` au premier niveau.

**Ce qui change dans les fichiers**

* Une ligne `cs` déjà en vigueur est modifiée à sa place.
* Une centreline qui n'en a pas reçoit un `cs` avant son premier `fix`.
* Pour _local_, la ligne `cs` est supprimée.
* Si vous videz le champ de sortie, sa ligne `cs` est mise en commentaire.

### Raccorder

Dit à Therion que deux scraps, ou deux lignes ou points ou plus, se raccordent sur la carte. En général, ils sont dans des scraps différents. Mapiah écrit la ligne `join` pour vous.

1. Faites un clic droit sur un survey, un fichier `.th`, le fichier racine, ou un scrap, un point ou une ligne.
2. Choisissez _Raccorder…_.
3. Entrez ou choisissez un élément dans chaque champ.
4. Vérifiez la ligne et l'endroit où elle va.
5. Cliquez sur _Raccorder_.
6. Enregistrez les fichiers modifiés.

Sur le canevas, sélectionnez les points ou les lignes et cliquez sur le bouton _Raccorder…_. Quand vous partez de scraps, de points ou de lignes, la fenêtre les contient déjà.

Ne confondez pas cette commande avec _Joindre les lignes aux extrémités communes_ (Ctrl+J<!-- macos: ⇧⌘J -->), qui réunit plusieurs lignes d'un scrap en une seule.

**Choisir les éléments**

Mapiah lit d'abord les fichiers `.th2` du projet, et cite ceux qu'il ne peut pas lire. Les propositions fonctionnent ensuite comme dans [Égaler des stations](#égaler-des-stations). Un champ vide donne la liste de ce qui peut se raccorder aux autres éléments, d'abord ceux des autres scraps.

* Cliquez sur _Ajouter un élément_ pour chaque ligne ou point de plus.
* Un scrap se raccorde seulement à un autre scrap.
* Tous les éléments doivent avoir la même projection.
* Un élément introuvable est écrit tel que vous l'avez entré, avec un avertissement.

Un élément sans ID en reçoit un quand vous raccordez. Pour annuler à la fois les ID et la ligne `join`, voir [Annuler une commande de projet](#annuler-une-commande-de-projet).

**Options**

* _Point de ligne_ dit quel point d'une ligne est raccordé : l'extrémité la plus proche (Therion la trouve), le premier point, le dernier point ou un repère. Le premier et le dernier point suivent l'ordre du fichier.
* _Lisser le raccord entre les lignes_ raccorde les lignes sans angle.
* _Nombre de raccords_ dit en combien d'endroits deux scraps se raccordent. Il sert seulement pour les scraps. Laissez-le vide pour un seul raccord.

**Avertissements**

La fenêtre dit pourquoi un raccord ne peut pas être écrit. Elle vous avertit aussi quand :

* Therion 6.3.4 ou une version antérieure utiliserait le mauvais point de ligne, ce qui arrive dans les lignes inversées et les scraps retournés ;
* Therion raccorde déjà les lignes de lui-même.

La ligne va là où irait une ligne `equate`, et _Emplacement_ fonctionne de la même façon (voir [Égaler des stations](#égaler-des-stations)).

### Voir et modifier les raccords

Donne la liste des lignes `join` du projet, avec leur survey, leur fichier et leur ligne.

Pour ouvrir la liste, faites un clic droit sur le fichier racine et choisissez _Raccords…_. Depuis un survey, la liste contient seulement les lignes `join` écrites dans ce survey.

* **Cliquez sur une ligne** pour ouvrir son fichier à cet endroit.
* _Modifier_ change les éléments et les options, dans la même fenêtre que [Raccorder](#raccorder). Cliquez sur _Appliquer_ pour terminer. Le commentaire et les autres options de la ligne sont conservés, de même qu'un élément que Mapiah ne trouve pas.
* _Supprimer_ retire la ligne du fichier.

Un survey ne peut pas nommer un élément qui est hors de lui. Si vous en ajoutez un, la ligne va là où _Raccorder…_ l'écrirait, peut-être dans un autre fichier. La fenêtre vous le dit avant.

Pour revenir sur une modification, utilisez _Annuler_ dans l'onglet du fichier. Si la ligne est passée dans un autre fichier, voir [Annuler une commande de projet](#annuler-une-commande-de-projet).

Les lignes `join` des fichiers `.th2` sont à la fin de la liste. Vous ne pouvez ni les modifier ni les supprimer ici : cliquez sur l'une d'elles pour la changer dans le texte de son fichier. L'arbre du projet les montre aussi, sous leur fichier ou leur scrap.

### Renommer une station

Renomme une station dans tout le projet, dessins compris.

1. Faites un clic droit sur un survey, une centreline, un fichier `.th` ou `.th2`, le fichier racine, ou un point station.
2. Choisissez _Renommer une station…_.
3. Entrez ou choisissez la station.
4. Entrez le nouveau nom, sans le survey.
5. Vérifiez la liste des modifications.
6. Cliquez sur _Renommer_, ou appuyez sur Entrée dans le nouveau nom.
7. Enregistrez les fichiers modifiés.

Sur le canevas, la commande est dans la fenêtre des options d'un point station sélectionné (faites un clic droit sur lui, ou appuyez sur O). Depuis un point, la fenêtre contient déjà sa station.

Dans un grand projet, trouver les modifications prend un moment. Une barre animée montre que Mapiah les cherche encore.

La station reste dans son survey, et chaque référence garde sa forme : `2@cave` devient `20@cave`.

**Ce qui change**

* les lignes de données, et les lignes `fix`, `equate`, `station`, `extend` et `mark` ;
* l'option `-entrance` des surveys ;
* les commandes `revise` des centrelines ;
* les scraps écrits dans des fichiers `.th`, comme dans les dessins ;
* dans les dessins, les options `-name` et `-from` des points et l'option `-stations` des scraps.

**Noms refusés**

La fenêtre donne la raison quand Therion n'accepte pas un nom. Mapiah refuse aussi un nom sans le préfixe ou le suffixe qu'une centreline ou un scrap ajoute avec `station-names`.

Si une autre station porte déjà le nouveau nom, les deux deviennent **une seule station**. Pour le faire, cochez d'abord _Renommer quand même_.

**Annulation et fichiers ouverts**

* Les fichiers `.th` reçoivent des modifications non enregistrées, même s'ils ne sont pas ouverts dans un onglet.
* Chaque fichier `.th2` reçoit une seule modification. Les dessins qui ne sont pas ouverts sont chargés, et leurs modifications restent aussi non enregistrées.
* Un fichier `.th2` en mode texte est modifié lui aussi, et reste en mode texte. Si son texte a des problèmes, rien n'est renommé tant que vous ne les avez pas corrigés.

Pour annuler le changement de nom dans tous les fichiers à la fois, voir [Annuler une commande de projet](#annuler-une-commande-de-projet).

### Renommer un scrap

Renomme un scrap dans tout le projet, dessins compris.

1. Faites un clic droit sur un scrap, un fichier `.th` ou `.th2`, ou le fichier racine.
2. Choisissez _Renommer un scrap…_.
3. Entrez ou choisissez le scrap.
4. Entrez le nouvel ID.
5. Vérifiez la liste des modifications.
6. Cliquez sur _Renommer_, ou appuyez sur Entrée dans le nouvel ID.
7. Enregistrez les fichiers modifiés.

Depuis un scrap, la fenêtre contient déjà ce scrap. La fenêtre des options d'un scrap a aussi un bouton _Renommer un scrap…_.

Vous pouvez entrer le nom complet du scrap, comme `xs@main.cave`, ou seulement son ID quand aucun autre scrap ne l'a. Un champ vide donne la liste de tous les scraps. Depuis un fichier, ses scraps viennent d'abord.

Seul l'ID du scrap lui-même change. Le scrap reste à sa place, et chaque référence garde sa forme : `xs@main` devient `entrance@main`.

Mapiah refuse un ID, et dit pourquoi, quand Therion ne l'accepte pas ou quand un autre objet du même survey l'a déjà. Cet objet peut aussi être une map, un point, une ligne, une aire, une station ou un autre survey.

**Ce qui change**

* la ligne `scrap`, et sa ligne `endscrap`, qui reçoit le nouvel ID même si elle n'en avait pas, sauf si le réglage _Écrire l'ID du scrap sur endscrap_ est désactivé ;
* les éléments des `map` ;
* les lignes `join` ;
* les objets des commandes `revise` ;
* les lignes `select` et `unselect`, et les lignes des tables `lookup`, des fichiers de configuration ;
* dans les dessins, l'option `-scrap` des points `section`.

Therion n'accepte pas certains ID sur `endscrap`, comme `x.s`. La fenêtre vous en avertit alors, et l'ID est retiré de cette ligne. Cela ne change rien d'autre, car l'ID n'y est donné que pour information.

Les commandes placées dans un bloc `source` d'un fichier de configuration ne sont pas modifiées. Vérifiez-les vous-même.

L'annulation et les fichiers ouverts fonctionnent comme dans [Renommer une station](#renommer-une-station). Les fichiers de configuration reçoivent des modifications non enregistrées, comme les fichiers `.th`.

### Renommer un survey

Renomme un survey dans tout le projet, dessins compris.

1. Faites un clic droit sur un survey, un fichier `.th` ou le fichier racine.
2. Choisissez _Renommer un survey…_.
3. Entrez ou choisissez le survey.
4. Entrez le nouveau nom.
5. Vérifiez la liste des modifications.
6. Cliquez sur _Renommer_, ou appuyez sur Entrée dans le nouveau nom.
7. Enregistrez les fichiers modifiés.

Depuis un survey, la fenêtre contient déjà ce survey. Vous pouvez entrer son nom complet, comme `main.cave`, ou seulement son propre nom quand aucun autre survey ne le porte. Un champ vide donne la liste de tous les surveys.

Seul le nom du survey lui-même change. Le survey reste à sa place, et chaque référence garde sa forme : `1@main.cave` devient `1@gallery.cave`. Les noms de fichiers ne changent pas non plus.

Mapiah refuse un nom, et dit pourquoi, quand Therion ne l'accepte pas ou quand un autre survey au même endroit le porte déjà.

**Ce qui change**

* la ligne `survey`, et la ligne `endsurvey` quand elle répète le nom ;
* les stations nommées avec `@`, comme `1@main`, dans les centrelines, les lignes `equate` et l'option `-entrance` des surveys ;
* les suffixes `station-names`, comme `@main` ;
* les éléments des `map`, et leurs options `-survey` et `-preview` ;
* les lignes `join` ;
* les objets des commandes `revise` ;
* les lignes `select` et `unselect`, et les lignes des tables `lookup`, des fichiers de configuration ;
* dans les dessins, l'option `-scrap` des points `section`, les options `-name` et `-from` des points, et les options `-stations` et `-station-names` des scraps.

Une référence écrite dans le survey lui-même ne le nomme pas : elle ne change donc pas.

L'annulation et les fichiers ouverts fonctionnent comme dans [Renommer une station](#renommer-une-station). Les fichiers de configuration reçoivent des modifications non enregistrées, comme les fichiers `.th`.

### Renommer un fichier

Renomme sur le disque un fichier de configuration, `.th` ou `.th2`, et modifie chaque ligne du projet qui le lit.

1. Faites un clic droit sur le fichier et choisissez _Renommer un fichier…_.
2. Entrez le nouveau nom.
3. Vérifiez la liste des modifications.
4. Cliquez sur _Renommer_, ou appuyez sur Entrée.
5. Enregistrez les fichiers modifiés.

Pour renommer le fichier de l'onglet actif, appuyez sur Ctrl+Maj+N. Quand le focus est sur l'entrée d'un fichier dans l'arbre du projet, ce raccourci renomme plutôt ce fichier-là. Sous macOS, _Renommer un fichier…_ est aussi dans le menu _Projet_ de la barre de menus, pour ce même fichier.

**Enregistrer les fichiers modifiés**

Le fichier prend aussitôt son nouveau nom sur le disque. Les lignes qui le lisent changent aussi, mais elles restent non enregistrées, même si leurs fichiers ne sont pas ouverts dans un onglet.

Tant que vous ne les enregistrez pas, le projet sur le disque lit encore l'ancien nom, et Therion ne trouve pas le fichier. Si vous abandonnez ces modifications, l'arbre du projet montre le fichier comme manquant.

**Ce qui ne change pas**

* Le fichier reste dans son dossier.
* Un fichier `.th` ou `.th2` garde son extension, affichée à côté du nom. Le nom d'un fichier de configuration se modifie en entier.
* Le fichier garde son onglet, son historique d'annulation et ses modifications non enregistrées.
* Les noms des surveys et les ID des scraps ne changent pas.

**Noms refusés**

La fenêtre donne la raison quand un nom ne peut pas être utilisé. Par exemple :

* un autre fichier, ou un fichier manquant du projet, porte déjà ce nom ;
* Therion lirait un autre fichier de ce nom, dans l'un des dossiers où il cherche ;
* le nom d'un fichier de configuration finit par `.th` ou `.th2`.

Vous ne pouvez pas renommer un fichier pendant l'exécution de Therion. _Renommer un fichier…_ n'est pas disponible pour les fichiers manquants, ni pour les fichiers non inclus dans le projet.

Pour rendre au fichier son ancien nom, voir [Annuler une commande de projet](#annuler-une-commande-de-projet).

### Annuler une commande de projet

Ces commandes peuvent modifier plusieurs fichiers, et peuvent être annulées dans tous ces fichiers à la fois :

* _Renommer une station…_, _Renommer un scrap…_ et _Renommer un survey…_ ;
* _Renommer un fichier…_, dont l'annulation rend aussi au fichier son ancien nom sur le disque ;
* _Raccorder…_, quand elle crée aussi des ID, et _Modifier un raccord_, quand la ligne passe dans un autre fichier ;
* _Systèmes de coordonnées…_ ;
* _Tout remplacer_ dans _Chercher dans les fichiers_, qui enregistre les fichiers modifiés.

Pour en annuler une :

1. Ouvrez l'un des fichiers qu'elle a modifiés.
2. Appuyez sur Ctrl+Z, ou cliquez sur _Annuler_, jusqu'à arriver à la commande. Mapiah demande quoi faire et donne la liste des fichiers.
3. Choisissez _Annuler dans les … fichiers_.

* _Seulement dans ce fichier_ laisse la modification dans les autres fichiers. Ensuite, l'annulation se fait séparément dans chaque fichier, sans question.
* Le bouton _Annuler_ ne change rien.

La commande est aussi annulée dans les fichiers qui ne sont pas ouverts dans un onglet. Rien n'est enregistré : enregistrez les fichiers ensuite. Avoir enregistré les fichiers après la commande n'empêche pas de l'annuler.

Rétablir (Ctrl+Maj+Z) pose la même question.

**Depuis l'arbre du projet**

Vous pouvez aussi annuler la dernière de ces commandes sans ouvrir de fichier : faites un clic droit sur le fichier racine et choisissez, par exemple, _Annuler « Renommer une station »_. La commande est annulée dans tous les fichiers, sans question. Ensuite, le menu a aussi _Rétablir « Renommer une station »_.

Quand le focus est dans l'arbre du projet, ou quand aucun fichier n'est ouvert, Ctrl+Z et Ctrl+Maj+Z font de même, mais posent d'abord la question. Appuyez sur F6 pour placer le focus dans l'arbre : cliquer sur un fichier de l'arbre l'ouvre et place le focus dans son onglet.

L'entrée du menu est grise quand l'un des fichiers a changé depuis la commande, ou quand un fichier renommé ne peut pas reprendre son ancien nom.

**Annuler le changement de nom d'un fichier**

Le fichier reprend aussitôt son ancien nom sur le disque. Les lignes qui le lisent sont rétablies, et restent non enregistrées.

Vous pouvez l'annuler dans un fichier qui lit le fichier renommé, ou dans le fichier renommé lui-même. Mapiah pose d'abord la question. Le changement de nom ne peut pas être annulé dans un seul fichier.

Dans le fichier renommé, Ctrl+Z suit l'ordre de vos actions : il annule d'abord ce que vous avez modifié après le changement de nom. Si vous aviez modifié le fichier avant de le renommer, la question propose aussi _Annuler la modification précédente_. Ce choix garde le nouveau nom et annule cette modification. Ensuite, seul l'arbre du projet peut annuler le changement de nom.

Si le fichier ne peut pas reprendre son ancien nom, par exemple parce qu'un autre fichier le porte, seule la modification du fichier actuel est annulée. Un message dit alors que le fichier garde son nom.

**Quand la commande est annulée dans un seul fichier**

La commande peut être annulée dans tous les fichiers seulement tant qu'elle est la dernière modification de chacun d'eux. Si un autre fichier a changé depuis, Mapiah annule la commande seulement dans ce fichier-ci, et un message cite les fichiers qui ont changé. Si vous annulez d'abord ces changements, la commande peut être annulée partout.

Il en va de même si un dessin a perdu son historique d'annulation, par exemple parce qu'il a été rechargé.

## Lancer Therion

Cliquez sur _Lancer Therion_ dans la barre du haut, ou appuyez sur T, pour lancer Therion sur le projet ouvert.

Quand aucun projet n'est ouvert, cliquez sur _Lancer Therion_ dans l'arbre du projet, ou appuyez sur Ctrl+T. Vous choisissez un projet, puis Mapiah l'ouvre et lance Therion dessus. Si vous choisissez un fichier `.th` ou `.th2`, il s'ouvre seulement, et un message dit pourquoi Therion n'a pas été lancé.

Le bouton de la barre du haut est désactivé quand :

* aucun projet n'est ouvert ;
* le projet n'a pas de fichier de configuration ;
* l'onglet actif est un fichier `.th2` hors du projet.

Les problèmes signalés par Therion sont affichés dans l'arbre du projet et dans les fichiers (voir [Erreurs et avertissements](#erreurs-et-avertissements)). Ceux de chaque exécution remplacent ceux de l'exécution précédente.

## Enregistrer, actualiser et fermer

### Tout enregistrer

Cliquez sur _Tout enregistrer_ (Ctrl+Maj+E) pour enregistrer tous les fichiers qui ont des modifications non enregistrées, sans question pour chacun. Le bouton est dans la barre d'outils, et dans son menu _Plus d'actions_, tant qu'il y a quelque chose à enregistrer.

Les fichiers sans onglet sont compris, comme ceux qu'une commande de projet a modifiés. Un nouveau fichier s'affiche d'abord, pour que vous puissiez choisir son nom.

Si un fichier ne peut pas être enregistré, Mapiah dit lequel et s'arrête.

### Actualiser le projet

Cliquez sur _Actualiser le projet_ (flèche circulaire), en haut de l'arbre du projet, pour relire le projet depuis le disque. Utilisez ce bouton quand un autre programme a modifié les fichiers.

Les onglets des fichiers du projet se ferment. Les fichiers hors du projet gardent leurs onglets.

### Modifications non enregistrées

Mapiah demande quoi faire des modifications non enregistrées avant d'ouvrir un autre projet, d'actualiser le projet, de le fermer (_Fermer le projet_) ou de quitter Mapiah. Il pose la question pour un fichier à la fois et affiche son onglet :

* _Enregistrer_ enregistre le fichier et passe au suivant.
* _Ne pas enregistrer_ abandonne ses modifications et continue.
* _Tout enregistrer_ enregistre ce fichier et tous ceux qui restent.
* Le bouton _Annuler_ arrête tout. Le projet et ses onglets restent ouverts.

Si un fichier ne peut pas être enregistré, Mapiah s'arrête comme avec le bouton _Annuler_.

Les questions suivent l'ordre de l'arbre du projet. Quand vous quittez Mapiah, il pose ensuite la question pour les fichiers hors du projet, dans l'ordre de leurs onglets. Dans les autres cas, ces fichiers restent ouverts : Mapiah ne pose donc pas la question pour eux.

Quitter avec Ctrl+Q pose aussi la question, de même que, sous macOS, quitter depuis le Dock.

Le titre de la fenêtre montre le nom du fichier actif. Tant qu'un fichier de la fenêtre a des modifications non enregistrées, un `•` le précède. Sous macOS, c'est le bouton de fermeture qui porte un point.

## Barre du haut

* _Enregistrer_ (Ctrl+S) et _Enregistrer sous_ (Ctrl+Maj+S) : enregistrent le fichier de l'onglet actif. Ils sont affichés quand un fichier est ouvert.
* _Tout enregistrer_ (Ctrl+Maj+E) : enregistre tous les fichiers qui ont des modifications non enregistrées (voir [Tout enregistrer](#tout-enregistrer)).
* _Lancer Therion_ (T) : lance Therion sur le projet ouvert (voir [Lancer Therion](#lancer-therion)).
* _Réglages_ (Ctrl+,) : ouvre les réglages de Mapiah.
* _Raccourcis clavier_ (Ctrl+K) : montre les raccourcis de cette page ou, quand un fichier est ouvert, ceux de l'éditeur de dessin.
* _Aide_ (F1) : montre cette page ou, quand un fichier est ouvert, l'aide de l'éditeur de dessin.
* _À propos de Mapiah_ : montre la version de Mapiah et d'autres informations.

Dans une fenêtre étroite, tous ces boutons sont dans le menu _Plus d'actions_.

Sous macOS, ils sont aussi dans la barre de menus, en haut de l'écran, avec les commandes des projets, des fichiers, des onglets et des fenêtres. Les menus agissent sur la fenêtre que vous utilisez. Ils sont désactivés quand une fenêtre de dialogue ou les réglages sont ouverts.

Dans la barre de menus, _Édition_ agit là où vous travaillez : dans un texte, sur le texte, et sinon sur le dessin.

_Dessin_ ajoute des points, des lignes et d'autres choses au dessin, et _Élément_ modifie les éléments sélectionnés. Chaque commande y montre ses touches. La plupart des touches sans ⌘, ⌃ ni ⌥, comme A pour _Ajouter une aire_, fonctionnent seulement dans la zone de dessin.

### Chercher dans une page d'aide

Vous pouvez chercher un mot dans la page d'aide que vous lisez. Dans une longue page, c'est plus rapide que de la faire défiler.

1. Appuyez sur Ctrl+F, ou cliquez sur la loupe en haut de la page.
2. Entrez ce que vous cherchez. La page va au premier résultat.
3. Appuyez sur Entrée pour aller au résultat suivant.

Tous les résultats sont en surbrillance, et le résultat actuel a une autre couleur. Les nombres à côté du champ donnent son numéro et le nombre total de résultats.

F3<!-- macos: ⌘G --> et Maj+F3<!-- macos: ⇧⌘G -->, ou les boutons fléchés, vont au résultat suivant et au résultat précédent. _Respecter la casse_ distingue les majuscules des minuscules.

Échap ferme la barre de recherche. Appuyez de nouveau sur Échap pour fermer l'aide.

## Taille et position de la fenêtre

Mapiah rouvre sa fenêtre comme elle était quand vous l'avez fermée : agrandie au maximum, ou à la même taille et à la même position.

**Sous Linux avec Wayland**, Mapiah peut rétablir seulement la taille de la fenêtre. Le bureau choisit sa place, car les applications ne peuvent pas définir la position de leurs propres fenêtres.

Pour que la fenêtre s'ouvre toujours au même endroit, demandez au bureau de mémoriser sa position. Sous KDE Plasma :

1. Ouvrez _Configuration du système → Gestion des fenêtres → Règles de fenêtres_.
2. Ajoutez une règle pour la fenêtre de Mapiah.
3. Réglez _Position_ sur _Mémoriser_.

## Récupération après un arrêt brutal

Pendant que vous travaillez, Mapiah sauvegarde régulièrement chaque fichier qui a des modifications non enregistrées. Si Mapiah ne se ferme pas normalement, après un plantage ou une coupure de courant, il affiche au démarrage suivant la fenêtre _Récupérer le travail non enregistré_.

* _Récupérer_ rouvre tous les fichiers.
* _Abandonner_ supprime toutes les sauvegardes, après confirmation.

Le choix vaut pour tous les fichiers de la liste. Chacun est affiché avec son dossier (ou _Nouveau fichier_) et l'heure de sa sauvegarde. Un avertissement signale un fichier qui a changé sur le disque après la sauvegarde, ou qui n'existe plus.

Le réglage _Sauvegarde automatique (minutes)_ dit à quel intervalle les sauvegardes sont faites.

### Comment retrouver le travail

Le travail récupéré revient sous forme de **modifications non enregistrées**. Rien n'est écrit dans vos fichiers tant que vous n'enregistrez pas.

* **Les fichiers `.th2`** s'ouvrent en mode texte, pour que vous puissiez vérifier le texte. Quitter le mode texte l'applique au dessin. _Abandonner les modifications du texte_ revient au fichier du disque.
* **Les fichiers de configuration et les fichiers `.th`** s'ouvrent dans leurs onglets de texte, quand Mapiah a rouvert le projet.
* **Un fichier `.th2` supprimé du disque** revient comme un nouveau fichier. Quand vous l'enregistrez, Mapiah propose son ancien nom, et son ancien dossier s'il existe encore.

Si le fichier racine du projet n'existe plus, le projet ne peut pas être rouvert. Dans ce cas :

* Ses fichiers de configuration et ses fichiers `.th` sont enregistrés comme copies à côté des originaux, avec `.recovered-` et la date et l'heure de la sauvegarde dans leur nom, comme `cave.th.recovered-20261209-103000`. Un message en donne la liste. Aucun fichier existant n'est remplacé.
* Ses fichiers `.th2` s'ouvrent quand même, hors de tout projet.

Une copie garde l'encodage de son fichier. Si cet encodage n'a pas un caractère du texte, la copie est en UTF-8, et sa ligne `encoding` le dit.

Un fichier `.th2` est sauvegardé même quand il ne peut pas être enregistré à cause d'un caractère absent de son encodage. Son texte revient avec ce caractère. Pour enregistrer le fichier, remplacez d'abord ce caractère.

### Plusieurs projets

Un seul projet est récupéré à chaque démarrage : celui dont la sauvegarde est la plus récente. Mapiah propose les autres aux démarrages suivants.

Si vous démarrez Mapiah avec un autre projet sur la ligne de commande, il n'ouvre pas ce projet, pour ne pas perdre le travail récupéré. Un message vous le dit. Ouvrez-le plus tard depuis les projets récents.

### Où sont les sauvegardes

Les sauvegardes sont dans un dossier `Autosave` propre à Mapiah, jamais à côté de vos fichiers :

| Système | Dossier |
|---|---|
| Linux (paquet natif et AppImage) | `~/.local/state/org.mapiah.mapiah/Autosave` (`$XDG_STATE_HOME/org.mapiah.mapiah/Autosave` si `XDG_STATE_HOME` est défini) |
| Linux (Flatpak) | `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah/Autosave` |
| macOS | `~/Library/Application Support/org.mapiah.mapiah/Autosave` |
| Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave` |

Chaque Mapiah en cours d'exécution y a son propre dossier. Deux Mapiah ouverts ensemble ne mélangent donc jamais leurs sauvegardes.

Sous Linux, le Flatpak utilise un autre dossier que les versions native et AppImage. Après un arrêt brutal, seule la même version récupère le travail.

## Ouvrir des fichiers depuis le gestionnaire de fichiers

Double-cliquez sur un fichier `.th`, `.th2` ou `.thconfig` pour l'ouvrir dans Mapiah. Cela fonctionne dans le gestionnaire de fichiers (Linux), l'Explorateur (Windows) et le Finder (macOS).

* **Sous Linux, avec l'AppImage** : il vous faut un outil d'intégration des AppImage, comme Gear Lever ou AppImageLauncher.
* **Sous Windows** : si une autre application ouvre déjà ces fichiers, Windows demande une fois laquelle utiliser.

Si Mapiah est déjà ouvert, il ouvre le fichier, et sa fenêtre passe au premier plan :

* **Un fichier `.th2`** s'ouvre dans un onglet de dessin.
* **Un fichier `.th` ou de configuration du projet ouvert** s'ouvre dans un onglet de texte. Le fichier de configuration racine du projet lui-même ne change rien.
* **Un fichier `.th` ou de configuration, quand aucun projet n'est ouvert**, s'ouvre comme projet.
* **Un fichier `.th` ou de configuration d'un autre projet** affiche la fenêtre _Ouvrir un autre projet ?_ :
  * _Remplacer le projet ouvert_ le ferme et ouvre le nouveau. Mapiah demande d'abord quoi faire des modifications non enregistrées.
  * _Ouvrir dans une nouvelle fenêtre Mapiah_ démarre un second Mapiah avec le nouveau projet. Ce choix n'existe pas sous macOS.
  * Le bouton _Annuler_ (ou Échap) n'ouvre rien.

Si le fichier n'existe plus, un message le dit.

Démarrer Mapiah sans fichier, depuis le menu des applications ou le menu Démarrer, démarre un second Mapiah quand un autre est déjà ouvert. Les fichiers que vous ouvrez ensuite vont au premier.

Les versions de développement (`flutter run`) démarrent toujours séparément.

## Arguments de ligne de commande

Vous pouvez ouvrir directement des fichiers quand vous démarrez Mapiah depuis un terminal.

### Arguments de position

```bash
mapiah /chemin/vers/fichier.th2   # Ouvre un dessin
mapiah /chemin/vers/therion.cfg   # Ouvre le projet, sans lancer Therion
mapiah a.th2 b.th2 cave.thconfig  # Ouvre les deux dessins et le projet
```

Les fichiers s'ouvrent selon leur extension, comme dans [Ouvrir un projet ou un fichier](#ouvrir-un-projet-ou-un-fichier). Si vous donnez plusieurs projets, seul le premier s'ouvre.

Mapiah ignore ces fichiers quand vous utilisez aussi `--th2`.

### Arguments nommés

#### --th2 : ouvrir des dessins

Ouvre un fichier `.th2`. Répétez l'option pour ouvrir plusieurs fichiers : chacun s'ouvre dans son propre onglet.

```bash
mapiah --th2 fichier1.th2 --th2 fichier2.th2
```

#### --thconfig : ouvrir un projet et lancer Therion

Ouvre un projet et lance Therion dessus. Le nom du fichier ne finit pas forcément par `.thconfig`. Utilisez cette option une seule fois.

```bash
mapiah --thconfig /chemin/vers/therion.cfg
```

#### --therion_run_parameters : définir les options de Therion

Définit des options supplémentaires pour Therion, comme `-d` pour le mode débogage. Mapiah les garde pour les exécutions suivantes, dans le réglage _Paramètres d'exécution de Therion_.

```bash
mapiah --therion_run_parameters "-d -q"
mapiah --thconfig projet.cfg --therion_run_parameters "-d"
```

#### --new_instance : démarrer un autre Mapiah

Démarre un nouveau Mapiah, même si un autre est déjà ouvert. Sans cette option, les fichiers s'ouvrent dans celui qui est déjà ouvert.

```bash
mapiah --new_instance /chemin/vers/autre.thconfig
```

#### --ide_bridge : relier Mapiah à un IDE

Relie Mapiah à un IDE (un éditeur Therion) tant que les deux fonctionnent. Vous n'avez pas à écrire cette option : l'IDE l'ajoute quand il démarre Mapiah.

Tant qu'ils sont reliés, la barre d'état d'un dessin affiche _Relié à_ et le nom de l'IDE :

* Quand vous sélectionnez des éléments sur le canevas, l'IDE peut montrer leurs lignes.
* L'IDE peut ouvrir un fichier `.th2` dans Mapiah, et mettre la fenêtre de Mapiah au premier plan.
* L'IDE peut sélectionner des éléments dans Mapiah et les montrer.
* L'IDE peut entourer des éléments d'un halo de couleur, et les expliquer quand le pointeur est dessus. Il peut signaler, par exemple, les changements depuis le dernier commit, les stations qu'il n'a pas trouvées, des erreurs et des avertissements.
* Quand l'IDE modifie un fichier, Mapiah le recharge et garde le zoom et la position. Si le fichier a des modifications non enregistrées, Mapiah demande d'abord : _Garder mes modifications_ ou _Charger depuis le disque_.

Si la liaison échoue ou se ferme, Mapiah continue de fonctionner normalement. La barre d'état affiche _Liaison IDE : désactivée_.

**Pour les développeurs d'IDE**

```bash
MAPIAH_IDE_BRIDGE_TOKEN=<clé> mapiah --ide_bridge=127.0.0.1:41234 cave.th2
```

* Mapiah se connecte à l'IDE qui écoute sur ce port du même ordinateur. Il accepte seulement `127.0.0.1`, `::1` et `localhost`.
* La clé à usage unique va dans la variable d'environnement `MAPIAH_IDE_BRIDGE_TOKEN`.
* `--ide_bridge 127.0.0.1:<port>`, avec une espace, fonctionne aussi.
* Un Mapiah démarré ainsi fonctionne toujours séparément, comme avec `--new_instance`.

#### --help et --version

Écrivent dans le terminal la liste des options, ou la version de Mapiah. Mapiah ne s'ouvre pas. `-h` est identique à `--help`.

```bash
mapiah --help
mapiah --version
```

#### Erreurs

Mapiah ignore une option qu'il ne connaît pas, et les fichiers s'ouvrent quand même. Un message dans le terminal cite cette option, sauf si les fichiers s'ouvrent dans un Mapiah déjà ouvert.

Mapiah s'arrête sur une erreur quand une option n'a pas sa valeur, ou quand `--thconfig` est utilisé plus d'une fois.
