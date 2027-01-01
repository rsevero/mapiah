<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Instruções de instalação
## Índice
- [Instruções de instalação](#instruções-de-instalação)
  - [Índice](#índice)
  - [Introdução](#introdução)
  - [Linux](#linux)
    - [Instalação do Therion no Linux](#instalação-do-therion-no-linux)
    - [Instalação do Mapiah no Linux](#instalação-do-mapiah-no-linux)
      - [Opção 1: Instalação do Mapiah via AppImage](#opção-1-instalação-do-mapiah-via-appimage)
      - [Opção 2: Instalação do Mapiah via Flatpak](#opção-2-instalação-do-mapiah-via-flatpak)
      - [Opção 3: Instalação do pacote deb ou rpm](#opção-3-instalação-do-pacote-deb-ou-rpm)
      - [Opção 4: Instalação pelo AUR (Arch Linux)](#opção-4-instalação-pelo-aur-arch-linux)
      - [Opção 5: Extração do arquivo tar.xz](#opção-5-extração-do-arquivo-tarxz)
      - [Mapiah Multiwindow (experimental)](#mapiah-multiwindow-experimental)
  - [MacOS](#macos)
    - [Instalação do Therion no MacOS](#instalação-do-therion-no-macos)
    - [Instalação do Mapiah no MacOS](#instalação-do-mapiah-no-macos)
  - [Windows](#windows)
    - [Instalação do Therion no Windows](#instalação-do-therion-no-windows)
    - [Instalação do Mapiah no Windows](#instalação-do-mapiah-no-windows)
  - [Primeira execução do Therion (teste)](#primeira-execução-do-therion-teste)
  - [Atualização do Mapiah](#atualização-do-mapiah)

## Introdução
Este documento fornece instruções detalhadas para a instalação do Mapiah nos 3 diferentes sistemas operacionais suportados: Linux, MacOS e Windows.

Como o Mapiah é um software para tornar mais amigável o uso do Therion, o primeiro passo é a instalação do Therion em seu sistema. O segundo passo é a instalação do Mapiah em si.

## Linux
### Instalação do Therion no Linux
Pacotes Therion para diversas distribuições Linux: [Debian GNU/Linux](http://packages.debian.org/testing/science/therion), [Arch Linux](https://aur.archlinux.org/packages/therion/), [Ubuntu](https://packages.ubuntu.com/search?keywords=therion), [Fedora](https://copr.fedorainfracloud.org/coprs/jmbegley/therion/).

Após a instalação do Therion, teste a instalação conforme descrito na seção "Primeira execução do Therion (teste)" abaixo.

### Instalação do Mapiah no Linux
Há várias formas de instalar o Mapiah no Linux, todas com a mesma funcionalidade:
* **AppImage:** um único arquivo, que roda sem instalar nada. Só para computadores Intel e AMD de 64 bits.
* **Flatpak:** atualiza com os seus outros Flatpaks, normalmente com downloads pequenos.
* **deb ou rpm:** um pacote para a sua distribuição, a partir da versão 2.0.0.
* **AUR:** um pacote para o Arch Linux, a partir da versão 2.0.0. Só para computadores Intel e AMD de 64 bits.
* **tar.xz:** uma pasta com o programa, para extrair em qualquer lugar, a partir da versão 2.1.0.

Em computadores ARM de 64 bits, como um Raspberry Pi 5 com um sistema de 64 bits, use o Flatpak, o deb, o rpm ou o tar.xz, a partir da versão 2.1.0. Para descobrir o tipo do seu computador, execute `uname -m`: ele mostra `x86_64` para Intel e AMD e `aarch64` para ARM.

#### Opção 1: Instalação do Mapiah via AppImage
1. Identifique a versão mais recente disponível do Mapiah na página de [lançamentos do Mapiah](https://github.com/rsevero/mapiah/releases).
2. Baixe o arquivo `.AppImage` correspondente.
3. Torne o arquivo baixado executável, por exemplo, usando o comando:
   ```bash
   chmod +x Mapiah-<versão>.AppImage
   ```
4. Execute o Mapiah com o comando:
   ```bash
    ./Mapiah-<versão>-linux-x86_64.AppImage
    ```
5. Abra no Mapiah o arquivo `cave.th2` dos dados de exemplo do Therion (veja seção "Primeira execução do Therion (teste)" abaixo).

    _Obs.:_ se sua instalação do Linux não suportar arquivos `.AppImage`, verifique na web como instalar o suporte a esses arquivos em sua distribuição específica.

#### Opção 2: Instalação do Mapiah via Flatpak
1. Se você tem o antigo pacote do Flathub instalado, remova-o:
  ```bash
  flatpak remove io.github.rsevero.mapiah
  ```
2. Instale o Flatpak no seu sistema se ainda não estiver disponível. Instruções estão disponíveis em: https://flatpak.org/setup/
3. Instale o Mapiah a partir do repositório Flatpak do Mapiah:
  ```bash
  flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
  ```
4. Para atualizar:
  ```bash
  flatpak update org.mapiah.mapiah
  ```

Se o endereço do passo 3 retornar um erro `404`, espere alguns minutos e tente de novo: novas versões podem demorar um pouco para aparecer.

Em vez do passo 3, você pode adicionar o repositório do Mapiah e instalar a partir dele:
```bash
flatpak remote-add --user --if-not-exists mapiah https://flatpak.mapiah.org/index.flatpakrepo
flatpak install --user mapiah org.mapiah.mapiah
```

#### Opção 3: Instalação do pacote deb ou rpm
Estes pacotes instalam o Mapiah como qualquer outro programa da sua distribuição, em computadores Intel, AMD e ARM de 64 bits. Eles não se atualizam sozinhos: para atualizar, instale o arquivo da nova versão da mesma forma.

| Pacote | Distribuições |
|---|---|
| `.deb` | Debian 12, Ubuntu 22.04 e versões posteriores |
| `.rpm` | Fedora, RHEL 9, openSUSE Leap 16.0 e versões posteriores |

1. Se você tem o Flatpak do Mapiah instalado, remova-o, para que o seu menu não misture os dois:
   ```bash
   flatpak uninstall org.mapiah.mapiah
   ```
2. Baixe o arquivo `.deb` ou `.rpm` para o seu computador da página de [lançamentos do Mapiah](https://github.com/rsevero/mapiah/releases):

   | Computador | `.deb` | `.rpm` |
   |---|---|---|
   | Intel e AMD | `…-linux-amd64.deb` | `…-linux-x86_64.rpm` |
   | ARM, a partir da versão 2.1.0 | `…-linux-arm64.deb` | `…-linux-aarch64.rpm` |
3. Na pasta do arquivo baixado, instale-o com o comando da sua distribuição. Estes são para Intel e AMD; em ARM, use o nome do arquivo que você baixou:
   * Debian e Ubuntu:
     ```bash
     sudo apt install ./Mapiah-<versão>-linux-amd64.deb
     ```
   * Fedora e RHEL:
     ```bash
     sudo dnf install ./Mapiah-<versão>-linux-x86_64.rpm
     ```
   * openSUSE:
     ```bash
     sudo zypper install --allow-unsigned-rpm ./Mapiah-<versão>-linux-x86_64.rpm
     ```
4. Abra o Mapiah pelo menu de aplicativos ou com o comando `mapiah`.

#### Opção 4: Instalação pelo AUR (Arch Linux)
No Arch Linux e nas distribuições baseadas nele, como EndeavourOS e CachyOS, instale o pacote [`mapiah-bin`](https://aur.archlinux.org/packages/mapiah-bin), a partir da versão 2.0.0. Ele é para computadores Intel e AMD de 64 bits.

Se você tem o Flatpak do Mapiah instalado, remova-o antes, para que o seu menu não misture os dois:
```bash
flatpak uninstall org.mapiah.mapiah
```

Com um assistente do AUR, como o `yay`, instale o Mapiah com:
```bash
yay -S mapiah-bin
```

Sem um assistente:
1. Instale as ferramentas para criar pacotes:
   ```bash
   sudo pacman -S --needed base-devel git
   ```
2. Baixe a receita do pacote:
   ```bash
   git clone https://aur.archlinux.org/mapiah-bin.git
   ```
3. Crie o pacote e instale-o:
   ```bash
   cd mapiah-bin
   makepkg -si
   ```

O assistente do AUR atualiza o Mapiah junto com os seus outros pacotes do AUR. Sem um assistente, execute `git pull` na pasta `mapiah-bin` e repita o passo 3.

#### Opção 5: Extração do arquivo tar.xz
Este arquivo tem apenas o programa, para computadores Intel, AMD e ARM de 64 bits. Use-o quando as outras opções não servirem, como em um computador em que você não pode instalar pacotes.

Ele precisa do GTK 3 e do OpenGL, que a maioria dos ambientes gráficos já tem, e de uma distribuição pelo menos tão recente quanto as da [opção 3](#opção-3-instalação-do-pacote-deb-ou-rpm).

1. Baixe o arquivo `.tar.xz` para o seu computador da página de [lançamentos do Mapiah](https://github.com/rsevero/mapiah/releases): `…-linux-x86_64.tar.xz` para Intel e AMD ou `…-linux-aarch64.tar.xz` para ARM. Em ARM, use `aarch64` em vez de `x86_64` nos próximos passos.
2. Na pasta do arquivo baixado, extraia-o:
   ```bash
   tar -xf Mapiah-<versão>-linux-x86_64.tar.xz
   ```
3. Execute o Mapiah:
   ```bash
   ./Mapiah-<versão>-linux-x86_64/mapiah
   ```

O Mapiah não é adicionado ao menu de aplicativos, e um duplo clique em um arquivo do Therion não o abre. No Wayland, a janela pode ter um ícone genérico.

Para atualizar, extraia o arquivo da nova versão e apague a pasta antiga. As suas configurações ficam em outro lugar e são mantidas.

#### Mapiah Multiwindow (experimental)
O Mapiah Multiwindow, experimental, disponível a partir da versão 1.7.0, mostra abas de arquivos em janelas próprias. Ele é instalado ao lado do Mapiah. Abrir várias janelas requer uma sessão Wayland: no X11 ele funciona com uma única janela, como o Mapiah. Em computadores ARM de 64 bits com Linux, ele está disponível a partir da versão 2.1.0, como Flatpak, deb, rpm ou tar.xz.

Um duplo clique em um arquivo do Therion continua abrindo o Mapiah, não o Mapiah Multiwindow.

* **Flatpak:**
  ```bash
  flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah_multiwindow.flatpakref
  ```
* **deb ou rpm**, a partir da versão 2.0.0: siga a [opção 3](#opção-3-instalação-do-pacote-deb-ou-rpm) com o arquivo cujo nome começa com `Mapiah-multiwindow-`. No passo 1, o Flatpak a remover é `org.mapiah.mapiah_multiwindow`. O comando que o abre é `mapiah-multiwindow`.
* **AUR**, a partir da versão 2.0.0: siga a [opção 4](#opção-4-instalação-pelo-aur-arch-linux) com o pacote `mapiah-multiwindow-bin`. O Flatpak a remover é `org.mapiah.mapiah_multiwindow`.
* **tar.xz**, a partir da versão 2.1.0: siga a [opção 5](#opção-5-extração-do-arquivo-tarxz) com o arquivo cujo nome começa com `Mapiah-multiwindow-`.

Instalado como deb, rpm, tar.xz ou pelo AUR, o Mapiah Multiwindow compartilha as configurações com o Mapiah instalado da mesma forma.

## MacOS
### Instalação do Therion no MacOS
Para instalar o Therion no MacOS, siga as instruções abaixo (adaptadas das disponíveis na página do repositório [homebrew-therion](https://github.com/ladislavb/homebrew-therion)).

Por favor abra o aplicativo Terminal e siga as instruções:
1. Instale as ferramentas de linha de comando
> xcode-select --install
2. Instale o Homebrew - http://brew.sh/
> /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
>
Teste a instalação com:
> brew update
> brew doctor
3. Instale o XQuartz
Se o seu macOS não contiver o servidor X11 (10.12 Sierra+), instale-o com o seguinte comando:
> brew install --cask xquartz
4. Instale o MacTeX
> brew install --cask mactex
5. Instale o tcl-tk e o bwidget
> brew install tcl-tk bwidget
6. Instale o Therion
> brew tap ladislavb/homebrew-therion
> brew install therion
7. Copiando Loch para /Applications
O Loch é instalado em <prefix>/opt/therion/loch.app/. Se você tiver uma versão mais antiga do Loch instalada em suas Aplicações, remova-a e copie a nova versão com:
> cp -R <prefix>/opt/therion/loch.app /Applications/loch.app
>
Substitua <prefix> por /usr/local para macOS Intel ou /opt/homebrew para Apple Silicon.
Após a instalação bem-sucedida, você deve ser capaz de:

    iniciar o XTherion digitando o comando xtherion na janela do Terminal
    executar o compilador Therion digitando o comando therion na janela do Terminal
    iniciar o visualizador Loch a partir do Launchpad

### Instalação do Mapiah no MacOS
O Mapiah requer o macOS 12 (Monterey) ou posterior.

1. Identifique a versão mais recente disponível do Mapiah na página de [lançamentos do Mapiah](https://github.com/rsevero/mapiah/releases).
2. Baixe o arquivo `.dmg` correspondente.
3. Abra o arquivo `.dmg` baixado e arraste o ícone do Mapiah para a pasta "Applications".
4. Execute o Mapiah a partir da pasta "Applications".
5. Abra no Mapiah o arquivo `cave.th2` dos dados de exemplo do Therion (veja seção "Primeira execução do Therion (teste)" abaixo).

O Mapiah ainda não é assinado com um certificado da Apple, por isso o macOS o bloqueia na primeira vez. Para permitir a execução, siga as [instruções da Apple](https://support.apple.com/pt-br/102445#openanyway).

## Windows
### Instalação do Therion no Windows
Baixe o instalador do Therion para Windows na página de [downloads do Therion](https://therion.speleo.sk/download.php) e siga as instruções do instalador.

### Instalação do Mapiah no Windows
1. Identifique a versão mais recente disponível do Mapiah na página de [lançamentos do Mapiah](https://github.com/rsevero/mapiah/releases).
2. Baixe o arquivo `.exe` para o seu computador:

   | Computador | Arquivo |
   |---|---|
   | Intel e AMD | `…-windows-x64.exe` |
   | ARM, como os que têm processador Snapdragon, a partir da versão 2.1.0 | `…-windows-arm64.exe` |
3. Execute o arquivo `.exe` baixado e siga as instruções do instalador.
4. Após a instalação, execute o Mapiah a partir do menu Iniciar.
5. Abra no Mapiah o arquivo `cave.th2` dos dados de exemplo do Therion (veja seção "Primeira execução do Therion (teste)" abaixo).

Para descobrir o tipo do seu computador, abra **Configurações → Sistema → Sobre** e veja _Tipo de sistema_.

Em computadores ARM com Windows 11, o arquivo para Intel e AMD também funciona, porém mais devagar. Se ele estiver instalado, o instalador para ARM o substitui e mantém as suas configurações.

O Mapiah para ARM precisa do runtime do Microsoft Visual C++. Se o seu computador não o tiver, o instalador o baixa da Microsoft e, por isso, precisa de conexão com a internet. Sem ela, instale você mesmo [o runtime](https://aka.ms/vc14/vc_redist.arm64.exe).

O Microsoft Defender às vezes acusa programas desconhecidos de serem maliciosos, por exemplo como [Bearfoos.A!ml](https://answers.microsoft.com/en-us/windows/forum/all/bearfoosaml-false-alarm/37707c6a-8222-44ad-a604-d75918dfb519) ou [Trojan:Win32/Wacatac.B!ml](https://github.com/flutter/flutter/issues/118430).

Se quiser ter mais segurança, verifique o instalador do Mapiah com um antivírus on-line antes de executá-lo.

## Primeira execução do Therion (teste)
Após instalar o Therion, você pode testá-lo com os [dados de exemplo](https://therion.speleo.sk/downloads/demo.zip) disponíveis na página web do Therion:
1. Baixe os dados de exemplo da página web do Therion e descompacte-os em algum lugar no disco rígido do seu computador.
2. Execute o XTherion (no Unix e MacOS X, digitando 'xtherion' na linha de comando; no Windows, há um atalho no menu Iniciar).
3. Abra o arquivo 'thconfig' do diretório de dados de exemplo.
4. Pressione 'F9' ou clique em 'compile' no menu para executar o Therion nos dados — você verá algumas mensagens do Therion, MetaPost e TeX.
5. Mapas em PDF e um modelo 3D serão criados no diretório de dados de exemplo.

## Atualização do Mapiah
Para atualizar o Mapiah, siga as mesmas instruções de instalação correspondentes ao seu sistema operacional, baixando a versão mais recente disponível na página de [lançamentos do Mapiah](https://github.com/rsevero/mapiah/releases).

No Windows, o instalador substitui a versão anterior e mantém as suas configurações. Se o Mapiah estava fixado na barra de tarefas em uma versão anterior à 2.0.0, fixe-o de novo.
