<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
É aqui que você edita os seus desenhos, os arquivos `.th2`.

<!-- keys-note -->

_Observação: no macOS, use Command (⌘) onde aparece "Ctrl" abaixo. Alguns atalhos têm outras teclas nele: a ajuda dentro do Mapiah as mostra._

<!-- /keys-note -->

No macOS, Control+clique faz o que faz um clique com o botão direito, em todo o Mapiah. Para selecionar várias linhas, use Command+clique.

## Índice
- [Índice](#índice)
- [Sequência do desenho](#sequência-do-desenho)
- [Barra superior](#barra-superior)
- [Abas de arquivo](#abas-de-arquivo)
  - [Abas em janelas próprias](#abas-em-janelas-próprias)
- [Janela de edição](#janela-de-edição)
  - [Canto superior direito](#canto-superior-direito)
  - [Canto inferior direito](#canto-inferior-direito)
  - [Lupa](#lupa)
- [Imagens](#imagens)
  - [A lista de imagens](#a-lista-de-imagens)
  - [Visibilidade da imagem](#visibilidade-da-imagem)
  - [Visibilidade da grade](#visibilidade-da-grade)
  - [Contornos das passagens](#contornos-das-passagens)
  - [Modo de transformação da imagem](#modo-de-transformação-da-imagem)
  - [Movimento da imagem](#movimento-da-imagem)
  - [Redimensionamento da imagem](#redimensionamento-da-imagem)
  - [Rotação da imagem](#rotação-da-imagem)
  - [Reordenação de imagens](#reordenação-de-imagens)
  - [Arquivos SVG](#arquivos-svg)
- [Croquis](#croquis)
  - [Visibilidade do croqui](#visibilidade-do-croqui)
  - [Reordenação de croquis](#reordenação-de-croquis)
- [Selecionando elementos](#selecionando-elementos)
  - [Áreas e as suas linhas de borda](#áreas-e-as-suas-linhas-de-borda)
- [Desenhando pontos](#desenhando-pontos)
  - [Bases](#bases)
- [Desenhando linhas](#desenhando-linhas)
  - [Como arrastar faz uma curva](#como-arrastar-faz-uma-curva)
  - [Linhas à mão livre](#linhas-à-mão-livre)
  - [Conexão de mapa](#conexão-de-mapa)
- [Edição de linha](#edição-de-linha)
- [Simplificar linhas](#simplificar-linhas)
  - [Métodos de simplificação](#métodos-de-simplificação)
  - [Simplificar com uma prévia](#simplificar-com-uma-prévia)
  - [Como as linhas são simplificadas](#como-as-linhas-são-simplificadas)
- [Converter segmentos de linha](#converter-segmentos-de-linha)
- [Dividir linha nos pontos selecionados](#dividir-linha-nos-pontos-selecionados)
- [Dividir linhas em cruzamentos](#dividir-linhas-em-cruzamentos)
- [Juntar linhas em extremidades coincidentes](#juntar-linhas-em-extremidades-coincidentes)
- [Desenhando áreas](#desenhando-áreas)
- [Mesclar áreas](#mesclar-áreas)
- [Operações com elementos](#operações-com-elementos)
  - [Copiar e colar](#copiar-e-colar)
  - [Recortar](#recortar)
  - [Duplicar](#duplicar)
  - [Criar IDs](#criar-ids)
- [Opções do elemento](#opções-do-elemento)
  - [Fechar uma linha](#fechar-uma-linha)
  - [Esboços de um croqui](#esboços-de-um-croqui)
  - [Opções em uma janela própria](#opções-em-uma-janela-própria)
- [Opções padrão](#opções-padrão)
- [Juntar](#juntar)
- [Modificadores de arrasto](#modificadores-de-arrasto)
  - [Mover com o mouse](#mover-com-o-mouse)
  - [Mover com o teclado](#mover-com-o-teclado)
  - [Redimensionar, rotacionar e espelhar elementos](#redimensionar-rotacionar-e-espelhar-elementos)
- [Esconder elementos](#esconder-elementos)
- [Pesquisar e selecionar](#pesquisar-e-selecionar)
  - [Critérios](#critérios)
- [Ajuste](#ajuste)
- [Zoom e pan](#zoom-e-pan)
  - [Digitar o zoom](#digitar-o-zoom)
  - [Ir para a outra ponta de uma linha](#ir-para-a-outra-ponta-de-uma-linha)
  - [Usar um trackpad](#usar-um-trackpad)
- [Salvar](#salvar)
  - [Formato original do arquivo](#formato-original-do-arquivo)
  - [Linhas inúteis](#linhas-inúteis)
- [Ordem de desenho e árvore de elementos](#ordem-de-desenho-e-árvore-de-elementos)
  - [O que as linhas da árvore mostram](#o-que-as-linhas-da-árvore-mostram)
  - [Selecionar elementos na árvore](#selecionar-elementos-na-árvore)
  - [Como a ordem funciona](#como-a-ordem-funciona)
  - [Mudar a ordem](#mudar-a-ordem)
- [Editor de texto do projeto](#editor-de-texto-do-projeto)
  - [Desfazer e reverter](#desfazer-e-reverter)
  - [Localizar e substituir](#localizar-e-substituir)
  - [Autocompletar](#autocompletar)
  - [Comentar linhas](#comentar-linhas)
  - [Problemas no texto](#problemas-no-texto)
  - [Régua de visão geral](#régua-de-visão-geral)
- [Modo texto](#modo-texto)
  - [Se o texto tem problemas](#se-o-texto-tem-problemas)
  - [Marcadores](#marcadores)
  - [Cursor e seleção](#cursor-e-seleção)
  - [Desfazer e salvar](#desfazer-e-salvar)
  - [Localizar, comentar e outras ferramentas](#localizar-comentar-e-outras-ferramentas)
  - [Autocompletar no modo texto](#autocompletar-no-modo-texto)
  - [A árvore do projeto no modo texto](#a-árvore-do-projeto-no-modo-texto)
  - [Detalhes](#detalhes)
- [Arquivos com problemas](#arquivos-com-problemas)
  - [Encontrar os erros](#encontrar-os-erros)
  - [Corrigir o arquivo no Mapiah](#corrigir-o-arquivo-no-mapiah)
  - [Corrigir o arquivo em outro programa](#corrigir-o-arquivo-em-outro-programa)
  - [Arquivos com problemas e o Therion](#arquivos-com-problemas-e-o-therion)
  - [Arquivos com avisos](#arquivos-com-avisos)

## Sequência do desenho

Um desenho normalmente é feito nesta ordem:

1. Adicione uma [imagem](#imagens) para desenhar sobre ela (I).
2. Adicione um [croqui](#croquis) (K).
3. Desenhe os [pontos](#desenhando-pontos) (P), começando pelas [bases](#bases).
4. Desenhe as [linhas](#desenhando-linhas), à mão livre (F) ou ponto a ponto (L).
5. Desenhe as [áreas](#desenhando-áreas) (A).

A imagem é opcional.

Pontos, linhas e áreas ficam sempre dentro de um croqui. Se o arquivo não tem nenhum, o Mapiah pede para você criar um quando você começa a desenhar. Se ele já tem um, pule o passo 2.

As áreas vêm por último porque as linhas são as bordas delas.

Você pode voltar a qualquer passo a qualquer momento.

## Barra superior

* ![Ícone salvar](assets/help/images/iconSave.png "Salvar") _Salvar_ (Ctrl+S): salva o arquivo da aba ativa. Só fica habilitado quando há alterações a salvar.
* ![Ícone salvar como](assets/help/images/iconSaveAs.png "Salvar como") _Salvar como_ (Ctrl+Shift+S): salva o arquivo ativo com outro nome.
* _Salvar todos_ (Ctrl+Shift+E): salva todos os arquivos com alterações não salvas. Só aparece enquanto há algum.
* ![Ícone executar Therion](assets/help/images/iconRunTherion.png "Executar Therion") _Executar Therion_ (T): executa o Therion no projeto aberto. Fica desabilitado sem um projeto que tenha arquivo de configuração, e enquanto a aba ativa for um arquivo fora do projeto.
* ![Ícone configurações](assets/help/images/iconSettings.png "Configurações") _Configurações_ (Ctrl+,): abre as configurações do Mapiah.
* ![Ícone atalhos de teclado](assets/help/images/iconKeyboardShortcuts.png "Atalhos de teclado") _Atalhos de teclado_ (Ctrl+K): mostra os atalhos do editor de desenho ou, quando não há nenhum arquivo aberto, os da página principal.
* ![Ícone ajuda](assets/help/images/iconHelp.png "Ajuda") _Ajuda_ (F1): mostra esta página ou, quando não há nenhum arquivo aberto, a ajuda da página principal.
* ![Ícone sobre](assets/help/images/iconAbout.png "Sobre o Mapiah") _Sobre o Mapiah_: mostra a versão do Mapiah e outras informações.

Numa janela estreita, tudo isso fica no menu _Mais ações_.

Para mostrar o Mapiah em tela cheia, pressione F11<!-- macos: ⌃⌘F -->. Pressione de novo para voltar.

Para localizar um texto nesta página, ou em qualquer outra página de ajuda, pressione Ctrl+F.

Para abrir um projeto ou um arquivo, pressione Ctrl+O. Sem projeto aberto, você também pode usar os botões da árvore do projeto.

## Abas de arquivo

Cada arquivo aberto tem uma aba no topo da janela. A ativa fica destacada.

* **Mudar para um arquivo**: clique na aba dele, ou pressione Ctrl+Tab<!-- macos: ⌃Tab --> para a próxima e Ctrl+Shift+Tab<!-- macos: ⌃⇧Tab --> para a anterior. Cada arquivo mantém o seu estado, então você pode ir de um a outro sem perder o seu trabalho.
* **Fechar um arquivo**: clique no **X** da aba dele, ou pressione Ctrl+W para a ativa.
* **Mudar a codificação de um arquivo `.th2`**: clique no botão _Propriedades do arquivo_ da aba dele.
* **Rolar as abas**: arraste-as para os lados, quando não cabem todas.
* **Ver o caminho completo de um arquivo**: deixe o ponteiro sobre o nome dele.
* **Copiar o caminho de um arquivo**: clique na aba dele com o botão direito e escolha _Copiar caminho_.
* **Encontrar um arquivo no disco**: clique na aba dele com o botão direito e escolha _Abrir a pasta do arquivo_.

O ícone antes do nome mostra o tipo do arquivo, como na árvore do projeto:

* um lápis: um arquivo `.th2`, um desenho;
* uma folha de texto: um arquivo `.th`;
* uma engrenagem: um arquivo de configuração, como o `thconfig`.

Quando você fecha um arquivo com alterações não salvas, o Mapiah pergunta antes:

* _Salvar_ salva as alterações e fecha a aba. Para um arquivo novo, você escolhe o nome.
* _Não salvar_ descarta as alterações e fecha a aba.
* _Cancelar_ mantém a aba aberta.

Se o arquivo não puder ser salvo, ou se você cancelar a escolha do nome, a aba continua aberta.

### Abas em janelas próprias

Isto só existe no Mapiah Multiwindow, um build experimental instalado ao lado do Mapiah normal.

Para mover uma aba para uma nova janela, clique nela com o botão direito e escolha _Mover para nova janela_, ou arraste-a para fora da janela.

O mesmo menu move uma aba entre janelas já abertas:

* _Mover para a janela principal_ a leva de volta para a janela principal.
* _Mover para a janela ▸_ lista as outras janelas.

Fechar uma janela secundária fecha as suas abas. O Mapiah pergunta antes sobre os arquivos com alterações não salvas. Fechar a janela principal encerra o Mapiah.

No Linux, isto precisa de uma sessão Wayland. No X11, o Mapiah Multiwindow funciona com uma só janela.

## Janela de edição

A área de desenho mostra o desenho. Os botões dela ficam nos cantos superior direito e inferior direito. Também aparecem botões para a seleção ou a ferramenta atual, como _Simplificar linhas_ quando uma linha está selecionada.

### Canto superior direito

A primeira fileira tem as ações sobre o desenho:

* ![Botão pesquisar](assets/help/images/buttonSearch.png "Pesquisar") _Pesquisar e selecionar_: encontra elementos pelas suas características (veja [Pesquisar e selecionar](#pesquisar-e-selecionar)).
* ![Botão apagar](assets/help/images/buttonDelete.png "Apagar") _Apagar_ (Del ou Backspace): apaga os elementos selecionados.
* ![Botão desfazer](assets/help/images/buttonUndo.png "Desfazer") _Desfazer_ (Ctrl+Z): desfaz a última alteração.
* ![Botão refazer](assets/help/images/buttonRedo.png "Refazer") _Refazer_ (Ctrl+Shift+Z): refaz a última alteração desfeita.

A segunda fileira tem a visualização e os auxílios de edição:

* _Texto_ (F2): mostra o arquivo como texto (veja [Modo texto](#modo-texto)).
* ![Botão lupa](assets/help/images/buttonLoupe.png "Lupa") _Alternar lupa_ (Z): mostra ou oculta a lupa (veja [Lupa](#lupa)).
* _Alternar marcas de direção em linhas não selecionadas_ (D): mostra ou oculta as marcas de direção das linhas que não estão selecionadas. É o mesmo que a configuração _Mostrar marcas de direção em linhas não selecionadas_.
* ![Botão Ajustar a pontos](assets/help/images/buttonSnap.png "Ajustar a pontos") _Ajustar a pontos_: abre as opções de ajuste (veja [Ajuste](#ajuste)).
* _Opções padrão_ (O, sem nada selecionado): define as opções que os novos elementos recebem (veja [Opções padrão](#opções-padrão)).

**Desfazer nunca perde alterações.** Se você desfaz algumas alterações e depois faz uma nova, as desfeitas não são perdidas: continue pressionando Ctrl+Z para voltar também por elas.

**Desfazer e refazer selecionam o que alteraram**, inclusive os elementos que trazem de volta. Se estiver em outro croqui, ele passa a ser o ativo. Elementos ocultos não são selecionados.

Durante a edição de uma linha, a edição continua se só essa linha foi alterada. Os pontos de linha que mudaram ficam selecionados.

**As edições do texto também são desfeitas aqui**, uma por vez (veja [Desfazer e salvar](#desfazer-e-salvar)).

**Comandos do projeto podem ser desfeitos em todos os arquivos deles.** Quando Ctrl+Z chega a um que alterou vários arquivos, como _Renomear base…_, o Mapiah pergunta se deve desfazê-lo em todos ou só neste.

**Salvar mantém o histórico de desfazer.** Você pode desfazer alterações feitas antes de salvar. O arquivo fica então com alterações não salvas, até você refazê-las ou salvá-lo de novo.

**Recarregar o arquivo ou fechar a aba dele limpa o histórico de desfazer.** Em um projeto, fechar a aba mantém o histórico se o arquivo não tem alterações não salvas e a linha dele na árvore do projeto está expandida.

### Canto inferior direito

* ![Botão imagens](assets/help/images/buttonImages.png "Imagens") _Alterar imagem_ (Alt+I): abre a lista de imagens (veja [Imagens](#imagens)).
* ![Botão selecionar elemento](assets/help/images/buttonSelectElement.png "Selecionar elemento") _Selecionar_ (C): seleciona elementos (veja [Selecionando elementos](#selecionando-elementos)).
* ![Botão editar linha](assets/help/images/buttonLineEdit.png "Editar linha") _Editar linha_ (N): edita os pontos de uma linha (veja [Edição de linha](#edição-de-linha)).
* ![Botão adicionar elemento](assets/help/images/buttonAddElement.png "Adicionar elemento") _Criar elemento_: deixe o ponteiro sobre ele para ver os botões abaixo.
  * ![Botão adicionar ponto](assets/help/images/buttonAddPoint.png "Adicionar ponto") _Criar ponto_ (P): veja [Desenhando pontos](#desenhando-pontos).
  * ![Botão adicionar linha à mão livre](assets/help/images/buttonAddFreehandLine.png "Adicionar linha à mão livre") _Criar linha à mão livre_ (F): veja [Linhas à mão livre](#linhas-à-mão-livre).
  * ![Botão adicionar linha](assets/help/images/buttonAddLine.png "Adicionar linha") _Criar linha_ (L): veja [Desenhando linhas](#desenhando-linhas).
  * ![Botão adicionar área](assets/help/images/buttonAddArea.png "Adicionar área") _Criar área_ (A): veja [Desenhando áreas](#desenhando-áreas).
  * _Adicionar imagem_ (I) e _Adicionar croqui_ (K).
* ![Botão opções de zoom](assets/help/images/buttonZoomOptions.png "Opções de zoom") _Opções de zoom_: deixe o ponteiro sobre ele para ver os botões de zoom (veja [Zoom e pan](#zoom-e-pan)).

Os últimos tipos que você usou também têm botões próprios. Clique em um para criar um elemento daquele tipo. Para ocultar esses botões, desligue a configuração _Mostrar botões dos últimos tipos PLA usados_.

### Lupa

A lupa mostra o desenho ampliado em volta do ponteiro, enquanto ele está sobre a área de desenho. No início ela fica no canto inferior esquerdo, acima da barra de escala.

* **Mover a lupa**: arraste a aba na borda superior dela. O Mapiah lembra o lugar.
* **Devolver a lupa ao canto**: clique duas vezes na aba dela.
* **Ligar ou desligar**: pressione Z, ou clique no botão dela no canto superior direito.

Cliques e arrastos sobre a lupa agem no desenho embaixo dela.

Duas configurações também a controlam: _Mostrar lupa_ e _Ampliação da lupa_.

## Imagens

Você pode colocar imagens embaixo do desenho, para desenhar sobre elas:

* **XVI**: topografias exportadas pelo Therion e por outros programas, com visadas, bases e uma grade;
* **imagens raster**, como croquis digitalizados;
* **imagens SVG**. Estas só aparecem no Mapiah, já que o XTherion não as tem.

Para adicionar uma, pressione I, ou clique em _Adicionar imagem_ na lista de imagens. O Mapiah então muda o zoom para mostrar o desenho inteiro, com a nova imagem.

### A lista de imagens

Pressione Alt+I, ou clique em _Alterar imagem_ no canto inferior direito. Cada imagem tem:

* uma caixa de seleção para mostrá-la ou ocultá-la;
* uma caixa de seleção para mostrar ou ocultar a grade dela, só para imagens XVI;
* o nome do arquivo;
* um botão _Editar imagem_, para movê-la, redimensioná-la ou rotacioná-la na área de desenho;
* um botão _Redefinir transformação da imagem_;
* um botão _Remover imagem_;
* uma alça (⣿), para mudar o lugar dela na lista.

Acima da lista, dois botões agem sobre todas as imagens: um as mostra ou oculta (Ctrl+I), o outro mostra ou oculta as grades delas (Ctrl+G<!-- macos: ⌥⌘G -->). Se alguma está oculta, o botão mostra todas.

### Visibilidade da imagem

Uma imagem oculta não é desenhada, mas continua no arquivo.

### Visibilidade da grade

Ocultar a grade de uma imagem XVI mantém na área de desenho as visadas, as bases, os contornos das passagens e as linhas do esboço dela. Essa escolha não é salva: a grade aparece de novo quando você reabre o arquivo.

### Contornos das passagens

As imagens XVI mostram o contorno da passagem em volta de cada visada que tem dimensões para a esquerda, para a direita, para cima e para baixo. Os contornos são cinza-claros e ficam sob as visadas.

### Modo de transformação da imagem

1. Clique no botão _Editar imagem_ da imagem.
2. Mova, redimensione, rotacione ou espelhe a imagem, como descrito abaixo.
3. Pressione Esc para terminar.

A imagem tem pequenas alças pretas nos cantos e no meio de cada lado. Clique na imagem para alternar entre redimensionar e rotacionar.

Para desfazer tudo o que foi feito na imagem, clique em _Redefinir transformação da imagem_. Ela volta ao tamanho e ao ângulo originais, às coordenadas 0, 0 e a ficar visível, com a sua grade. A raiz XVI não muda.

### Movimento da imagem

Arraste a imagem, ou use as setas. As teclas que você pode segurar estão descritas em [Modificadores de arrasto](#modificadores-de-arrasto). Com Alt, você pode começar a arrastar em qualquer lugar da área de desenho.

### Redimensionamento da imagem

Arraste uma alça preta. Enquanto arrasta, você pode segurar:

* **Shift**, para manter as proporções;
* **Alt**, para redimensionar a partir do centro para os dois lados;
* **Ctrl**, para um controle mais fino.

No Linux, alguns ambientes usam Alt+arrastar para mover janelas. Se é o caso do seu, escolha outra tecla para isso nas configurações do sistema.

**Para espelhar a imagem**, pressione Alt+M (na horizontal) ou Ctrl+M<!-- macos: ⇧⌘M --> (na vertical), ou use os dois botões à esquerda da área de desenho.

### Rotação da imagem

1. Clique na imagem no modo de transformação. As alças dos cantos ficam curvas, e um marcador de pivô aparece.
2. Arraste uma alça curva para rotacionar a imagem.

A imagem gira em torno do pivô. Arraste o marcador para mudá-lo. Em imagens XVI com uma raiz XVI, o pivô não pode ser movido.

Enquanto rotaciona, você pode segurar:

* **Ctrl**, para rotacionar em passos do ângulo preferencial;
* **Shift**, para manter o canto oposto no lugar.

### Reordenação de imagens

Arraste a alça (⣿) de uma imagem para o novo lugar dela na lista. Uma barra colorida mostra para onde ela vai. Ctrl+Z desfaz a mudança.

As imagens no alto da lista são desenhadas embaixo das outras. É o contrário da árvore do projeto.

### Arquivos SVG

Um arquivo SVG precisa ter um `viewBox`, ou `width` e `height` em números. Sem eles, o Mapiah mostra um erro e não adiciona a imagem.

## Croquis

Os croquis de cada arquivo `.th2` estão listados na árvore do projeto. Clique na seta de um arquivo para vê-los. Na área de desenho, o croqui no alto é desenhado em cima dos outros. No mapa, o Therion pode usar outra ordem (veja [Como a ordem funciona](#como-a-ordem-funciona)).

Arquivos abertos que não estão no projeto são listados em _Arquivos abertos fora do projeto_, mesmo sem projeto aberto.

**Para tornar um croqui o ativo**, faça uma destas coisas:

* clique na linha dele na árvore do projeto;
* use Alt+clique nele na área de desenho;
* pressione Alt+K para ir ao próximo.

**Para adicionar um croqui**, pressione K, ou clique com o botão direito na linha do arquivo e escolha _Adicionar croqui_.

**Para outras ações**, clique com o botão direito na linha de um croqui. Você pode copiá-lo, recortá-lo, duplicá-lo, apagá-lo, ocultá-lo ou mostrá-lo, abrir as opções dele, mudar o lugar dele e, em um projeto, renomeá-lo. Se vários croquis estão selecionados, a ação vale para todos eles. Ctrl+clique seleciona vários.

Croquis copiados e recortados são colados com Ctrl+V. Ctrl+Z desfaz essas alterações.

### Visibilidade do croqui

Clique no ícone de olho na linha de um croqui para mostrá-lo ou ocultá-lo. Isso não abre a aba do arquivo. A linha de um croqui oculto fica esmaecida, mas os elementos dele continuam na árvore.

* O croqui ativo não pode ser ocultado. Ative outro antes.
* Ativar um croqui oculto o mostra. No modo texto, clicar na linha dele só move o cursor.
* Não há ícone de olho em um arquivo com um só croqui.

Para agir sobre todos os croquis de uma vez, clique com o botão direito na linha do arquivo e escolha _Ocultar todos exceto o ativo_ ou _Mostrar todos os croquis_.

### Reordenação de croquis

Arraste a linha do croqui, ou use o menu do botão direito dela ou os atalhos (veja [Mudar a ordem](#mudar-a-ordem)).

Um croqui novo, colado ou duplicado vai logo depois do ativo.

## Selecionando elementos

Com a ferramenta _Selecionar_ (C):

* **Selecionar um elemento**: clique nele. O que estava selecionado antes é desselecionado.
* **Acrescentar um elemento à seleção, ou tirá-lo dela**: use Ctrl+clique nele.
* **Selecionar tudo**: pressione Ctrl+A.
* **Desselecionar tudo**: pressione Esc, ou clique em uma parte vazia da área de desenho.
* **Selecionar vários de uma vez**: arraste a partir de uma parte vazia da área de desenho para desenhar uma janela de seleção. Segure Ctrl para acrescentar à seleção.

A janela de seleção seleciona os pontos e as linhas que estão inteiramente dentro dela. Ela não seleciona áreas.

O ponteiro vira uma mão apontando onde um clique seleciona um elemento: sobre um ponto ou uma linha, ou sobre a linha de borda de uma área.

Se há mais de um elemento onde você clica, o diálogo _Vários elementos clicados_ deixa você escolher um deles ou todos. Depois o ponteiro volta para onde você clicou, sobre o que você escolheu, e você já pode arrastar. No Linux com Wayland, isso depende do ambiente gráfico.

### Áreas e as suas linhas de borda

Clique na linha de borda de uma área para selecionar a área, a linha ou as duas. As teclas que você segura decidem:

* **Nenhuma tecla**: o diálogo _Vários elementos clicados_ deixa você escolher.
* **Ctrl**: o mesmo, mas a sua escolha é acrescentada à seleção ou tirada dela.
* **Shift**: seleciona a área, sem diálogo. Clique de novo para selecionar as linhas de borda dela.
* **Ctrl+Shift**: o mesmo que Shift, mas os outros elementos selecionados continuam selecionados.

Continue segurando Shift e clique de novo para percorrer as escolhas:

1. A área.
2. Todas as linhas de borda dela.
3. Se há várias, cada linha de borda, na ordem que elas têm na área.

Depois recomeça pela área. Se você clica onde linhas de borda de várias áreas se encontram, as escolhas de cada área vêm uma depois da outra.

## Desenhando pontos

1. Pressione P, ou clique em _Criar ponto_.
2. Clique onde o ponto fica. Clique de novo para cada outro ponto.
3. Pressione Esc para terminar.

Um novo ponto recebe o último tipo que você usou. Para usar outro tipo recente, clique no botão dele no canto inferior direito.

**Para mudar o tipo de um ponto**, selecione-o, pressione O e escolha o tipo. Os próximos pontos que você desenhar também recebem esse tipo.

### Bases

Um ponto do tipo _Base_ marca uma base topográfica no desenho. O Therion usa as bases para posicionar o croqui no mapa.

O Mapiah dá um nome a cada novo ponto de base:

* **Se você clica em uma base de uma imagem XVI**, o ponto recebe o nome dessa base, a não ser que um ponto de base do desenho já o tenha.
* **Caso contrário**, ele recebe o nome que vem depois do último usado, como `13` depois de `12`.

Para clicar exatamente nas bases de uma imagem XVI, ligue _Bases_ em _Ajuste a arquivo XVI_ (veja [Ajuste](#ajuste)).

Confira o nome de cada base. Para corrigi-lo, selecione o ponto, pressione O e mude a opção _Base_.

## Desenhando linhas

Há duas maneiras de desenhar uma linha:

* **Ponto a ponto** (L): clique em cada ponto de linha. Você controla cada segmento de linha, reto ou curvo.
* **À mão livre** (F): arraste o ponteiro pela forma da linha (veja [Linhas à mão livre](#linhas-à-mão-livre)).

Uma nova linha recebe o último tipo que você usou. Para mudá-lo, selecione a linha, pressione O e escolha o tipo.

Para desenhar uma linha ponto a ponto:

1. Pressione L, ou clique em _Criar linha_.
2. Clique onde a linha começa, e depois onde fica cada um dos próximos pontos de linha.
3. Pressione Enter para terminar a linha.

Cada clique cria um segmento de linha reto. **Para fazer uma curva**, não solte o botão do mouse depois de pressioná-lo: arraste, e o segmento de linha se curva.

**Enquanto desenha**, você pode usar estas teclas:

* **Shift**, ao colocar um ponto de linha: mantém a direção a partir do ponto de linha anterior em um múltiplo do ângulo preferencial.
* **Backspace ou Del**: remove o último ponto de linha. Se a linha só tinha um segmento de linha, você continua a partir do ponto inicial dela.
* **Esc**: apaga toda a linha inacabada, para você começar outra.
* **Shift+L**: torna reto o último segmento de linha.
* **Shift+U**: torna curvo o último segmento de linha, com os pontos de controle a um terço e a dois terços do caminho.
* **Setas**: movem o último ponto de linha (veja [Mover com o teclado](#mover-com-o-teclado)).

O ângulo preferencial é definido na configuração _Ângulo preferencial_.

### Como arrastar faz uma curva

As curvas do Therion, e do Mapiah, são curvas Bézier cúbicas: cada segmento de linha tem dois pontos de controle. A configuração _Método de criação de nova linha_ escolhe como o arrasto os posiciona.

**Quadrático do Mapiah**: o ponteiro é um único ponto de controle, como em uma curva quadrática. O Mapiah o transforma nos dois pontos de controle de uma curva cúbica.

* Segure Shift para manter o ponto de controle em um múltiplo do ângulo preferencial, medido a partir do ponto de linha.

**Cúbico suave do xTherion**: o ponteiro é o primeiro ponto de controle do próximo segmento de linha. O segundo ponto de controle do segmento atual o espelha do outro lado do ponto de linha, então a linha fica suave ali.

* Segure Shift para manter o ponto de controle em um múltiplo do ângulo preferencial, medido a partir do ponto de linha.
* Segure Ctrl para manter o ponto de controle espelhado à mesma distância do ponto de linha.
* Segure Alt para fazer um canto. O segmento de linha atual fica como está, e você só altera o próximo. Comece a arrastar sem Alt, e pressione-o antes de soltar o botão do mouse.
* Shift e Alt podem ser usados juntos.

### Linhas à mão livre

1. Pressione F, ou clique em _Criar linha à mão livre_.
2. Pressione o botão do mouse onde a linha começa, e arraste pela forma dela.
3. Solte o botão para terminar a linha.

O Mapiah simplifica a linha. Ela é feita só de segmentos de linha retos. Para transformá-los em curvas, veja [Converter segmentos de linha](#converter-segmentos-de-linha).

O início e o fim da linha seguem o [ajuste](#ajuste). O resto segue o ponteiro.

Para descartar a linha enquanto você arrasta, pressione Esc.

### Conexão de mapa

Uma conexão de mapa é uma linha que liga um corte à sua base. O Mapiah pode desenhá-la para você, para cortes com os nomes que o TopoDroid dá.

1. Selecione um ou mais pontos do tipo _Corte_.
2. Pressione M, ou clique em _Criar linhas de conexão de mapa_.

A opção `-scrap` de cada ponto precisa terminar com `-xs-` e o nome da base, como em `caverna-xs-12`. O croqui ativo precisa ter um ponto `station` com esse nome. Se os dois existem, o Mapiah desenha uma linha do tipo _Conexão de mapa_ entre os dois pontos.

## Edição de linha

Na edição de linha, você altera os pontos e a forma de uma linha.

**Para entrar nela**, clique duas vezes em uma linha com a ferramenta _Selecionar_, ou selecione uma linha e pressione N.

**Para sair dela**, pressione Esc. Se há pontos de linha selecionados, o primeiro Esc só os desseleciona. A linha continua selecionada.

**Para selecionar um ponto de linha ou um ponto de controle**, clique nele. O ponteiro, que é uma cruz, vira uma mão apontando sobre um deles.

**Para acrescentar um ponto de linha à seleção, ou tirá-lo dela**, use Ctrl+clique nele. Use Ctrl+clique em um segmento de linha para fazer o mesmo com os pontos das duas pontas dele. Para acrescentar vários pontos de uma vez, segure Ctrl enquanto desenha uma janela de seleção.

**Para curvar uma curva Bézier**, arraste-a por um ponto da própria curva:

* O ponto que você agarrou acompanha o ponteiro, e as pontas do segmento de linha ficam no lugar.
* Pontos de linha suaves continuam suaves.
* Ao terminar, as pontas do segmento de linha ficam selecionadas.
* Segure Ctrl para mover só na horizontal ou na vertical, ou Shift para desligar o ajuste por um momento.

Arrastar um segmento de linha reto não o curva: desenha uma janela de seleção.

**Para alterar o `l-size` ou a `orientation` de um ponto de linha slope**, arraste a seta vermelha dele. O ponto não precisa estar selecionado antes. A seta aparece quando o ponto tem pelo menos uma das duas opções, e fica amarela sob o ponteiro.

* O comprimento da seta é o `l-size`, na escala do desenho: a ponta dela é onde terminam os traços do declive. Sem `l-size`, a seta tem sempre o mesmo comprimento na tela.
* A direção da seta é a `orientation`. Sem ela, a seta é perpendicular à linha.
* Arrastar altera só as opções que o ponto já tem. Segure Alt para definir também o `l-size`, ou Ctrl para definir também a `orientation`.
* Todos os pontos da linha que têm uma dessas opções mostram suas setas. Clicar em uma seta ou arrastá-la seleciona o ponto dela, e só ele.
* Enquanto a janela de opção do `l-size` ou da `orientation` está aberta, só a seta do ponto selecionado pode ser arrastada.

Para dar a um ponto sua primeira seta, defina `l-size` ou `orientation` nas opções dele (O).

## Simplificar linhas

Simplificar remove os pontos de linha de que uma linha não precisa, mantendo quase a mesma forma.

1. Selecione as linhas. Pontos e áreas que também estejam selecionados não mudam.
2. Pressione Ctrl+L.
3. Pressione de novo para simplificar mais.

### Métodos de simplificação

* **Simplificar linhas** (Ctrl+L): cada segmento de linha mantém o seu tipo, reto ou curva Bézier.
* **Simplificar linhas forçando Bézier** (B): antes, tudo vira curva Bézier.
* **Simplificar linhas forçando reto** (Shift+B): antes, tudo vira segmento de linha reto.

### Simplificar com uma prévia

_Simplificar linhas interativamente_ (Ctrl+Shift+I) mostra o resultado enquanto você escolhe o método e a intensidade.

* **Para ficar com o resultado**, clique em _Salvar_ ou _Fechar_, ou clique fora do diálogo. Ctrl+Z o desfaz em um só passo.
* **Para desistir dele**, clique em _Cancelar_ ou pressione Esc. As linhas ficam como estavam.

No build Mapiah Multiwindow, ele abre em uma [janela própria](#opções-em-uma-janela-própria), que você pode mover para outro monitor. Enquanto ela está aberta, você pode aplicar zoom e deslocar o desenho com o mouse, o trackpad e as teclas de zoom, para ver o resultado de perto. O zoom não muda o resultado: a tolerância continua a do zoom com que a janela foi aberta.

Todo o resto na janela do desenho espera até você fechá-la. Um clique ali a fecha e fica com o resultado.

### Como as linhas são simplificadas

* **Tolerância**: quanto a linha pode se afastar da forma original. Começa em 1 pixel de tela, e cresce o mesmo tanto cada vez que você repete o comando. Como ela é medida na tela, afastar o zoom simplifica mais.
* **Segmentos de linha retos** usam o [algoritmo de Ramer–Douglas–Peucker](https://en.wikipedia.org/wiki/Ramer%E2%80%93Douglas%E2%80%93Peucker_algorithm).
* **Curvas Bézier** usam um algoritmo próprio.
* **Linhas mistas** são tratadas em partes: cada sequência de segmentos de linha do mesmo tipo é simplificada por si.

## Converter segmentos de linha

Você pode transformar segmentos de linha retos em curvas Bézier, e o contrário:

* **J**, ou _Converter segmentos de linha para Bézier_;
* **Shift+J**, ou _Converter segmentos de linha para reta_.

O que é convertido depende de onde você está:

* **Com linhas selecionadas**: todos os segmentos de linha delas.
* **Na [edição de linha](#edição-de-linha)**: os segmentos de linha que terminam nos pontos de linha selecionados. O primeiro ponto de uma linha não tem nenhum, então selecionar só ele não basta.

Segmentos de linha que já têm aquele tipo não mudam. A seleção continua a mesma, e Ctrl+Z desfaz a conversão.

## Dividir linha nos pontos selecionados

1. Na [edição de linha](#edição-de-linha), selecione um ou mais pontos de linha, mas não as extremidades da linha.
2. Pressione Ctrl+P.

A linha é dividida em cada um desses pontos, e as novas linhas ficam selecionadas. Ctrl+Z desfaz a divisão.

Se a linha tinha um ID, como em `parede1`, as novas linhas são `parede1-1`, `parede1-2` e assim por diante.

Uma linha que é borda de uma área não pode ser dividida. O Mapiah mostra uma mensagem.

## Dividir linhas em cruzamentos

1. Selecione duas ou mais linhas do mesmo croqui.
2. Pressione Ctrl+Shift+X.

Cada linha é dividida onde cruza outra linha selecionada, e as novas linhas ficam selecionadas. Elas mantêm as opções da linha original. Ctrl+Z desfaz a divisão.

Os IDs e as bordas de área funcionam como em [Dividir linha nos pontos selecionados](#dividir-linha-nos-pontos-selecionados).

## Juntar linhas em extremidades coincidentes

Isto transforma em uma só as linhas cujas extremidades se encontram.

1. Selecione duas ou mais linhas.
2. Pressione Ctrl+J<!-- macos: ⇧⌘J -->, ou clique em _Juntar linhas em extremidades coincidentes_.

As linhas juntadas ficam selecionadas, e Ctrl+Z desfaz a alteração.

* Duas extremidades se encontram quando estão a até 3 pixels de tela uma da outra. Afastar o zoom facilita juntar linhas um pouco separadas.
* Se as linhas formam grupos separados, cada grupo vira uma linha.
* A nova linha tem o tipo e as opções da primeira linha selecionada do seu grupo.
* As linhas são invertidas quando preciso. O desenho não muda de forma.

Se nenhuma extremidade se encontra, o Mapiah mostra uma mensagem e não altera nada.

## Desenhando áreas

Uma área é limitada por linhas. Desenhe primeiro as linhas de borda dela (veja [Desenhando linhas](#desenhando-linhas)).

1. Pressione A, ou clique em _Criar área_.
2. Clique em cada linha de borda da área.
3. Pressione Enter para terminar. A nova área fica selecionada.

Se há várias linhas onde você clica, um diálogo deixa você escolher uma.

Uma nova área recebe o último tipo que você usou. Para mudá-lo, selecione a área, pressione O e escolha o tipo.

Linhas de borda sem ID recebem um, já que a área se refere a elas pelos IDs.

**Para mudar as linhas de borda depois**, selecione só a área e pressione O. Em _Bordas da área_, você pode remover uma linha de borda, ou clicar em _Adicionar borda de área_ e depois em outra linha.

## Mesclar áreas

Isto troca as áreas selecionadas por uma só, com o menor número possível de linhas de borda.

1. Selecione as áreas, ou as linhas de borda delas.
2. Pressione Ctrl+Shift+A, ou clique em _Mesclar áreas_.

Juntas, as áreas precisam ter duas ou mais linhas de borda. Uma só área com várias linhas de borda também serve.

Para selecionar uma área sem o diálogo, use Shift+clique na linha de borda dela (veja [Áreas e as suas linhas de borda](#áreas-e-as-suas-linhas-de-borda)).

A nova área fica selecionada, e Ctrl+Z desfaz a mesclagem.

**O que acontece com as linhas de borda:**

* Linhas que não estão fechadas são fechadas com um segmento de linha reto.
* Linhas que se cruzam, ou que têm um segmento de linha em comum, viram uma linha que segue o contorno externo delas.
* Linhas que não tocam nenhuma outra continuam separadas, como bordas da nova área.

**Opções e IDs:**

* A nova área tem o tipo, as opções e o ID da primeira área selecionada.
* Cada nova linha tem as opções e o ID da primeira linha do seu grupo.
* Áreas e linhas sem ID ganham um, já que as bordas de área precisam dele.

Se parte de uma linha ficaria fora do contorno externo, o Mapiah mostra um erro e não altera nada.

## Operações com elementos

Estas agem sobre os elementos selecionados. Ctrl+Z desfaz cada uma em um só passo.

### Copiar e colar

1. Selecione os elementos e pressione Ctrl+C.
2. Para colá-los em outro arquivo, vá para a aba dele.
3. Pressione Ctrl+V.

Os elementos vão para o croqui ativo e se tornam a seleção. Tudo o que eles têm vai junto, como os pontos de linha. Uma área leva junto as suas linhas de borda.

Se um ID já existe no arquivo, o elemento colado ganha um novo. As referências a ele, como as das bordas de área, acompanham o novo ID.

### Recortar

Pressione Ctrl+X para copiar os elementos selecionados e removê-los do arquivo. Depois você pode colá-los no mesmo arquivo ou em outro.

### Duplicar

Pressione Ctrl+D para duplicar os elementos selecionados. As cópias ficam no mesmo lugar que os originais e se tornam a seleção. Elas têm IDs próprios.

### Criar IDs

Os comandos do Therion, como `join` e as bordas de área, se referem aos elementos pelos IDs deles. Este comando dá um ID (a opção `-id`) a cada ponto, linha e área que não tem um. Os IDs que já existem não mudam.

Clique com o botão direito em uma linha da árvore do projeto e escolha:

* em um arquivo `.th2`, _Criar IDs para todos os elementos_: para todos os croquis dele, mesmo os ocultos;
* em um croqui, _Criar IDs para os elementos_: para os croquis selecionados;
* em um ponto, linha ou área, _Criar IDs_: para os elementos selecionados.

Se o croqui ou elemento em que você clica não está selecionado, o comando só age sobre ele.

Uma mensagem diz quantos IDs foram criados. O comando fica desabilitado quando nada precisa de um ID, no modo texto e para arquivos com problemas.

**Os novos IDs** têm o ID do croqui, o tipo do elemento e um número, como em `caverna-scrap1-line3`. Pontos, linhas e áreas são numerados separadamente, na ordem do arquivo. Números já usados são pulados.

Eles começam com o ID do croqui para serem únicos em toda a topografia, como o Therion exige.

## Opções do elemento

Clique com o botão direito em um elemento selecionado, ou pressione O, para abrir as opções dos elementos selecionados. As opções dependem dos tipos dos elementos.

Em um número com decimais, digite vírgula ou ponto. O Mapiah muda a vírgula para ponto, de que o Therion precisa.

Duas opções também têm botões e atalhos próprios:

* _Alternar opção de borda nas linhas de declive selecionadas_ (Ctrl+B): liga ou desliga `border`. Linhas de outros tipos não mudam.
* _Alternar opção de visibilidade nos elementos selecionados_ (V): desliga ou liga `visibility`.

Para editar as opções de um croqui, clique com o botão direito na linha dele na árvore do projeto e escolha _Opções…_.

Em um projeto, _Renomear croqui…_, na mesma janela, muda o ID do croqui e todas as referências a ele.

### Fechar uma linha

Mude a opção _Fechar_ de uma linha para _Ligado_ para fechar a linha. Se o início e o fim dela não estão no mesmo lugar, o Mapiah acrescenta um segmento de linha que os une:

* um reto, se o primeiro e o último segmentos da linha são retos;
* uma curva Bézier nos outros casos.

A curva se une de forma suave a uma curva Bézier, e em ângulo a um segmento reto.

Para alternar _Fechar_ entre _Ligado_ e _Desligado_ sem abrir as opções, selecione as linhas e pressione Shift+C. Se a opção não está _Ligado_ em todas, ela passa a _Ligado_ em todas.

Ctrl+Z desfaz a opção e o novo segmento de linha juntos.

Se _Fechar_ está _Ligado_ nas [opções padrão](#opções-padrão), cada nova linha é fechada do mesmo modo quando você termina de desenhá-la.

Mudar a opção depois para _Desligado_ ou _Automático_, ou removê-la, não remove o segmento de linha.

### Esboços de um croqui

A opção _Esboço_ de um croqui define as imagens que o Therion exporta com o croqui. Elas só são desenhadas quando o layout tem `sketches on`.

Para ver os esboços de um croqui:

1. Clique com o botão direito na linha do croqui na árvore do projeto e escolha _Opções…_.
2. Escolha _Esboço_.
3. Escolha _Definido_.

Para cada esboço, você pode editar o nome do arquivo e as coordenadas do seu canto inferior esquerdo. Você também pode adicionar e remover esboços:

* _Adicionar imagem carregada_ adiciona uma imagem que já está no desenho, e preenche o nome do arquivo e as coordenadas dela.
* _Adicionar de arquivo…_ adiciona uma imagem do disco. Digite as coordenadas dela, já que ela não tem lugar na área de desenho.
* _Remover esboço_ remove um esboço.

O caminho da imagem é salvo em relação ao arquivo `.th2`.

A opção _Esboço_ salva só o nome do arquivo e a posição de uma imagem, não a escala nem a rotação dela. O Mapiah avisa se a imagem está redimensionada ou rotacionada na área de desenho, já que o Therion não vai usar essas mudanças.

### Opções em uma janela própria

No build Mapiah Multiwindow, estas janelas sempre abrem em uma janela própria, fora da área de desenho:

* as opções de elementos, croquis e segmentos de linha, e as opções padrão;
* os tipos de ponto, linha e área, e os tipos de segmento de linha;
* as imagens e os alvos de ajuste;
* as listas _Vários elementos clicados_ e _Vários pontos clicados_, exibidas quando um clique atinge mais de um.

O diálogo _Simplificar linhas interativamente_ também: veja [Simplificar com uma prévia](#simplificar-com-uma-prévia).

Você pode mover essa janela para qualquer lugar, inclusive para outro monitor. Arraste o seu título para movê-la e as suas bordas para redimensioná-la.

Ela abre onde abriria na área de desenho. No Linux, o ambiente gráfico escolhe o lugar.

_Fechar_, Esc ou Ctrl+W a fecha. Ela também fecha sozinha, como quando você clica na área de desenho.

As teclas de zoom, de deslocamento e de desfazer pressionadas nela agem no desenho, mas Del e Backspace não.

As escolhas de uma opção e os tipos abertos a partir dela abrem ao lado da linha clicada.

O build normal e o Linux X11 mantêm todas as janelas de opções na área de desenho.

## Opções padrão

As opções padrão são dadas a cada novo ponto, linha ou área. Elas evitam que você defina a mesma opção várias vezes.

1. Pressione O sem nada selecionado, ou clique em _Opções padrão_ no canto superior direito.
2. Escolha a aba _Pontos_, _Linhas_ ou _Áreas_.
3. Defina as opções, como você faz para um elemento.

Elas são usadas até que você as altere. Para remover uma, deixe-a como não definida. Para remover todas as da aba atual, clique em _Redefinir_.

Um novo elemento só recebe as opções que o tipo dele aceita. Por exemplo, um `clip` padrão para linhas só é usado nos tipos de linha que têm essa opção.

## Juntar

_Juntar…_ escreve uma linha `join`. Ela diz ao Therion que os pontos e linhas selecionados se conectam com outros, geralmente de outros croquis.

O desenho não muda: o Therion junta os elementos quando faz o mapa. Para transformar linhas em uma só, use [Juntar linhas em extremidades coincidentes](#juntar-linhas-em-extremidades-coincidentes).

1. Selecione um ou mais pontos e linhas, e nada mais. O arquivo precisa fazer parte do projeto aberto.
2. Clique em _Juntar…_.
3. Acrescente os outros elementos pelos IDs deles, como uma linha de outro croqui.

Elementos sem ID ganham um quando você junta. A linha `join` é uma alteração não salva de um arquivo `.th`. Ctrl+Z pergunta se deve retirar os IDs e a linha juntos, ou só os IDs.

A ajuda da página principal descreve o resto do diálogo, em _Juntar_.

## Modificadores de arrasto

As mesmas teclas funcionam quando você move imagens, elementos selecionados e pontos selecionados de uma linha. Você pode combiná-las.

### Mover com o mouse

Arraste o que está selecionado. O ponteiro vira uma mão aberta onde você pode começar a arrastar: sobre um ponto ou uma linha selecionados, ou sobre a linha de borda de uma área selecionada. No Windows, ele vira quatro setas.

Enquanto arrasta, você pode segurar:

* **Alt**, para começar a arrastar em qualquer lugar da área de desenho. A seleção não muda;
* **Ctrl**, para mover só na horizontal ou na vertical;
* **Shift**, para desligar o ajuste por um momento.

### Mover com o teclado

* **Seta**: move pela configuração _Fator de ajuste_, em unidades do desenho.
* **Shift+Seta**: move dez vezes mais.
* **Alt+Seta**: move 1 pixel de tela.
* **Alt+Shift+Seta**: move 10 pixels de tela.

Essas teclas também movem o último ponto de linha de uma linha que você está desenhando.

### Redimensionar, rotacionar e espelhar elementos

Isto precisa da configuração _Ativar transformações de elementos_. A seleção então tem alças.

**Para redimensionar**, arraste uma alça. Enquanto arrasta, você pode segurar:

* **Shift**, para manter as proporções;
* **Alt**, para redimensionar a partir do centro para os dois lados;
* **Ctrl**, para um controle mais fino.

No Linux, alguns ambientes usam Alt+arrastar para mover janelas. Se é o caso do seu, escolha outra tecla para isso nas configurações do sistema.

**Para rotacionar**, clique nos elementos selecionados, e depois arraste uma alça de um canto. Enquanto arrasta, você pode segurar:

* **Ctrl**, para rotacionar em passos do ângulo preferencial;
* **Shift**, para manter o canto oposto no lugar.

**Para espelhar**, pressione Alt+M (na horizontal) ou Ctrl+M<!-- macos: ⇧⌘M --> (na vertical). Enquanto você rotaciona, use H e V.

## Esconder elementos

Esconda elementos por um tempo para trabalhar no que está embaixo deles. Ctrl+H<!-- macos: ⇧⌘H --> faz uma de duas coisas:

* **Com elementos selecionados**, os oculta. O botão é _Ocultar elementos selecionados_.
* **Sem nada selecionado**, mostra de novo todos os elementos ocultos. O botão é _Mostrar todos os elementos ocultos_.

Elementos ocultos não são desenhados, e não se pode clicar neles. Eles continuam no arquivo, e aparecem de novo quando você o reabre.

Isto não é a opção `visibility`, que oculta elementos no mapa feito pelo Therion.

## Pesquisar e selecionar

Isto encontra elementos do croqui ativo pelas características deles, como todos os pontos de um tipo.

1. Clique em ![Botão Pesquisar](assets/help/images/buttonSearch.png "Pesquisar e selecionar") no canto superior direito.
2. Marque _Pontos_, _Linhas_ ou _Áreas_. Você pode marcar mais de um.
3. Escolha os critérios. A parte de baixo do diálogo mostra quantos elementos correspondem.
4. Clique em _Definir seleção_, para selecionar só esses elementos. Ou use _Adicionar à seleção_ ou _Remover da seleção_.

_Redefinir_ limpa os critérios. _Cancelar_ fecha o diálogo, e a seleção não muda.

### Critérios

* _Todos_: todos os elementos daquele tipo. Desliga os outros critérios.
* _Por ID_: o ID tem o texto que você digita. Maiúsculas e minúsculas são iguais.
* _Por tipo_: um ou mais tipos. Tipos desconhecidos encontrados no croqui também são listados.
* _Por subtipo_: um ou mais subtipos. Você também pode digitar um que não está na lista. Só para pontos e linhas.
* _Por opção_: o elemento tem uma opção (_Definido_) ou não tem (_Não definido_). _Indefinido_ ignora a opção.
* _Por opção de segmento de linha_: o mesmo, para as opções dos segmentos de linha. Com _Definido_, pelo menos um segmento de linha tem a opção. Com _Não definido_, nenhum a tem. Só para linhas.

Um elemento precisa corresponder a **todos** os critérios escolhidos em _Pontos_, _Linhas_ ou _Áreas_. Os resultados dos três são somados.

## Ajuste

Com o ajuste, o que você desenha ou move salta para alvos próximos, como uma base ou um ponto de linha. Para desligá-lo por um momento, segure Shift enquanto arrasta.

**Para desligar ou ligar todo o ajuste**, pressione Shift+S, também enquanto você desenha uma linha. Ele muda em todos os arquivos, e continua assim depois que você reinicia o Mapiah. Os alvos que você escolheu são mantidos. Enquanto está desligado, o botão _Ajustar a pontos_ fica cinza.

_Ativar ajuste_, no alto das opções de ajuste e nas configurações, faz o mesmo.

Clique em ![Botão Ajustar a pontos](assets/help/images/buttonSnap.png "Ajustar a pontos") no canto superior direito para escolher os alvos.

**Ajuste a pontos** (escolha um):

* _Nenhum_;
* _Pontos_: todos os pontos;
* _Pontos por tipo_: só os pontos dos tipos que você escolher.

**Ajuste a pontos de linha** (escolha um):

* _Nenhum_;
* _Pontos de linha_: os pontos de linha de todas as linhas;
* _Pontos de linha por tipo de linha_: só os dos tipos de linha que você escolher.

Nos dois, _Ajustar a croquis inativos_ acrescenta os alvos dos croquis inativos que estão visíveis.

**Ajuste a arquivo XVI** (escolha quantos quiser):

* _Linhas de grade_;
* _Interseções de linhas de grade_;
* _Visadas_: o início e o fim de cada visada;
* _Linhas do esboço_: os pontos de linha do esboço;
* _Bases_.

## Zoom e pan

**Para mudar o zoom**, gire a roda do mouse, ou deixe o ponteiro sobre _Opções de zoom_ e clique em um botão:

* ![Botão zoom in](assets/help/images/buttonZoomIn.png "Aproximar") _Aproximar_ (=, + ou Ctrl++).
* ![Botão zoom 1:1](assets/help/images/buttonZoomOneToOne.png "Zoom 1:1") _Zoom 1:1_ (1 ou Ctrl+0): uma unidade do desenho é um pixel de tela.
* ![Botão zoom na seleção](assets/help/images/buttonZoomSelection.png "Zoom na seleção") _Zoom seleção_ (2): mostra os elementos selecionados.
* ![Botão zoom no croqui](assets/help/images/buttonZoomScrap.png "Zoom no croqui") _Zoom no croqui_ (3): mostra o croqui ativo.
* ![Botão zoom no arquivo](assets/help/images/buttonZoomFile.png "Zoom no arquivo") _Zoom arquivo_ (4): mostra o desenho inteiro.
* ![Botão desenhar retângulo de zoom](assets/help/images/buttonZoomSelectionWindow.png "Desenhar retângulo de zoom") _Desenhar retângulo de zoom_ (5): arraste na área de desenho para desenhar um retângulo, e a parte do desenho dentro dele é mostrada.
* ![Botão zoom out](assets/help/images/buttonZoomOut.png "Afastar") _Afastar_ (-, _ ou Ctrl+-).

**Para mover a vista (pan)**, arraste com o botão direito do mouse. Para usar o botão do meio (a roda), mude a configuração _Botão do mouse que move o desenho_. Ctrl+roda do mouse move na vertical, e Shift+roda do mouse move na horizontal.

### Digitar o zoom

1. Clique na porcentagem na ponta direita da barra de status.
2. Digite o novo zoom, como 150 ou 12,5.
3. Pressione Enter, ou clique em outro lugar. Esc cancela.

Como no _Zoom 1:1_, este zoom é em torno da seleção ou, sem nada selecionado, em torno do meio da área de desenho.

### Ir para a outra ponta de uma linha

Com uma única linha selecionada, pressione E, ou clique em _Mover a vista para a outra ponta da linha_. O zoom não muda. Pressione de novo para voltar.

* Com uma ponta da linha na tela, centraliza a outra ponta.
* Com nenhuma ponta na tela, centraliza o início da linha.
* Com as duas na tela, não faz nada.

Uma ponta muito perto da borda da tela conta como fora dela.

### Usar um trackpad

* **Mover a vista**: arraste com dois dedos. A configuração _Velocidade do arrasto com dois dedos_ faz o desenho se mover mais ou menos que os seus dedos. No macOS, o desenho continua se movendo por um instante depois de um movimento rápido.
* **Zoom**: afaste os dois dedos para aproximar, e junte-os para afastar. O zoom é em torno da seleção, que fica no lugar na tela. Sem nada selecionado, é em torno do meio da área de desenho, onde quer que esteja o ponteiro.

Um mesmo gesto pode fazer os dois. O zoom só começa quando a distância entre os seus dedos muda um pouco, para que um simples arrasto não mude o zoom.

## Salvar

Pressione Ctrl+S para salvar o arquivo, ou Ctrl+Shift+S para salvá-lo com outro nome.

### Formato original do arquivo

O Mapiah mantém o texto original do arquivo o máximo possível. As linhas que você não alterou são salvas como estavam.

Mesmo assim, algumas coisas são corrigidas quando o arquivo é lido, e as correções são salvas com ele:

* **Bordas de área que não existem** são removidas: aquelas cujo ID nenhuma linha do arquivo tem.
* **Opções da linha entre os pontos de linha** vão para a primeira linha do comando `line`. As opções dos pontos de linha ficam onde estão.
* **Um subtipo definido antes do primeiro ponto de linha, ou nele**, se torna o subtipo da linha.
* **Configurações encontradas mais abaixo** sobem para junto das que estão no início do arquivo.

As configurações do início vão da linha `encoding` até o primeiro elemento que não é uma configuração, um comentário ou uma linha vazia. Comentários e linhas vazias entre configurações são mantidos. As configurações que sobem ficam antes das últimas linhas vazias dessa parte. Nada mais é movido.

### Linhas inúteis

Linhas inúteis são partes do arquivo que não acrescentam nada ao desenho:

* linhas com menos de dois pontos de linha;
* áreas sem borda;
* pontos de linha repetidos: pontos de linha seguidos no mesmo lugar.

O Mapiah as apaga quando lê o arquivo. Para mantê-las, ligue a configuração _Manter linhas inúteis_ antes de abrir o arquivo.

Quando são mantidas, o texto delas fica no arquivo, no mesmo lugar:

* **Linhas e áreas** não aparecem na área de desenho e não podem ser selecionadas nela. Para vê-las ou mudá-las, use o [modo texto](#modo-texto). Os IDs delas não podem ser dados a outros elementos.
* **Pontos de linha repetidos** geralmente aparecem como um só ponto. Se você mover ou apagar esse ponto, os pontos repetidos dele são apagados do arquivo.

## Ordem de desenho e árvore de elementos

A árvore do projeto também mostra o que há dentro de cada arquivo `.th2`: os seus croquis e, em cada croqui, os seus pontos, linhas e áreas. Você pode usá-la para selecionar elementos e para escolher o que é desenhado em cima do quê.

Clique na seta de um arquivo para expandi-lo. Isso não abre nenhuma aba e não altera nada. O Mapiah só lê os arquivos que você expande ou abre, e mostra _Carregando…_ enquanto isso.

Comentários, linhas vazias, configurações, imagens e pontos de linha não aparecem na árvore. Eles ficam onde estão no arquivo.

### O que as linhas da árvore mostram

Cada linha da árvore mostra, nesta ordem:

* um ícone, com uma pequena prévia do tipo;
* se é ponto, linha ou área, o seu tipo e o seu subtipo;
* em itálico, o nome de uma base, ou o texto de um `label` ou `remark`. Deixe o ponteiro sobre ele para ver um texto de várias linhas;
* o ID, se houver.

A prévia segue a configuração _Método de visualização_. Ela só depende do tipo e do subtipo, não da forma, das opções, do zoom ou do tamanho dos símbolos. Linhas e áreas são desenhadas sobre uma forma de exemplo. A prévia de uma área não mostra os símbolos das suas linhas de borda, e um `label` mostra o seu marcador de ponto, não o seu texto.

Os croquis começam recolhidos. Um croqui recolhido mostra um ícone de seleção quando um dos seus elementos está selecionado. Para expandir ou recolher croquis com o teclado:

* _Shift+K_: o croqui ativo;
* _Alt+Shift+K_: todos os croquis do arquivo ativo.

Esses atalhos não fazem nada enquanto a árvore está filtrada.

O campo _Filtrar árvore_ também encontra croquis e elementos, por qualquer texto das suas linhas. Ele só procura em arquivos já carregados e sem problemas.

Fechar a aba de um arquivo expandido mantém os elementos dele na árvore, a não ser que você tenha escolhido _Não salvar_ para as alterações dele.

### Selecionar elementos na árvore

* **Clique em um ponto, linha ou área** para selecioná-lo.
* **Clique em um croqui** para torná-lo o ativo.
* **Clique duas vezes em um elemento** para também aproximar o zoom até ele.
* **Ctrl+clique em elementos** para acrescentá-los à seleção, ou tirá-los dela.
* **Shift+clique** para selecionar do último elemento clicado até este.
* **Ctrl+clique em croquis** para selecionar vários, para reordená-los. O croqui ativo não muda.

Uma seleção não pode ter elementos de croquis diferentes.

Clicar em uma linha da árvore abre a aba do arquivo dela, se preciso. Clicar com o botão direito não abre.

A área de desenho se move para mostrar a seleção, ou o croqui inteiro. Ela se desloca só o necessário, e só afasta o zoom se a seleção não couber. Só um clique duplo aproxima o zoom.

**A árvore acompanha a área de desenho**: as linhas dos elementos selecionados e do croqui ativo ficam destacadas. A árvore se expande e rola para mostrar a primeira, e nunca recolhe nada. Uma linha escondida pelo filtro continua escondida.

Para manter recolhidos os croquis recolhidos, desligue a configuração _Expandir na árvore do projeto os croquis dos elementos selecionados_.

### Como a ordem funciona

Como no Therion, **a primeira linha da árvore é desenhada em cima de todas as outras**, e a última fica embaixo. As linhas estão na ordem do arquivo, como no XTherion.

**Novos elementos** ficam logo acima do elemento selecionado. Sem nada selecionado, ficam acima do último elemento desenhado ou colado, então cada um fica em cima do anterior.

Para escolher onde os novos elementos ficam, selecione o elemento que deve ficar abaixo deles, e depois a ferramenta de desenho. Alguns casos especiais:

* Com vários elementos selecionados, eles ficam acima do primeiro deles no arquivo.
* Se o elemento foi apagado, eles ficam onde ele estava.
* Logo depois que você abre um arquivo ou ativa um croqui, eles ficam em cima de tudo no croqui.

**Áreas**: o preenchimento de uma área é desenhado junto com a sua linha de borda. Para mudar onde o preenchimento fica, mova a linha de borda na árvore. Mover só a área pode não mudar nada na área de desenho.

**No mapa, o Therion pode usar outra ordem:**

* Dentro de um croqui, ele primeiro agrupa os símbolos pelas opções `-place` (`bottom`, `default`, `top`) e `-clip`. A ordem do arquivo vale dentro de cada grupo.
* Entre croquis, ele só usa a ordem do arquivo com `scrap-sort off` no arquivo de configuração. Por padrão, ele usa a altura média das bases deles, com o mais alto em cima.

A área de desenho sempre usa a ordem do arquivo. A única exceção é a seleção, que é desenhada acima do resto enquanto está selecionada.

### Mudar a ordem

Você pode mudar a ordem de três maneiras:

* **Arraste** as linhas selecionadas para o novo lugar.
* **Clique com o botão direito** em um elemento e escolha _Avançar_, _Recuar_, _Trazer para a frente_ ou _Enviar para trás_. Pontos, linhas e áreas também têm _Mover para o croqui_.
* **Use o teclado**: Ctrl+] avança, Ctrl+[ recua, Ctrl+Shift+] traz para a frente e Ctrl+Shift+[ envia para trás.

Page Up faz o mesmo que Ctrl+], e Page Down o mesmo que Ctrl+[, também com Shift. Elas são mais fáceis em teclados que precisam de AltGr para digitar os colchetes, como o francês. Em um teclado sem essas teclas, como o de um MacBook, use Fn com as setas para cima e para baixo.

Ctrl+Z desfaz a mudança. Se o arquivo não tem aba, uma é aberta. A ordem não pode ser mudada no modo texto (veja [Modo texto](#modo-texto)).

**Ao arrastar:**

* Sobre um elemento, a metade de cima da linha da árvore significa antes dele, e a de baixo, depois.
* Sobre um croqui, os elementos vão para o início ou o fim dele. Os croquis vão para antes ou depois dele.
* Sobre um arquivo, as metades significam o início e o fim da lista de croquis dele.
* Um croqui recolhido se expande se você esperar sobre ele. A árvore rola quando você chega perto da borda dela.
* Não é possível arrastar enquanto a árvore está filtrada.

**Movimentos que não são possíveis:**

* croquis e elementos juntos;
* de um arquivo para outro;
* um movimento que deixaria uma área e uma das suas linhas de borda em croquis diferentes. Uma área leva junto as suas linhas de borda.

As linhas arrastadas mostram por que um movimento não é possível, e os croquis desabilitados em _Mover para o croqui_ também.

**Com o teclado**, os atalhos agem sobre os elementos selecionados na área de desenho, ou sobre os croquis selecionados na árvore. A área de desenho precisa estar com o foco.

Os menus do botão direito de arquivos, croquis e elementos também podem criar IDs (veja [Criar IDs](#criar-ids)).

## Editor de texto do projeto

Os arquivos de configuração e `.th` abrem em abas de texto. O editor colore os comandos do Therion, e pode recolher blocos para facilitar a leitura do arquivo.

Quando você para de digitar, o Mapiah lê o texto de novo e atualiza a árvore do projeto. O arquivo tem alterações não salvas enquanto o texto dele difere do que está no disco.

### Desfazer e reverter

* _Ctrl+Z_ desfaz e _Ctrl+Shift+Z_ refaz. O texto que mudou fica selecionado. Os botões _Desfazer_ e _Refazer_ da barra de ferramentas do editor fazem o mesmo.
* O botão _Reverter alterações não salvas_ descarta todas as alterações não salvas de uma vez.

Desfazer até o texto salvo deixa o arquivo sem alterações não salvas.

O que você digita sem pausa é desfeito em um só passo. Cada comando também é um passo, como _Alternar comentário_, uma palavra inserida pelo autocompletar ou uma substituição. O mesmo vale para uma alteração que um comando do projeto faz no arquivo, como _Fixar base…_, mesmo que o arquivo não estivesse aberto numa aba.

Quando um comando do projeto alterou vários arquivos, como _Renomear base…_, o Mapiah pergunta se deve desfazê-lo em todos ou só neste. A ajuda da página principal o descreve, em _Desfazer um comando do projeto_.

Cada arquivo guarda o seu histórico de desfazer enquanto o projeto está aberto, mesmo depois que você salva o arquivo ou fecha a aba dele. Fechar ou atualizar o projeto o apaga.

### Localizar e substituir

**No arquivo ativo**, pressione _Ctrl+F_ ou clique na lupa da barra de ferramentas do editor. O Mapiah procura quando você para de digitar, ou na hora quando você pressiona _Enter_.

**Em todos os arquivos do projeto**, pressione _Ctrl+Shift+F_ ou clique na lupa no topo da árvore do projeto. Os arquivos `.th2` não são pesquisados. Esc volta para a árvore do projeto.

Para substituir, clique em _Alternar substituição_ no início da barra de localizar. No arquivo ativo, você pode usar _Substituir_ ou _Substituir todas_. Em todos os arquivos, só _Substituir todas_.

### Autocompletar

Enquanto você digita, uma lista ao lado do cursor oferece as palavras que cabem ali. Só são oferecidas as palavras que começam com o que você digitou.

* _Enter_, _Tab_ ou um clique insere a palavra destacada.
* _Seta para cima_ e _Seta para baixo_ movem o destaque, e _Page Up_ e _Page Down_ o movem uma página.
* _Esc_ fecha a lista. Um segundo _Esc_ fecha a barra de localizar.
* _Shift+Enter_ fecha a lista e quebra a linha.
* _Ctrl+Espaço<!-- macos: ⌥Esc -->_ abre a lista a qualquer momento, mesmo antes de você digitar algo.
* _Ctrl+Z_ desfaz uma palavra inserida em um só passo.

Digitar um espaço, rolar o texto ou mover o cursor para outro lugar também fecha a lista. Depois de um comando ou opção cuja próxima palavra tem sugestões, como `data` ou `-format`, ela abre de novo para essa palavra.

A configuração _Autocompletar_ pode fazer a lista abrir só com _Ctrl+Espaço<!-- macos: ⌥Esc -->_, ou nunca.

O autocompletar também funciona em arquivos `.th2` no modo texto (veja [Modo texto](#modo-texto)).

#### Comandos, opções e valores

A lista oferece:

* os comandos do bloco em que o cursor está, primeiro o `end…` que fecha o bloco;
* as opções de um comando, depois de `-`;
* os valores que uma opção aceita;
* os valores de argumentos, como os estilos e leituras de `data`, `units`, `flags`, ou os tipos e formatos de `export`.

#### Nomes do projeto

A lista também oferece nomes, como o Mapiah os leu por último no projeto:

* **Depois de `input` e `source`**: os arquivos e pastas ao lado do arquivo, primeiro os arquivos `.th`, `.th2` e `thconfig`. Digite uma pasta, como `caves/`, para listar o que há nela. Os arquivos podem demorar um instante para aparecer.
* **Depois de `select` e `unselect`**: topografias, mapas e croquis, pelo nome completo, como `first.main` ou `s1@first.main`.
* **Depois de `equate`**: bases, nomeadas a partir da topografia em que o cursor está, como `3@deep`.
* **Depois de `join`**: croquis, linhas e pontos, nomeados da mesma forma.
* **Depois de `fix`, `station`, `extend` e `mark`, dentro de um `centreline`**: as bases das suas linhas de dados e do projeto.
* **Dentro de um bloco `map`**: mapas e croquis.
* **Depois de `-layout`**: layouts.

Para `join`, a lista segue o que o Therion aceita:

* Só são oferecidos linhas e pontos com ID, já que um `join` não pode citar os outros.
* Depois de um croqui, só são oferecidos croquis. Depois de uma linha ou de um ponto, só linhas e pontos.
* Cada linha é seguida do seu primeiro ponto (`:0`), do último (`:end`) e das suas marcas. Primeiro e último seguem a ordem do arquivo. Digite `:` depois do nome da linha para listá-los de novo.

#### Fins de bloco

Inserir uma palavra que abre um bloco também acrescenta o `end…` que o fecha, abaixo de uma linha vazia. O cursor fica depois da palavra. Isso vale para palavras como `survey`, `centreline`, `map`, `scrap`, `surface`, `layout` e `code`.

Nenhum `end…` é acrescentado quando o bloco já está fechado mais abaixo. `source` também não ganha um, pois quase sempre só nomeia um arquivo.

_Ctrl+Z_ remove a palavra e o seu `end…` juntos. Para desligar os fins de bloco, use a configuração _Autocompletar acrescenta fins de bloco_.

### Comentar linhas

Pressione _Ctrl+/_, ou escolha _Alternar comentário_ no menu do botão direito do texto, para comentar ou descomentar as linhas selecionadas. Sem seleção, o comando age sobre a linha do cursor.

* Se todas as linhas estão comentadas, cada uma perde o seu primeiro `#`.
* Senão, cada uma recebe um `#` no início. Uma linha que já estava comentada recebe um segundo.

Um _Ctrl+Z_ desfaz a alteração.

Alguns detalhes:

* A linha inteira é comentada, mesmo que só parte dela esteja selecionada.
* Uma seleção que termina no início de uma linha não inclui essa linha.
* Linhas vazias, ou só com espaços ou tabulações, ficam como estão.
* Só conta um `#` bem no início da linha. Uma linha como `  # nota` não é tratada como comentada.

O comando não é oferecido quando o texto não pode ser editado, ou quando todas as linhas estão vazias.

### Problemas no texto

Um ponto na margem, ao lado do número da linha, marca uma linha com um problema. Deixe o ponteiro sobre o ponto ou o número para ler as mensagens.

Os problemas vêm de dois lugares:

* **O Mapiah** os encontra quando lê o arquivo, e de novo enquanto você edita.
* **O Therion** os relata quando é executado.

Os dois tipos também aparecem na árvore do projeto. Para ir a um problema, clique nele: o arquivo abre na linha dele. Alguns problemas relatados pelo Therion não têm arquivo ou linha. Eles só ficam na saída da execução.

### Régua de visão geral

A faixa estreita na borda direita do texto representa o arquivo inteiro, da primeira linha, no alto, à última, embaixo. Clique ou arraste nela para rolar o texto até ali. O retângulo sombreado é a parte que você vê na tela.

Traços coloridos mostram onde estão as coisas:

* à esquerda, as alterações desde que o arquivo foi salvo pela última vez: **verde** para linhas adicionadas, **azul** para linhas modificadas e um traço fino **vermelho** onde linhas foram removidas;
* no meio, **laranja** para as ocorrências, enquanto a barra de localizar está aberta, e **cinza** para as linhas selecionadas. A ocorrência atual é mais escura;
* à direita, as linhas com problemas, na cor dos seus pontos da margem: **vermelho** para erros, **âmbar** para avisos e **azul** para informações.

As mesmas cores marcam as próprias linhas, em uma faixa entre os números das linhas e o texto. Ali, os problemas têm só o seu ponto. Onde as marcas se sobrepõem nessa faixa, a seleção fica por cima, depois as ocorrências e as alterações.

## Modo texto

Você pode editar um arquivo `.th2` como texto, na própria aba dele.

1. Clique em _Texto_ no canto superior direito da área de desenho, ou pressione F2.
2. Edite o texto.
3. Clique em _Área de desenho_, ou pressione F2, para voltar ao desenho.

Voltar aplica as suas alterações ao desenho. Salvar no modo texto também as aplica.

Os botões da área de desenho e a barra de status ficam ocultos no modo texto.

### Se o texto tem problemas

Um texto com problemas nunca é aplicado nem salvo. As linhas são marcadas, e o Mapiah deixa você escolher:

* _Continuar editando_, para corrigi-las;
* _Descartar alterações do texto_, para voltar à área de desenho com o arquivo como estava. Esse botão também fica na barra de ferramentas do texto.

Além dos erros de [arquivos com problemas](#arquivos-com-problemas), também são problemas: um caractere que a codificação do arquivo não tem e um texto que o Mapiah não consegue ler.

### Marcadores

Outros marcadores aparecem enquanto você edita. Eles não impedem que o texto seja aplicado.

**Marcadores informativos** mostram o que salvar vai mudar:

* linhas que serão reescritas;
* linhas inúteis que serão apagadas, a não ser que a configuração _Manter linhas inúteis_ esteja ligada;
* configurações que vão subir para o início do arquivo, e para qual linha;
* linhas ou fins de linha que serão adicionados.

**Marcadores de aviso** mostram as linhas que o Therion lê de outro modo (veja [Arquivos com avisos](#arquivos-com-avisos)).

### Cursor e seleção

O cursor começa no primeiro elemento selecionado ou, sem nada selecionado, no croqui ativo. O texto rola para mostrar essa linha, com até 5 linhas antes e depois dela.

Quando você volta à área de desenho, a linha do cursor diz o que fica selecionado:

* um ponto, linha ou área: esse elemento;
* um ponto de linha: esse ponto, com a linha aberta para edição;
* um croqui: nada, mas o croqui se torna o ativo;
* uma linha fora dos croquis: nada.

A área de desenho se move para mostrar a seleção. Ela só afasta o zoom se a seleção não couber.

### Desfazer e salvar

* **No modo texto**, Ctrl+Z e Ctrl+Shift+Z desfazem e refazem as suas edições do texto uma por vez, como no [editor de texto do projeto](#desfazer-e-reverter).
* **Quando não há mais edições para desfazer**, Ctrl+Z continua nas alterações feitas antes delas na área de desenho, e o texto acompanha.
* **De volta à área de desenho**, eles também passam pelas suas edições do texto uma por vez.

Os botões _Desfazer_ e _Refazer_ da barra de ferramentas do editor de texto fazem o mesmo.

Na área de desenho, um passo pode levar a um texto com erros, como uma linha que você não tinha terminado de digitar. O Mapiah mostra então o texto em vez do desenho, na linha que mudou e com os erros marcados. Continue desfazendo ou refazendo: o desenho volta assim que o texto não tiver erros.

Se você digitar nesse texto, fica no modo texto até sair dele.

Se você desfizer algumas edições e depois digitar, as edições desfeitas são descartadas, como no editor de texto do projeto. Se você também tiver desfeito alterações feitas na área de desenho, nada é descartado.

O histórico de desfazer é mantido quando você salva, e quando você sai do modo texto e entra nele de novo.

_Salvar como_ verifica o texto antes de pedir o nome. Se você cancelar, nada muda.

Depois de salvar, desfazer ou refazer, o Mapiah pode não conseguir abrir o texto de novo. Ele então volta à área de desenho e mostra uma mensagem. Nada é perdido: pressione F2 para abrir o texto.

### Localizar, comentar e outras ferramentas

Estas funcionam como no [editor de texto do projeto](#editor-de-texto-do-projeto):

* **Localizar** (Ctrl+F) e **substituir** (Ctrl+H<!-- macos: ⌥⌘F -->). F3<!-- macos: ⌘G --> vai para a próxima ocorrência, e Shift+F3<!-- macos: ⇧⌘G --> para a anterior. A pesquisa em todos os arquivos não inclui os arquivos `.th2`.
* **Alternar comentário** (Ctrl+/). Descomentar uma linha `##XTHERION##` deixa `#XTHERION##`, que o XTherion não lê mais.
* **Régua de visão geral**. As linhas alteradas são as que diferem do arquivo como foi salvo pela última vez. Elas incluem as alterações feitas na área de desenho e por comandos como _Renomear base…_. Em um desenho nunca salvo, são as alteradas desde que você entrou no modo texto.

### Autocompletar no modo texto

Funciona como no editor de texto do projeto (veja [Autocompletar](#autocompletar)), e oferece o que cabe em um arquivo `.th2`:

* **Fora de um croqui**: `scrap`, `join` e `encoding`.
* **Dentro de um croqui**: `point`, `line`, `area` e `join`.
* **Tipos**: os tipos de pontos, linhas e áreas. Depois de `tipo:`, os subtipos deles, como em `wall:blocks`.
* **Opções**: depois de `-`, as opções para aquele tipo que ainda não estão na linha, e depois os valores delas.
* **Em um bloco `line`**: as opções de ponto de linha para aquele tipo, como `smooth`, `l-size` ou `altitude`, e os valores delas.
* **Em um bloco `area`**: os IDs das linhas do croqui que a área ainda não tem.
* **Bases**: depois de `-name` em um ponto `station`, e depois de `-from` em um ponto `extra`.
* **Croquis**: depois de `-scrap` em um ponto `section`.
* **Depois de `join`**: o mesmo que em um arquivo `.th`, inclusive os elementos do texto que você está editando.

`scrap`, `line` e `area` também ganham o `end…` que os fecha.

As bases e os croquis são nomeados a partir da topografia que lê o arquivo. Coordenadas não são oferecidas.

### A árvore do projeto no modo texto

* **Clique em uma linha da árvore** para mover o cursor até aquele elemento ou croqui. A seleção da área de desenho e o croqui ativo não mudam.
* _Copiar_, no menu do botão direito de um elemento, copia o texto dele, para você colar. O ID também é copiado. Se você colar no mesmo arquivo, mude o ID, já que ele não pode se repetir.
* **A visibilidade dos croquis** pode ser alterada, como na área de desenho.

Estes ficam desabilitados: arrastar, mudar a ordem, _Mover para o croqui_, _Recortar_, _Duplicar_, _Apagar_, _Adicionar croqui_, _Opções…_ e o botão _Propriedades do arquivo_ da aba. Volte à área de desenho para usá-los.

Para mudar a codificação, edite a linha `encoding`.

### Detalhes

* **Configurações do arquivo**: configurações encontradas mais abaixo sobem para junto das que estão no início do arquivo. Os comentários e linhas vazias entre estas são mantidos. Isso também acontece quando você salva pela área de desenho (veja [Formato original do arquivo](#formato-original-do-arquivo)).
* **Fins de linha**: um arquivo que tem um retorno de carro sem avanço de linha não pode ser aberto no modo texto. Corrija os fins de linha dele em outro editor e recarregue-o.
* **Imagens**: se uma imagem está sendo inserida, o Mapiah espera por ela antes de entrar no modo texto.
* Enquanto o Mapiah aplica ou salva o texto, os cliques na árvore do projeto são ignorados e o autocompletar não oferece nada.

## Arquivos com problemas

Um arquivo `.th2` está com problemas quando tem erros que impedem o Mapiah de mostrá-lo na área de desenho. Os elementos dele também não aparecem na árvore, até que você o corrija.

Exemplos de erros:

* um ponto, linha ou área fora de um croqui;
* um croqui dentro de outro croqui;
* um `endscrap` sem um croqui aberto, ou um `endline`, `endarea` ou `endscrap` faltando;
* uma borda de área que não indica uma linha válida;
* um ID repetido: dois elementos ou croquis do arquivo com o mesmo;
* um comando malformado, um comando desconhecido ou uma opção desconhecida.

Um tipo desconhecido de ponto, linha ou área não é um erro.

### Encontrar os erros

* **Na árvore do projeto**, um indicador no arquivo mostra o número de erros. Deixe o ponteiro sobre ele para ver os primeiros.
* **Numa aba**, uma página lista todos os erros, com o número e o texto de cada linha. _Detalhes_ mostra a mensagem original, útil quando você relata um problema. _Copiar caminho_ copia o caminho do arquivo.

### Corrigir o arquivo no Mapiah

1. Abra o arquivo.
2. Clique em _Editar como texto_, ou pressione F2. O cursor vai para o primeiro erro.
3. Corrija as linhas marcadas.
4. Salve o arquivo.

A área de desenho fica disponível assim que o texto não tem mais erros e é aplicado, o que acontece quando você salva ou sai do modo texto. Depois disso, desfazer não traz de volta o arquivo com problemas.

Se você sair do modo texto sem salvar, a correção é uma alteração não salva.

Se você sair do modo texto (com _Sair do modo texto_ ou F2) quando ainda há erros, o que acontece depende do texto:

* Se você o alterou, o Mapiah diz que ele não pode ser aplicado, e deixa você continuar editando ou descartar as alterações.
* Se não o alterou, a página com os erros volta.

Um arquivo que não pode ser lido como texto, ou que não é válido na sua codificação, não pode ser aberto assim. Uma mensagem diz o que corrigir.

### Corrigir o arquivo em outro programa

1. Corrija o arquivo no outro programa e salve-o.
2. No Mapiah, clique em _Recarregar_ na página do arquivo, ou clique com o botão direito na linha dele na árvore do projeto e escolha _Recarregar_.

Se o arquivo tiver alterações não salvas no Mapiah, ele pergunta antes. _Salvar_ as salva e recarrega, _Não salvar_ as descarta e recarrega, e _Cancelar_ não recarrega.

_Recarregar_ também aparece na árvore do projeto para um arquivo que não pôde ser carregado por outro motivo.

### Arquivos com problemas e o Therion

O Therion pode falhar por causa de um arquivo com problemas. O diálogo _Executar Therion_ avisa sobre os arquivos com problemas do projeto, mas a execução começa mesmo assim.

O Therion lê os arquivos do disco, então uma correção ainda não salva não conta. O aviso a marca com "(correção não salva)".

O aviso é só sobre arquivos que o Mapiah carregou. Se você salvar uma correção com um novo nome com _Salvar como_, o arquivo original continua com problemas, e o Mapiah pode não avisar sobre ele.

### Arquivos com avisos

Algumas linhas estão certas para o Mapiah, mas o Therion as lê de outro modo e em geral acusa um erro. Elas não deixam o arquivo com problemas. O Mapiah avisa sobre elas:

* **Na árvore do projeto**, um indicador de aviso mostra o número dessas linhas. Deixe o ponteiro sobre ele para ver as primeiras.
* **No modo texto**, cada linha tem um marcador de aviso.

Os avisos são atualizados enquanto você edita. Para abrir arquivos com avisos direto no modo texto, ligue a configuração _Abrir arquivos com avisos no modo texto_.

Estas linhas recebem um aviso:

* **Um `#` dentro de uma palavra**, como em `point 1 2 station#x`. Para o Therion, ele não começa um comentário.
* **Um `#` onde deveria estar um valor**, como em `-text #b`. Para o Therion, ele começa um comentário, então `-text` fica sem valor.
* **Um espaço não separável**, ou outro espaço especial, entre duas palavras. O Therion as lê como uma só palavra.
* **Aspas duplas no nome de uma base ou de um croqui**, como em `-name "c""d"`. O Therion as recusa.
* **Um ID no `endscrap` que não é o do seu croqui**, ou que tem outros caracteres além de letras sem acentos, dígitos, `_`, `/` e `-`, como em `endscrap x.s`. O Therion o recusa, mesmo quando `scrap x.s` está certo. O ID pode ser omitido: `endscrap`.
* **Um comando ou uma opção que não está em minúsculas**, como em `POINT 1 2 station`, `-Text` ou `Smooth off`. O mesmo vale para os valores de opções como `-align`, `-clip` ou `smooth`, como em `-align TOP`.
