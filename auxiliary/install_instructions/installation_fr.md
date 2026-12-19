<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Instructions d'installation
## Table des matières
- [Instructions d'installation](#instructions-dinstallation)
  - [Table des matières](#table-des-matières)
  - [Introduction](#introduction)
  - [Linux](#linux)
    - [Installer Therion sous Linux](#installer-therion-sous-linux)
    - [Installer Mapiah sous Linux](#installer-mapiah-sous-linux)
      - [Choix 1, installer Mapiah avec AppImage](#choix-1-installer-mapiah-avec-appimage)
      - [Choix 2, installer Mapiah avec Flatpak](#choix-2-installer-mapiah-avec-flatpak)
  - [macOS](#macos)
    - [Installer Therion sous macOS](#installer-therion-sous-macos)
    - [Installer Mapiah sous macOS](#installer-mapiah-sous-macos)
  - [Windows](#windows)
    - [Installer Therion sous Windows](#installer-therion-sous-windows)
    - [Installer Mapiah sous Windows](#installer-mapiah-sous-windows)
  - [Premier essai de Therion](#premier-essai-de-therion)
  - [Mettre à jour Mapiah](#mettre-à-jour-mapiah)

## Introduction
Ce document explique comment installer Mapiah sur les trois systèmes d'exploitation pris en charge : Linux, macOS et Windows.

Mapiah rend Therion plus facile à utiliser. Il faut donc d'abord installer Therion sur votre système, puis Mapiah.

## Linux
### Installer Therion sous Linux
Plusieurs distributions Linux proposent un paquet Therion : [Debian GNU/Linux](http://packages.debian.org/testing/science/therion), [Arch Linux](https://aur.archlinux.org/packages/therion/), [Ubuntu](https://packages.ubuntu.com/search?keywords=therion), [Fedora](https://copr.fedorainfracloud.org/coprs/jmbegley/therion/).

Après avoir installé Therion, vérifiez qu'il fonctionne : voir « Premier essai de Therion » ci-dessous.

### Installer Mapiah sous Linux
Mapiah existe en deux versions pour Linux : un fichier AppImage et un paquet Flatpak. Leurs fonctions sont les mêmes. L'AppImage est plus simple à utiliser. Les téléchargements de Flatpak sont en général plus petits, surtout pour les mises à jour.

#### Choix 1, installer Mapiah avec AppImage
1. Cherchez la dernière version de Mapiah sur la [page des versions de Mapiah](https://github.com/rsevero/mapiah/releases).
2. Téléchargez le fichier `.AppImage` correspondant.
3. Rendez ce fichier exécutable, par exemple :
   ```bash
   chmod +x Mapiah-<version>-linux-x86_64.AppImage
   ```
4. Lancez Mapiah :
   ```bash
   ./Mapiah-<version>-linux-x86_64.AppImage
   ```
5. Dans Mapiah, ouvrez le fichier `cave.th2` des données d'exemple de Therion (voir « Premier essai de Therion » ci-dessous).

    _Note :_ si votre système ne sait pas ouvrir les fichiers `.AppImage`, cherchez comment les activer pour votre distribution.

#### Choix 2, installer Mapiah avec Flatpak
1. Si l'ancien paquet de Flathub est installé, supprimez-le :
```bash
flatpak remove io.github.rsevero.mapiah
```
2. Installez Flatpak s'il n'est pas déjà sur votre système. Les instructions sont sur https://flatpak.org/setup/
3. Installez Mapiah depuis le dépôt Flatpak de Mapiah :
```bash
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
```
4. Pour le mettre à jour plus tard :
```bash
flatpak update org.mapiah.mapiah
```

## macOS
### Installer Therion sous macOS
Pour installer Therion sous macOS, suivez ces instructions, adaptées de la page du dépôt [homebrew-therion](https://github.com/ladislavb/homebrew-therion).

Ouvrez l'application Terminal, puis :
1. Installez les outils de ligne de commande :
> xcode-select --install
2. Installez Homebrew - http://brew.sh/
> /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
>
Vérifiez l'installation :
> brew update
> brew doctor
3. Installez XQuartz
Si votre macOS ne contient pas le serveur X11 (10.12 Sierra et suivants), installez-le :
> brew install --cask xquartz
4. Installez MacTeX
> brew install --cask mactex
5. Installez tcl-tk et bwidget
> brew install tcl-tk bwidget
6. Installez Therion
> brew tap ladislavb/homebrew-therion
> brew install therion
7. Copiez Loch dans /Applications
Loch est installé dans `<prefix>/opt/therion/loch.app/`. Si une ancienne version de Loch est dans Applications, supprimez-la, puis copiez la nouvelle :
> cp -R <prefix>/opt/therion/loch.app /Applications/loch.app
>
Remplacez `<prefix>` par `/usr/local` sur un Mac Intel, ou par `/opt/homebrew` sur un Mac Apple Silicon.

Après l'installation, vous pouvez :

    démarrer XTherion avec la commande `xtherion` dans le Terminal
    lancer le compilateur Therion avec la commande `therion` dans le Terminal
    démarrer la visionneuse Loch depuis le Launchpad

### Installer Mapiah sous macOS
Mapiah a besoin de macOS 12 (Monterey) ou d'une version plus récente.

1. Cherchez la dernière version de Mapiah sur la [page des versions de Mapiah](https://github.com/rsevero/mapiah/releases).
2. Téléchargez le fichier `.dmg` correspondant.
3. Ouvrez ce fichier et faites glisser l'icône de Mapiah dans le dossier Applications.
4. Lancez Mapiah depuis le dossier Applications.
5. Dans Mapiah, ouvrez le fichier `cave.th2` des données d'exemple de Therion (voir « Premier essai de Therion » ci-dessous).

## Windows
### Installer Therion sous Windows
Téléchargez le programme d'installation de Therion pour Windows depuis la [page de téléchargement de Therion](https://therion.speleo.sk/download.php) et suivez ses instructions.

### Installer Mapiah sous Windows
1. Cherchez la dernière version de Mapiah sur la [page des versions de Mapiah](https://github.com/rsevero/mapiah/releases).
2. Téléchargez le fichier `.exe` correspondant.
3. Lancez ce fichier `.exe` et suivez les instructions.
4. Après l'installation, démarrez Mapiah depuis le menu Démarrer.
5. Dans Mapiah, ouvrez le fichier `cave.th2` des données d'exemple de Therion (voir « Premier essai de Therion » ci-dessous).

## Premier essai de Therion
Après avoir installé Therion, essayez-le avec les [données d'exemple](https://therion.speleo.sk/downloads/demo.zip) du site de Therion :
1. Téléchargez les données d'exemple et décompressez-les sur votre disque.
2. Lancez XTherion (sous Linux et macOS, avec la commande `xtherion` ; sous Windows, avec son raccourci du menu Démarrer).
3. Ouvrez le fichier `thconfig` du dossier des données d'exemple.
4. Appuyez sur `F9` ou cliquez sur `compile` dans le menu pour lancer Therion sur les données. Vous verrez des messages de Therion, de MetaPost et de TeX.
5. Les cartes PDF et un modèle 3D sont créés dans le dossier des données d'exemple.

## Mettre à jour Mapiah
Pour mettre à jour Mapiah, suivez les mêmes instructions d'installation pour votre système, avec la dernière version de la [page des versions de Mapiah](https://github.com/rsevero/mapiah/releases).
