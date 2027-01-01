<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Mise à jour disponible

Des versions plus récentes de Mapiah existent, mais pas sur Flathub. Cette version, qui vient de Flathub, n'est plus mise à jour.

Pour passer à la version actuelle, lancez ces commandes dans un terminal :

```
# Supprimer cette version de Mapiah.
flatpak remove io.github.rsevero.mapiah
# Installer la dernière version Flatpak de Mapiah depuis le dépôt officiel.
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
```

Voir aussi la page de [Mapiah sur Flathub](https://flathub.org/apps/details/io.github.rsevero.mapiah).

## Pourquoi Mapiah a quitté Flathub

* **Taille** : Flathub demandait que Mapiah contienne Therion et tout ce dont Therion a besoin. Le paquet est passé d'environ 14 Mo à plus de 950 Mo.
* **Vitesse** : le Therion inclus est beaucoup plus lent qu'un Therion installé sur votre ordinateur.
* **Travail** : chaque nouvelle version était longue à construire, avec beaucoup d'étapes manuelles.
