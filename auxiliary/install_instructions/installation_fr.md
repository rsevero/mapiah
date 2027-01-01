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
      - [Choix 3, installer le paquet deb ou rpm](#choix-3-installer-le-paquet-deb-ou-rpm)
      - [Choix 4, installer depuis l'AUR (Arch Linux)](#choix-4-installer-depuis-laur-arch-linux)
      - [Mapiah Multiwindow (expérimental)](#mapiah-multiwindow-expérimental)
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
Il y a plusieurs façons d'installer Mapiah sous Linux. Les fonctions de Mapiah sont toujours les mêmes.
* **AppImage :** un seul fichier, à lancer sans rien installer.
* **Flatpak :** Mapiah se met à jour avec vos autres Flatpak, en général avec de petits téléchargements.
* **deb ou rpm :** un paquet pour votre distribution, à partir de la version 2.0.0.
* **AUR :** un paquet pour Arch Linux, à partir de la version 2.0.0.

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

Si l'adresse de l'étape 3 donne une erreur `404`, attendez quelques minutes et réessayez : une nouvelle version met parfois un peu de temps à apparaître.

Au lieu de l'étape 3, vous pouvez ajouter le dépôt de Mapiah, puis installer Mapiah depuis ce dépôt :
```bash
flatpak remote-add --user --if-not-exists mapiah https://flatpak.mapiah.org/index.flatpakrepo
flatpak install --user mapiah org.mapiah.mapiah
```

#### Choix 3, installer le paquet deb ou rpm
Ces paquets installent Mapiah comme tout autre programme de votre distribution, sur les ordinateurs Intel et AMD 64 bits. Ils ne se mettent pas à jour tout seuls : pour mettre à jour Mapiah, installez de la même façon le fichier de la nouvelle version.

| Paquet | Distributions |
|---|---|
| `.deb` | Debian 12, Ubuntu 22.04 et versions suivantes |
| `.rpm` | Fedora, RHEL 9, openSUSE Leap 16.0 et versions suivantes |

1. Si le Flatpak de Mapiah est installé, supprimez-le, pour que votre menu ne mélange pas les deux :
   ```bash
   flatpak uninstall org.mapiah.mapiah
   ```
2. Téléchargez le fichier `.deb` ou `.rpm` depuis la [page des versions de Mapiah](https://github.com/rsevero/mapiah/releases).
3. Dans le dossier du fichier téléchargé, installez-le avec la commande de votre distribution :
   * Debian et Ubuntu :
     ```bash
     sudo apt install ./Mapiah-<version>-linux-amd64.deb
     ```
   * Fedora et RHEL :
     ```bash
     sudo dnf install ./Mapiah-<version>-linux-x86_64.rpm
     ```
   * openSUSE :
     ```bash
     sudo zypper install --allow-unsigned-rpm ./Mapiah-<version>-linux-x86_64.rpm
     ```
4. Ouvrez Mapiah depuis le menu des applications, ou avec la commande `mapiah`.

#### Choix 4, installer depuis l'AUR (Arch Linux)
Sous Arch Linux et les distributions qui en viennent, comme EndeavourOS et CachyOS, installez le paquet [`mapiah-bin`](https://aur.archlinux.org/packages/mapiah-bin), à partir de la version 2.0.0. Il est prévu pour les ordinateurs Intel et AMD 64 bits.

Si le Flatpak de Mapiah est installé, supprimez-le d'abord, pour que votre menu ne mélange pas les deux :
```bash
flatpak uninstall org.mapiah.mapiah
```

Avec un assistant AUR, comme `yay`, installez Mapiah ainsi :
```bash
yay -S mapiah-bin
```

Sans assistant AUR :
1. Installez les outils qui fabriquent les paquets :
   ```bash
   sudo pacman -S --needed base-devel git
   ```
2. Téléchargez la recette du paquet :
   ```bash
   git clone https://aur.archlinux.org/mapiah-bin.git
   ```
3. Fabriquez le paquet et installez-le :
   ```bash
   cd mapiah-bin
   makepkg -si
   ```

Votre assistant AUR met à jour Mapiah avec vos autres paquets AUR. Sans assistant, lancez `git pull` dans le dossier `mapiah-bin`, puis refaites l'étape 3.

#### Mapiah Multiwindow (expérimental)
Mapiah Multiwindow est une version expérimentale, disponible à partir de la version 1.7.0. Elle peut afficher les onglets de fichiers dans leurs propres fenêtres. Elle s'installe à côté de Mapiah, sans le remplacer. Pour ouvrir plusieurs fenêtres, il faut une session Wayland : sous X11, elle n'a qu'une seule fenêtre, comme Mapiah.

Un double-clic sur un fichier Therion ouvre toujours Mapiah, et non Mapiah Multiwindow.

* **Flatpak :**
  ```bash
  flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah_multiwindow.flatpakref
  ```
* **deb ou rpm**, à partir de la version 2.0.0 : suivez le [choix 3](#choix-3-installer-le-paquet-deb-ou-rpm), avec le fichier dont le nom commence par `Mapiah-multiwindow-`. À l'étape 1, le Flatpak à supprimer est `org.mapiah.mapiah_multiwindow`. La commande qui ouvre Mapiah Multiwindow est `mapiah-multiwindow`.
* **AUR**, à partir de la version 2.0.0 : suivez le [choix 4](#choix-4-installer-depuis-laur-arch-linux), avec le paquet `mapiah-multiwindow-bin`. Le Flatpak à supprimer est `org.mapiah.mapiah_multiwindow`.

Installé par un paquet deb ou rpm, ou depuis l'AUR, Mapiah Multiwindow partage ses réglages avec le Mapiah installé de la même façon.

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

Mapiah n'est pas encore signé avec un certificat d'Apple. macOS le bloque donc au premier lancement. Pour l'autoriser, suivez les instructions d'Apple : [« Ouvrir quand même »](https://support.apple.com/fr-fr/102445#openanyway).

## Windows
### Installer Therion sous Windows
Téléchargez le programme d'installation de Therion pour Windows depuis la [page de téléchargement de Therion](https://therion.speleo.sk/download.php) et suivez ses instructions.

### Installer Mapiah sous Windows
1. Cherchez la dernière version de Mapiah sur la [page des versions de Mapiah](https://github.com/rsevero/mapiah/releases).
2. Téléchargez le fichier `.exe` correspondant.
3. Lancez ce fichier `.exe` et suivez les instructions.
4. Après l'installation, démarrez Mapiah depuis le menu Démarrer.
5. Dans Mapiah, ouvrez le fichier `cave.th2` des données d'exemple de Therion (voir « Premier essai de Therion » ci-dessous).

Microsoft Defender signale parfois à tort des programmes qu'il ne connaît pas comme malveillants, par exemple sous le nom [Bearfoos.A!ml](https://answers.microsoft.com/en-us/windows/forum/all/bearfoosaml-false-alarm/37707c6a-8222-44ad-a604-d75918dfb519) ou [Trojan:Win32/Wacatac.B!ml](https://github.com/flutter/flutter/issues/118430) (pages en anglais).

Pour plus de sûreté, vérifiez le programme d'installation de Mapiah avec un antivirus en ligne avant de le lancer.

## Premier essai de Therion
Après avoir installé Therion, essayez-le avec les [données d'exemple](https://therion.speleo.sk/downloads/demo.zip) du site de Therion :
1. Téléchargez les données d'exemple et décompressez-les sur votre disque.
2. Lancez XTherion (sous Linux et macOS, avec la commande `xtherion` ; sous Windows, avec son raccourci du menu Démarrer).
3. Ouvrez le fichier `thconfig` du dossier des données d'exemple.
4. Appuyez sur `F9` ou cliquez sur `compile` dans le menu pour lancer Therion sur les données. Vous verrez des messages de Therion, de MetaPost et de TeX.
5. Les cartes PDF et un modèle 3D sont créés dans le dossier des données d'exemple.

## Mettre à jour Mapiah
Pour mettre à jour Mapiah, suivez les mêmes instructions d'installation pour votre système, avec la dernière version de la [page des versions de Mapiah](https://github.com/rsevero/mapiah/releases).

Sous Windows, le programme d'installation remplace l'ancienne version et garde vos réglages. Si une version antérieure à la 2.0.0 était épinglée à la barre des tâches, épinglez Mapiah de nouveau.
