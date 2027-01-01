<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Observação: no macOS, use Command (⌘) onde aparece "Ctrl" abaixo. Alguns atalhos têm outras teclas nele: a ajuda dentro do Mapiah as mostra._

<!-- /keys-note -->

_Os menus mostram o atalho de cada item à sua direita._

No macOS, Control+clique faz o que faz um clique com o botão direito, em todo o Mapiah. Para selecionar várias linhas, use Command+clique.

## Índice
- [Projetos e arquivos](#projetos-e-arquivos)
- [Comandos do projeto](#comandos-do-projeto)
- [Desfazer comandos do projeto](#desfazer-comandos-do-projeto)
- [Editor de texto](#editor-de-texto)
- [Diálogos](#diálogos)
- [Diálogos dos comandos do projeto](#diálogos-dos-comandos-do-projeto)
- [Arquivos não incluídos no projeto](#arquivos-não-incluídos-no-projeto)
- [Diálogo Executar Therion](#diálogo-executar-therion)

## Projetos e arquivos

| Ação                                                      | Atalho                                                                                                               |
| --------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Abrir as configurações                                    | Ctrl+,                                                                                                               |
| Abrir o menu do botão direito                             | Shift+F10<!-- linux: Shift+F10 ou a tecla Menu --><!-- windows: Shift+F10 ou a tecla Menu --><!-- macos: ⌃Return --> |
| Abrir o menu _Mais ações_                                 | F10<!-- macos: — -->                                                                                                 |
| Abrir projeto/arquivo                                     | Ctrl+O ou Ctrl+Shift+O                                                                                               |
| Abrir um projeto e executar o Therion, sem projeto aberto | Ctrl+T                                                                                                               |
| Ajuda                                                     | F1<!-- macos: F1 ou ⌘? -->                                                                                           |
| Atalhos de teclado                                        | Ctrl+K<!-- linux: Ctrl+K ou Ctrl+? -->                                                                               |
| Executar o Therion no projeto aberto                      | T                                                                                                                    |
| Fechar a aba ativa                                        | Ctrl+W<!-- windows: Ctrl+W ou Ctrl+F4 -->                                                                            |
| Fechar _Pesquisar nos arquivos_                           | Esc                                                                                                                  |
| Ir para a aba anterior                                    | Ctrl+Shift+Tab<!-- macos: ⌃⇧Tab -->                                                                                  |
| Ir para a parte anterior da janela                        | Shift+F6                                                                                                             |
| Ir para a próxima aba                                     | Ctrl+Tab<!-- macos: ⌃Tab -->                                                                                         |
| Ir para a próxima parte da janela                         | F6                                                                                                                   |
| Localizar na página de ajuda aberta                       | Ctrl+F                                                                                                               |
| Mostrar a árvore do projeto por pasta ou pela estrutura   | Ctrl+Shift+B                                                                                                         |
| Novo projeto                                              | Ctrl+N                                                                                                               |
| Pesquisar em todos os arquivos do projeto                 | Ctrl+Shift+F                                                                                                         |
| Sair do Mapiah                                            | Ctrl+Q                                                                                                               |
| Salvar o arquivo ativo                                    | Ctrl+S                                                                                                               |
| Salvar o arquivo ativo com outro nome                     | Ctrl+Shift+S                                                                                                         |
| Salvar todos os arquivos com alterações não salvas        | Ctrl+Shift+E                                                                                                         |
| Tela cheia, ativar e desativar                            | F11<!-- macos: ⌃⌘F -->                                                                                               |

### Sem o mouse

**F6** vai de uma parte da janela para a próxima: a árvore do projeto, o desenho ou o texto da aba ativa e as janelas de opções abertas na área de desenho. **Shift+F6** volta.

Na árvore do projeto, escolha uma linha com as setas e pressione Enter para abri-la.

**Shift+F10<!-- macos: ⌃Return -->** faz o que faz um clique com o botão direito: abre o menu de uma linha da árvore ou de um texto, e as opções na área de desenho. Escolha um item com as setas e Enter, ou pressione Esc para fechar o menu.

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

## Editor de texto

Estes atalhos funcionam no texto de um arquivo de configuração, de um arquivo `.th` ou de um arquivo `.th2` no modo texto.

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

## Diálogos

Estes atalhos funcionam em todos os diálogos, nas configurações e nas janelas de opções da área de desenho.

| Ação                   | Atalho                       |
| ---------------------- | ---------------------------- |
| Acionar o botão padrão | Enter                        |
| Cancelar               | Esc<!-- macos: Esc ou ⌘. --> |

O botão padrão é o principal, como _Salvar_ ou _Criar_. Ele é outro só quando o botão principal faz algo que não pode ser desfeito. No diálogo _Substituir todas_, por exemplo, ele é _Cancelar_.

Se outro botão estiver com o foco, Enter aciona esse botão.

## Diálogos dos comandos do projeto

Estes atalhos funcionam nos diálogos de _Equiparar bases_, _Fixar base_, _Juntar_, _Joins_, _Renomear arquivo_, _Renomear base_, _Renomear croqui_, _Renomear topografia_ e _Sistemas de coordenadas_.

| Ação                                        | Atalho                  |
| ------------------------------------------- | ----------------------- |
| Escolher a sugestão destacada               | Enter                   |
| Fechar o diálogo                            | Esc                     |
| Ir para a sugestão seguinte ou anterior     | Para baixo ou Para cima |
| Renomear, no campo _Novo nome_ ou _Novo ID_ | Enter                   |

## Arquivos não incluídos no projeto

Estes atalhos funcionam na árvore do projeto.

| Ação                                         | Atalho       |
| -------------------------------------------- | ------------ |
| Acrescentar um arquivo à seleção, ou tirá-lo | Ctrl+clique  |
| Selecionar um intervalo de arquivos          | Shift+clique |

## Diálogo Executar Therion

| Ação                   | Atalho |
| ---------------------- | ------ |
| Abrir arquivos gerados | O      |
| Fechar o diálogo       | Esc    |
| Reexecutar Therion     | T      |
