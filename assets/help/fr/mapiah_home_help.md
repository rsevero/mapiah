<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Page de départ de l'espace de travail. Elle présente l'arbre du projet, les onglets des fichiers et les actions principales.

La documentation complète à imprimer, avec les instructions d'installation, les pages d'aide et les raccourcis clavier, est dans `Mapiah-Guide_utilisateur-fr.pdf`, à la racine du [dépôt de Mapiah](https://github.com/rsevero/mapiah). Une copie est jointe à chaque version.

_Note : pour Mapiah, les touches Ctrl et Meta (Commande sous macOS) sont équivalentes. Ci-dessous, les raccourcis indiquent « Ctrl » pour faire court._

Sous macOS, Ctrl+clic sur une entrée de l'arbre du projet ou sur un onglet ouvre plutôt son menu du clic droit. Pour sélectionner plusieurs entrées, utilisez Commande+clic.

## Travailler avec un projet

**Ouvrir un projet/fichier** est le point de départ habituel d'un projet Therion. Choisissez le fichier de configuration principal, quel que soit son nom, même sans l'extension `.thconfig`. Mapiah charge ce fichier, puis suit ses lignes `source`, `input` et les autres références, de fichier en fichier, pour construire l'arbre du projet. Ouvrir un autre projet remplace l'arbre chargé ; les onglets de fichiers se comportent comme d'habitude.

**Ouvrir un projet/fichier** ouvre aussi un fichier Therion seul, selon son extension :
* un fichier `.th` s'ouvre comme un projet sans fichier de configuration : l'arbre du projet montre ses surveys, ses centrelines et les fichiers qu'il lit avec `input`. Il remplace le projet chargé, comme un fichier de configuration ;
* un fichier `.th2` s'ouvre dans un onglet de dessin, dans la partie _Fichiers ouverts hors du projet_, et le projet chargé reste ouvert. Un `.th2` du projet chargé ouvre son onglet, comme un clic dans l'arbre du projet.

Tout autre fichier est lu comme un fichier de configuration, quels que soient son nom et son extension. Therion a besoin d'un fichier de configuration. **Lancer Therion** est donc désactivé quand l'onglet actif est un `.th2` hors du projet chargé, ou un fichier d'un projet ouvert depuis un `.th`.

**Projets/fichiers récents** : Mapiah se souvient des projets que vous ouvrez, quelle que soit la façon de les ouvrir, et des fichiers `.th` et `.th2` que vous ouvrez seuls (avec **Ouvrir un projet/fichier**, depuis cette liste ou depuis la ligne de commande). Chacun apparaît une seule fois, du plus récent au plus ancien. Le réglage _Projets/fichiers récents_ donne leur nombre (5 par défaut). Un `.th2` ouvert par un clic dans l'arbre du projet n'est pas retenu : son projet l'est. Un projet dont le fichier principal est absent, ou qui ne peut pas être chargé, n'est pas retenu, ni un `.th2` absent. L'icône de chaque entrée indique sa nature : une horloge pour un projet, une feuille de texte pour un `.th` et un stylo pour un `.th2`. Quand aucun projet n'est ouvert, l'arbre du projet affiche cette liste sous ses boutons : cliquez sur une entrée pour l'ouvrir. Quand un projet est ouvert, le bouton _Ouvrir un projet/fichier récent_ (icône d'horloge), dans la première rangée de l'arbre du projet, affiche aussi la liste. Le projet ouvert y est marqué et ne peut pas être choisi ; un `.th2` ouvert peut l'être, pour afficher son onglet. Ouvrir un projet ou un `.th` récent demande d'abord quoi faire des fichiers non enregistrés du projet ouvert, comme **Ouvrir un projet/fichier**. Ouvrir un `.th2` ne le demande pas, car le projet ouvert reste ouvert. Un projet dont le fichier est devenu introuvable, par exemple sur un disque non connecté, reste dans la liste, mais désactivé, avec « Introuvable » sous son nom. _Vider la liste_, à la fin du menu du bouton, efface la liste.

**Nouveau projet**, dans l'arbre du projet quand aucun projet n'est ouvert, crée un petit projet Therion et l'ouvre. Choisissez le _Dossier du projet_ : _Parcourir..._ choisit un dossier existant. _Créer un dossier_ demande un nom, crée un dossier dans le dossier choisi (ou, si aucun n'est choisi, dans le dernier dossier utilisé), et le choisit. Aucun dossier n'est choisi à l'ouverture de la fenêtre. Mapiah ne crée jamais de lui-même le dossier du projet : le projet va dans le dossier choisi, et le nom du dossier est le nom du projet. Ce nom sert à nommer les fichiers et devient l'identifiant de leur survey. Il doit donc être un identifiant Therion valide : seulement des lettres sans accent, des chiffres, `_` et `-`, sans commencer par `-`, 64 caractères au maximum. La fenêtre montre le nom du projet et la liste des fichiers avant de les créer :

* `<nom>.thconfig` : `source <nom>.th` et `export map -output <nom>.pdf` ;
* `<nom>.th` : le survey vide `<nom>`.

Chaque fichier commence par `encoding UTF-8`. Aucun fichier `.th2` n'est créé. Pour commencer à dessiner, faites un clic droit sur le survey `<nom>` dans l'arbre du projet et choisissez _Inclure un nouveau fichier à l'intérieur_ › _Fichier .th2…_ (voir **Ajouter des fichiers au projet** ci-dessous). Le dossier peut déjà contenir d'autres fichiers et sous-dossiers : ils sont conservés. Vous ne pouvez pas l'utiliser seulement s'il contient déjà un élément du même nom que l'un de ces deux fichiers ; la fenêtre dit lequel. Mapiah ne remplace rien de ce qui existe. « Lancer Therion » fonctionne sur le projet dès qu'il a un dessin avec du contenu.

**Ajouter des fichiers au projet** : faites un clic droit sur une entrée de l'arbre du projet pour créer un fichier `.th` ou `.th2` et ajouter la ligne qui le fait lire par Therion. Le menu a jusqu'à trois sous-menus, avec chacun _Fichier .th…_ et _Fichier .th2…_ :
* _Inclure un nouveau fichier avant_ et _Inclure un nouveau fichier après_ placent la ligne juste avant ou juste après l'élément de l'entrée (un bloc survey, centreline, map ou scrap, ou la ligne `source` ou `input` d'un fichier inclus), au même niveau. Après un survey, le nouveau fichier est à côté de lui et n'en fait pas partie. Ces choix existent pour chaque entrée qui correspond à une ligne d'un fichier de configuration ou d'un `.th`.
* _Inclure un nouveau fichier à l'intérieur_ place la ligne dans l'élément de l'entrée : le nouveau fichier en fait partie. Ce choix existe pour le fichier de configuration, les fichiers `.th` et les surveys. La ligne va juste après la dernière ligne `source` ou `input` de l'élément, pour garder ensemble les fichiers inclus. S'il n'y en a pas, elle va au début : juste après la ligne `survey` dans un survey, et en haut d'un fichier de configuration ou d'un `.th`, après sa ligne `encoding`, que Therion exige en premier. Dans un `.th` qui contient un seul survey, la ligne va dans ce survey.

Dans un fichier de configuration, la ligne est `source <chemin>` ; dans un `.th`, `input <chemin>`. Le chemin part du dossier depuis lequel Therion lit le fichier. Un `.th2` ne va jamais dans un fichier de configuration : Therion le lit à travers un `.th`. Là où sa ligne irait dans un fichier de configuration, le sous-menu propose donc seulement _Fichier .th…_. Un bloc sans ligne de fin, comme un survey sans `endsurvey`, ne propose ni _après_ ni _à l'intérieur_.

La fenêtre _Nouveau fichier .th_ ou _Nouveau fichier .th2_ demande le nom du fichier, sans extension, et le _Dossier_, qui est d'abord celui du fichier qui inclut (_Parcourir..._ en choisit un autre). Le nom suit les règles de **Nouveau projet**, car il sert aussi d'identifiant. Un nouveau `.th` contient le survey `<nom>`. Un nouveau `.th2` contient un scrap vide, `<nom>-s1`, ou le premier nom libre parmi `<nom>-s2`, `<nom>-s3`… si le survey qui le reçoit a déjà ce scrap. Chacun commence par `encoding UTF-8`. La fenêtre montre le fichier et la ligne à ajouter, avec son fichier et son numéro de ligne. Mapiah ne remplace jamais un fichier existant.

Le nouveau fichier est écrit aussitôt et s'ouvre. La ligne est une modification non enregistrée du fichier qui inclut. Elle s'ajoute à son texte actuel, avec ses autres modifications non enregistrées, et apparaît dans son onglet s'il est ouvert. Enregistrez ce fichier pour que Therion lise le nouveau.

Un fichier `.th` ou `.th2` manquant est un fichier cité par une ligne `source` ou `input`, mais qui n'existe pas. Le menu du clic droit de son entrée contient _Créer le fichier_. Mapiah crée alors le fichier, avec le même contenu de départ et à son nom, ainsi que les dossiers nécessaires, sans changer aucun autre fichier.

**Fichiers non inclus dans le projet** : les fichiers `.th` et `.th2` du dossier du projet et de ses sous-dossiers que le projet ne lit pas apparaissent à la fin de l'arbre, sous _Non inclus dans le projet_, avec leur chemin depuis le dossier du projet, en gris et en italique. Therion les ignore tant qu'aucune ligne `source` ou `input` ne les lit. Mapiah ne cherche pas dans les dossiers dont le nom commence par `.` (comme `.git`), ni dans les liens vers des dossiers, ni hors du dossier du projet. Cliquez sur le titre pour replier ou déplier cette partie. La liste suit les changements du projet. Les fichiers créés par d'autres programmes apparaissent au changement suivant du projet, ou avec _Actualiser_ dans le menu du clic droit du titre. Dans un très grand dossier, Mapiah arrête de chercher après 10 000 éléments et affiche _Certains dossiers n'ont pas été parcourus_.

Cliquez sur un `.th2` de cette liste pour l'ouvrir et le dessiner ; un `.th` s'ouvre seulement quand il est inclus. Pour inclure un fichier, cliquez sur le bouton _+_ qui apparaît quand le pointeur est sur son entrée, ou sur _Inclure dans <fichier>_ dans le menu du clic droit. La ligne va dans le fichier `.th` du projet situé dans le même dossier (pour un `.th2`) ou dans le dossier parent le plus proche. S'il n'y en a pas, un `.th` va dans le fichier de configuration. Un `.th2`, qui ne va jamais dans un fichier de configuration, n'a alors pas d'emplacement par défaut : utilisez _Inclure dans…_. L'entrée du menu cite le fichier avant tout changement. _Inclure dans…_, dans le même menu, donne la liste de tous les autres endroits possibles : fichiers de configuration (pour les `.th` seulement), fichiers `.th` et surveys. Les entrées du projet ont aussi _Inclure un fichier existant avant_, _Inclure un fichier existant à l'intérieur_ et _Inclure un fichier existant après_, à côté des sous-menus _Inclure un nouveau fichier_, avec la liste de ces fichiers. Leur dernier choix, _En choisir plusieurs…_ (ou _Plus…_ quand la liste est raccourcie), ouvre la liste complète, avec un filtre et une case pour chaque fichier : cochez les fichiers à inclure, ou utilisez la case au-dessus de la liste pour cocher tous les fichiers affichés, puis cliquez sur _Inclure_. Inclure un fichier fonctionne comme en ajouter un nouveau, sans écrire le fichier : la ligne est une modification non enregistrée du fichier qui inclut. Si un `.th2` a un ID de scrap déjà utilisé à l'endroit choisi, Mapiah vous demande d'abord confirmation ; Therion signale une erreur tant que les scraps ne sont pas renommés.

**Inclure plusieurs fichiers à la fois** : sous _Non inclus dans le projet_, Ctrl+clic (Cmd+clic sous macOS) sur une entrée l'ajoute à la sélection ou l'en retire. Maj+clic sélectionne toutes les entrées depuis la dernière cliquée. Aucun des deux n'ouvre de fichier. Le bouton _+_ et le menu du clic droit d'une entrée sélectionnée agissent alors sur tous les fichiers sélectionnés. S'ils ont le même emplacement par défaut, _Inclure 2 fichiers dans <fichier>_ y place leurs lignes, l'une après l'autre. Sinon, _Inclure 2 fichiers, chacun à son emplacement par défaut_ place chacun au sien et cite ceux qui n'en ont pas. _Inclure dans…_ donne la liste des endroits possibles pour tous les fichiers sélectionnés. Les fichiers qui vont au même endroit sont inclus en une seule modification du fichier qui inclut. Le menu d'une entrée hors de la sélection agit seulement sur cette entrée.

_Retirer du projet_, dans le menu du clic droit d'un fichier `.th` ou `.th2` inclus ou d'un fichier manquant, met en commentaire la ligne `source` ou `input` qui le lit, avec `#` au début de chacune de ses lignes. Le fichier reste sur le disque et passe dans _Non inclus dans le projet_. Comme pour l'inclusion, c'est une modification non enregistrée du fichier qui inclut : enregistrez-le pour la garder, ou annulez-la avec Ctrl+Z dans l'onglet de ce fichier, ou avec _Mettre en commentaire ou rétablir_ (Ctrl+/) sur la ligne. Retirer un `.th` retire aussi les fichiers que lui seul lit : Mapiah vous demande d'abord confirmation et dit combien. Si l'un d'eux a des modifications non enregistrées, _Enregistrer et retirer_ les enregistre avant. Si une autre ligne lit encore le fichier, Mapiah dit où.

_Égaler des stations…_, dans le menu du clic droit d'un survey, d'une centreline, d'un fichier `.th` ou du fichier principal du projet, écrit une ligne `equate`. Cette ligne dit à Therion que deux stations ou plus, souvent de surveys différents, sont le même point. Entrez chaque station dans son champ (_Ajouter une station_ en ajoute). Les propositions donnent les stations du projet par leur nom complet, comme `2@first.main`, avec leur fichier et leur ligne : d'abord les stations dont le nom est celui que vous entrez, puis celles du survey cliqué (pour un `.th`, son premier survey). Une partie du nom suffit si une seule station correspond. Un champ vide donne déjà la liste des stations possibles, d'abord celles des surveys pas encore cités. _Échap_ ferme la liste, puis la fenêtre. Haut et Bas parcourent les propositions, et Entrée choisit celle en surbrillance, comme dans les champs de _Systèmes de coordonnées…_. Choisir une station, par un clic ou par Entrée, place le curseur dans le champ de station suivant ; depuis le dernier, sur _Égaler_ quand ce bouton est actif. Un nom qui ne correspond à aucune station du projet est écrit tel quel, avec un avertissement. Il est alors lu comme un nom complet depuis le premier niveau, et la ligne va donc au premier niveau d'un `.th`. Mapiah place la ligne juste avant le `endsurvey` du survey sur lequel vous avez fait le clic droit, s'il contient toutes les stations. Sinon, il choisit le survey le plus profond qui les contient toutes. Il nomme chaque station par rapport à ce survey (`equate 2@first 1@second` dans `main`). Des stations de surveys de premier niveau différents reçoivent leurs noms complets, au premier niveau du `.th` qui les lit tous. _Emplacement_ permet de choisir un autre survey qui les contient, ou le premier niveau d'un autre `.th`. La fenêtre montre la ligne et sa place avant d'écrire quoi que ce soit. Comme pour l'inclusion, la ligne est une modification non enregistrée de son fichier : enregistrez-le pour la garder.

_Systèmes de coordonnées…_, dans le menu du clic droit du fichier principal du projet, montre et définit les systèmes de coordonnées (`cs`) du projet. Le _Système de coordonnées de sortie_, affiché quand le fichier principal est un fichier de configuration, est le `cs` dans lequel Therion écrit ses cartes. S'il est vide, Therion utilise le premier système d'entrée qu'il trouve. En dessous, chaque centreline qui a des lignes `fix` a une entrée, avec ses stations fixées, la place de son premier `fix` et le `cs` de leurs coordonnées ; vide signifie _local_, sans système de coordonnées. _Choisir pour tous_ remplit toutes les entrées à la fois. Les champs proposent les systèmes que Therion connaît (`UTM33S`, `EPSG:32733`, `lat-long`, `OSGB:SK`…). Mapiah refuse un système que Therion ne connaît pas et, pour la sortie, un système dans lequel Therion ne peut pas écrire (`lat-long`, `long-lat`, `ETRS`, `JTSK`, `JTSK03`). Les `cs` des layouts, des surfaces et des importations sont affichés en lecture seule. La fenêtre vous avertit quand certaines données de position ont un `cs` et d'autres non, ce que Therion refuse, et quand le fichier de configuration a plusieurs lignes `cs` au premier niveau. Mapiah modifie sur place la ligne `cs` déjà en vigueur, ajoute un `cs` avant le premier `fix` d'une centreline qui n'en a pas, le supprime pour _local_, et met en commentaire la ligne `cs` de sortie quand vous la videz. Comme pour l'inclusion, ce sont des modifications non enregistrées : enregistrez les fichiers pour les garder.

_Fixer une station…_, dans le menu du clic droit d'un survey, d'une centreline, d'un fichier `.th` ou du fichier principal du projet, écrit la ligne `fix` d'une station, qui donne sa position à Therion, avec une ligne `cs` juste avant. Entrez la station, avec les mêmes propositions que _Égaler des stations…_. Ce doit être une station du projet, car son `fix` va dans la centreline qui la cite. Choisir la station dans les propositions, par un clic ou par Entrée, place le curseur dans _X (est)_. Entrez ensuite _X (est)_, _Y (nord)_ et _Z (altitude)_, dans les unités de longueur de la centreline : en mètres, sauf si sa commande `units` en indique d'autres. Choisissez enfin le _Système de coordonnées_, avec les mêmes propositions que les champs de _Systèmes de coordonnées…_. Le champ contient d'abord le `cs` déjà en vigueur à cet endroit, sinon celui que partagent toutes les lignes `fix` du projet, sinon `local`. Il ne peut pas rester vide. Mapiah écrit `cs` et `fix` juste après le dernier `fix` de la centreline, ou avant sa première ligne de données. Il écrit toujours le `cs`, même s'il répète celui en vigueur : chaque `fix` écrit par Mapiah a donc son `cs` sur la ligne précédente. Pour une station déjà fixée, la fenêtre dit où est sa ligne `fix` et remplit les champs avec ses valeurs. _Mettre à jour_ modifie cette ligne sur place, garde ses écarts types et son commentaire, et modifie la ligne `cs` qui la précède ; un `fix` qui suit garde son propre système. La fenêtre vous avertit quand d'autres lignes `fix` n'ont pas de `cs`, ou quand un système local est mélangé à des systèmes géographiques. Elle montre les lignes et leur place avant d'écrire quoi que ce soit. Comme pour l'inclusion, les lignes sont une modification non enregistrée de leur fichier : enregistrez-le pour les garder.

_Raccorder…_ écrit une ligne `join`. Cette ligne dit à Therion que deux scraps, ou deux lignes ou points ou plus, souvent de scraps différents, se raccordent. Cette action est dans le menu du clic droit d'un survey, d'un fichier `.th` ou du fichier principal du projet, et dans celui des scraps, des points et des lignes de l'arbre. Sur le canevas, le bouton _Raccorder…_ ouvre la même fenêtre. Depuis des scraps, des points ou des lignes, la fenêtre les contient déjà. Ceux qui n'ont pas d'ID en reçoivent un quand vous cliquez sur _Raccorder_. « Annuler » dans leur fichier `.th2` retire ces ID, mais pas la ligne `join`. Ne confondez pas cette action avec _Joindre les lignes aux extrémités communes_ (Ctrl+J), qui réunit des lignes d'un scrap en une seule.

Mapiah lit d'abord les fichiers `.th2` du projet, et cite ceux qu'il ne peut pas lire. Entrez chaque élément dans son champ (_Ajouter un élément_ en ajoute), avec le même genre de propositions que _Égaler des stations…_. Un champ vide donne déjà la liste de ce qui peut se raccorder aux éléments indiqués, d'abord ceux des autres scraps. _Échap_ ferme la liste. Pour une ligne, _Point de ligne_ choisit ce qui est raccordé : son extrémité la plus proche (_Extrémité proche_), que Therion trouve seul, son premier ou son dernier point, dans l'ordre du fichier, ou l'un de ses repères. _Lisser le raccord entre les lignes_ raccorde les lignes sans angle. _Nombre de raccords_, pour les scraps seulement, dit en combien d'endroits les deux scraps se raccordent.

Un scrap se raccorde seulement à un autre scrap, et tous les éléments doivent avoir la même projection. Si un raccord ne peut pas être écrit, la fenêtre dit pourquoi. Un élément introuvable dans les dessins est écrit tel quel, avec un avertissement. La fenêtre signale aussi les points de ligne que Therion 6.3.4 et les versions antérieures lisent mal, dans les lignes inversées et les scraps retournés. Elle dit aussi quand Therion raccorde déjà les lignes de lui-même. La ligne va là où irait une ligne `equate`, et _Emplacement_ fonctionne de la même façon. La ligne est une modification non enregistrée de son fichier : enregistrez-le pour la garder.

_Raccords…_, dans le menu du clic droit du fichier principal du projet et des surveys, donne la liste des lignes `join` du projet, ou seulement de celles écrites dans ce survey. Chacune est affichée avec son survey, son fichier et son numéro de ligne. Cliquez sur l'une d'elles pour ouvrir son fichier à cet endroit.

_Modifier_ ouvre la même fenêtre que _Raccorder…_, avec les éléments et les options de la ligne. _Appliquer_ change la ligne à sa place, et garde son commentaire et ses autres options. Un élément que Mapiah ne trouve pas reste tel qu'il est écrit. Si un élément est hors du survey où se trouve la ligne, elle ne peut pas le nommer. Elle va alors là où _Raccorder…_ l'écrirait, dans un autre fichier si besoin, et la fenêtre le dit avant.

_Supprimer_ retire la ligne du fichier. Les deux actions sont des modifications non enregistrées du fichier, que « Annuler » annule dans son onglet : enregistrez-le pour les garder. Les lignes `join` des fichiers `.th2` sont à la fin de la liste. Vous ne pouvez ni les modifier ni les supprimer ici : cliquez sur l'une d'elles pour la changer dans le texte du fichier. L'arbre les montre aussi, sous leur fichier ou leur scrap.

_Renommer une station…_ renomme une station dans tout le projet : ses lignes de données, ses lignes `fix`, `equate`, `station`, `extend` et `mark`, et, dans les dessins, les points station (`-name`, `-from`) et les `-stations` des scraps. Cette action est dans le menu du clic droit d'un survey, d'une centreline, d'un fichier `.th` ou `.th2` ou du fichier principal du projet. Elle est aussi dans le menu du clic droit d'un point station de l'arbre des éléments et, sur le canevas, dans la fenêtre des options d'un seul point station sélectionné (clic droit, ou O) : la fenêtre contient alors déjà la station du point. Entrez la station, avec les mêmes propositions que _Égaler des stations…_ (en choisir une, par un clic ou par Entrée, place le curseur dans le nouveau nom), et son nouveau nom, sans le survey : la station reste dans son survey, et chaque référence garde sa forme (`2@cave` devient `20@cave`). Mapiah refuse un nom que Therion n'accepte pas et dit pourquoi. Il refuse aussi un nom sans le préfixe ou le suffixe qu'une centreline ou un scrap ajoute avec `station-names`. Si le nouveau nom appartient déjà à une autre station, les deux n'en font plus qu'une : la fenêtre le dit, et _Renommer_ demande de cocher _Renommer quand même_. La fenêtre donne la liste de tous les changements avant d'écrire quoi que ce soit. Entrée, dans le champ du nouveau nom, renomme. Les fichiers `.th` reçoivent des modifications non enregistrées, dans leur onglet s'il est ouvert. Chaque `.th2` reçoit une seule modification, que son propre « Annuler » annule ; les dessins non ouverts sont chargés, et leurs modifications restent aussi à enregistrer. Un `.th2` en mode texte quitte ce mode, est renommé, puis y revient. Si son texte contient des problèmes, rien n'est renommé tant qu'ils ne sont pas corrigés. Renommer avec l'ancien nom annule le tout en une fois.

_Renommer un survey…_ renomme un survey dans tout le projet : sa ligne `survey`, sa ligne `endsurvey` si elle répète le nom, et chaque référence dont le chemin du survey passe par lui. Ces références sont : les stations nommées avec `@` (`1@main`) dans les centrelines, les lignes `equate` et l'option `-entrance` des surveys ; les suffixes `station-names` comme `@main` ; les éléments des `map` et leurs options `-survey` et `-preview` ; les lignes `join` ; les lignes `select` et `unselect` des fichiers `thconfig` ; et, dans les dessins, l'option `-scrap` des points `section`, les options `-name` et `-from` des points, et les options `-stations` et `-station-names` des scraps. Cette action est dans le menu du clic droit d'un survey, d'un fichier `.th` ou du fichier principal du projet : depuis un survey, la fenêtre contient déjà ce survey. Entrez le survey par son nom complet (`main.cave`) ou, si aucun autre survey ne le porte, par son nom seul. Mapiah propose les surveys du projet, et tous si le champ est vide (en choisir un, par un clic ou par Entrée, place le curseur dans le nouveau nom). Entrez ensuite son nouveau nom. Seul le nom du survey lui-même change : le survey reste à sa place, et chaque référence garde sa forme (`1@main.cave` devient `1@gallery.cave`). Une référence écrite dans le survey lui-même ne le nomme pas, car Therion lit les chemins depuis l'endroit où ils sont écrits : elle ne change pas. Mapiah refuse un nom que Therion n'accepte pas et dit pourquoi. Il refuse aussi le nom d'un autre survey au même endroit. La fenêtre donne la liste de tous les changements avant d'écrire quoi que ce soit. Entrée, dans le champ du nouveau nom, renomme. Les fichiers `.th` et `thconfig` reçoivent des modifications non enregistrées, dans leur onglet s'il est ouvert. Chaque `.th2` reçoit une seule modification, que son propre « Annuler » annule ; les dessins non ouverts ou en mode texte sont traités comme avec _Renommer une station…_. Renommer avec l'ancien nom annule le tout en une fois. Les noms de fichiers ne changent pas : un survey `main` dans `main.th` garde le nom de son fichier.

**Actualiser le projet** : le bouton _Actualiser le projet_ (flèche circulaire), dans la première rangée de l'arbre du projet quand un projet est ouvert, relit le projet depuis le disque, par exemple après un changement fait par un autre programme ou par Therion. Les onglets des fichiers du projet se ferment, comme quand vous rouvrez le projet ; les fichiers hors du projet gardent leurs onglets.

Avant d'ouvrir un autre projet, d'actualiser le projet chargé (_Actualiser le projet_) ou de le fermer (_Fermer le projet_), Mapiah vous interroge sur chaque fichier du projet qui a des modifications non enregistrées, l'un après l'autre, dans l'ordre de l'arbre. L'onglet du fichier s'affiche pendant la question ; un fichier modifié depuis l'arbre, sans onglet, en reçoit un. _Enregistrer_ enregistre le fichier et continue. _Ne pas enregistrer_ abandonne ses modifications et continue. _Tout enregistrer_ l'enregistre, ainsi que tous les fichiers restants, sans autre question. _Annuler_ arrête tout : le projet et ses onglets restent tels quels et, si vous ouvriez un autre projet, la fenêtre de choix de fichier ne s'ouvre pas. Si un enregistrement échoue, Mapiah s'arrête comme avec _Annuler_. Les fichiers hors du projet ne sont pas concernés, car leurs onglets restent ouverts.

Tant qu'un fichier a des modifications non enregistrées, avec ou sans onglet, la barre d'outils affiche _Tout enregistrer_ (Ctrl+Alt+S, aussi dans le menu _Plus d'actions_), même si aucun onglet n'est ouvert. Ce bouton enregistre tous ces fichiers sans poser de question, y compris les fichiers `.th` et de configuration que _Égaler des stations…_, _Systèmes de coordonnées…_, _Inclure un nouveau fichier_ et _Retirer du projet_ modifient sans les ouvrir. Seul un nouveau fichier s'affiche d'abord, pour « Enregistrer sous ». Si un enregistrement échoue, Mapiah dit quel fichier est en cause et s'arrête.

Quitter Mapiah, en fermant sa fenêtre ou, sous macOS, avec Cmd+Q ou _Quitter_ dans le Dock, pose les mêmes questions pour chaque fichier qui a des modifications non enregistrées, dans le projet et hors du projet : d'abord les fichiers du projet, dans l'ordre de l'arbre, puis les autres, dans l'ordre des onglets. _Annuler_ garde Mapiah ouvert.

Le panneau latéral contient des fichiers et des éléments logiques. Les fichiers sont les `thconfig`, les `.th` et les `.th2`. Les éléments logiques sont les scraps, les surveys, les maps et les centrelines trouvés dans ces fichiers. Le champ _Filtrer l'arbre_ garde seulement les entrées dont le nom contient le texte entré. Il ne cherche pas dans les fichiers : utilisez pour cela _Chercher dans les fichiers_. Le champ s'affiche seulement quand un projet ou un `.th2` est ouvert. Les chevrons déplient et replient les branches. La largeur du panneau est conservée dans les réglages ; le panneau est toujours déplié au démarrage. Une marque signale un fichier texte qui a des modifications non enregistrées. Des indicateurs signalent les erreurs trouvées par Mapiah ou par Therion. Passer le pointeur sur le point d'erreur d'un fichier montre les premières, avec leurs lignes. Cliquer dessus ouvre le fichier à la première erreur, ou à la première de Therion s'il en a signalé. Les fichiers manquants et les références circulaires sont des erreurs du projet.

L'erreur d'un fichier manquant se trouve sur le fichier dont la ligne `source` ou `input` le cite. Cliquer sur un fichier manquant affiche, dans la zone de dessin, la ligne et le fichier qui le citent. Comme dans Therion, un chemin `input` absolu désigne le fichier tel qu'il est écrit seulement dans les fichiers dont le nom ne contient aucun dossier, depuis le fichier de configuration, comme celui cité par `source cave.th`. Ailleurs, Therion le cherche à partir du dossier du fichier qui inclut, et l'arbre du projet fait de même. Si un fichier cité par une ligne `source`, ou par une ligne `input` d'un `.th`, n'est pas à l'endroit indiqué, Mapiah le cherche comme Therion : dans `~/.therion` (sous Windows, le dossier `.therion` de votre dossier personnel), puis dans les dossiers système de Therion, puis dans le dossier de chaque fichier de configuration qui a une ligne `source` et qui est inclus par un `input` dont le chemin contient un dossier. Mapiah ne suit pas `source-path` de `therion.ini`. Une ligne `source` désigne son fichier à partir du dossier du fichier de configuration avec lequel Therion est lancé.

Mapiah affiche aussi un avertissement sur ces lignes, car Therion s'y arrête sur une erreur :
* une ligne `source`, `input` ou `import` qui n'a pas exactement le seul nom de fichier attendu, comme `input a b` ou `input` seul ; le fichier visé n'est alors pas dans l'arbre ;
* une ligne `survey`, `map` ou `scrap` sans identifiant, ou une ligne `equate` ou `join` avec moins de deux stations ou éléments ;
* une ligne `survey`, `map` ou `scrap` dont un mot après l'identifiant n'est pas une option, ou une ligne `surface` ou `centreline` avec un tel mot : Therion le lit comme une option inconnue ;
* une ligne `endsurvey` avec plus qu'un identifiant, que Mapiah ne lit pas comme la fin du survey ;
* une ligne dont la commande n'est pas en minuscules, comme `INPUT cave.th` : Therion reconnaît les commandes seulement en minuscules.

Cliquez sur un fichier `.th2` pour ouvrir son onglet de canevas. Cliquez sur un `thconfig` ou un `.th` pour ouvrir son onglet de texte. Cliquer sur un scrap, un survey, une map ou une centreline sélectionne sa source et va à sa place, si sa ligne est connue.

Déplier un fichier `.th2` charge sa liste de scraps et d'éléments sans ouvrir d'onglet ; seuls les fichiers dépliés sont chargés. Ouvrir un `.th2`, par un clic sur son entrée, en passant à son onglet ou par le menu Fichier, déplie aussi son entrée, pour montrer ses scraps ; les scraps déjà dépliés le restent. La liste suit l'ordre de dessin du fichier. Voir **Ordre de dessin et arbre des éléments** et **Fichiers endommagés** dans l'aide de l'édition TH2.

**Lancer Therion** exécute la configuration principale du projet chargé. Quand aucun projet n'est ouvert, ce bouton de l'arbre du projet ouvre un projet et l'exécute. Si vous choisissez un `.th` ou un `.th2`, il s'ouvre comme avec **Ouvrir un projet/fichier**, sans lancer Therion, et un message dit pourquoi. Quand un projet est chargé, l'action le relance, sauf s'il n'a pas de fichier de configuration ou si l'onglet actif est un `.th2` hors du projet. Les messages de Therion remplacent ceux de l'exécution précédente ; une simple modification ne les efface pas.

## Fichiers `.th2` seuls

Vous pouvez ouvrir un dessin seul en cliquant sur un `.th2` dans un projet chargé, ou au démarrage, avec son chemin ou l'option `--th2`. `Ctrl/Cmd+O` ouvre un projet dans l'espace de travail.

```bash
mapiah fichier.th2
mapiah --th2 fichier.th2
```

## Barre du haut

* **Ouvrir un projet/fichier** : ouvre la configuration d'un projet, ou un fichier `.th` ou `.th2`, dans l'espace de travail. `Ctrl/Cmd+O` et `Ctrl/Cmd+Maj+O` font de même.
* **Lancer Therion** : exécute le projet chargé, ou ouvre un projet et l'exécute si aucun n'est chargé. Désactivé quand l'onglet actif est un `.th2` hors du projet chargé, ou un fichier d'un projet sans fichier de configuration.
* **Réglages** : ouvre les réglages de l'application.
* **Raccourcis clavier** : montre les raccourcis disponibles.
* **Aide** : montre cette fenêtre.
* **À propos de Mapiah** : montre les informations sur l'application.

## Taille et position de la fenêtre

Mapiah rouvre sa fenêtre comme vous l'avez laissée : en plein écran, ou à la même taille et à la même position.

Sous Linux avec Wayland, une application ne peut ni lire ni choisir la position de sa fenêtre : seul le bureau place les fenêtres. Mapiah rétablit alors la taille, et le bureau choisit la position. Pour retrouver la même position, demandez au bureau de la mémoriser. Sous KDE Plasma : _Configuration du système → Gestion des fenêtres → Règles de fenêtres_, ajoutez une règle pour la fenêtre de Mapiah et réglez _Position_ sur _Mémoriser_.

## Récupération après un arrêt brutal

Pendant que vous travaillez, Mapiah sauvegarde régulièrement chaque fichier qui a des modifications non enregistrées dans un dossier qui lui est propre (voir **Sauvegarde automatique (minutes)** dans l'aide des réglages). Si Mapiah ne se ferme pas normalement, après un plantage ou une coupure de courant, il affiche au démarrage suivant la fenêtre **Récupérer le travail non enregistré**, avant d'ouvrir quoi que ce soit.

* La fenêtre donne la liste des fichiers sauvegardés du projet concerné et des fichiers hors projet, avec le dossier de chacun (ou _Nouveau fichier_), la date de la sauvegarde, et un avertissement si le fichier a changé sur le disque après la sauvegarde ou n'existe plus.
* Une seule décision vaut pour tous : **Récupérer** les rouvre tous ; **Abandonner** supprime toutes leurs sauvegardes, après confirmation.
* Le travail récupéré revient sous forme de **modifications non enregistrées** : rien n'est écrit dans vos fichiers tant que vous n'enregistrez pas. Les `.th2` s'ouvrent en mode texte avec le texte récupéré, pour que vous puissiez le vérifier. Quitter le mode texte l'applique au dessin, et **Abandonner les modifications du texte** revient au fichier du disque. Les fichiers d'un projet reviennent quand Mapiah a rouvert ce projet, ses `thconfig` et ses `.th` dans leurs onglets de texte. Un `.th2` dont l'original a été supprimé revient comme un nouveau fichier ; à l'enregistrement, Mapiah propose le nom de l'original, dans son dossier si ce dossier existe encore.
* Si le fichier principal du projet n'existe plus, ses `thconfig` et ses `.th` sont enregistrés à côté des originaux, sous le même nom suivi de `.recovered-` et de la date et l'heure de la sauvegarde (par exemple `cave.th.recovered-20261209-103000`), sans jamais remplacer un fichier existant ; un message en donne la liste. Ses `.th2` s'ouvrent comme des fichiers seuls.
* Un seul projet est récupéré à chaque démarrage : s'il existe des sauvegardes de plusieurs projets, Mapiah propose le plus récent, puis les autres aux démarrages suivants.
* Si la ligne de commande cite un autre projet, Mapiah ne l'ouvre pas, pour ne pas perdre le travail récupéré ; un message le dit. Ouvrez-le ensuite depuis la liste des projets récents.

Les sauvegardes sont dans un dossier `Autosave` propre à Mapiah, jamais à côté de vos fichiers :

| Système | Dossier |
|---|---|
| Linux (paquet natif et AppImage) | `~/.local/state/org.mapiah.mapiah/Autosave` (`$XDG_STATE_HOME/org.mapiah.mapiah/Autosave` si `XDG_STATE_HOME` est défini) |
| Linux (Flatpak) | `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah/Autosave` |
| macOS | `~/Library/Containers/org.mapiah.mapiah/Data/Library/Application Support/org.mapiah.mapiah/Autosave` |
| Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave` |

Chaque Mapiah en cours d'exécution garde ses sauvegardes dans son propre sous-dossier. Deux fenêtres Mapiah ouvertes ensemble ne prennent donc jamais les sauvegardes l'une de l'autre pour celles d'un arrêt brutal. Sous Linux, le Flatpak et les versions native ou AppImage utilisent des dossiers différents : seule la même version récupère le travail après un arrêt brutal.

## Arguments de ligne de commande

Des arguments de ligne de commande permettent d'ouvrir des fichiers au démarrage de Mapiah.

### Arguments de position

```bash
mapiah /chemin/vers/fichier.th2   # Ouvre un canevas TH2 seul
mapiah /chemin/vers/therion.cfg   # Ouvre le projet, sans lancer Therion
mapiah a.th2 b.th2 cave.thconfig  # Ouvre les deux dessins et le projet
```

Mapiah reconnaît les fichiers TH2 à leur extension `.th2` et ouvre chacun dans un onglet de canevas. Un `.th` s'ouvre comme un projet sans fichier de configuration. Tout autre fichier s'ouvre comme la configuration d'un projet et devient la racine de l'arbre. Un seul projet peut être ouvert : si vous en donnez plusieurs, le premier s'ouvre.

### Arguments nommés

#### --th2 : ouvrir des fichiers TH2 seuls

Vous pouvez répéter cette option ; chaque fichier s'ouvre dans son onglet de canevas.

```bash
mapiah --th2 fichier1.th2 --th2 fichier2.th2
mapiah --th2 /chemin/vers/topo.th2
```

#### --thconfig : charger et exécuter un projet

Utilisez au plus un `--thconfig` par commande. Mapiah charge l'arbre du projet pour la configuration choisie, dont le nom ne finit pas forcément par `.thconfig`.

```bash
mapiah --thconfig projet.cfg
mapiah --thconfig /chemin/vers/therion.cfg
```

#### --therion_run_parameters : définir les options de Therion

Définit des options supplémentaires données à Therion à la compilation (par exemple `-d` pour le mode débogage). La valeur est conservée dans le réglage `Main_TherionRunParameters`.

```bash
mapiah --therion_run_parameters "-d -q"
mapiah --thconfig projet.cfg --therion_run_parameters "-d"
```

#### --ide_bridge : relier Mapiah à un IDE

Un IDE (ici, un éditeur Therion) qui démarre Mapiah peut se relier à lui tant que les deux fonctionnent. `--ide_bridge=127.0.0.1:<port>` (ou `--ide_bridge 127.0.0.1:<port>`) connecte Mapiah à l'IDE qui écoute sur ce port du même ordinateur, avec la clé à usage unique que l'IDE place dans la variable d'environnement `MAPIAH_IDE_BRIDGE_TOKEN`. Mapiah accepte seulement `127.0.0.1`, `::1` et `localhost`. Un Mapiah démarré ainsi fonctionne toujours seul, comme avec `--new_instance`, même si un autre Mapiah est déjà ouvert. Vous n'avez pas à écrire cette option : l'IDE l'ajoute.

Tant que la liaison est active, la barre d'état d'un dessin `.th2` affiche _Relié à_ et le nom de l'IDE, et :

* quand vous sélectionnez des éléments du dessin, l'IDE sait sur quelles lignes du fichier ils sont, et peut les montrer ;
* l'IDE peut ouvrir un fichier `.th2` dans Mapiah et mettre la fenêtre de Mapiah au premier plan ;
* l'IDE peut sélectionner les éléments des lignes qu'il indique et les montrer sur le dessin ;
* l'IDE peut entourer des éléments d'un halo de couleur, avec une infobulle au passage de la souris : par exemple les changements depuis la dernière version enregistrée, les stations introuvables, ou ses erreurs et avertissements ;
* quand l'IDE change un fichier sur le disque, Mapiah le recharge en gardant le zoom et la position. Si le fichier a des modifications non enregistrées, Mapiah demande d'abord : _Garder mes modifications_ ou _Charger depuis le disque_.

Si Mapiah ne peut pas se connecter, ou si la liaison se ferme, il continue de fonctionner normalement, et la barre d'état affiche _Liaison IDE : désactivée_. Sans `--ide_bridge`, rien ne change.

```bash
MAPIAH_IDE_BRIDGE_TOKEN=<clé> mapiah --ide_bridge=127.0.0.1:41234 cave.th2
```

Si la valeur d'une option obligatoire manque, ou si vous donnez plus d'un `--thconfig`, Mapiah s'arrête sur une erreur.

#### --new_instance : démarrer un Mapiah séparé

Démarre un nouveau Mapiah même si un autre est déjà ouvert, au lieu de lui envoyer les fichiers (voir **Ouvrir des fichiers depuis le gestionnaire de fichiers** ci-dessous).

```bash
mapiah --new_instance /chemin/vers/autre.thconfig
```

## Ouvrir des fichiers depuis le gestionnaire de fichiers

Mapiah ouvre les fichiers `.th`, `.th2` et `.thconfig` sur lesquels vous double-cliquez dans le gestionnaire de fichiers (Linux), l'Explorateur (Windows) ou le Finder (macOS), et se propose comme leur application par défaut. Sous Linux, l'AppImage a besoin pour cela d'un outil d'intégration, comme Gear Lever ou AppImageLauncher. Sous Windows, si une autre application ouvre déjà ces fichiers, Windows demande une fois laquelle utiliser.

Si Mapiah est déjà ouvert, les fichiers lui sont envoyés au lieu de démarrer un autre Mapiah, et sa fenêtre passe au premier plan :

* un `.th2` s'ouvre dans un onglet de canevas, ou son onglet passe au premier plan ;
* un `.th` ou un fichier de configuration du projet ouvert s'ouvre dans un onglet de texte, comme quand vous cliquez dessus dans l'arbre du projet ; le fichier de configuration principal du projet ouvert ne change rien ;
* si aucun projet n'est ouvert, un `.th` ou un fichier de configuration s'ouvre comme projet ;
* pour un `.th` ou un fichier de configuration d'un autre projet, Mapiah demande quoi faire, dans la fenêtre _Ouvrir un autre projet ?_ :
  * _Remplacer le projet ouvert_ le ferme, après une question sur ses fichiers non enregistrés, et ouvre le nouveau ;
  * _Ouvrir dans une nouvelle fenêtre Mapiah_ démarre un second Mapiah avec le nouveau projet (pas sous macOS) ;
  * _Annuler_ (ou Échap) n'ouvre rien.

Un fichier qui n'existe plus ne s'ouvre pas ; un message le cite. Démarrer Mapiah sans fichier, depuis le menu des applications ou le menu Démarrer, démarre toujours un second Mapiah si un autre est ouvert. Les fichiers ouverts ensuite vont au premier Mapiah. Les versions de développement (`flutter run`) démarrent toujours séparément.
