<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Observação: no macOS, use Command (⌘) onde aparece "Ctrl" abaixo. Alguns atalhos têm outras teclas nele: a ajuda dentro do Mapiah as mostra._

<!-- /keys-note -->

No macOS, Control+clique faz o que faz um clique com o botão direito, em todo o Mapiah. Para selecionar várias linhas, use Command+clique.

## Índice
- [Arquivos, ajuda e desfazer](#arquivos-ajuda-e-desfazer)
- [Zoom, mover a vista e exibição](#zoom-mover-a-vista-e-exibição)
- [Selecionar](#selecionar)
- [Desenhar](#desenhar)
- [Enquanto você desenha uma linha](#enquanto-você-desenha-uma-linha)
- [Editar a seleção](#editar-a-seleção)
- [Ordem de desenho](#ordem-de-desenho)
- [Opções](#opções)
- [Mover](#mover)
- [Redimensionar, rotacionar e espelhar](#redimensionar-rotacionar-e-espelhar)
- [Linhas e pontos de linha](#linhas-e-pontos-de-linha)
- [Croquis](#croquis)
- [Imagens](#imagens)
- [Árvore do projeto](#árvore-do-projeto)
- [Comandos do projeto](#comandos-do-projeto)
- [Desfazer comandos do projeto](#desfazer-comandos-do-projeto)
- [Modo texto](#modo-texto)
- [Pesquisar em arquivos de texto](#pesquisar-em-arquivos-de-texto)

## Arquivos, ajuda e desfazer

| Ação                                                      | Atalho                                                                                                               |
| --------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Abrir as configurações                                    | Ctrl+,                                                                                                               |
| Abrir o menu do botão direito                             | Shift+F10<!-- linux: Shift+F10 ou a tecla Menu --><!-- windows: Shift+F10 ou a tecla Menu --><!-- macos: ⌃Return --> |
| Abrir o menu _Mais ações_                                 | F10<!-- macos: — -->                                                                                                 |
| Abrir projeto/arquivo                                     | Ctrl+O ou Ctrl+Shift+O                                                                                               |
| Abrir um projeto e executar o Therion, sem projeto aberto | Ctrl+T                                                                                                               |
| Ajuda                                                     | F1<!-- macos: F1 ou ⌘? -->                                                                                           |
| Alternar entre área de desenho e modo texto (`.th2`)      | F2                                                                                                                   |
| Atalhos de teclado                                        | Ctrl+K<!-- linux: Ctrl+K ou Ctrl+? -->                                                                               |
| Desfazer                                                  | Ctrl+Z                                                                                                               |
| Executar o Therion                                        | T                                                                                                                    |
| Fechar a aba ativa                                        | Ctrl+W<!-- windows: Ctrl+W ou Ctrl+F4 -->                                                                            |
| Fechar _Pesquisar nos arquivos_                           | Esc                                                                                                                  |
| Ir para a aba anterior                                    | Ctrl+Shift+Tab<!-- macos: ⌃⇧Tab -->                                                                                  |
| Ir para a parte anterior da janela                        | Shift+F6                                                                                                             |
| Ir para a próxima aba                                     | Ctrl+Tab<!-- macos: ⌃Tab -->                                                                                         |
| Ir para a próxima parte da janela                         | F6                                                                                                                   |
| Localizar na página de ajuda aberta                       | Ctrl+F                                                                                                               |
| Mostrar a árvore do projeto por pasta ou pela estrutura   | Ctrl+Shift+B                                                                                                         |
| Novo projeto                                              | Ctrl+N                                                                                                               |
| Refazer                                                   | Ctrl+Shift+Z ou Ctrl+Y                                                                                               |
| Sair do Mapiah                                            | Ctrl+Q                                                                                                               |
| Salvar arquivo                                            | Ctrl+S                                                                                                               |
| Salvar arquivo como                                       | Ctrl+Shift+S                                                                                                         |
| Salvar todos os arquivos com alterações não salvas        | Ctrl+Shift+E                                                                                                         |
| Tela cheia, ativar e desativar                            | F11<!-- macos: ⌃⌘F -->                                                                                               |

Você pode manter pressionadas as teclas de alguns comandos para repeti-los: desfazer, refazer, aumentar e diminuir o zoom, avançar e recuar elementos, próxima aba e aba anterior, e próxima ocorrência e ocorrência anterior num texto. As setas que movem o que está selecionado também se repetem. Enquanto desenha uma linha, mantenha Backspace pressionado para excluir os últimos pontos dela, um a um. As configurações do seu sistema decidem a velocidade da repetição.

### Sem o mouse

**F6** vai de uma parte da janela para a próxima: a árvore do projeto, o desenho ou o texto da aba ativa e as janelas de opções abertas na área de desenho. **Shift+F6** volta.

Na árvore do projeto, escolha uma linha com as setas e pressione Enter para abri-la.

**Shift+F10<!-- macos: ⌃Return -->** faz o que faz um clique com o botão direito: abre o menu de uma linha da árvore ou de um texto, e as opções na área de desenho. Escolha um item com as setas e Enter, ou pressione Esc para fechar o menu.

## Zoom, mover a vista e exibição

| Ação                                                           | Atalho                    |
| -------------------------------------------------------------- | ------------------------- |
| Afastar                                                        | -, _ ou Ctrl+-            |
| Alternar ajuste                                                | Shift+S                   |
| Alternar lupa                                                  | Z                         |
| Alternar marcas de direção em linhas não selecionadas          | D                         |
| Aproximar                                                      | =, + ou Ctrl++            |
| Aproximar ou afastar                                           | Roda do mouse             |
| Desenhar um retângulo de zoom                                  | 5                         |
| Mover a vista na horizontal                                    | Shift+roda do mouse       |
| Mover a vista na vertical                                      | Ctrl+roda do mouse        |
| Mover a vista para a outra extremidade da linha selecionada    | E                         |
| Ocultar os elementos selecionados, ou mostrar todos os ocultos | Ctrl+H<!-- macos: ⇧⌘H --> |
| Zoom 1:1                                                       | 1 ou Ctrl+0               |
| Zoom na seleção                                                | 2                         |
| Zoom no arquivo                                                | 4                         |
| Zoom no croqui                                                 | 3                         |

## Selecionar

| Ação                                                                                    | Atalho            |
| --------------------------------------------------------------------------------------- | ----------------- |
| Acrescentar um elemento ou um ponto de linha à seleção, ou tirá-lo                      | Ctrl+clique       |
| Acrescentar à seleção o que está dentro de uma janela de seleção                        | Ctrl+arrastar     |
| Clicar na linha de borda de uma área: o mesmo, mantendo o resto da seleção              | Ctrl+Shift+clique |
| Clicar na linha de borda de uma área: selecionar a área, depois as linhas de borda dela | Shift+clique      |
| Desselecionar tudo                                                                      | Esc               |
| Ferramenta de seleção                                                                   | C                 |
| Selecionar tudo                                                                         | Ctrl+A            |

## Desenhar

| Ação                                                                      | Atalho |
| ------------------------------------------------------------------------- | ------ |
| Criar área                                                                | A      |
| Criar linha                                                               | L      |
| Criar linha à mão livre                                                   | F      |
| Criar linhas de conexão de mapa a partir dos pontos de corte selecionados | M      |
| Criar ponto                                                               | P      |
| Descartar a linha à mão livre, enquanto você arrasta                      | Esc    |
| Terminar a área                                                           | Enter  |

## Enquanto você desenha uma linha

| Ação                                                                                | Atalho                            |
| ----------------------------------------------------------------------------------- | --------------------------------- |
| Apagar a linha inacabada                                                            | Esc                               |
| Apagar o último ponto de linha                                                      | Del ou Backspace                  |
| Definir o próximo ponto de controle separadamente (_Cúbico suave do xTherion_)      | Alt, depois de começar a arrastar |
| Manter o ponto de controle espelhado à mesma distância (_Cúbico suave do xTherion_) | Ctrl+arrastar                     |
| Manter um ponto de controle em um múltiplo do ângulo preferencial                   | Shift+arrastar                    |
| Manter um ponto de linha em um múltiplo do ângulo preferencial                      | Shift+clique                      |
| Mover o último ponto de linha em 1 pixel de tela                                    | Alt+Seta                          |
| Mover o último ponto de linha em 10 pixels de tela                                  | Alt+Shift+Seta                    |
| Mover o último ponto de linha em 10 vezes o fator de ajuste                         | Shift+Seta                        |
| Mover o último ponto de linha pelo fator de ajuste                                  | Seta                              |
| Terminar a linha                                                                    | Enter                             |
| Tornar curvo o último segmento de linha                                             | Shift+U                           |
| Tornar reto o último segmento de linha                                              | Shift+L                           |

## Editar a seleção

| Ação                                             | Atalho           |
| ------------------------------------------------ | ---------------- |
| Apagar elementos ou pontos de linha selecionados | Del ou Backspace |
| Colar elementos                                  | Ctrl+V           |
| Copiar elementos selecionados                    | Ctrl+C           |
| Duplicar elementos selecionados                  | Ctrl+D           |
| Mesclar áreas                                    | Ctrl+Shift+A     |
| Recortar elementos selecionados                  | Ctrl+X           |

## Ordem de desenho

| Ação                                        | Atalho                          |
| ------------------------------------------- | ------------------------------- |
| Avançar elementos selecionados              | Ctrl+] ou Page Up               |
| Enviar elementos selecionados para trás     | Ctrl+Shift+[ ou Shift+Page Down |
| Recuar elementos selecionados               | Ctrl+[ ou Page Down             |
| Trazer elementos selecionados para a frente | Ctrl+Shift+] ou Shift+Page Up   |

## Opções

| Ação                                                         | Atalho                        |
| ------------------------------------------------------------ | ----------------------------- |
| Abrir as opções dos elementos selecionados                   | O                             |
| Abrir as opções padrão, sem nada selecionado                 | O                             |
| Alternar a opção de borda das linhas de declive selecionadas | Ctrl+B                        |
| Alternar a opção de fechamento das linhas selecionadas       | Shift+C                       |
| Alternar a opção de inversão das linhas selecionadas         | R                             |
| Alternar a opção de visibilidade                             | V                             |
| Definir o azimute em passos de 15°, na bússola               | Ctrl+clique ou Ctrl+arrastar  |
| Definir uma opção também em tipos que não a aceitam          | Ctrl+clique no valor da opção |
| Fechar as janelas de opções                                  | Esc                           |

## Mover

Estes atalhos movem os elementos, pontos de linha, pontos de controle ou imagem selecionados.

| Ação                                       | Atalho         |
| ------------------------------------------ | -------------- |
| Mover 1 pixel de tela                      | Alt+Seta       |
| Mover 10 pixels de tela                    | Alt+Shift+Seta |
| Mover 10 vezes o fator de ajuste           | Shift+Seta     |
| Mover de qualquer lugar da área de desenho | Alt+arrastar   |
| Mover pelo fator de ajuste                 | Seta           |
| Mover sem ajuste                           | Shift+arrastar |
| Mover só na horizontal ou na vertical      | Ctrl+arrastar  |

## Redimensionar, rotacionar e espelhar

Estes atalhos funcionam em uma imagem no modo de transformação. Também funcionam nos elementos selecionados, com a configuração _Ativar transformações de elementos_ ligada.

Para rotacionar, clique antes na imagem ou nos elementos selecionados.

| Ação                                                      | Atalho                           |
| --------------------------------------------------------- | -------------------------------- |
| Espelhar na horizontal                                    | Alt+M                            |
| Espelhar na horizontal, enquanto você rotaciona elementos | H                                |
| Espelhar na vertical                                      | Ctrl+M<!-- macos: ⇧⌘M -->        |
| Espelhar na vertical, enquanto você rotaciona elementos   | V                                |
| Redimensionar                                             | Arrastar uma alça                |
| Redimensionar a partir do centro para os dois lados       | Alt+arrastar uma alça            |
| Redimensionar com as mesmas proporções                    | Shift+arrastar uma alça          |
| Redimensionar com um controle mais fino                   | Ctrl+arrastar uma alça           |
| Rotacionar                                                | Arrastar uma alça de canto       |
| Rotacionar com o canto oposto no lugar                    | Shift+arrastar uma alça de canto |
| Rotacionar em passos do ângulo preferencial               | Ctrl+arrastar uma alça de canto  |

## Linhas e pontos de linha

| Ação                                                                               | Atalho                    |
| ---------------------------------------------------------------------------------- | ------------------------- |
| Acrescentar um ponto de linha entre os selecionados                                | /                         |
| Alternar suavização                                                                | S                         |
| Converter segmentos de linha em curvas Bézier                                      | J                         |
| Converter segmentos de linha em retos                                              | Shift+J                   |
| Curvar um segmento de linha Bézier, na edição de linha                             | Arrastar a curva          |
| Definir também a `orientation`, ao arrastar a seta de um ponto de linha de declive | Ctrl+arrastar             |
| Definir também o `l-size`, ao arrastar a seta de um ponto de linha de declive      | Alt+arrastar              |
| Desselecionar todos os pontos de linha, na edição de linha                         | Esc                       |
| Dividir as linhas selecionadas nos cruzamentos                                     | Ctrl+Shift+X              |
| Dividir linhas nos pontos de linha selecionados                                    | Ctrl+P                    |
| Editar a linha em que você clica duas vezes                                        | Clique duplo              |
| Editar a linha selecionada                                                         | N                         |
| Juntar linhas em extremidades coincidentes                                         | Ctrl+J<!-- macos: ⇧⌘J --> |
| Sair da edição de linha, sem ponto de linha selecionado                            | Esc                       |
| Simplificar linhas                                                                 | Ctrl+L                    |
| Simplificar linhas interativamente                                                 | Ctrl+Shift+I              |
| Simplificar linhas, forçando curvas Bézier                                         | B                         |
| Simplificar linhas, forçando segmentos retos                                       | Shift+B                   |

## Croquis

| Ação                                | Atalho     |
| ----------------------------------- | ---------- |
| Criar croqui                        | K          |
| Ir para o próximo croqui            | Alt+K      |
| Mudar o croqui ativo para o clicado | Alt+clique |

## Imagens

| Ação                                | Atalho                    |
| ----------------------------------- | ------------------------- |
| Abrir a lista de imagens            | Alt+I                     |
| Adicionar imagem                    | I                         |
| Mostrar ou ocultar todas as grades  | Ctrl+G<!-- macos: ⌥⌘G --> |
| Mostrar ou ocultar todas as imagens | Ctrl+I                    |

## Árvore do projeto

| Ação                                                   | Atalho       |
| ------------------------------------------------------ | ------------ |
| Expandir ou recolher o croqui ativo                    | Shift+K      |
| Expandir ou recolher todos os croquis do arquivo ativo | Alt+Shift+K  |
| Selecionar ou desselecionar um elemento ou croqui      | Ctrl+clique  |
| Selecionar um intervalo de elementos                   | Shift+clique |

## Comandos do projeto

Estes atalhos funcionam em qualquer parte da janela, também enquanto você edita um texto ou um desenho. Eles precisam de um projeto aberto.

Cada um abre o diálogo do comando. O que já vem preenchido, ou é sugerido primeiro, depende de onde você está:

* **Na árvore do projeto**, com o foco nela: a linha com o foco.
* **Num desenho:** os elementos ou croquis selecionados.
* **No texto de um arquivo `.th`:** a topografia, a poligonal ou o croqui em volta do cursor.

No diálogo, você sempre pode escolher outra coisa.

* _Juntar_ começa com os pontos e linhas selecionados, ou com os croquis selecionados.
* _Renomear base_ começa com a base do ponto selecionado.
* _Renomear croqui_ num desenho começa com o croqui selecionado ou, sem nenhum, com o croqui ativo.
* _Renomear arquivo_ renomeia o arquivo da linha com o foco ou, sem nenhuma, o arquivo da aba ativa. O arquivo deve fazer parte do projeto.
* _Joins_ e _Sistemas de coordenadas_ são sempre do projeto inteiro.

| Ação                    | Atalho                          |
| ----------------------- | ------------------------------- |
| Equiparar bases         | Ctrl+E                          |
| Fixar base              | Ctrl+Shift+D                    |
| Joins                   | Ctrl+Shift+K                    |
| Juntar                  | Ctrl+Shift+J<!-- macos: ⌥⌘J --> |
| Renomear arquivo        | Ctrl+Shift+N                    |
| Renomear base           | Ctrl+Shift+R                    |
| Renomear croqui         | Ctrl+Shift+P                    |
| Renomear topografia     | Ctrl+Shift+Y                    |
| Sistemas de coordenadas | Ctrl+Shift+C                    |

## Desfazer comandos do projeto

Estes atalhos funcionam com o foco na árvore do projeto, ou sem nenhum arquivo aberto.

| Ação                                 | Atalho                 |
| ------------------------------------ | ---------------------- |
| Desfazer o último comando do projeto | Ctrl+Z                 |
| Refazer o último comando do projeto  | Ctrl+Shift+Z ou Ctrl+Y |

## Modo texto

Estes atalhos funcionam no texto de um arquivo de configuração, de um arquivo `.th` ou de um arquivo `.th2` no modo texto.

Em um arquivo `.th2`, Ctrl+Z e Ctrl+Shift+Z desfazem e refazem as suas edições do texto e depois passam para as alterações feitas na área de desenho. Na área de desenho, eles também passam pelas suas edições do texto.

| Ação                                                | Atalho                          |
| --------------------------------------------------- | ------------------------------- |
| Alternar comentário das linhas selecionadas         | Ctrl+/                          |
| Aumentar o recuo das linhas selecionadas            | Tab                             |
| Desfazer a última edição do texto                   | Ctrl+Z                          |
| Diminuir o recuo das linhas selecionadas            | Shift+Tab                       |
| Fechar a barra de localizar                         | Esc                             |
| Inserir a sugestão de autocompletar destacada       | Enter ou Tab                    |
| Ir para a ocorrência anterior                       | Shift+F3<!-- macos: ⇧⌘G -->     |
| Ir para a próxima ocorrência                        | F3<!-- macos: ⌘G -->            |
| Ir para a próxima ocorrência, no campo de localizar | Enter                           |
| Localizar no arquivo de texto ativo                 | Ctrl+F                          |
| Mostrar sugestões de autocompletar                  | Ctrl+Espaço<!-- macos: ⌥Esc --> |
| Refazer a última edição desfeita do texto           | Ctrl+Shift+Z ou Ctrl+Y          |
| Salvar o arquivo de texto ativo                     | Ctrl+S                          |
| Substituir no arquivo de texto ativo                | Ctrl+H<!-- macos: ⌥⌘F -->       |

## Pesquisar em arquivos de texto

* **Ctrl+F** pesquisa no texto da aba ativa, também em um arquivo `.th2` no modo texto. F3<!-- macos: ⌘G --> e Shift+F3<!-- macos: ⇧⌘G --> vão para a próxima ocorrência e para a anterior.
* **Ctrl+H<!-- macos: ⌥⌘F -->** abre também o campo do texto novo. Na área de desenho, Ctrl+H<!-- macos: ⇧⌘H --> oculta elementos.
* **Ctrl+Shift+F** abre _Pesquisar nos arquivos_ na árvore do projeto, para pesquisar em vários arquivos de uma vez. Ele nunca pesquisa em arquivos `.th2`, nem no modo texto. Esc volta para a árvore do projeto.

### Em quais arquivos se pesquisa

* _Abas de texto abertas_: os arquivos de configuração e `.th` abertos em abas.
* _Arquivos do projeto_: todos os arquivos de configuração e `.th` do projeto que podem ser gravados, abertos ou não.

Clique em uma ocorrência para abrir o arquivo com ela selecionada. Se o arquivo mudou desde a pesquisa, o Mapiah pesquisa de novo e seleciona a ocorrência mais próxima.

### Substituir em vários arquivos

_Substituir todas_ mostra quantas ocorrências e arquivos vão mudar, e pergunta antes de começar. Depois, substitui o texto e salva os arquivos.

Para desfazer, pressione Ctrl+Z em um dos arquivos. O Mapiah pergunta se deve desfazer em todos ou só nele. Os arquivos desfeitos ficam então com alterações não salvas: salve-os para terminar.

Um arquivo aberto que não faz parte do projeto é marcado como _Somente pesquisa_. Você pode ir até as ocorrências dele, mas _Substituir todas_ nunca o altera nem o salva.
