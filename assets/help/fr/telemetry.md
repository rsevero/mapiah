<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Télémétrie : données d'utilisation anonymes

Si vous l'acceptez, Mapiah collecte des données d'utilisation anonymes et agrégées. Elles aident à choisir les priorités de développement et à comprendre comment l'application est utilisée.

## Ce qui est collecté

Pour chaque jour où vous utilisez Mapiah, un seul enregistrement agrégé peut être envoyé. Il contient :

| Champ                          | Description                                                        |
| ------------------------------ | ------------------------------------------------------------------ |
| Date                           | date UTC (par exemple 2026-03-20)                                  |
| Type de système                | linux, macos ou windows                                            |
| Version du système             | texte de version donné par le système d'exploitation               |
| Distribution Linux             | nom de la distribution (Linux seulement, ex. « Fedora Linux 43 »)  |
| Environnement de bureau        | environnement de bureau (Linux seulement, ex. « KDE »)             |
| Version de Mapiah              | la version de Mapiah que vous utilisez                             |
| Type de paquet                 | AppImage, Flatpak ou autre                                         |
| Fichiers TH2 (distincts)       | nombre de fichiers TH2 différents ouverts ce jour-là               |
| Nombre d'ouvertures TH2        | nombre total d'ouvertures d'un fichier TH2                         |
| Temps TH2 (minutes)            | nombre total de minutes avec au moins un fichier TH2 ouvert        |
| Fichiers THConfig (distincts)  | nombre de fichiers THConfig différents utilisés                    |
| Nombre d'exécutions de Therion | nombre de fois où Therion a été lancé                              |
| Temps de Therion (secondes)    | nombre total de secondes d'exécution de Therion                    |

## Ce qui n'est PAS collecté

* Votre nom, votre adresse électronique ou toute information de compte
* Les identifiants de votre appareil, votre adresse IP ou votre position
* Les noms et les chemins de vos fichiers
* Le contenu de vos topographies et de vos fichiers TH2
* Toute information qui permette de vous identifier ou d'identifier votre ordinateur

## Comment les données sont traitées

Mapiah rassemble les données sur votre ordinateur pendant la journée, et n'envoie que l'enregistrement agrégé de la veille. Aucune donnée partielle ou en temps réel ne quitte votre ordinateur. Les enregistrements partent en HTTPS vers `api.mapiah.org`. Si un envoi échoue (pas de réseau, serveur arrêté), Mapiah réessaie toutes les 15 minutes.

Quand vous acceptez ou refusez la télémétrie pour la première fois, Mapiah envoie aussitôt une notification au serveur, sans aucune information d'identification. Elle sert à augmenter le compteur anonyme des acceptations ou des refus. Mapiah connaît ainsi la tendance générale, sans suivre les utilisateurs.

## Comment changer votre choix

Vous pouvez activer ou désactiver la télémétrie à tout moment dans la page _Réglages_, section **Général**, avec l'interrupteur « Partager des données d'utilisation anonymes ». Vous pouvez aussi cliquer sur « Revoir le détail de la télémétrie et votre accord » pour revoir cette fenêtre.

Quand vous désactivez la télémétrie, toutes les données de télémétrie enregistrées sur votre ordinateur sont supprimées aussitôt, et une notification anonyme est envoyée au serveur. Quand vous la réactivez, une notification anonyme est aussi envoyée.

## Transparence du logiciel libre

Comme pour tout logiciel libre, vous pouvez lire le code source pour voir exactement comment la télémétrie fonctionne.

Le code concerné est dans `lib/src/controllers/mp_telemetry_controller.dart` et `lib/src/widgets/mp_telemetry_consent_dialog.dart`.

Les données de télémétrie sont enregistrées dans le fichier de réglages interne de Mapiah, puis envoyées au serveur par des requêtes HTTPS POST vers `https://api.mapiah.org/v1/telemetry`. Les avis d'adhésion et de retrait partent vers `https://api.mapiah.org/v1/telemetry/opt-in` et `https://api.mapiah.org/v1/telemetry/opt-out`.
