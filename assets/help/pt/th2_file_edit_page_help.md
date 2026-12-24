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
  - [Autocompletar](#autocompletar)
  - [Comentários e diagnósticos](#comentários-e-diagnósticos)
- [Ordem de desenho e árvore de elementos](#ordem-de-desenho-e-árvore-de-elementos)
- [Arquivos com problemas](#arquivos-com-problemas)
- [Modo texto](#modo-texto)
- [Imagens](#imagens)
  - [Modo de transformação da imagem](#modo-de-transformação-da-imagem)
  - [Movimento da imagem](#movimento-da-imagem)
  - [Redimensionamento da imagem](#redimensionamento-da-imagem)
  - [Rotação da imagem](#rotação-da-imagem)
  - [Visibilidade da imagem](#visibilidade-da-imagem)
  - [Visibilidade da grade](#visibilidade-da-grade)
  - [Reordenação de imagens](#reordenação-de-imagens)
- [Modificadores de arrasto](#modificadores-de-arrasto)
  - [Elementos selecionados](#elementos-selecionados)
  - [Pontos finais/controle em edição de linha](#pontos-finaiscontrole-em-edição-de-linha)
- [Croquis](#croquis)
  - [Visibilidade do croqui](#visibilidade-do-croqui)
  - [Reordenação de croquis](#reordenação-de-croquis)
- [Desenhando linhas](#desenhando-linhas)
  - [Conexão de mapa](#conexão-de-mapa)
- [Janela de edição](#janela-de-edição)
  - [Canto superior direito](#canto-superior-direito)
  - [Canto inferior direito](#canto-inferior-direito)
  - [Lupa](#lupa)
- [Opções do elemento](#opções-do-elemento)
  - [Opções em uma janela própria](#opções-em-uma-janela-própria)
- [Opções padrão](#opções-padrão)
- [Salvar](#salvar)
  - [Formato original do arquivo](#formato-original-do-arquivo)
- [Selecionando elementos](#selecionando-elementos)
- [Operações com elementos](#operações-com-elementos)
  - [Copiar e colar](#copiar-e-colar)
  - [Duplicar](#duplicar)
  - [Recortar](#recortar)
  - [Criar IDs](#criar-ids)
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
* À direita:
  * ![Ícone salvar](assets/help/images/iconSave.png "Salvar")  _Salvar_: salva as alterações no mesmo arquivo. Só fica habilitado se houver alterações a serem salvas. (Ctrl+S)
  * ![Ícone salvar como](assets/help/images/iconSaveAs.png "Salvar como")  _Salvar como_: salva as alterações em um novo arquivo. (Shift+Ctrl+S)
  * _Executar Therion_: quando nenhum projeto está carregado, abre um projeto e o executa; caso contrário, executa novamente o projeto carregado.
  * ![Ícone executar Therion](assets/help/images/iconRunTherion.png "Executar Therion") _Executar Therion_: executa o Therion com o projeto atualmente aberto.
  * ![Ícone ajuda](assets/help/images/iconHelp.png "Ajuda") _Ajuda_: mostra esta caixa de diálogo.

## Abas de arquivo

Quando múltiplos arquivos estão abertos, cada arquivo aparece como uma aba no topo do editor. O nome do arquivo é exibido na aba juntamente com um botão **X** para fechar esse arquivo.

O ícone antes do nome mostra o tipo do arquivo, como na árvore do projeto:
* um lápis: um arquivo `.th2`, um desenho;
* uma folha de texto: um arquivo `.th`;
* uma engrenagem: um arquivo de configuração, como o `thconfig`.

Pare o ponteiro sobre o nome para ver o caminho completo do arquivo, com a extensão.

**Recursos das abas:**
* **Alternar entre arquivos**: Clique em qualquer aba para alternar para esse arquivo
* **Fechar um arquivo**: Clique no botão **X** na aba para fechar esse arquivo. Se o arquivo tiver alterações não salvas, o Mapiah pergunta antes: _Salvar_ as salva (um arquivo novo recebe o diálogo _Salvar como_) e fecha a aba, _Não salvar_ fecha a aba e as descarta, e _Cancelar_ mantém a aba aberta. Se o salvamento falhar, ou o diálogo _Salvar como_ for cancelado, a aba continua aberta
* **Rolar as abas**: Se você tiver muitos arquivos abertos, use o mouse para clicar e arrastar horizontalmente nas abas para rolá-las
* **Seleção múltipla**: Use o botão _Abrir arquivo_ na barra superior para selecionar e abrir múltiplos arquivos de uma vez

A aba do arquivo atualmente ativo é destacada, facilitando ver qual arquivo você está editando. Todos os arquivos abertos mantêm seu estado de edição, para que você possa alternar entre eles sem perder seu trabalho.

### Abas em janelas próprias

Isto só existe no Mapiah Multiwindow, um build experimental instalado ao lado do Mapiah normal.

Para mover uma aba para uma nova janela, clique nela com o botão direito e escolha _Mover para nova janela_, ou arraste-a para fora da janela.

O mesmo menu move uma aba entre janelas já abertas:
* _Mover para a janela principal_ a leva de volta para a janela principal.
* _Mover para a janela ▸_ lista as outras janelas.

Fechar uma janela secundária fecha as suas abas. O Mapiah pergunta antes sobre os arquivos com alterações não salvas. Fechar a janela principal encerra o Mapiah.

No Linux, isto precisa de uma sessão Wayland. No X11, o Mapiah Multiwindow funciona com uma só janela.

## Editor de texto do projeto

Arquivos `thconfig` e `.th` do projeto são abertos em abas de texto. O realce de sintaxe e o recolhimento facilitam a leitura. Durante a edição, a análise é atrasada por alguns instantes e a árvore do projeto é atualizada depois dessa pausa. A aba fica marcada como alterada enquanto o seu texto difere do arquivo no disco. _Ctrl+Z_ desfaz e _Ctrl+Shift+Z_ refaz edições de texto, como no desenho, selecionando o que mudou; os botões _Desfazer_ e _Refazer_ da barra do editor também, habilitados quando há algo para desfazer ou refazer. O botão _Reverter_, antes deles, descarta de uma vez todas as alterações não salvas. Cada arquivo guarda o seu próprio histórico enquanto o projeto está aberto, mesmo depois de a aba fechar ou de o arquivo ser salvo: digitar sem pausa é um passo, e cada comando é um passo próprio, como _Alternar comentário_, uma palavra do autocompletar, _Substituir_, _Reverter_, ou uma mudança que um comando do projeto fez no arquivo, como _Fixar base…_, _Renomear base…_ ou _Renomear topografia…_, mesmo quando o arquivo não tinha aba aberta. Desfazer até o texto salvo deixa a aba sem alterações de novo. Fechar ou atualizar o projeto apaga os históricos. _Ctrl+F_, ou o botão da lupa na barra do editor, localiza no arquivo ativo, quando você faz uma pausa ao digitar no campo de localizar, ou na hora com _Enter_; _Alternar substituição_, no início da barra de localizar, mostra o campo de substituir, com _Substituir_ e _Substituir todas_. _Ctrl+Shift+F_, ou o botão da lupa no topo da árvore do projeto, pesquisa em todos os arquivos do projeto, e o _Alternar substituição_ dela oferece _Substituir todas_ em todos eles.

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

### Comentários e diagnósticos

_Alternar comentário_, no menu do botão direito do texto, ou _Ctrl+/_, comenta ou descomenta as linhas que o cursor ou a seleção tocam, as linhas inteiras mesmo quando só parte de uma está selecionada. Uma linha está comentada quando seu primeiro caractere é `#`. Se todas essas linhas estiverem comentadas, cada uma perde seu primeiro `#`; senão, cada uma recebe um `#` no início, e uma linha já comentada recebe um segundo. Linhas vazias, ou só com espaços ou tabulações, nunca são alteradas e não contam. Uma seleção que termina no início de uma linha não inclui essa linha. Um `#` depois de espaços, como em `  # nota`, não deixa a linha comentada. O item não é oferecido quando o texto não pode ser editado ou todas essas linhas estão vazias. Um _Ctrl+Z_ desfaz a alteração.

Diagnósticos do analisador são produzidos ao carregar ou analisar novamente a fonte e aparecem no editor e na árvore do projeto. Diagnósticos do compilador são produzidos ao executar o Therion. Os dois tipos podem coexistir. No editor de texto, uma linha com diagnósticos tem um ponto na margem dos números de linha; passar o mouse sobre o ponto ou o número da linha mostra as mensagens da linha. Um diagnóstico com arquivo e linha conhecidos pode ser selecionado para navegar até esse local; sem uma linha de origem, ele permanece na saída da execução e não pode direcionar para uma linha da árvore.

A faixa estreita na borda direita do texto, a _régua de visão geral_, representa o arquivo inteiro, por mais longo que seja, da primeira linha, no alto, à última, embaixo. Traços coloridos nela mostram onde estão as coisas: roxo para as linhas alteradas desde que o arquivo foi salvo pela última vez (uma linha roxa fina onde linhas foram removidas), cinza para as linhas selecionadas, verde-azulado para as ocorrências encontradas enquanto a barra de localizar está aberta (um verde-azulado mais escuro para a atual) e as cores dos pontos da margem para as linhas com diagnósticos. Onde as marcas se sobrepõem, os diagnósticos ficam por cima, depois a seleção, depois as ocorrências e depois as alterações. Um retângulo sombreado mostra a parte do arquivo que está na tela. Clique ou arraste na régua para rolar o texto até ali.

## Ordem de desenho e árvore de elementos

Cada linha de arquivo `.th2` na árvore do projeto tem uma seta. Expandi-la carrega o arquivo e mostra seus croquis e, abaixo de cada croqui, seus pontos, linhas e áreas. Comentários, linhas vazias, configurações, imagens e pontos de linha não aparecem na árvore; eles permanecem onde estão no arquivo.

* **Carregamento sem abrir aba**: expandir um arquivo faz sua leitura em segundo plano. A árvore mostra _Carregando…_ até terminar. Nenhuma aba é aberta e nada é alterado. Só os arquivos expandidos são lidos; arquivos nunca são lidos apenas para responder a uma pesquisa.
* **Ordem de desenho**: as linhas seguem a ordem do arquivo, que é a ordem usada pelo XTherion. Como no Therion, a primeira linha é desenhada por último, em cima das linhas abaixo dela, e a última fica embaixo de todas. Como no XTherion, pontos, linhas e áreas recém-desenhados, colados ou duplicados vão logo acima do elemento selecionado ou, quando nada está selecionado, do último elemento desenhado ou colado, então cada um fica em cima do anterior. Para escolher onde os novos elementos vão, selecione o elemento que deve ficar logo abaixo deles antes de escolher uma ferramenta de desenho; com vários elementos selecionados, eles vão acima do que vem primeiro no arquivo. Se esse elemento foi excluído, eles vão para onde ele estava. Logo depois de abrir um arquivo ou ativar um croqui, eles vão para o início do croqui, ficando em cima. Dentro de um croqui, o Therion primeiro agrupa os símbolos pelas opções `-place` (`bottom`, `default`, `top`) e `-clip`, e usa a ordem do arquivo dentro de cada grupo. Entre croquis, o Therion só usa a ordem do arquivo com `scrap-sort off` no thconfig; por padrão, ele empilha os croquis pela altura média de suas bases, com o mais alto em cima. O desenho do Mapiah sempre usa a ordem do arquivo. No desenho do Mapiah, os elementos selecionados são pintados temporariamente acima dos demais.
* **Áreas**: o preenchimento de uma área é pintado junto com sua linha de borda, então mudar apenas a ordem da linha da área pode não ter efeito visível no desenho. Mova a linha da linha de borda para mudar a posição do preenchimento na pilha.
* **Rótulos**: cada linha mostra o tipo de elemento, seu tipo (e subtipo, se houver), depois, em itálico, o nome da base ou o texto de um ponto `label` ou `remark`, e por fim seu id Therion, se houver, exatamente como está no arquivo. Passe o mouse sobre um `label` ou `remark` de várias linhas para ver todas elas.
* **Ícones de tipo**: o ícone de cada linha de ponto, linha ou área é uma pequena prévia de seu tipo e subtipo, desenhada como o desenho a mostra com a configuração _Método de visualização_ atual, sobre a cor de fundo do desenho. Linhas e áreas aparecem em uma pequena moldura sobre uma forma de exemplo fixa; a prévia de uma área mostra apenas seu próprio preenchimento e contorno, não os símbolos de suas linhas de borda. Os ícones dependem só do tipo e do subtipo: o zoom, a configuração de tamanho dos símbolos, a escala do croqui, outras opções e a forma do elemento não os alteram. Um ponto `label` mostra seu marcador de ponto, não seu texto.
* **Croquis**: os croquis começam recolhidos, então expandir um arquivo mostra apenas seus croquis. Clique na seta de um croqui para recolhê-lo ou expandi-lo; recolher um croqui oculta suas linhas. Um croqui recolhido mostra um ícone de seleção quando um de seus elementos está selecionado.
* **Expandir croquis com o teclado**: _Shift+K_ expande ou recolhe o croqui ativo. _Alt+Shift+K_ expande todos os croquis do arquivo ativo ou, quando todos estão expandidos, os recolhe. Esses atalhos não fazem nada enquanto a árvore está filtrada.
* **Seleção**: clicar em um ponto, linha ou área o seleciona, como a ferramenta Selecionar seguida de um clique no elemento. Clicar na linha de qualquer ponto, linha, área ou croqui também abre a aba do arquivo, se ele ainda não tiver uma, para que o arquivo seja desenhado, e passa a aba para a frente. Clicar com o botão direito em uma linha não abre a aba. Clicar em um croqui o torna o croqui ativo. Em seguida, a área de desenho se move para mostrar a seleção, ou o croqui inteiro: ele desloca a visualização apenas o necessário e só afasta o zoom quando a seleção não cabe no zoom atual. Nunca aproxima o zoom.
* **Selecionar várias linhas**: Ctrl+clique em um ponto, linha ou área alterna sua seleção no croqui ativo. Shift+clique estende a seleção desde a última linha de elemento clicada. Ctrl+clique em croquis seleciona vários croquis para reordenação sem mudar o croqui ativo; um clique comum só o torna ativo. A seleção não abrange croquis diferentes.
* **Clique duplo**: um clique duplo em um elemento também aproxima a visualização da seleção.
* **A seleção acompanha o desenho**: as linhas dos elementos selecionados no desenho ficam destacadas, assim como a linha do croqui ativo. Quando a seleção muda, ou outra aba fica ativa, a árvore expande, se necessário, as linhas do croqui e do arquivo dos elementos selecionados, sem nunca recolher nenhuma linha, e rola apenas o necessário para mostrar a primeira linha selecionada. Para manter recolhidos os croquis recolhidos, desative _Expandir na árvore do projeto os croquis dos elementos selecionados_ nas configurações. Uma linha oculta pelo filtro de busca continua oculta. Se a árvore estiver escondida, ela rola quando voltar a ser mostrada.
* **Arrastar**: arraste linhas selecionadas para movê-las juntas na ordem do arquivo. Na linha de um ponto, linha ou área, a metade superior coloca antes e a inferior depois. Na linha de um croqui, pontos, linhas e áreas vão para o início ou fim desse croqui; croquis vão antes ou depois do croqui inteiro. As metades superior e inferior da linha do arquivo significam o início e o fim da lista de croquis. Um croqui recolhido se expande após uma breve pausa. A árvore rola ao arrastar perto de sua borda. Arrastar fica indisponível durante a pesquisa.
* **Movimentos recusados**: uma seleção mista de croquis e elementos de desenho e uma mudança entre arquivos são recusadas. Mover uma área para outro croqui leva junto suas linhas de borda; um movimento que deixaria uma linha de borda em um croqui diferente de alguma área que a usa é recusado. A prévia do arraste mostra por que uma soltura é recusada, e destinos indisponíveis de Mover para o croqui mostram o motivo abaixo do nome.
* **Menu de ordem**: clique com o botão direito na linha de um elemento para Avançar, Recuar, Trazer para a frente ou Enviar para trás. Pontos, linhas e áreas também oferecem Mover para o croqui. O clique direito seleciona um elemento de desenho ainda não selecionado; em uma linha selecionada, mantém a seleção. Essas ações movem elementos inteiros entre seus irmãos, incluindo o conteúdo interno de uma linha ou área.
* **Criar IDs**: os menus de contexto das linhas de arquivo, croqui e elemento dão ids a pontos, linhas e áreas que não têm um (veja [Criar IDs](#criar-ids)).
* **Atalhos de ordem**: Ctrl+] avança a seleção, Ctrl+[ a recua, Ctrl+Shift+] a traz para a frente e Ctrl+Shift+[ a envia para trás (Cmd em vez de Ctrl no macOS). Eles agem na aba de desenho ativa sobre os elementos de desenho selecionados, ou sobre os croquis selecionados na árvore, e precisam que o foco do teclado esteja nessa aba. São ignorados enquanto Alt está pressionado.
* **Desfazer**: cada edição pela árvore abre a aba do arquivo se necessário e pode ser desfeita com Ctrl+Z. As edições pela árvore ficam desabilitadas no modo texto (veja [Modo texto](#modo-texto)).
* **Filtro**: o campo _Filtrar árvore_ da árvore do projeto também encontra os rótulos completos dos croquis e elementos de arquivos já carregados e válidos, incluindo nomes de bases e textos de `label` e `remark`. As linhas encontradas aparecem junto com seu croqui e arquivo.
* **Fechar uma aba**: fechar a aba de um arquivo cuja linha na árvore está expandida mantém seus elementos na árvore, a menos que o arquivo tivesse alterações não salvas e você tenha escolhido _Não salvar_.

## Arquivos com problemas

Quando um arquivo `.th2` tem qualquer problema de leitura ou de estrutura, o Mapiah o marca como um arquivo com problemas. Suas linhas de elementos e o editor de desenho ficam indisponíveis. Corrija-o com _Editar como texto_ (ou F2) na sua página, ou em outro editor de texto e recarregue-o.

Exemplos de problemas:
* Um ponto, linha ou área fora de um croqui.
* Um croqui dentro de outro croqui.
* Um `endscrap` sem um croqui aberto, ou um `endline`, `endarea` ou `endscrap` faltando.
* Uma borda de área que não aponta para uma linha válida.
* Um comando malformado, um comando desconhecido ou uma opção desconhecida.

Tipos desconhecidos de ponto, linha ou área, sozinhos, continuam aceitos; opções desconhecidas são erros.

* **Na árvore do projeto**: a linha do arquivo mostra um indicador com o número de problemas. Passe o mouse sobre ele para ver o número da linha e a categoria dos primeiros problemas. Expandir a linha mostra uma única linha explicando que o arquivo deve ser corrigido com _Editar como texto_, ou fora do Mapiah e recarregado.
* **Em uma aba**: abrir um arquivo com problemas, pelo projeto ou avulso, mostra uma página no lugar do desenho. Ela explica a situação, mostra o caminho do arquivo com um botão _Copiar caminho_ e lista cada problema com o número da linha, sua categoria e a linha do arquivo. _Detalhes_ revela a mensagem original do interpretador, útil ao relatar um problema.
* **Editar como texto**: mostra o texto do arquivo como ele está no disco, com os problemas marcados nas suas linhas e o cursor no primeiro deles. Um arquivo que não pode ser lido como texto, ou que não é válido na sua codificação, não pode ser aberto assim; a mensagem diz o que corrigir. Veja [Modo texto](#modo-texto) para saber como funciona a edição do texto.
* **Aplicar a correção**: quando o texto não tem mais problemas, aplicá-lo (saindo do modo texto ou salvando) torna a área de desenho disponível. Essa primeira aplicação não é um passo de desfazer: desfazer não traz de volta o arquivo com problemas. A correção fica não salva até você salvar; fechar ou recarregar a aba pergunta antes se você quer salvá-la, como acontece com as edições na área de desenho.
* **Sair do modo texto**: com um texto que corrige o arquivo, sair mostra a área de desenho; com um texto editado que ainda tem problemas, mostra o aviso de que o texto não pode ser aplicado; com o texto com problemas sem alterações, volta à página do arquivo com problemas. Enquanto o arquivo tem problemas, o botão da visão de texto diz _Sair do modo texto_.
* **Recarregar**: depois de corrigir o arquivo fora do Mapiah, use o botão _Recarregar_ dessa página, ou clique com o botão direito na linha do arquivo ou na sua linha de explicação na árvore e escolha _Recarregar_. Recarregar traz de volta o arquivo como ele está no disco. Se o arquivo tiver alterações não salvas, o Mapiah pergunta antes, como ao fechar sua aba: _Salvar_ as salva e depois recarrega, _Não salvar_ as descarta e recarrega, e _Cancelar_ não recarrega. A mesma opção da árvore vale para um arquivo cujo carregamento falhou inesperadamente.
* **Executar o Therion**: ao executar o projeto carregado, a caixa de diálogo _Executar Therion_ avisa sobre os arquivos carregados do projeto que estão com problemas no disco, pois o Therion pode falhar por causa deles. A execução começa mesmo assim. Uma correção aplicada no modo texto mas ainda não salva continua contando como problema, pois o Therion lê o arquivo do disco; o aviso a marca com "(correção não salva)". O aviso só cobre arquivos carregados: depois de salvar uma correção com _Salvar como_ com um novo nome, o arquivo original, ainda com problemas no disco, pode fazer a execução falhar sem aviso.

Algumas linhas não são problema para o Mapiah, mas o Therion as lê de outro modo e em geral acusa um erro nelas: um comentário que o Therion lê em outro lugar que o Mapiah, como em `point 1 2 station#x` (sem comentário para o Therion, pois um `#` dentro de uma palavra faz parte dela) ou `-text #b` (um comentário para o Therion, então `-text` fica sem valor), e um espaço não separável, ou outro espaço não ASCII, dentro de uma palavra, como em `point 1 2 station -id p1` com um espaço não separável depois de `-id` (uma só palavra para o Therion, que só conta como espaço em branco os caracteres até o espaço), e aspas duplas no nome de uma base ou na referência a um croqui, como em `-name "c""d"`, que o Therion rejeita, e um comando ou nome de opção fora de minúsculas, como em `POINT 1 2 station`, `-Text` ou `Smooth off` dentro de uma linha, que o Therion só conhece em minúsculas, assim como os valores de opções como `-align`, `-clip` ou `smooth`, como em `-align TOP`. Elas não deixam o arquivo com problemas; o Mapiah avisa sobre elas:

* **Na árvore do projeto**: a linha do arquivo mostra um indicador de aviso com o número dessas linhas. Passe o mouse sobre ele para ver as primeiras, cada uma com o que o Therion lê de outro modo. O indicador é atualizado a cada edição, desfazer e refazer.
* **No modo texto**: essas linhas têm marcadores de aviso, desde que o modo texto abre e enquanto você edita. Com a configuração _Abrir arquivos com avisos no modo texto_ ativada, um arquivo com avisos já abre no modo texto.

## Modo texto

Uma aba `.th2` pode mostrar seu arquivo como código-fonte do Therion e ser editada como texto.

* **Alternar**: o botão _Texto_ no canto superior direito, ou F2, mostra o arquivo como texto; o botão _Área de desenho_ da visão de texto, ou F2, volta à área de desenho. Os botões da área de desenho, os chips de últimos usados e a barra de status ficam ocultos no modo texto. Ao mudar para uma aba que está no modo texto, o foco vai para o texto. Se uma imagem estiver sendo inserida, a troca espera ela terminar. Um arquivo com um retorno de carro sem avanço de linha não pode ser aberto no modo texto: normalize seus fins de linha em outro editor e recarregue-o.
* **Seleção**: entrar no modo texto coloca o cursor no primeiro elemento selecionado, na ordem do arquivo; sem nada selecionado, na linha `scrap` do croqui ativo, para que sair sem mover o cursor mantenha esse croqui ativo. Sair dele seleciona o elemento da linha do cursor: um ponto, linha ou área é selecionado; um ponto de linha abre a edição de linha com esse ponto selecionado; uma linha de croqui torna esse croqui ativo; uma linha do nível do arquivo limpa a seleção. A área de desenho se move para mostrar a seleção: desloca a visualização apenas o necessário e só afasta o zoom quando a seleção não cabe.
* **Aplicar**: sair do modo texto ou salvar com o texto alterado verifica o texto e, se ele não tiver problemas, o aplica ao desenho como um único passo de desfazer. Se tiver problemas, nada é aplicado, as linhas com problema são marcadas e um aviso oferece _Continuar editando_ e _Descartar alterações do texto_. Caracteres que a codificação do arquivo não comporta, texto que o Mapiah não consegue ler e IDs duplicados também são problemas. _Descartar alterações do texto_, no aviso ou na barra de ferramentas do texto, descarta as edições do texto e volta à área de desenho com o arquivo inalterado.
* **Marcadores**: durante a edição, marcadores informativos mostram as linhas que o salvamento vai reescrever ou remover (pontos de linha duplicados, linhas com menos de dois pontos, áreas sem borda), as configurações que vão subir para a seção de configurações (o marcador diz para qual linha) e as linhas ou fins de linha que serão adicionados. Marcadores de aviso mostram as linhas que o Therion lê de outro modo que o Mapiah (veja [Arquivos com problemas](#arquivos-com-problemas)). Nenhum deles impede a aplicação do texto.
* **Desfazer**: antes da sua primeira edição do texto, Ctrl+Z e Ctrl+Shift+Z desfazem e refazem edições da área de desenho, e o texto acompanha. A partir da primeira edição do texto, eles atuam só no texto, como nas abas de texto: digitar sem pausa é um passo, cada comando é um passo próprio, e o que mudou fica selecionado. As edições da área de desenho ficam inacessíveis até você sair do modo texto, e o histórico do texto recomeça cada vez que você entra nele. Digitar nunca apaga o histórico da área de desenho. Cada aplicação é um passo de desfazer da área de desenho.
* **Salvar**: _Salvar_ verifica e aplica o texto antes; um texto com problemas nunca é gravado. Depois de salvar, o texto mostra exatamente o que foi gravado e seu histórico de desfazer recomeça. _Salvar como_ verifica o texto antes de a janela de arquivos abrir e o aplica depois que um nome é escolhido; cancelar não muda nada, e o texto não pode ser editado enquanto a janela está aberta. Se o editor de texto não puder ser reaberto depois de salvar, ou depois de desfazer ou refazer edições da área de desenho, o Mapiah volta à área de desenho com uma mensagem; nada é perdido e F2 abre o texto novamente.
* **Seção de configurações**: comentários e linhas vazias entre as configurações no início do arquivo são mantidos. Configurações encontradas mais adiante no arquivo sobem para a seção de configurações, antes das suas linhas vazias finais. Salvar normalmente a partir da área de desenho segue a mesma regra (veja [Formato original do arquivo](#formato-original-do-arquivo)).
* **A árvore do projeto**: um clique ou clique com o botão direito em uma linha move o cursor do texto para aquele elemento ou croqui, acompanhando-o nas suas edições, e não muda a seleção da área de desenho nem o croqui ativo. Arrastar e soltar, ordem de desenho, _Mover para o croqui_, _Recortar_, _Duplicar_, _Apagar_, _Adicionar croqui_, _Opções…_ e as _Propriedades_ da aba ficam desabilitados; volte à área de desenho para usá-los. A codificação é alterada na linha `encoding`. _Copiar_ também é oferecido nas linhas de pontos, linhas e áreas, e copia código TH2 que pode ser colado no texto. Os IDs são copiados como estão, então colar no mesmo arquivo gera IDs duplicados que precisam ser corrigidos. A visibilidade dos croquis funciona como na área de desenho. Enquanto o Mapiah aplica ou salva o texto, cliques na árvore são ignorados.
* **Localizar**: Ctrl+F localiza e substitui no texto, como nas abas `thconfig` e `.th`. A pesquisa em vários arquivos não inclui arquivos `.th2`.
* **Autocompletar**: funciona como nas abas `thconfig` e `.th` (veja [Editor de texto do projeto](#editor-de-texto-do-projeto)). Oferece `scrap`, `join` e `encoding` fora de um croqui; `point`, `line`, `area` e `join` dentro de um croqui; os tipos de ponto, linha e área e, depois de `tipo:`, seus subtipos, como `wall:blocks`; depois de `-`, as opções que o tipo daquele elemento aceita, exceto as que já estão na linha; os valores de opções como `-visibility`, `-align`, `-place`, `-outline`, `-subtype` ou `-projection`; em um bloco `line`, as opções de ponto de linha do seu tipo, como `smooth`, `l-size` ou `altitude`, com seus valores; e o `end…` do bloco em que o cursor está. `scrap`, `line` e `area` também ganham o seu `end…`, como nas outras abas. Dentro de um bloco `area`, oferece os IDs das linhas do croqui que a área ainda não lista. Depois de `-name` em um ponto `station` e de `-from` em um ponto `extra`, oferece as bases do projeto, e depois de `-scrap` em um ponto `section`, seus croquis, como nomeados a partir da topografia que lê o arquivo. Depois de `join`, oferece o mesmo que em uma aba `.th`, incluindo os objetos do texto em edição, mesmo os ainda não aplicados ao desenho. Coordenadas não são oferecidas. Nada é oferecido enquanto o Mapiah aplica ou salva o texto.
* **Alternar comentário**: _Alternar comentário_, no menu do botão direito, e Ctrl+/ funcionam como nas abas `thconfig` e `.th` (veja [Editor de texto do projeto](#editor-de-texto-do-projeto)). Linhas `##XTHERION##` não têm tratamento especial: descomentar uma a transforma em `#XTHERION##…`, que o XTherion não lê mais.
* **Régua de visão geral**: funciona como nas abas `thconfig` e `.th` (veja [Editor de texto do projeto](#editor-de-texto-do-projeto)). As linhas alteradas são as que diferem do texto como estava quando o modo texto foi aberto ou o arquivo foi salvo pela última vez.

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

### Duplicar
Elementos selecionados podem ser rapidamente duplicados no mesmo lugar.

**Para duplicar elementos selecionados:**
- Pressione _Ctrl+D_
- Todos os elementos selecionados e seus filhos são duplicados
- Os elementos duplicados aparecem na mesma posição que os originais
- A operação de duplicação cria novos IDs exclusivos para todos os elementos duplicados
- Os elementos duplicados se tornam a nova seleção
- A operação de duplicação pode ser desfeita com _Ctrl+Z_

### Recortar
Elementos selecionados podem ser recortados (copiados para a área de transferência e imediatamente removidos do arquivo).

**Para recortar elementos selecionados:**
- Pressione _Ctrl+X_
- Pelo menos um elemento deve estar selecionado
- Os elementos são copiados para a área de transferência e então removidos do arquivo
- O conteúdo da área de transferência pode ser colado com _Ctrl+V_ no mesmo arquivo ou em outro arquivo aberto
- A operação de recortar pode ser desfeita com _Ctrl+Z_, que restaura os elementos nas suas posições originais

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
