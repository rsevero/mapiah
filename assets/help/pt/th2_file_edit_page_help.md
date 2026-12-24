<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Aqui é onde toda a edição de arquivos TH2 é feita.

_Observação: no Mapiah as teclas Ctrl e Meta (Command no macOS) são intercambiáveis. Nas menções de atalhos abaixo usa-se "Ctrl" por brevidade._

## Índice
- [Índice](#índice)
- [Barra superior](#barra-superior)
- [Abas de arquivo](#abas-de-arquivo)
  - [Abas em janelas próprias](#abas-em-janelas-próprias)
- [Editor de texto do projeto](#editor-de-texto-do-projeto)
  - [Desfazer e reverter](#desfazer-e-reverter)
  - [Localizar e substituir](#localizar-e-substituir)
  - [Autocompletar](#autocompletar)
  - [Comentar linhas](#comentar-linhas)
  - [Problemas no texto](#problemas-no-texto)
  - [Régua de visão geral](#régua-de-visão-geral)
- [Ordem de desenho e árvore de elementos](#ordem-de-desenho-e-árvore-de-elementos)
  - [O que as linhas da árvore mostram](#o-que-as-linhas-da-árvore-mostram)
  - [Selecionar elementos na árvore](#selecionar-elementos-na-árvore)
  - [Como a ordem funciona](#como-a-ordem-funciona)
  - [Mudar a ordem](#mudar-a-ordem)
- [Arquivos com problemas](#arquivos-com-problemas)
  - [Encontrar os erros](#encontrar-os-erros)
  - [Corrigir o arquivo no Mapiah](#corrigir-o-arquivo-no-mapiah)
  - [Corrigir o arquivo em outro programa](#corrigir-o-arquivo-em-outro-programa)
  - [Arquivos com problemas e o Therion](#arquivos-com-problemas-e-o-therion)
  - [Arquivos com avisos](#arquivos-com-avisos)
- [Modo texto](#modo-texto)
  - [Se o texto tem problemas](#se-o-texto-tem-problemas)
  - [Marcadores](#marcadores)
  - [Cursor e seleção](#cursor-e-seleção)
  - [Desfazer e salvar](#desfazer-e-salvar)
  - [Localizar, comentar e outras ferramentas](#localizar-comentar-e-outras-ferramentas)
  - [Autocompletar no modo texto](#autocompletar-no-modo-texto)
  - [A árvore do projeto no modo texto](#a-árvore-do-projeto-no-modo-texto)
  - [Detalhes](#detalhes)
- [Janela de edição](#janela-de-edição)
  - [Canto superior direito](#canto-superior-direito)
  - [Canto inferior direito](#canto-inferior-direito)
  - [Lupa](#lupa)
- [Desenhando linhas](#desenhando-linhas)
  - [Conexão de mapa](#conexão-de-mapa)
- [Selecionando elementos](#selecionando-elementos)
- [Operações com elementos](#operações-com-elementos)
  - [Copiar e colar](#copiar-e-colar)
  - [Recortar](#recortar)
  - [Duplicar](#duplicar)
  - [Criar IDs](#criar-ids)
- [Opções do elemento](#opções-do-elemento)
  - [Opções em uma janela própria](#opções-em-uma-janela-própria)
- [Opções padrão](#opções-padrão)
- [Salvar](#salvar)
  - [Formato original do arquivo](#formato-original-do-arquivo)
- [Imagens](#imagens)
  - [Visibilidade da imagem](#visibilidade-da-imagem)
  - [Modo de transformação da imagem](#modo-de-transformação-da-imagem)
  - [Movimento da imagem](#movimento-da-imagem)
  - [Redimensionamento da imagem](#redimensionamento-da-imagem)
  - [Rotação da imagem](#rotação-da-imagem)
  - [Visibilidade da grade](#visibilidade-da-grade)
  - [Contornos das passagens](#contornos-das-passagens)
  - [Reordenação de imagens](#reordenação-de-imagens)
- [Modificadores de arrasto](#modificadores-de-arrasto)
  - [Elementos selecionados](#elementos-selecionados)
  - [Pontos finais/controle em edição de linha](#pontos-finaiscontrole-em-edição-de-linha)
- [Croquis](#croquis)
  - [Visibilidade do croqui](#visibilidade-do-croqui)
  - [Reordenação de croquis](#reordenação-de-croquis)
- [Simplificar linhas](#simplificar-linhas)
  - [Métodos de simplificação](#métodos-de-simplificação)
  - [Segmentos de linha em curva Bézier](#segmentos-de-linha-em-curva-bézier)
  - [Segmentos de linha mistos](#segmentos-de-linha-mistos)
  - [Segmentos de linha reta](#segmentos-de-linha-reta)
- [Converter segmentos de linha](#converter-segmentos-de-linha)
- [Dividir linha nos pontos selecionados](#dividir-linha-nos-pontos-selecionados)
- [Dividir linhas em cruzamentos](#dividir-linhas-em-cruzamentos)
- [Juntar linhas em extremidades coincidentes](#juntar-linhas-em-extremidades-coincidentes)
- [Juntar](#juntar)
- [Mesclar áreas](#mesclar-áreas)
- [Esconder elementos](#esconder-elementos)
- [Pesquisar e selecionar](#pesquisar-e-selecionar)
- [Ajuste](#ajuste)
- [Zoom e pan](#zoom-e-pan)

## Barra superior

* ![Ícone salvar](assets/help/images/iconSave.png "Salvar") _Salvar_ (Ctrl+S): salva o arquivo da aba ativa. Só fica habilitado quando há alterações a salvar.
* ![Ícone salvar como](assets/help/images/iconSaveAs.png "Salvar como") _Salvar como_ (Shift+Ctrl+S): salva o arquivo ativo com outro nome.
* _Salvar todos_ (Ctrl+Alt+S): salva todos os arquivos com alterações não salvas. Só aparece enquanto há algum.
* ![Ícone executar Therion](assets/help/images/iconRunTherion.png "Executar Therion") _Executar Therion_ (T): executa o Therion no projeto aberto. Fica desabilitado sem um projeto que tenha arquivo de configuração, e enquanto a aba ativa for um arquivo fora do projeto.
* ![Ícone configurações](assets/help/images/iconSettings.png "Configurações") _Configurações_: abre as configurações do Mapiah.
* ![Ícone atalhos de teclado](assets/help/images/iconKeyboardShortcuts.png "Atalhos de teclado") _Atalhos de teclado_ (Ctrl+K): mostra os atalhos.
* ![Ícone ajuda](assets/help/images/iconHelp.png "Ajuda") _Ajuda_ (F1): mostra este diálogo.
* ![Ícone sobre](assets/help/images/iconAbout.png "Sobre o Mapiah") _Sobre o Mapiah_: mostra a versão do Mapiah e outras informações.

Numa janela estreita, tudo isso fica no menu _Mais ações_.

Para abrir um projeto ou um arquivo, pressione Ctrl+O. Sem projeto aberto, você também pode usar os botões da árvore do projeto.

## Abas de arquivo

Cada arquivo aberto tem uma aba no topo da janela. A ativa fica destacada.

* **Mudar para um arquivo**: clique na aba dele. Cada arquivo mantém o seu estado, então você pode ir de um a outro sem perder o seu trabalho.
* **Fechar um arquivo**: clique no **X** da aba dele.
* **Mudar a codificação de um arquivo `.th2`**: clique no botão _Propriedades do arquivo_ da aba dele.
* **Rolar as abas**: arraste-as para os lados, quando não cabem todas.
* **Ver o caminho completo de um arquivo**: deixe o ponteiro sobre o nome dele.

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

## Editor de texto do projeto

Os arquivos de configuração e `.th` abrem em abas de texto. O editor colore os comandos do Therion, e pode recolher blocos para facilitar a leitura do arquivo.

Quando você para de digitar, o Mapiah lê o texto de novo e atualiza a árvore do projeto. O arquivo tem alterações não salvas enquanto o texto dele difere do que está no disco.

### Desfazer e reverter

* _Ctrl+Z_ desfaz e _Ctrl+Shift+Z_ refaz. O texto que mudou fica selecionado. Os botões _Desfazer_ e _Refazer_ da barra de ferramentas do editor fazem o mesmo.
* O botão _Reverter alterações não salvas_ descarta todas as alterações não salvas de uma vez.

Desfazer até o texto salvo deixa o arquivo sem alterações não salvas.

O que você digita sem pausa é desfeito em um só passo. Cada comando também é um passo, como _Alternar comentário_, uma palavra inserida pelo autocompletar ou uma substituição. O mesmo vale para uma alteração que um comando do projeto faz no arquivo, como _Fixar base…_, mesmo que o arquivo não estivesse aberto numa aba.

Cada arquivo guarda o seu histórico de desfazer enquanto o projeto está aberto, mesmo depois que você salva o arquivo ou fecha a aba dele. Fechar ou atualizar o projeto o apaga.

### Localizar e substituir

**No arquivo ativo**, pressione _Ctrl+F_ ou clique na lupa da barra de ferramentas do editor. O Mapiah procura quando você para de digitar, ou na hora quando você pressiona _Enter_.

**Em todos os arquivos do projeto**, pressione _Ctrl+Shift+F_ ou clique na lupa no topo da árvore do projeto. Os arquivos `.th2` não são pesquisados.

Para substituir, clique em _Alternar substituição_ no início da barra de localizar. No arquivo ativo, você pode usar _Substituir_ ou _Substituir todas_. Em todos os arquivos, só _Substituir todas_.

### Autocompletar

Enquanto você digita, uma lista ao lado do cursor oferece as palavras que cabem ali. Só são oferecidas as palavras que começam com o que você digitou.

* _Enter_, _Tab_ ou um clique insere a palavra destacada.
* _Seta para cima_ e _Seta para baixo_ movem o destaque, e _Page Up_ e _Page Down_ o movem uma página.
* _Esc_ fecha a lista. Um segundo _Esc_ fecha a barra de localizar.
* _Shift+Enter_ fecha a lista e quebra a linha.
* _Ctrl+Espaço_ abre a lista a qualquer momento, mesmo antes de você digitar algo.
* _Ctrl+Z_ desfaz uma palavra inserida em um só passo.

Digitar um espaço, rolar o texto ou mover o cursor para outro lugar também fecha a lista. Depois de um comando ou opção cuja próxima palavra tem sugestões, como `data` ou `-format`, ela abre de novo para essa palavra.

A configuração _Autocompletar_ pode fazer a lista abrir só com _Ctrl+Espaço_, ou nunca.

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

* **roxo**: linhas alteradas desde que o arquivo foi salvo pela última vez. Uma linha fina mostra onde linhas foram removidas;
* **cinza**: linhas selecionadas;
* **verde-azulado**: ocorrências, enquanto a barra de localizar está aberta. A atual é mais escura;
* **a cor dos pontos da margem**: linhas com problemas.

Onde eles se sobrepõem, os problemas ficam por cima, depois a seleção, as ocorrências e as alterações.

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

## Arquivos com problemas

Um arquivo `.th2` está com problemas quando tem erros que impedem o Mapiah de mostrá-lo na área de desenho. Os elementos dele também não aparecem na árvore, até que você o corrija.

Exemplos de erros:

* um ponto, linha ou área fora de um croqui;
* um croqui dentro de outro croqui;
* um `endscrap` sem um croqui aberto, ou um `endline`, `endarea` ou `endscrap` faltando;
* uma borda de área que não indica uma linha válida;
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
* **Um comando ou uma opção que não está em minúsculas**, como em `POINT 1 2 station`, `-Text` ou `Smooth off`. O mesmo vale para os valores de opções como `-align`, `-clip` ou `smooth`, como em `-align TOP`.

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

Além dos erros de [arquivos com problemas](#arquivos-com-problemas), também são problemas: um ID repetido, um caractere que a codificação do arquivo não tem e um texto que o Mapiah não consegue ler.

### Marcadores

Outros marcadores aparecem enquanto você edita. Eles não impedem que o texto seja aplicado.

**Marcadores informativos** mostram o que salvar vai mudar:

* linhas que serão reescritas ou removidas, como pontos de linha repetidos, linhas com menos de dois pontos e áreas sem borda;
* configurações que vão subir para o início do arquivo, e para qual linha;
* linhas ou fins de linha que serão adicionados.

**Marcadores de aviso** mostram as linhas que o Therion lê de outro modo (veja [Arquivos com avisos](#arquivos-com-avisos)).

### Cursor e seleção

O cursor começa no primeiro elemento selecionado ou, sem nada selecionado, no croqui ativo.

Quando você volta à área de desenho, a linha do cursor diz o que fica selecionado:

* um ponto, linha ou área: esse elemento;
* um ponto de linha: esse ponto, com a linha aberta para edição;
* um croqui: nada, mas o croqui se torna o ativo;
* uma linha fora dos croquis: nada.

A área de desenho se move para mostrar a seleção. Ela só afasta o zoom se a seleção não couber.

### Desfazer e salvar

* **Antes de você editar o texto**, Ctrl+Z e Ctrl+Shift+Z desfazem e refazem as alterações feitas na área de desenho, e o texto acompanha.
* **Depois da sua primeira edição**, eles só agem sobre o texto, como no [editor de texto do projeto](#desfazer-e-reverter).
* **De volta à área de desenho**, todas as suas edições do texto são desfeitas em um só passo. As alterações feitas antes delas na área de desenho também podem ser desfeitas.

O histórico de desfazer do texto recomeça cada vez que você entra no modo texto, e cada vez que você salva.

_Salvar como_ verifica o texto antes de pedir o nome. Se você cancelar, nada muda.

Depois de salvar, desfazer ou refazer, o Mapiah pode não conseguir abrir o texto de novo. Ele então volta à área de desenho e mostra uma mensagem. Nada é perdido: pressione F2 para abrir o texto.

### Localizar, comentar e outras ferramentas

Estas funcionam como no [editor de texto do projeto](#editor-de-texto-do-projeto):

* **Localizar e substituir** (Ctrl+F). A pesquisa em todos os arquivos não inclui os arquivos `.th2`.
* **Alternar comentário** (Ctrl+/). Descomentar uma linha `##XTHERION##` deixa `#XTHERION##`, que o XTherion não lê mais.
* **Régua de visão geral**. As linhas alteradas são as que diferem do texto de quando você entrou no modo texto ou salvou pela última vez.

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

## Janela de edição

### Canto superior direito
Os botões ficam em duas linhas. Primeira linha:
* ![Botão pesquisar](assets/help/images/buttonSearch.png "Pesquisar")  _Pesquisar_: abre a caixa de diálogo de pesquisa e seleção. (Ver [Pesquisar e selecionar](#pesquisar-e-selecionar))
* ![Botão apagar](assets/help/images/buttonDelete.png "Apagar")  _Apagar_: apaga os elementos atualmente selecionados. Só fica habilitado se houver pelo menos um elemento selecionado. (Delete/Backspace)
* ![Botão desfazer](assets/help/images/buttonUndo.png "Desfazer")  _Desfazer_: desfaz a última operação de edição executada. Só fica habilitado se houver pelo menos uma operação a desfazer. (Ctrl+Z)
* ![Botão refazer](assets/help/images/buttonRedo.png "Refazer")  _Refazer_: refaz a última operação desfeita. Só fica habilitado se houver pelo menos uma operação a refazer. (Ctrl+Shift+Z)

Segunda linha, com os auxílios de visualização e edição:
* _Texto_: mostra o arquivo como texto (veja [Modo texto](#modo-texto)). (F2)
* ![Botão lupa](assets/help/images/buttonLoupe.png "Lupa")  _Lupa_: liga e desliga a lupa. (Ver [Lupa](#lupa)) (Ctrl+Alt+Z)
* _Marcas de direção_: liga e desliga as marcas de direção nas linhas não selecionadas, como a configuração _Mostrar marcas de direção em linhas não selecionadas_. Aparece pressionado enquanto elas estão ligadas. (Ctrl+Alt+R)
* ![Botão Ajustar a pontos](assets/help/images/buttonSnap.png "Ajustar a pontos")  _Ajustar a pontos_: alterna a janela _Alvos de ajuste_, onde são apresentadas as opções de ajuste.
* _Opções padrão_: abre a janela de opções padrão, onde é possível configurar valores padrão de opções para novos pontos, linhas e áreas. (O sem elementos selecionados)

Caso existam operações na pilha de refazer e uma nova operação de edição seja executada, a pilha de refazer é migrada para a pilha de desfazer, mantendo os "refazer" acessíveis.

### Canto inferior direito
* ![Botão imagens](assets/help/images/buttonImages.png "Imagens")  _Imagens_: abre a janela de imagens (overlay). Mostra todas as imagens inseridas no arquivo atual. Cada linha de imagem possui uma caixa de seleção de visibilidade, uma caixa de seleção de visibilidade da grade (somente imagens XVI), um botão de exclusão e um identificador de arrasto para reordenação. Também apresenta um botão "Adicionar imagem (I)". (Alt+I)
* ![Botão selecionar elemento](assets/help/images/buttonSelectElement.png "Selecionar elemento")  _Selecionar elemento_: permite selecionar elementos no arquivo TH2. (C)
* ![Botão editar linha](assets/help/images/buttonLineEdit.png "Editar linha")  _Editar linha_: permite editar linhas individuais no arquivo TH2. (N)
  * Um clique duplo em uma linha ou em um de seus segmentos de linha visíveis, usando a ferramenta _Selecionar elemento_, também entra no modo _Editar linha_ para aquela linha.
  * Pressione _Esc_ para desselecionar os pontos de linha selecionados; sem pontos de linha selecionados, _Esc_ sai do modo _Editar linha_, e a linha continua selecionada.
  * Arraste um segmento de linha de curva Bézier por um ponto da própria curva para curvá-lo: os pontos finais ficam no lugar e o ponto agarrado acompanha o cursor. Junções suaves continuam suaves. Depois, os pontos finais do segmento ficam selecionados. Mantenha _Ctrl_ pressionado durante o arrasto para restringir o movimento à direção horizontal ou vertical dominante, ou _Shift_ para desativar o ajuste temporariamente. Arrastar um segmento de linha reta continua desenhando uma janela de seleção.
* ![Botão adicionar elemento](assets/help/images/buttonAddElement.png "Adicionar elemento")  _Adicionar elemento_: permite adicionar novos elementos ao arquivo TH2. Ao passar o mouse, os botões abaixo são mostrados:
  * ![Botão adicionar ponto](assets/help/images/buttonAddPoint.png "Adicionar ponto")  _Adicionar ponto_: adiciona um novo ponto ao arquivo TH2. (P)
  * ![Botão adicionar linha](assets/help/images/buttonAddLine.png "Adicionar linha")  _Adicionar linha_: adiciona uma nova linha ao arquivo TH2. (L)
  * ![Botão adicionar linha à mão livre](assets/help/images/buttonAddFreehandLine.png "Adicionar linha à mão livre")  _Adicionar linha à mão livre_: desenha uma nova linha arrastando o ponteiro; o traço é simplificado e armazenado como uma série de segmentos retos. (F)
  * ![Botão adicionar área](assets/help/images/buttonAddArea.png "Adicionar área")  _Adicionar área_: adiciona uma nova área ao arquivo TH2. (A)
* ![Botão opções de zoom](assets/help/images/buttonZoomOptions.png "Opções de zoom")  _Opções de zoom_: apresenta as opções de zoom. Ao passar o mouse, os botões abaixo são mostrados:
  * ![Botão zoom in](assets/help/images/buttonZoomIn.png "Aproximar")  _Aproximar_: dá zoom in na visualização do arquivo TH2. (= ou +)
  * ![Botão zoom 1:1](assets/help/images/buttonZoomOneToOne.png "Zoom 1:1")  _Zoom 1:1_: ajusta a visualização para mostrar os elementos no tamanho original, isto é, cada ponto TH2 corresponde a um pixel de tela. (1)
  * ![Botão zoom na seleção](assets/help/images/buttonZoomSelection.png "Zoom na seleção")  _Zoom na seleção_: ajusta a visualização para mostrar os elementos atualmente selecionados. (2)
  * ![Botão zoom no croqui](assets/help/images/buttonZoomScrap.png "Zoom no croqui")  _Zoom no croqui_: ajusta a visualização para mostrar o croqui atualmente selecionado. (3)
  * ![Botão zoom no arquivo](assets/help/images/buttonZoomFile.png "Zoom no arquivo")  _Zoom no arquivo_: ajusta a visualização para mostrar todos os elementos do arquivo. (4)
  * ![Botão zoom na janela de seleção](assets/help/images/buttonZoomSelectionWindow.png "Zoom na janela de seleção")  _Zoom na janela de seleção_: ajusta a visualização para mostrar a área selecionada pelo usuário com um arrasto do mouse. (5)
  * ![Botão zoom out](assets/help/images/buttonZoomOut.png "Afastar")  _Afastar_: dá zoom out na visualização do arquivo TH2. (- ou _)

### Lupa
Enquanto o mouse está sobre a área de desenho, uma lupa é exibida no canto inferior esquerdo, acima da barra de escala. Ela mostra o desenho ampliado em torno do cursor do mouse e acompanha o cursor enquanto ele se move pela área de desenho.

Arraste a aba na sua borda superior para movê-la para qualquer lugar sobre a área de desenho. A posição da lupa é lembrada a partir daí. Um clique duplo na aba a devolve ao canto. Cliques e arrastos sobre a lupa agem no desenho embaixo dela.

**Ctrl+Alt+Z**, ou o botão ![Botão lupa](assets/help/images/buttonLoupe.png "Lupa") no canto superior direito, a liga e desliga. As configurações _Mostrar lupa_ e _Ampliação da lupa_, na seção Edição TH2 das configurações, a controlam.

## Desenhando linhas
Ao desenhar linhas, cada novo segmento é inicialmente criado como um segmento de linha reta. Para convertê-lo em um segmento de curva Bézier, não solte o botão do mouse e arraste. A posição do mouse será tratada como a posição do único ponto de controle de uma curva Bézier quadrática.

O comportamento exato desse arrasto depende da opção de configuração "Método de criação de nova linha". "Quadrático do Mapiah" mantém o comportamento atual descrito abaixo e também permite manter _Shift_ pressionado durante o arrasto para restringir o ponto de controle ao múltiplo mais próximo do ângulo preferencial configurado em relação ao nó compartilhado. "Cúbico suave do xTherion" usa a posição arrastada como o futuro ponto de controle do próximo segmento, espelha o outro ponto de controle do segmento atual em torno do ponto final compartilhado e permite manter _Ctrl_ pressionado durante o arrasto para fixar a distância do ponto de controle espelhado. Ao definir esse ponto de controle no modo "Cúbico suave do xTherion", você também pode manter _Shift_ pressionado durante o arrasto para restringi-lo ao múltiplo mais próximo do ângulo preferencial configurado em relação ao nó compartilhado. Essa restrição por _Shift_ também pode ser combinada com _Alt_ no modo "Cúbico suave do xTherion".

Ao desenhar com "Quadrático do Mapiah" ou "Cúbico suave do xTherion", você também pode manter _Shift_ pressionado ao definir um nó para restringi-lo ao múltiplo mais próximo do ângulo preferencial configurado em relação ao nó anterior.

Ao desenhar com "Cúbico suave do xTherion", você também pode transformar o nó compartilhado em um ponto de canto separando os dois pontos de controle. Comece arrastando normalmente para definir o ponto de controle do segmento atual no nó final compartilhado. Depois, sem soltar o botão do mouse, mantenha _Alt_ pressionado e continue arrastando para redefinir apenas o futuro ponto de controle do próximo segmento. Isso mantém fixa a alça do segmento atual enquanto altera a próxima de forma independente.

Ao desenhar com "Quadrático do Mapiah" ou "Cúbico suave do xTherion", você pode pressionar _Backspace_ ou _Delete_ para remover o último nó criado. Se esse era o único segmento concluído até então, o Mapiah volta ao nó inicial original para que você possa continuar desenhando a partir dele.

Ao desenhar com "Quadrático do Mapiah" ou "Cúbico suave do xTherion", você pode pressionar _Esc_ para excluir todo o caminho inacabado e iniciar um novo.

Ao desenhar com "Quadrático do Mapiah" ou "Cúbico suave do xTherion", você pode pressionar _Shift+L_ para converter o último segmento (inacabado) de uma curva Bézier para uma linha reta, ou _Shift+U_ para convertê-lo de uma linha reta para uma curva Bézier. Ao converter para curva Bézier, os pontos de controle são posicionados em um terço e dois terços da corda do segmento.

Ao desenhar uma linha, você também pode mover pelo teclado o último nó criado:
* Pressione uma tecla _Seta_ para movê-lo pelo fator de ajuste configurado (`TH2Edit_NudgeFactor`), medido em pixels da área de desenho
* Pressione _Shift+Seta_ para mover por dez vezes o fator de ajuste
* Pressione _Alt+Seta_ para mover por 1 pixel de tela
* Pressione _Alt+Shift+Seta_ para mover por 10 pixels de tela

Curvas Bézier no Therion (e no Mapiah) são curvas cúbicas, isto é, têm 2 pontos de controle para cada segmento. Apenas durante a criação do segmento, o Mapiah finge que a curva Bézier sendo criada é uma Bézier quadrática (com apenas um ponto de controle) para dar flexibilidade ao usuário na criação do segmento.

Observe que, apesar de o Mapiah simular a existência de apenas um ponto de controle, uma curva Bézier cúbica real é criada com dois pontos de controle, como esperado.

### Conexão de mapa
Para os pontos do tipo Corte selecionados, ao pressionar Ctrl+Alt+X, o Mapiah procura por uma opção "Croqui" que termine com "-xs-BASE", onde BASE será tratada como a base onde o corte foi criado. Ele procura por um tipo de ponto base com sua opção "Nome" definida como BASE. Se ambos forem encontrados, uma linha do tipo "conexão de mapa" é criada entre o ponto do corte e o ponto da base.

## Selecionando elementos
Para selecionar um elemento, clique nele com a ferramenta _Selecionar elemento_ ativa. Para selecionar vários elementos, mantenha a tecla _Shift_ pressionada enquanto clica neles. Para desselecionar um elemento, mantenha a tecla _Shift_ pressionada enquanto clica nele. Para selecionar todos os elementos, use a opção _Selecionar tudo_ na ferramenta _Selecionar elemento_ ou use o atalho de teclado _Ctrl+A_.

Também é possível selecionar elementos arrastando uma janela de seleção com o mouse. Para fazer isso, clique e segure o botão esquerdo do mouse em uma parte vazia da área de desenho e arraste o mouse. Todos os elementos que estão total ou parcialmente dentro da janela de seleção serão selecionados. Para adicionar elementos à seleção, mantenha a tecla _Shift_ pressionada enquanto arrasta a janela de seleção.

Ao clicar em uma linha que define a borda de uma área, o comportamento depende das teclas modificadoras pressionadas:

1. **Sem modificador (ou modificadores diferentes de Ctrl+Shift)**: tanto a área quanto a linha são candidatas à seleção. Se exatamente uma delas já estiver selecionada, a outra é adicionada; caso contrário, a caixa de diálogo "Vários elementos clicados" é exibida para que você escolha qual(is) elemento(s) adicionar à seleção.
2. **Ctrl+clique (sem Alt nem Shift)**: apenas linhas de borda são adicionadas à seleção diretamente, sem exibir a caixa de diálogo. Se a área tiver mais de uma linha de borda, o primeiro clique seleciona todas as linhas de borda dessa área. Cliques adicionais com Ctrl, enquanto você mantiver Ctrl pressionado, percorrem as linhas de borda da mesma área na ordem em que aparecem nos `THAreaBorderTHIDs` da área e depois voltam a selecionar todas as linhas de borda.
3. **Ctrl+Alt+clique (sem Shift)**: apenas a área é adicionada à seleção diretamente, sem exibir a caixa de diálogo.

## Operações com elementos

### Copiar e colar
Elementos selecionados podem ser copiados para uma área de transferência (clipboard) e colados no arquivo atual ou em outro arquivo aberto.

**Para copiar elementos selecionados:**
- Pressione _Ctrl+C_
- Pelo menos um elemento deve estar selecionado

**Para colar elementos copiados:**
- Pressione _Ctrl+V_
- Os elementos colados aparecem no croqui atual
- Todos os elementos filhos (segmentos de linha, bordas de área, etc.) são automaticamente incluídos na colagem
- As referências de THID são automaticamente resolvidas para evitar conflitos: se o THID de um elemento colado já existe no arquivo de destino, um novo THID exclusivo é automaticamente gerado
- Os elementos colados se tornam a nova seleção, deixando-os prontos para edição ou movimento adicional
- A operação de colagem pode ser desfeita com _Ctrl+Z_

**Colagem entre arquivos:**
Quando você tem múltiplos arquivos abertos em abas, você pode copiar elementos de um arquivo e colá-los em outro arquivo. Simplesmente alterne para a aba do arquivo de destino e pressione _Ctrl+V_.

### Recortar
Elementos selecionados podem ser recortados (copiados para a área de transferência e imediatamente removidos do arquivo).

**Para recortar elementos selecionados:**
- Pressione _Ctrl+X_
- Pelo menos um elemento deve estar selecionado
- Os elementos são copiados para a área de transferência e então removidos do arquivo
- O conteúdo da área de transferência pode ser colado com _Ctrl+V_ no mesmo arquivo ou em outro arquivo aberto
- A operação de recortar pode ser desfeita com _Ctrl+Z_, que restaura os elementos nas suas posições originais

### Duplicar
Elementos selecionados podem ser rapidamente duplicados no mesmo lugar.

**Para duplicar elementos selecionados:**
- Pressione _Ctrl+D_
- Todos os elementos selecionados e seus filhos são duplicados
- Os elementos duplicados aparecem na mesma posição que os originais
- A operação de duplicação cria novos IDs exclusivos para todos os elementos duplicados
- Os elementos duplicados se tornam a nova seleção
- A operação de duplicação pode ser desfeita com _Ctrl+Z_

### Criar IDs
Dá um id do Therion (`-id`) a cada ponto, linha e área que ainda não tem um, para que outros comandos do Therion (bordas de área, `join`, conexões de mapa) possam se referir a eles. Elementos que já têm id o mantêm.

**Onde encontrar** (clique com o botão direito na árvore do projeto):
- Na linha de um arquivo `.th2`: _Criar IDs para todos os elementos_, para todos os croquis do arquivo, inclusive os ocultos
- Na linha de um croqui: _Criar IDs para os elementos_, para os croquis selecionados, ou só para o croqui clicado se ele não estiver selecionado
- Na linha de um ponto, linha ou área: _Criar IDs_, para os elementos selecionados, ou só para o elemento clicado se ele não estiver selecionado

**Os ids:**
- São `<id do croqui>-point<n>`, `<id do croqui>-line<n>` ou `<id do croqui>-area<n>`, por exemplo `caverna-scrap1-line3`
- Cada tipo é numerado separadamente, na ordem do arquivo, pulando ids que já existem no arquivo
- O id do croqui no início os mantém únicos entre os arquivos de uma topografia: o Therion resolve ids por topografia, e os ids de croquis já precisam ser únicos nele

**Observações:**
- Uma mensagem informa quantos ids foram criados
- É um único passo, desfeito com _Ctrl+Z_
- A opção fica desabilitada quando todos os elementos do seu escopo já têm id, no modo texto e para arquivos com problemas

## Opções do elemento
Clicar com o botão direito em um elemento selecionado apresenta uma janela (overlay) com as opções disponíveis para os elementos selecionados. A janela de opções do elemento também pode ser aberta usando o atalho de teclado 'O' quando houver pelo menos um elemento selecionado.
As opções disponíveis dependem do tipo de elemento selecionado.

Duas opções também têm seus próprios botões, mostrados com os outros botões dos elementos selecionados e na edição de linha:
* _Alternar opção de borda_: liga e desliga a opção `border` nas linhas de declive selecionadas. Linhas selecionadas de outros tipos ficam como estão. (B)
* _Alternar opção de visibilidade_: desliga e liga a opção `visibility` nos elementos selecionados. (V)

Para editar as opções de um croqui, clique com o botão direito na sua linha na barra lateral do projeto e escolha **Opções…**.

A opção _Esboço_ do croqui define as imagens de fundo que o Therion desenha sob o croqui quando o layout tem `sketches on`. Após escolher _Definido_, todos os esboços do croqui são listados com seu nome de arquivo e as coordenadas do seu canto inferior esquerdo, que podem ser editados diretamente; use _Remover esboço_ para excluir um deles. _Adicionar imagem carregada_ adiciona um esboço a partir de uma imagem já carregada no arquivo, preenchendo seu nome de arquivo e as coordenadas do seu canto inferior esquerdo. _Adicionar de arquivo…_ adiciona um esboço a partir de um arquivo de imagem no disco; como essa imagem não está posicionada na área de desenho, digite as coordenadas do seu canto inferior esquerdo. Os arquivos escolhidos são armazenados com caminho relativo ao arquivo TH2. O Therion não redimensiona nem rotaciona esboços, então um aviso é apresentado quando a imagem carregada está redimensionada ou rotacionada no Mapiah.

### Opções em uma janela própria
No build Mapiah Multiwindow, estas janelas sempre abrem em uma janela própria, fora da área de desenho:
* as opções de elementos, croquis e segmentos de linha, e as opções padrão;
* os tipos de ponto, linha e área, e os tipos de segmento de linha;
* as imagens e os alvos de snap;
* as listas _Vários elementos clicados_ e _Vários pontos clicados_, exibidas quando um clique atinge mais de um.

Você pode mover essa janela para qualquer lugar, inclusive para outro monitor. Arraste o seu título para movê-la e as suas bordas para redimensioná-la.

Ela abre onde abriria na área de desenho. No Linux, o ambiente gráfico escolhe o lugar.

_Fechar_ ou Esc a fecha. Ela também fecha sozinha, como quando você clica na área de desenho.

As teclas de zoom, de deslocamento e de desfazer pressionadas nela agem no desenho, mas Del e Backspace não.

As escolhas de uma opção e os tipos abertos a partir dela abrem ao lado da linha clicada.

O build normal e o Linux X11 mantêm todas as janelas de opções na área de desenho.

## Opções padrão

Opções padrão são valores de opção que são automaticamente aplicados a novos pontos, linhas ou áreas do tipo correspondente. São definidas uma vez e reutilizadas em todas as criações subsequentes de elementos até serem alteradas ou removidas.

Abra a janela de opções padrão:
* Pressionando 'O' sem nenhum elemento selecionado, ou
* Clicando no botão _Opções padrão_ (ícone de ajuste) no canto superior direito.

A janela contém três abas: **Pontos**, **Linhas** e **Áreas**. Selecione a aba da categoria do elemento para a qual deseja configurar os padrões.

Dentro de cada aba, as opções disponíveis funcionam de forma idêntica ao editor de opções do elemento. Definir uma opção a armazena como padrão para a categoria selecionada. Remover uma opção a exclui dos padrões.

Apenas opções aplicáveis ao tipo específico do elemento recém-criado são aplicadas. Por exemplo, se uma opção "clip" padrão for definida para linhas, ela só será aplicada ao criar tipos de linha que suportam a opção "clip".

O botão **Redefinir** no topo da janela limpa todos os padrões da aba atualmente exibida. O botão fica desabilitado quando nenhum padrão está definido para aquela categoria.

## Salvar

### Formato original do arquivo
O Mapiah preserva o máximo possível a formatação original do arquivo ao salvar. No entanto, algumas mudanças são feitas durante o parsing e aparecem na versão salva mesmo que o usuário não tenha editado nada:
* Pontos consecutivos de linha com pontos finais idênticos são mesclados em um único ponto de linha.
* Linhas com zero ou um ponto de linha são removidas.
* Referências inexistentes de borda de área são removidas, isto é, a área menciona um ID de borda, mas não há uma linha com o mesmo ID no arquivo.
* Áreas sem referências de borda são removidas.
* Opções de linha definidas na área [LINE DATA] são movidas para a definição da linha. Não confundir com opções de ponto de linha, que são definidas na área [LINE DATA] e são preservadas lá.
* Opções de subtipo definidas antes do primeiro ponto de linha ou no primeiro ponto são transformadas em subtipo da linha.
* A seção de configurações vai da linha `encoding` até o primeiro elemento que não é uma configuração, um comentário ou uma linha vazia. Comentários e linhas vazias entre as configurações são mantidos. Configurações encontradas mais adiante no arquivo sobem para a seção de configurações, antes das suas linhas vazias finais; nada mais é movido.

## Imagens
A janela de imagens é aberta com o botão ![Botão imagens](assets/help/images/buttonImages.png "Imagens") (Alt+I) no canto inferior direito. Ela lista todas as imagens (fundos de topografia XVI, imagens raster e imagens SVG exclusivas do Mapiah) inseridas no arquivo atual.

Imagens SVG são sempre armazenadas como inserções de imagem exclusivas do Mapiah. Para importar um SVG, o arquivo precisa definir um `viewBox` ou valores numéricos de `width` e `height`. Se nenhum deles estiver disponível, o Mapiah mostra um erro de importação e não insere a imagem.

Um botão _alternar todas_ aparece acima da lista quando há imagens presentes. Seu tooltip e ícone refletem o que o botão fará:
* _Ocultar todas as imagens_ (ícone de olho fechado): exibido quando todas as imagens estão visíveis; clicar oculta todas as imagens.
* _Mostrar todas as imagens_ (ícone de olho): exibido quando alguma imagem está oculta; clicar torna todas as imagens visíveis.

Cada linha de imagem contém:
* Uma caixa de seleção de visibilidade para mostrar ou ocultar a imagem na área de desenho
* Uma caixa de seleção de visibilidade da grade (somente imagens XVI) para mostrar ou ocultar a grade da topografia independentemente da imagem
* O nome do arquivo da imagem
* Um botão de edição para entrar no modo de transformação da imagem na área de desenho
* Um botão de redefinição para restaurar o deslocamento, a escala e a rotação da imagem aos valores padrão
* Um botão de exclusão para remover a imagem
* Um identificador de arrasto (⣿) para reordenar as imagens

### Visibilidade da imagem
Clicar na caixa de seleção de visibilidade alterna se a imagem é exibida na área de desenho. Imagens ocultas ainda são armazenadas no arquivo.

### Modo de transformação da imagem
Clique no botão de editar de uma linha de imagem para entrar no modo de transformação dessa imagem. A imagem passa a ser destacada na área de desenho com pequenas alças pretas nos cantos e no meio de cada lado. Clicar novamente na imagem já selecionada enquanto esse modo está ativo alterna para o modo de rotação da imagem, onde as alças dos cantos passam a ser alças curvas de rotação e um marcador de pivô é exibido.

Enquanto o modo de transformação da imagem estiver ativo:
* Arraste a própria imagem para movê-la
* Arraste qualquer alça preta para redimensioná-la
* Clique na imagem selecionada para alternar entre o modo mover/redimensionar e o modo de rotação
* Pressione _Alt+M_ para espelhar a imagem horizontalmente
* Pressione _Ctrl+M_ para espelhar a imagem verticalmente
* Use os dois botões de espelhamento mostrados no lado esquerdo da área de desenho para executar as mesmas ações com o mouse
* Pressione _Esc_ para sair do modo de transformação da imagem

Clique no botão de redefinição em uma linha de imagem para voltar `xx`, `yy` e o ângulo de rotação para `0`, `xScale` e `yScale` para `1`, e a visibilidade da imagem e da grade XVI para o estado padrão visível. A redefinição mantém o XVI root inalterado.

### Movimento da imagem
No modo de transformação da imagem, arraste o corpo da imagem para mover a imagem selecionada.

Movimentação pelo teclado:
* Pressione uma tecla de _Seta_ para mover a imagem selecionada pelo fator de ajuste configurado (`TH2Edit_NudgeFactor`), medido em pixels da área de desenho
* Pressione _Shift+Seta_ para mover por dez vezes o fator de ajuste
* Pressione _Alt+Seta_ para mover por 1 pixel de tela
* Pressione _Alt+Shift+Seta_ para mover por 10 pixels de tela

Os seguintes modificadores podem ser combinados durante o movimento:
* Mantenha _Alt_ pressionado e arraste em qualquer lugar da área de desenho para mover a imagem selecionada sem precisar começar sobre o corpo da imagem
* Mantenha _Ctrl_ pressionado enquanto arrasta para restringir o movimento à direção horizontal ou vertical dominante
* Mantenha _Shift_ pressionado enquanto arrasta para desativar temporariamente o ajuste

### Redimensionamento da imagem
No modo de transformação da imagem, arraste qualquer alça preta para redimensionar a imagem selecionada.

Você também pode espelhar a imagem instantaneamente sem arrastar:
* Pressione _Alt+M_ para negar `xScale`
* Pressione _Ctrl+M_ para negar `yScale`
* As ações de espelhamento podem ser desfeitas com _Ctrl+Z_

Modificadores de redimensionamento:
* Mantenha _Ctrl_ pressionado ao arrastar uma alça para preservar a proporção da imagem
* Mantenha _Shift_ pressionado ao arrastar uma alça para redimensionar de forma simétrica em torno do centro da imagem
* Mantenha _Alt_ pressionado ao arrastar uma alça para fazer um redimensionamento mais fino e lento

### Rotação da imagem
Enquanto o modo de transformação da imagem estiver ativo, clique na imagem selecionada para entrar no modo de rotação. As alças dos cantos mudam para alças curvas de rotação e um marcador de pivô aparece.

No modo de rotação:
* Arraste uma alça curva de canto para rotacionar a imagem
* Arraste o marcador de pivô para alterar o centro de rotação
* Mantenha _Ctrl_ pressionado ao rotacionar para ajustar o ângulo ao valor configurado
* Mantenha _Shift_ pressionado ao rotacionar para manter o canto oposto fixo

Para imagens XVI com `xviRoot`, o marcador de pivô é mostrado, mas não pode ser movido.

### Visibilidade da grade
Para imagens de fundo XVI, uma segunda caixa de seleção controla se a grade da topografia é exibida. Ocultar a grade mantém as visadas, os contornos das passagens, as bases e as linhas de esboço visíveis, removendo apenas as linhas da grade da área de desenho. O estado da visibilidade da grade é salvo com a sessão.

### Contornos das passagens
As imagens XVI mostram o contorno da passagem em volta de cada visada que tem dimensões para a esquerda, para a direita, para cima e para baixo. Os contornos são cinza-claros e ficam sob as visadas.

### Reordenação de imagens
Clique e arraste o identificador de arrasto (⣿) de qualquer linha de imagem para alterar sua posição na lista. A ordem das imagens nesta lista determina a ordem de renderização na área de desenho: imagens listadas antes são desenhadas abaixo das imagens listadas depois. A reordenação pode ser desfeita com _Ctrl+Z_.

Durante o arrasto:
* A linha arrastada desaparece da lista e uma prévia semitransparente dela segue o cursor.
* Uma barra colorida aparece acima da linha onde a imagem arrastada será inserida ao soltar o botão do mouse.

## Modificadores de arrasto
O Mapiah usa os mesmos modificadores de movimento para imagens de fundo, elementos selecionados e pontos finais/controle selecionados no modo de edição de linha. Esses modificadores podem ser combinados.

### Elementos selecionados
Quando um ou mais elementos estão selecionados no modo de seleção:
* Pressione uma tecla de _Seta_ para mover os elementos selecionados pelo fator de ajuste configurado (`TH2Edit_NudgeFactor`), medido em pixels da área de desenho
* Pressione _Shift+Seta_ para mover por dez vezes o fator de ajuste
* Pressione _Alt+Seta_ para mover por 1 pixel de tela
* Pressione _Alt+Shift+Seta_ para mover por 10 pixels de tela
* Arraste os elementos selecionados para movê-los normalmente
* Mantenha _Alt_ pressionado e arraste em qualquer lugar da área de desenho para mover a seleção atual sem alterar a seleção
* Mantenha _Ctrl_ pressionado enquanto arrasta para restringir o movimento à direção horizontal ou vertical dominante
* Mantenha _Shift_ pressionado enquanto arrasta para desativar temporariamente o ajuste

Se a configuração `TH2Edit_EnableElementTransforms` estiver ativada, a seleção atual também passa a suportar redimensionamento, rotação e espelhamento:
* Arraste qualquer alça da seleção para redimensionar os elementos selecionados
* Mantenha _Ctrl_ pressionado enquanto arrasta uma alça da seleção para preservar a proporção atual
* Mantenha _Shift_ pressionado enquanto arrasta uma alça da seleção para redimensionar de forma simétrica em torno do centro da seleção
* Mantenha _Alt_ pressionado enquanto arrasta uma alça da seleção para um redimensionamento mais fino e lento
* Clique nos elementos selecionados para alternar do modo normal de seleção para o modo de rotação de elementos
* No modo de rotação de elementos, arraste uma alça de canto da seleção para rotacionar a seleção
* Mantenha _Ctrl_ pressionado enquanto rotaciona para ajustar o ângulo ao valor configurado
* Mantenha _Shift_ pressionado enquanto rotaciona para manter o canto oposto fixo
* Pressione _Alt+M_ para espelhar a seleção horizontalmente
* Pressione _Ctrl+M_ para espelhar a seleção verticalmente

### Pontos finais/controle em edição de linha
Quando um ou mais pontos finais/controle estão selecionados no modo de edição de linha:
* Pressione uma tecla de _Seta_ para mover o ponto ou os pontos selecionados pelo fator de ajuste configurado (`TH2Edit_NudgeFactor`), medido em pixels da área de desenho
* Pressione _Shift+Seta_ para mover por dez vezes o fator de ajuste
* Pressione _Alt+Seta_ para mover por 1 pixel de tela
* Pressione _Alt+Shift+Seta_ para mover por 10 pixels de tela
* Arraste o ponto ou os pontos selecionados para movê-los normalmente
* Mantenha _Alt_ pressionado e arraste em qualquer lugar da área de desenho para mover a seleção atual de pontos sem alterar a seleção
* Mantenha _Ctrl_ pressionado enquanto arrasta para restringir o movimento à direção horizontal ou vertical dominante
* Mantenha _Shift_ pressionado enquanto arrasta para desativar temporariamente o ajuste

## Croquis
A barra lateral do projeto lista os croquis de cada arquivo `.th2` na ordem do arquivo: como no Therion, a primeira linha é desenhada por último, em cima dos croquis abaixo dela. A antiga caixa de diálogo mostrava a ordem inversa. Abra a linha do arquivo pela seta para ver seus croquis. Abas de arquivos fora do projeto aparecem em **Arquivos abertos fora do projeto**, mesmo quando nenhum projeto está aberto.

Clique na linha de um croqui para ativá-lo. Você também pode usar _Alt+clique_ em um croqui inativo na área de desenho ou pressionar _Alt+K_ para alternar entre croquis. Clique com o botão direito na linha do croqui para **Copiar**, **Recortar**, **Duplicar**, **Apagar**, **Ocultar/Mostrar**, **Opções…** e ações de ordem de desenho. Quando a linha pertence à seleção de croquis, o menu atua em todos os croquis selecionados; use _Ctrl+clique_ para selecionar vários. Copiar coloca os croquis na área de transferência para _Ctrl+V_; Recortar, Duplicar e Apagar são operações que podem ser desfeitas.

### Visibilidade do croqui
Clique no ícone de olho na linha de um croqui para mostrá-lo ou ocultá-lo sem abrir sua aba. O texto de um croqui oculto fica esmaecido, mas seus elementos continuam na árvore. O ícone não aparece quando há apenas um croqui. O último croqui visível não pode ser ocultado. O croqui ativo também não pode ser ocultado: seu ícone de olho fica desabilitado até outro croqui se tornar ativo. Ativar um croqui oculto o mostra. No modo texto, clicar na linha de um croqui só move o cursor do texto; não ativa o croqui.

Clique com o botão direito na linha de um arquivo para **Ocultar todos exceto o ativo** ou **Mostrar todos os croquis**, e também para **Adicionar croqui**. A ação de visibilidade não abre uma aba.

### Reordenação de croquis
Arraste a linha de um croqui, use o menu de ordem de desenho ou seus atalhos para movê-lo na pilha. As alterações podem ser desfeitas com _Ctrl+Z_. Um croqui novo, colado ou duplicado vai logo depois do croqui ativo. Veja **Ordem de desenho e árvore de elementos** para saber como o Therion empilha os croquis.

## Simplificar linhas
Curvas Bézier e segmentos de linha reta são simplificados de forma diferente. Para simplificar linhas, selecione-as primeiro. É possível ter outros tipos de elementos selecionados (pontos ou áreas) durante a simplificação; eles não serão alterados pelo processo.

### Métodos de simplificação
Há três métodos de simplificação de linha disponíveis:
* __Manter tipos originais (Ctrl+L)__: cada segmento de linha é simplificado usando o algoritmo de simplificação do seu próprio tipo.
* __Forçar Bézier (Ctrl+Alt+L)__: todos os segmentos de linha são, se necessário, primeiro convertidos para curvas Bézier e então simplificados usando o algoritmo de simplificação de Bézier.
* __Forçar reta (Ctrl+Shift+L)__: todos os segmentos de linha são, se necessário, primeiro convertidos para retas e então simplificados usando o algoritmo de simplificação de reta.

O __diálogo de simplificação interativa de linhas (Ctrl+Alt+Shift+L)__ expõe esses mesmos parâmetros com uma visualização imediata. Use-o para alternar entre os três métodos e ajustar a intensidade da simplificação antes de confirmar o resultado final. Fechar o diálogo, salvá-lo ou clicar fora dele mantém a visualização atual como uma única ação desfazível. Cancelar restaura as linhas selecionadas originais sem criar uma entrada de desfazer.

### Segmentos de linha em curva Bézier
Cada pressionamento de _Ctrl+[Alt]+L_ executa uma rodada de simplificação. O Mapiah usa um algoritmo iterativo para simplificar segmentos em curva Bézier. Ele opera no espaço da área de desenho. A tolerância inicial (epsilon) equivale a 1,5 pixels de tela. Esse valor é convertido para coordenadas da área de desenho. Em cada execução subsequente, a tolerância é aumentada pelo mesmo valor inicial.

### Segmentos de linha mistos
Quando uma linha contém tanto segmentos em curva Bézier quanto segmentos retos, o Mapiah trata cada parte separadamente. Cada parte contendo apenas segmentos Bézier é simplificada usando o algoritmo de simplificação de Bézier. Cada parte contendo apenas segmentos retos é simplificada usando o algoritmo de simplificação de reta.

### Segmentos de linha reta
Cada pressionamento de _Ctrl+[Shift]+L_ executa uma rodada de simplificação. O Mapiah usa uma versão iterativa (não recursiva) do [algoritmo de Ramer–Douglas–Peucker](https://en.wikipedia.org/wiki/Ramer%E2%80%93Douglas%E2%80%93Peucker_algorithm) para simplificar segmentos de linha reta. Ele opera no espaço da área de desenho. A tolerância inicial (epsilon) equivale a 1,5 pixels de tela. Esse valor é convertido para coordenadas da área de desenho. Em cada execução subsequente, a tolerância é aumentada pelo mesmo valor inicial.

## Converter segmentos de linha

O Mapiah pode converter segmentos de linha entre os tipos reta e Bézier sem alterar a seleção da linha.

**Atalhos e botões:**
- Pressione `J` ou clique no botão **Converter segmentos de linha para Bézier** para converter para Bézier.
- Pressione `Shift+J` ou clique no botão **Converter segmentos de linha para reta** para converter para reta.

**Quando está disponível:**
- No modo de edição de linha (_N_), a ação fica habilitada quando pelo menos um ponto selecionado não é o ponto inicial da linha.
- No modo de seleção (_C_), a ação fica habilitada quando pelo menos uma linha está selecionada.

**Como funciona:**
- No modo de edição de linha, apenas os segmentos selecionados que não são o segmento inicial são convertidos.
- No modo de seleção, todas as linhas selecionadas são processadas e cada segmento não inicial é convertido para o tipo solicitado.
- Segmentos que já estão no tipo solicitado permanecem inalterados.
- Linhas mistas podem ser convertidas em qualquer direção.
- A operação pode ser desfeita com _Ctrl+Z_.

## Dividir linha nos pontos selecionados

No modo de edição de linha (_N_), selecione um ou mais pontos internos da linha e pressione _Ctrl+P_ para dividir a linha em múltiplas linhas nesses pontos.

**Como funciona:**
- A primeira nova linha contém todos os segmentos desde o início da linha original até o primeiro ponto selecionado (inclusive).
- Cada linha subsequente começa com um novo segmento reto cujo ponto final é uma cópia da posição do último ponto de divisão selecionado, seguido pelos segmentos originais até o próximo ponto selecionado (ou o fim da linha).
- Após a divisão, todas as novas linhas criadas ficam selecionadas.
- A operação pode ser desfeita com _Ctrl+Z_.

**IDs:** Se a linha original possuía a opção `-id` (por exemplo, `parede1`), cada nova linha recebe um ID derivado: `parede1-1`, `parede1-2`, e assim por diante.

**Limitação:** Linhas que fazem parte da borda de uma área não podem ser divididas. Uma mensagem é exibida caso isso seja tentado.

## Dividir linhas em cruzamentos

Pressione `Ctrl+Shift+X` para dividir as linhas selecionadas em cada interseção com outras linhas selecionadas no mesmo croqui.

**Como funciona:**
- Para cada linha selecionada, cada ponto de cruzamento com qualquer outra linha selecionada é calculado.
- Cada cruzamento vira um ponto de divisão, produzindo múltiplas linhas.
- As novas linhas herdam as opções da original; se a linha original possuía a opção `-id` (por exemplo, `parede1`), cada nova linha recebe um ID derivado: `parede1-1`, `parede1-2`, e assim por diante.
- Após a divisão, todas as linhas recém-criadas ficam selecionadas.
- A operação pode ser desfeita com `Ctrl+Z`.
- **Limitação:** Linhas que fazem parte da borda de uma área não podem ser divididas. Uma mensagem é exibida caso isso seja tentado.

## Juntar linhas em extremidades coincidentes

Pressione `Ctrl+J` (ou clique no botão **Juntar linhas em extremidades coincidentes**) para juntar linhas selecionadas cujas extremidades de início/fim coincidam.

**Quando está disponível:**
A ação fica habilitada quando há pelo menos duas linhas selecionadas.

**Como funciona:**
- A operação verifica as linhas selecionadas em busca de extremidades coincidentes usando tolerância equivalente a 3 pixels de tela (convertida para coordenadas da área de desenho no momento da execução, conforme o zoom atual).
- Uma única execução pode produzir múltiplas linhas finais quando as linhas selecionadas formam grupos independentes.
- Para cada linha final criada, prevalecem o tipo e as opções da primeira linha selecionada naquele grupo.
- Os segmentos são reorientados quando necessário para manter continuidade geométrica; segmentos Bézier invertidos preservam a mesma forma visual.
- As linhas finais criadas ficam selecionadas.
- A operação pode ser desfeita com _Ctrl+Z_.

Se não houver extremidades coincidentes, o Mapiah exibe uma mensagem e não altera o arquivo.

## Juntar

Clique no botão **Juntar…** para escrever uma linha `join`, que diz ao Therion que os pontos e linhas selecionados se conectam com outros, geralmente de outros croquis. O desenho em si não muda: o Therion junta os elementos quando faz o mapa. Para transformar linhas selecionadas numa só, use [Juntar linhas em extremidades coincidentes](#juntar-linhas-em-extremidades-coincidentes).

**Quando está disponível:**
O botão fica habilitado quando só pontos e linhas estão selecionados, um ou mais, e o arquivo faz parte do projeto aberto.

**Como funciona:**
- O diálogo começa com os elementos selecionados. Acrescente os outros, como uma linha de outro croqui, pelos IDs deles.
- Elementos sem ID recebem um quando você juntar. _Ctrl+Z_ retira os IDs novos, mas não a linha `join`, que é uma edição não salva de um arquivo `.th`.
- A página de ajuda do projeto descreve o resto do diálogo, em _Juntar…_.

## Mesclar áreas

Pressione _Ctrl+Alt+M_ (ou clique no botão **Mesclar áreas**) para mesclar as linhas de borda das áreas selecionadas no menor número possível de linhas fechadas, substituindo as áreas selecionadas por uma única área mesclada.

**Quando está disponível:**
A ação é habilitada quando o número total de linhas de borda distintas entre as áreas selecionadas for dois ou mais. As áreas podem ser selecionadas diretamente, ou indiretamente pela seleção de uma ou mais de suas linhas de borda. Isso cobre dois cenários comuns:
- Uma área que já possui mais de uma linha de borda (`THAreaBorderTHID`).
- Duas ou mais áreas selecionadas, seja selecionando as próprias áreas ou suas linhas de borda.

**Como funciona:**
1. O Mapiah coleta todas as áreas selecionadas, mais quaisquer áreas referenciadas por linhas de borda selecionadas, e então reúne suas linhas de borda distintas (LTSAs — Linhas a Mesclar das Áreas Selecionadas).
2. Qualquer LTSA que não esteja fechada (último ponto ≠ primeiro ponto) é automaticamente fechada com um segmento reto.
3. As LTSAs são agrupadas por possibilidade de mesclagem. Linhas pertencem ao mesmo grupo quando se cruzam ou compartilham um segmento geometricamente idêntico; linhas isoladas formam grupos individuais.
4. Para cada grupo com mais de uma linha, todos os segmentos são montados em uma única linha mesclada usando um algoritmo de traçado do contorno externo.
5. Uma única nova área é criada, referenciando todas as linhas mescladas como suas bordas.
6. A área mesclada resultante fica selecionada após a operação.
7. A operação pode ser desfeita com _Ctrl+Z_.

**Opções e IDs:**
- A nova área herda todas as opções (tipo, subtipo etc.) da primeira área selecionada.
- Cada linha mesclada herda todas as opções da primeira LTSA do seu grupo.
- IDs Therion explícitos (`-id`) são preservados quando existiam na área canônica e na linha canônica de cada grupo. Linhas e áreas sem ID explícito recebem IDs gerados automaticamente para que possam ser corretamente referenciados como bordas de área.

Se forem detectados segmentos fora do contorno externo durante a mesclagem, o Mapiah exibe uma mensagem de erro e não realiza alterações.

## Esconder elementos
Pressione _Ctrl+H_ para ocultar temporariamente elementos na área de desenho sem removê-los do arquivo. O botão _Ocultar elementos selecionados_, mostrado enquanto há elementos selecionados, e o botão _Mostrar todos os elementos ocultos_, mostrado enquanto não há, fazem o mesmo.

**Quando há elementos selecionados:**
* Os elementos selecionados são adicionados à lista de ocultos e desselecionados.
* Elementos ocultos não são desenhados na área de desenho e não podem ser clicados ou selecionados.

**Quando não há elementos selecionados:**
* Todos os elementos ocultos voltam a ser visíveis.

Elementos ocultos são um estado temporário apenas da área de desenho: não são salvos no arquivo e são sempre restaurados quando o arquivo é reaberto.

## Pesquisar e selecionar
O diálogo de pesquisar e selecionar permite encontrar e selecionar elementos no croqui atual com base em suas características. Abra-o clicando no botão ![Botão Pesquisar](assets/help/images/buttonSearch.png "Pesquisar e selecionar") no canto superior direito.

O diálogo tem três seções recolhíveis: **Pontos**, **Linhas** e **Áreas**. Ative uma seção marcando sua caixa de seleção. Cada seção ativada oferece critérios de filtragem:

* **Todos**: seleciona todos os elementos daquele tipo no croqui atual. Ativar esta opção desativa os outros critérios.
* **Por ID**: filtra elementos cujo ID do Therion contém o texto digitado (correspondência parcial, sem distinção de maiúsculas/minúsculas).
* **Por subtipo**: filtra elementos pelo subtipo. Selecione subtipos conhecidos nos chips e/ou digite texto livre para subtipos desconhecidos. Disponível apenas para pontos e linhas.
* **Por tipo**: filtra elementos pelo tipo. Selecione um ou mais tipos dos chips disponíveis. Tipos desconhecidos encontrados no croqui atual também são listados.
* **Por opção**: filtra elementos por opções específicas estarem definidas ou não. Cada opção pode ser definida como _Indefinido_ (ignorado), _Definido_ (elemento deve ter a opção) ou _Não definido_ (elemento não deve ter a opção).
* **Por opção de segmento de linha** _(apenas linhas)_: filtra linhas pela presença ou ausência de opções específicas em seus segmentos de linha. Cada opção pode ser definida como _Indefinido_ (ignorado), _Definido_ (pelo menos um segmento da linha deve ter a opção) ou _Não definido_ (nenhum segmento da linha pode ter a opção).

Quando múltiplos critérios estão ativados dentro de uma seção, um elemento deve corresponder a **todos** eles (lógica E). Quando múltiplas seções estão ativadas, elementos correspondentes de qualquer seção são incluídos (lógica OU).

Uma barra de status na parte inferior mostra o número de elementos que correspondem aos critérios atuais, atualizada ao vivo conforme você altera os filtros.

**Botões de ação:**
* **Definir seleção**: substitui a seleção atual pelos elementos correspondentes.
* **Adicionar à seleção**: adiciona os elementos correspondentes à seleção atual.
* **Remover da seleção**: remove os elementos correspondentes da seleção atual.
* **Cancelar**: fecha o diálogo sem alterar a seleção.
* **Redefinir**: redefine todos os critérios sem fechar o diálogo.

## Ajuste
Há várias opções de ajuste disponíveis que podem ser controladas na janela _Alvos de ajuste_, apresentada quando o botão ![Botão Ajustar a pontos](assets/help/images/buttonSnap.png "Ajustar a pontos") é pressionado:

* Ajuste a arquivo XVI (zero ou mais opções podem ser selecionadas):
  * __Linhas de grade__: ajuste às linhas de grade.
  * __Interseções de linhas de grade__: ajuste às interseções das linhas de grade do arquivo XVI.
  * __Visadas__: ajuste aos pontos inicial e final das visadas do arquivo XVI.
  * __Linhas do esboço__: ajuste aos pontos das linhas do esboço do arquivo XVI.
  * __Bases__: ajuste às bases definidas no arquivo XVI.
* Ajuste a pontos (opção única):
  * __Nenhum__: sem ajuste a pontos do arquivo TH2.
  * __Pontos__: ajuste a todos os pontos definidos no arquivo TH2.
  * __Pontos por tipo__: ajuste somente aos tipos de ponto selecionados no arquivo TH2.
  * __Ajustar a croquis inativos__: também usar pontos correspondentes de croquis inativos visíveis.
* Ajuste a pontos de linha (opção única):
  * __Pontos de linha__: ajuste a todos os pontos de linha do arquivo TH2.
  * __Pontos de linha por tipo__: ajuste somente aos pontos de linha dos tipos de linha selecionados.
  * __Nenhum__: sem ajuste a pontos de linha.
  * __Ajustar a croquis inativos__: também usar pontos de linha correspondentes de croquis inativos visíveis.

## Zoom e pan
A visualização do arquivo TH2 pode ser aproximada e afastada usando os botões de zoom ou a roda do mouse.

Os botões de zoom aparecem quando o mouse está sobre _Opções de zoom_, na ordem dos seus atalhos de teclado:
* _Aproximar_ (= ou +)
* _Zoom 1:1_ (1)
* _Zoom na seleção_ (2)
* _Zoom no croqui_ (3)
* _Zoom no arquivo_ (4)
* _Zoom na janela de seleção_ (5)
* _Afastar_ (- ou _)

O zoom atual é mostrado como porcentagem no canto inferior direito da barra de status. Clique nele para digitar uma nova porcentagem de zoom, como 150 ou 12,5, e pressione Enter, ou clique em outro lugar, para aplicá-la; Esc cancela. Como no _Zoom 1:1_, o zoom é em torno da seleção quando há uma; caso contrário, em torno do meio da área de desenho.
A visualização também pode ser movida (pan) arrastando o mouse com o botão direito pressionado, ou com o botão do meio (roda do mouse), conforme a configuração _Botão do mouse que move o desenho_ (o botão direito por padrão).
_Ctrl+roda do mouse_ move verticalmente, _Shift+roda do mouse_ move horizontalmente.

Com uma única linha selecionada, _Mover a vista para a outra ponta da linha_ (__E__, ou o seu botão) mostra a outra ponta da linha, mantendo o zoom: quando só uma ponta da linha está na tela, centraliza a outra ponta; quando nenhuma está, centraliza o início da linha; quando as duas estão, não faz nada. Uma ponta muito perto das bordas da tela não conta como estando na tela. Usá-lo de novo volta para a primeira ponta.

Em um trackpad, arrastar com dois dedos move o desenho, que acompanha os dedos; a configuração _Velocidade do arrasto com dois dedos_ faz com que ele se mova mais ou menos que os dedos. Afastar os dois dedos aproxima e juntá-los afasta, em torno do meio da área de desenho, onde quer que esteja o ponteiro do mouse. Com elementos selecionados, o zoom é em torno da seleção, que fica onde está na tela. Um mesmo gesto pode mover e aplicar zoom ao mesmo tempo; o zoom só começa quando a distância entre os dedos muda um pouco, para que arrastar com dois dedos não aplique zoom. No macOS, o desenho continua se movendo por um instante após um movimento rápido.
