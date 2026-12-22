<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Mise à jour disponible

Des versions plus récentes de Mapiah existent, mais cette version de Flathub n'est plus mise à jour.

Pour mettre à jour Mapiah, dans un terminal :

```
# Supprimer cette version de Mapiah.
flatpak remove io.github.rsevero.mapiah
# Installer la dernière version Flatpak de Mapiah depuis le dépôt officiel.
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
```

Vous trouverez plus d'informations sur la page de Mapiah sur Flathub : [Mapiah sur Flathub](https://flathub.org/apps/details/io.github.rsevero.mapiah)

## Pourquoi ce changement
La version Flathub de Mapiah n'est plus maintenue, pour ces raisons :

- La construction du paquet est très lente, demande beaucoup de ressources et plusieurs étapes manuelles.
- Flathub limite l'accès aux applications externes. Mapiah doit donc inclure Therion et ses dépendances, et le paquet passe d'environ 14 Mo à plus de 950 Mo.
- Therion est nettement plus lent dans ce paquet qu'installé directement sur le système.
