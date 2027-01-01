<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Dans cette page, vous changez la façon dont Mapiah fonctionne. Les réglages sont dans des groupes, comme _Général_ et _Édition TH2_.

<!-- keys-note -->

_Note : sous macOS, utilisez Commande (⌘) partout où « Ctrl » est écrit ci-dessous. Quelques raccourcis y ont d'autres touches : l'aide affichée dans Mapiah les montre._

<!-- /keys-note -->

## Sommaire
- [Sommaire](#sommaire)
- [Utiliser les réglages](#utiliser-les-réglages)
  - [Réinitialiser un seul réglage](#réinitialiser-un-seul-réglage)
  - [Boutons](#boutons)
  - [Champs avec des boutons haut et bas](#champs-avec-des-boutons-haut-et-bas)
  - [Nombres à virgule](#nombres-à-virgule)
  - [Où sont les réglages](#où-sont-les-réglages)
- [Section Général](#section-général)
  - [Sauvegarde automatique (minutes)](#sauvegarde-automatique-minutes)
  - [Langue](#langue)
  - [Projets/fichiers récents](#projetsfichiers-récents)
  - [Partager des données d'utilisation anonymes](#partager-des-données-dutilisation-anonymes)
- [Section Arbre du projet](#section-arbre-du-projet)
  - [Largeur du panneau de l'arbre du projet](#largeur-du-panneau-de-larbre-du-projet)
- [Section Éditeur de texte](#section-éditeur-de-texte)
  - [Complétion automatique](#complétion-automatique)
  - [La complétion ajoute la fin des blocs](#la-complétion-ajoute-la-fin-des-blocs)
  - [Police](#police)
  - [Taille de la police](#taille-de-la-police)
- [Section Édition TH2](#section-édition-th2)
  - [Opacité des motifs d'aire (%)](#opacité-des-motifs-daire-)
  - [Unité des symboles d'aire](#unité-des-symboles-daire)
  - [Permettre de transformer les éléments](#permettre-de-transformer-les-éléments)
  - [Activer l'aimantation](#activer-laimantation)
  - [Signaler par une bordure les éléments qui ont un ID](#signaler-par-une-bordure-les-éléments-qui-ont-un-id)
  - [Signaler par une bordure les lignes de talus sans l-size](#signaler-par-une-bordure-les-lignes-de-talus-sans-l-size)
  - [Signaler par une bordure les éléments non visibles](#signaler-par-une-bordure-les-éléments-non-visibles)
  - [Déplier dans l'arbre du projet les scraps des éléments sélectionnés](#déplier-dans-larbre-du-projet-les-scraps-des-éléments-sélectionnés)
  - [Garder les lignes inutiles](#garder-les-lignes-inutiles)
  - [Unité des symboles de ligne](#unité-des-symboles-de-ligne)
  - [Épaisseur des lignes](#épaisseur-des-lignes)
  - [Grossissement de la loupe](#grossissement-de-la-loupe)
  - [Bouton de la souris qui déplace la vue](#bouton-de-la-souris-qui-déplace-la-vue)
  - [Méthode de création des lignes](#méthode-de-création-des-lignes)
  - [Pas de déplacement au clavier](#pas-de-déplacement-au-clavier)
  - [Ouvrir en mode texte les fichiers avec des avertissements](#ouvrir-en-mode-texte-les-fichiers-avec-des-avertissements)
  - [Rayon des points](#rayon-des-points)
  - [Unité des symboles de point](#unité-des-symboles-de-point)
  - [Tolérance de sélection](#tolérance-de-sélection)
  - [Afficher le sens des lignes non sélectionnées](#afficher-le-sens-des-lignes-non-sélectionnées)
  - [Afficher les boutons des derniers types utilisés](#afficher-les-boutons-des-derniers-types-utilisés)
  - [Afficher les points des lignes](#afficher-les-points-des-lignes)
  - [Afficher la loupe](#afficher-la-loupe)
  - [Angle d'aimantation](#angle-daimantation)
  - [Vitesse du déplacement à deux doigts](#vitesse-du-déplacement-à-deux-doigts)
  - [Mode d'affichage des symboles](#mode-daffichage-des-symboles)
  - [Écrire l'ID du scrap sur endscrap](#écrire-lid-du-scrap-sur-endscrap)
- [Section Therion](#section-therion)
  - [Journal de débogage 1](#journal-de-débogage-1)
  - [Chemin du programme Therion](#chemin-du-programme-therion)
  - [Paramètres d'exécution de Therion](#paramètres-dexécution-de-therion)

## Utiliser les réglages

1. Changez les réglages que vous voulez.
2. Cliquez sur _Enregistrer et fermer_, ou sur _Appliquer_ pour garder la page ouverte.

Rien ne change tant que vous n'avez pas fait l'étape 2.

### Réinitialiser un seul réglage

Cliquez sur le bouton de réinitialisation (↺) à droite d'un réglage pour revenir à sa valeur par défaut. Enregistrez-la ou appliquez-la ensuite.

### Boutons

* _Enregistrer et fermer_ : applique les changements et ferme la page. Si une valeur n'est pas valide, la page reste ouverte et montre laquelle.
* _Appliquer_ : applique les changements et garde la page ouverte.
* _Annuler_, ou Échap : abandonne les changements et ferme la page.
* _Réinitialiser tous les réglages_ : remet la valeur par défaut dans chaque réglage. Enregistrez ou appliquez ensuite.

### Champs avec des boutons haut et bas

Certains nombres peuvent changer de un en un. Entrez le nombre, ou utilisez les boutons, les touches fléchées haut et bas ou la molette de la souris. Les touches et la molette fonctionnent seulement après un clic dans le champ.

### Nombres à virgule

Entrez une virgule ou un point, comme dans 0,5 ou 0.5. Mapiah remplace la virgule par un point pendant que vous écrivez.

### Où sont les réglages

Sous Linux, Mapiah garde deux fichiers. `settings.json` contient ce que vous choisissez dans cette page et les options par défaut des éléments. `state.json` contient ce que Mapiah retient de lui-même, comme les projets récents et la place de la fenêtre.

| Système | Emplacement |
|---|---|
| Linux (natif et AppImage) | `~/.config/org.mapiah.mapiah/settings.json` et `~/.local/state/org.mapiah.mapiah/state.json` |
| Linux (Flatpak) | Les mêmes fichiers, dans `~/.var/app/org.mapiah.mapiah/config/org.mapiah.mapiah` et `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah` |
| macOS | Les préférences `org.mapiah.mapiah`, dans `~/Library/Preferences` |
| Windows | `%APPDATA%\Mapiah developers\Mapiah\shared_preferences.json` |

Sous Linux, `XDG_CONFIG_HOME` et `XDG_STATE_HOME` remplacent `~/.config` et `~/.local/state` quand elles sont définies.

Jusqu'à la version 1.7.0, tout était dans `~/.local/share/org.mapiah.mapiah/shared_preferences.json` sous Linux. Mapiah copie vos réglages depuis ce fichier la première fois que vous ouvrez une version plus récente. Il garde l'ancien fichier : un ancien Mapiah fonctionne donc encore, mais il ne reçoit pas les changements faits ensuite.

## Section Général

### Sauvegarde automatique (minutes)

À quel intervalle Mapiah sauvegarde les fichiers qui ont des modifications non enregistrées. Si Mapiah ou l'ordinateur s'arrête brutalement, vous pouvez récupérer votre travail.

De 0 à 60 minutes. La valeur par défaut est 2, et 0 désactive les sauvegardes.

* Les sauvegardes ne modifient jamais vos fichiers. Elles vont dans un dossier propre à Mapiah.
* Mapiah sauvegarde seulement les fichiers qui ont changé depuis leur dernière sauvegarde. Si vous faites glisser quelque chose sur le canevas, la sauvegarde attend.
* La sauvegarde d'un fichier est supprimée quand vous enregistrez le fichier, quand vous annulez ou abandonnez ses modifications, ou quand vous fermez son onglet ou son projet.
* Toutes les sauvegardes sont supprimées quand vous quittez Mapiah normalement, ou quand vous mettez ce réglage à 0.

Pour savoir où sont les sauvegardes et comment les récupérer, voir _Récupération après un arrêt brutal_ dans l'aide de la page principale.

### Langue

La langue de Mapiah. _Système_, la valeur par défaut, utilise la langue de votre ordinateur.

Les pages déjà ouvertes changent seulement quand vous les ouvrez de nouveau.

### Projets/fichiers récents

Combien de projets et de fichiers Mapiah garde dans la liste des projets et fichiers récents. De 1 à 20. La valeur par défaut est 5.

Si vous diminuez ce nombre, les plus anciens quittent la liste. L'augmenter ensuite ne les fait pas revenir.

### Partager des données d'utilisation anonymes

Activez ce réglage pour envoyer des données anonymes sur votre utilisation de Mapiah, et aider ainsi à l'améliorer. Ces données ne contiennent jamais d'information personnelle ni le contenu de vos fichiers.

Pour voir ce qui est collecté, cliquez sur _Revoir le détail de la télémétrie et votre accord_, sous le réglage.

## Section Arbre du projet

### Largeur du panneau de l'arbre du projet

La largeur de l'arbre du projet, en pixels, de 180 à 560. La valeur par défaut est 240. Une nouvelle valeur sert à la prochaine ouverture de Mapiah.

Il est plus facile de faire glisser le bord de l'arbre du projet. La largeur est alors enregistrée ici.

## Section Éditeur de texte

Ces réglages concernent le texte des fichiers de configuration, des fichiers `.th` et des fichiers `.th2`.

### Complétion automatique

Quand la liste des propositions s'ouvre :

* _Automatique_ (par défaut) : pendant que vous écrivez, et avec Ctrl+Espace<!-- macos: ⌥Échap -->.
* _Seulement avec Ctrl+Espace<!-- macos: ⌥Échap -->_.
* _Désactivée_ : jamais.

Voir _Complétion automatique_ dans l'aide de l'éditeur de dessin.

### La complétion ajoute la fin des blocs

Quand vous choisissez un mot qui ouvre un bloc, comme `survey`, Mapiah ajoute aussi le `endsurvey` qui le ferme. Ce réglage est activé par défaut.

Désactivez-le pour insérer seulement le mot. Il ne peut pas changer quand _Complétion automatique_ est _Désactivée_.

### Police

La police du texte. La police par défaut, _Noto Sans Mono (intégrée)_, est fournie avec Mapiah. Les numéros de ligne l'utilisent toujours.

Choisissez une police dans la liste, ou entrez son nom. Écrire réduit aussi la liste. Un exemple de la police est sous le champ.

La liste contient les polices à chasse fixe que Mapiah trouve sur votre ordinateur. Vous pouvez entrer le nom de toute police installée, même absente de la liste.

Un avertissement apparaît dans deux cas, mais vous pouvez quand même utiliser la police :

* **La police est introuvable** : _Noto Sans Mono_ la remplace.
* **La police n'est pas à chasse fixe** : les colonnes et les retraits ne seront pas alignés.

### Taille de la police

La taille du texte et des numéros de ligne, en pixels. De 6 à 48. La valeur par défaut est 13.

## Section Édition TH2

Ces réglages concernent l'éditeur de dessin. Seul _Garder les lignes inutiles_ a un effet sur ce qui est enregistré dans vos fichiers.

### Opacité des motifs d'aire (%)

À quel point le remplissage des aires cache ce qui est dessous. À 0, le remplissage est invisible ; à 100, il cache tout. La valeur par défaut est 35.

* Le remplissage est tout ce qui est à l'intérieur du contour de l'aire : son motif, son fond et les formes qui y sont dessinées.
* Le contour ne change pas.
* Les aires sélectionnées ne changent pas : elles sont remplies d'un vert transparent.
* Ce réglage est sans effet avec le mode d'affichage _Symboles simplifiés de Mapiah_.

### Unité des symboles d'aire

La taille des motifs qui remplissent les aires, en pixels. La valeur par défaut est 20. Augmentez-la pour agrandir les motifs.

C'est la taille de l'unité `u` de Therion. Ce réglage est sans effet avec le mode d'affichage _Symboles simplifiés de Mapiah_.

Les points et les lignes ont leur propre unité : _Unité des symboles de point_ et _Unité des symboles de ligne_.

### Permettre de transformer les éléments

Vous permet de redimensionner, de tourner et de retourner les éléments sélectionnés avec la souris et le clavier. Ce réglage est désactivé par défaut.

Voir _Redimensionner, tourner et retourner des éléments_ dans l'aide de l'éditeur de dessin.

### Activer l'aimantation

Ce que vous dessinez ou déplacez saute sur les cibles proches, comme une station ou un point de ligne. Ce réglage est activé par défaut.

Quand il est désactivé, rien n'est aimanté, dans aucun fichier. Les cibles que vous avez choisies sont conservées. Maj+S, dans l'éditeur de dessin, change aussi ce réglage.

Voir _Aimantation_ dans l'aide de l'éditeur de dessin.

### Signaler par une bordure les éléments qui ont un ID

Dessine une bordure particulière autour des éléments qui ont un ID. Ce réglage est activé par défaut.

### Signaler par une bordure les lignes de talus sans l-size

Dessine une bordure particulière autour des lignes de talus sans aucun `l-size`, pour vous montrer celles qui en ont encore besoin. Ce réglage est activé par défaut.

### Signaler par une bordure les éléments non visibles

Dessine une bordure particulière autour des éléments avec `visibility off`, qui n'apparaissent pas sur la carte. Ce réglage est activé par défaut.

### Déplier dans l'arbre du projet les scraps des éléments sélectionnés

Quand vous sélectionnez un élément sur le canevas, son scrap se déplie dans l'arbre du projet pour le montrer. Ce réglage est activé par défaut.

Quand il est désactivé, un scrap replié reste replié. Une icône sur son entrée indique qu'il contient des éléments sélectionnés. Pour le déplier, cliquez sur sa flèche ou appuyez sur Maj+K.

### Garder les lignes inutiles

Les lignes inutiles sont des parties d'un fichier `.th2` qui n'ajoutent rien au dessin :

* les lignes de moins de deux points de ligne ;
* les aires sans contour ;
* les points de ligne répétés : des points de ligne consécutifs à la même place.

Quand ce réglage est désactivé, comme il l'est par défaut, Mapiah les supprime quand il lit un fichier. Le fichier lui-même change seulement quand vous l'enregistrez.

Quand il est activé, Mapiah garde leur texte dans le fichier, à la même place. Activez-le si vous ne voulez pas que Mapiah change des parties du fichier que vous n'avez pas modifiées, par exemple quand vous utilisez git.

Un changement de ce réglage vaut pour les fichiers que vous ouvrez ensuite. Dans un fichier déjà ouvert, il vaut seulement quand vous modifiez son texte en mode texte.

### Unité des symboles de ligne

La taille des symboles le long des lignes, comme les traits des puits, en pixels. La valeur par défaut est 40. Augmentez-la pour agrandir les symboles.

C'est la taille de l'unité `u` de Therion. Ce réglage est sans effet avec le mode d'affichage _Symboles simplifiés de Mapiah_.

Les points et les aires ont leur propre unité : _Unité des symboles de point_ et _Unité des symboles d'aire_.

### Épaisseur des lignes

L'épaisseur des lignes dessinées, en pixels. La valeur par défaut est 2.

### Grossissement de la loupe

Combien de fois la loupe agrandit le dessin. De 2 à 10. La valeur par défaut est 4.

Ce grossissement est relatif au zoom du canevas. À 4, la loupe montre toujours le dessin 4 fois plus grand que le canevas.

### Bouton de la souris qui déplace la vue

Le bouton de la souris avec lequel vous faites glisser le dessin pour déplacer la vue : _Bouton droit_ (par défaut) ou _Bouton du milieu_. L'autre bouton ne déplace pas la vue.

Un clic avec le bouton droit, sans glisser, fonctionne de la même façon avec les deux choix.

### Méthode de création des lignes

Comment un glisser forme une courbe pendant que vous dessinez une ligne :

* _Mapiah, quadratique_ (par défaut) : le pointeur est le seul point de contrôle de la courbe.
* _xTherion, cubique lissée_ : fonctionne comme dans XTherion. Le pointeur est le point de contrôle du segment de ligne suivant, et celui du segment actuel est son symétrique.

Pour les touches que vous pouvez utiliser avec chaque méthode, voir _Dessiner des lignes_ dans l'aide de l'éditeur de dessin.

### Pas de déplacement au clavier

De combien les touches fléchées déplacent la sélection, en unités du dessin. La valeur par défaut est 2. Avec Maj, le déplacement est dix fois plus grand.

### Ouvrir en mode texte les fichiers avec des avertissements

Ouvre un fichier `.th2` en mode texte quand il a des lignes que Therion lit autrement. Des marques signalent ces lignes. Ce réglage est désactivé par défaut.

Cela arrive une fois à chaque chargement du fichier. Quand vous quittez le mode texte, le dessin apparaît comme d'habitude.

### Rayon des points

La taille des points dessinés, en pixels. La valeur par défaut est 7.

### Unité des symboles de point

La taille des symboles des points et du texte des étiquettes, en pixels. La valeur par défaut est 25. Augmentez-la pour les agrandir.

C'est la taille de l'unité `u` de Therion. Ce réglage est sans effet avec le mode d'affichage _Symboles simplifiés de Mapiah_.

Les lignes et les aires ont leur propre unité : _Unité des symboles de ligne_ et _Unité des symboles d'aire_.

### Tolérance de sélection

À quelle distance d'un élément vous pouvez cliquer pour le sélectionner, en pixels. La valeur par défaut est 7. Augmentez-la pour cliquer plus facilement sur les éléments.

### Afficher le sens des lignes non sélectionnées

Montre par des petits traits le sens de toutes les lignes du scrap actif. Quand ce réglage est désactivé, comme il l'est par défaut, seules les lignes sélectionnées ont ces traits.

Vous pouvez aussi appuyer sur D dans la zone de dessin.

### Afficher les boutons des derniers types utilisés

Affiche sur le canevas des boutons avec les derniers types de point, de ligne et d'aire que vous avez utilisés. Cliquez sur un bouton pour ajouter un élément de ce type. Ce réglage est activé par défaut.

### Afficher les points des lignes

Montre chaque point de ligne par un rond, 4 fois plus large que la ligne. Les ronds sont noirs, ou plus clairs sur les lignes sombres. Ce réglage est activé par défaut.

Les ronds apparaissent sur toutes les lignes, y compris celles des scraps inactifs.

### Afficher la loupe

Affiche la loupe, qui agrandit le dessin autour du pointeur. Ce réglage est activé par défaut.

Vous pouvez aussi appuyer sur Z dans la zone de dessin.

* Le pointeur est toujours au centre de la loupe, marqué d'une petite croix.
* Quand le pointeur sort du canevas, la loupe continue de montrer le dernier endroit. Avant la première arrivée du pointeur, elle montre le milieu du canevas.
* Si vous déplacez la loupe, elle garde sa place dans tous les fichiers, même après un redémarrage de Mapiah.
* La loupe n'apparaît pas en mode texte, ni quand le canevas est trop petit pour elle.

Pour la déplacer, voir _Loupe_ dans l'aide de l'éditeur de dessin.

### Angle d'aimantation

Le pas des angles, en degrés, quand vous gardez une touche appuyée pour garder la direction. La valeur par défaut est 15, et 0 désactive ce pas.

Il sert quand vous :

* tournez une image ou les éléments sélectionnés avec Ctrl ;
* dessinez une ligne avec Maj, pour placer un point de ligne ou un point de contrôle.

### Vitesse du déplacement à deux doigts

De combien le dessin se déplace quand vous faites glisser deux doigts sur un pavé tactile. De 0,1 à 10. À 1, la valeur par défaut, le dessin suit vos doigts. À 2, il va deux fois plus loin, et à 0,5, deux fois moins loin.

Ce réglage change aussi la distance que le dessin parcourt après un geste rapide sous macOS. Il ne change rien pour la souris.

### Mode d'affichage des symboles

Comment les symboles des points, des lignes et des aires sont dessinés :

* _Therion (par défaut)_ : les symboles que Therion utilise quand le layout n'a pas de `symbol-set`.
* _Therion AUT_, _Therion BCRA_, _Therion NSS_, _Therion NZSS_, _Therion SKBB_ et _Therion UIS_ : les symboles que Therion utilise avec ce `symbol-set`. Les types sans symbole dans le jeu utilisent celui par défaut.
* _Symboles simplifiés de Mapiah_ : des formes simples, à la place des symboles de Therion.

Ce sont les jeux autrichien (AUT), britannique (BCRA), américain (NSS), néo-zélandais (NZSS), slovaque (SKBB) et international (UIS).

Les jeux SBE et ASF de Therion ne sont pas dans la liste, car le résultat serait le même qu'avec _Therion (par défaut)_.

### Écrire l'ID du scrap sur endscrap

Ajoute l'ID d'un scrap à sa ligne `endscrap`, comme dans `endscrap s1`, quand Mapiah crée, colle, duplique ou renomme le scrap. Ce réglage est activé par défaut. Désactivez-le pour avoir seulement `endscrap`.

L'ID n'y est donné que pour information. Mapiah ne l'écrit pas quand Therion ne l'accepte pas sur `endscrap`, comme `x.s`.

Changer ce réglage ne change pas les scraps déjà présents dans vos fichiers. Quand vous renommez un scrap dont la ligne `endscrap` a déjà un ID, cet ID est toujours mis à jour, car Therion refuse un ID qui n'est pas celui du scrap.

Mapiah 1.7.0 et les versions antérieures ne peuvent pas ouvrir les dessins qui ont un ID sur `endscrap`. Désactivez ce réglage si vous partagez des fichiers avec quelqu'un qui utilise ces versions.

## Section Therion

### Journal de débogage 1

Enregistre plus de détails sur la façon dont Mapiah démarre et exécute Therion, pour quand vous signalez un problème. Ce réglage est désactivé par défaut.

### Chemin du programme Therion

Où est Therion sur votre ordinateur. Mapiah en a besoin pour lancer Therion.

Cliquez sur le champ et choisissez le programme Therion.

### Paramètres d'exécution de Therion

Des options de la ligne de commande de Therion, utilisées à chaque exécution. Par exemple, `-d` sert au débogage, et `-q` affiche moins de texte. Séparez-les par des espaces. Par défaut, il n'y en a aucune.

Vous pouvez aussi les changer dans la fenêtre d'exécution de Therion, ou avec l'option `--therion_run_parameters` quand vous démarrez Mapiah.
