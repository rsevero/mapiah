<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Télémétrie : données d'utilisation anonymes

Si vous l'acceptez, Mapiah envoie des données anonymes sur la façon dont il est utilisé. Elles aident à décider quoi améliorer en premier. Sans votre accord, aucune donnée d'utilisation n'est collectée.

## Ce qui est collecté

Un enregistrement pour chaque jour où vous utilisez Mapiah, avec :

| Champ                                  | Description                                                               |
| -------------------------------------- | ------------------------------------------------------------------------- |
| Date                                   | date sur votre ordinateur (par exemple 2026-03-20)                        |
| Type de système                        | linux, macos ou windows                                                   |
| Version du système                     | texte de la version, tel que le système d'exploitation le donne           |
| Distribution Linux                     | nom de la distribution (Linux seulement, par exemple « Fedora Linux 43 ») |
| Gestionnaire de fenêtres               | environnement de bureau (Linux seulement, par exemple « KDE »)            |
| Version de Mapiah                      | la version de Mapiah que vous utilisez                                    |
| Type de paquet                         | AppImage, AUR, deb, Flatpak, rpm ou autre                                 |
| Fichiers `.th2` (différents)           | nombre de fichiers `.th2` différents ouverts ce jour-là                   |
| Nombre d'ouvertures `.th2`             | nombre total de fois où un fichier `.th2` a été ouvert                    |
| Temps `.th2` (minutes)                 | nombre total de minutes avec au moins un fichier `.th2` ouvert            |
| Fichiers de configuration (différents) | nombre de fichiers de configuration différents utilisés                   |
| Nombre d'exécutions de Therion         | nombre de fois où Therion a été lancé                                     |
| Temps de Therion (secondes)            | nombre total de secondes d'exécution de Therion                           |

## Ce qui n'est PAS collecté

* Votre nom, votre adresse électronique ou toute information de compte
* Les identifiants d'appareil, les adresses IP ou la position géographique
* Les noms ou les chemins des fichiers
* Le contenu de vos fichiers
* Tout ce qui pourrait vous identifier ou identifier votre ordinateur

## Comment changer votre choix

1. Ouvrez les réglages.
2. Dans la section _Général_, activez ou désactivez _Partager des données d'utilisation anonymes_.
3. Cliquez sur _Enregistrer et fermer_.

Pour revoir la question du début, cliquez sur _Revoir le détail de la télémétrie et votre accord_, sous le réglage.

Quand vous désactivez ce réglage, toutes les données d'utilisation enregistrées sur votre ordinateur sont supprimées aussitôt.

## Comment les données sont traitées

Pendant la journée, les données restent sur votre ordinateur. L'enregistrement d'une journée est envoyé seulement après la fin de cette journée, quand vous utilisez de nouveau Mapiah. Si l'envoi échoue, Mapiah réessaie toutes les 15 minutes tant qu'il est ouvert.

Pour compter les fichiers différents, Mapiah garde leurs chemins sur votre ordinateur. Il les supprime la première fois que vous utilisez Mapiah un jour suivant. Les chemins ne sont jamais envoyés, seulement leur nombre.

Chaque fois que vous acceptez ou refusez, Mapiah le signale aussi aussitôt au serveur. Cela sert seulement à compter combien de personnes acceptent et refusent, et ne contient aucune information d'identification.

## Pour les experts

Mapiah est un logiciel libre : vous pouvez donc vérifier exactement ce qu'il fait. Le code est dans `lib/src/controllers/mp_telemetry_controller.dart` et `lib/src/widgets/mp_telemetry_consent_dialog.dart`.

Les données sont enregistrées dans le fichier de réglages interne de Mapiah. Elles sont envoyées par des requêtes HTTPS POST à ces adresses :

* Les enregistrements : `https://api.mapiah.org/v1/telemetry`
* Chaque fois que quelqu'un accepte : `https://api.mapiah.org/v1/telemetry/opt-in`
* Chaque fois que quelqu'un refuse : `https://api.mapiah.org/v1/telemetry/opt-out`
