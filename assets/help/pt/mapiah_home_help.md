<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Página inicial do espaço de trabalho, onde são apresentados a árvore do projeto, as abas de arquivos e as ações principais.

A documentação completa para impressão, incluindo instruções de instalação, páginas de ajuda e atalhos de teclado, está em `Mapiah-Guia_do_usuario-pt.pdf` na raiz do [repositório do Mapiah](https://github.com/rsevero/mapiah). Uma cópia acompanha cada versão lançada.

_Observação: no Mapiah as teclas Ctrl e Meta (Command no macOS) são intercambiáveis. Nas menções de atalhos abaixo usa-se "Ctrl" por brevidade._

## Fluxo do projeto

**Abrir projeto/arquivo** é o ponto de entrada normal para um projeto Therion. Selecione qualquer arquivo de configuração raiz, inclusive um arquivo sem a extensão `.thconfig`. O Mapiah carrega esse arquivo e segue recursivamente suas referências `source`, `input` e relacionadas na árvore do projeto. Abrir outro projeto substitui a árvore carregada; o ciclo de vida habitual das abas de arquivo é preservado.

**Abrir projeto/arquivo** também abre arquivos Therion avulsos, pela extensão:
* um arquivo `.th` abre como um projeto sem arquivo de configuração: a árvore do projeto mostra seus surveys, centrelines e os arquivos que ele inclui com `input`, e abri-lo substitui o projeto carregado, como para uma configuração;
* um arquivo `.th2` abre numa aba para desenho, listado em _Arquivos abertos fora do projeto_, e o projeto carregado continua aberto. Um `.th2` do projeto carregado abre a sua aba, como quando você clica nele na árvore do projeto.

Qualquer outro arquivo é lido como arquivo de configuração, seja qual for o nome ou a extensão. O Therion precisa de um arquivo de configuração para executar, por isso **Executar Therion** fica desabilitado enquanto a aba ativa for um `.th2` fora do projeto carregado, ou qualquer arquivo de um projeto aberto a partir de um `.th`.

**Projetos/arquivos recentes**: o Mapiah lembra os projetos que você abre, seja como for que os abra, e os arquivos `.th` e `.th2` que você abre avulsos (com **Abrir projeto/arquivo**, por esta lista ou pela linha de comando), cada um uma vez, do aberto mais recentemente ao mais antigo, tantos quantos a configuração _Projetos/arquivos recentes_ indicar (5 por padrão). Um `.th2` aberto clicando nele na árvore do projeto não é lembrado: o seu projeto é. Um projeto cujo arquivo raiz não existe, ou que não pôde ser carregado, não é lembrado, nem um `.th2` que não existe. O ícone de cada item diz o que ele é: um relógio para um projeto, uma folha de texto para um `.th` e uma caneta para um `.th2`. Quando nenhum projeto está aberto, a árvore do projeto os lista abaixo dos seus botões; clique em um para abri-lo. Com um projeto aberto, o botão _Abrir projeto/arquivo recente_ (ícone de relógio) na linha de cima da árvore do projeto também os lista; o projeto aberto fica marcado e não pode ser escolhido, enquanto um `.th2` aberto pode, para mostrar a sua aba. Abrir um projeto ou `.th` recente pergunta primeiro sobre os arquivos não salvos do projeto aberto, como faz **Abrir projeto/arquivo**; abrir um `.th2` não pergunta, já que o projeto aberto continua aberto. Um projeto cujo arquivo não é mais encontrado, por exemplo num disco que não está conectado, continua na lista, mas aparece desabilitado, com "Não encontrado" abaixo do nome. _Limpar lista_, no fim do menu do botão, esvazia a lista.

**Novo projeto**, na árvore do projeto quando nenhum projeto está aberto, cria um pequeno projeto Therion e o abre. Escolha a _Pasta do projeto_: _Procurar..._ escolhe uma pasta que já existe, e _Criar pasta_ pede um nome e cria uma nova pasta dentro da escolhida (ou, antes de escolher alguma, dentro da última pasta que você usou), e a escolhe. Nenhuma pasta está escolhida quando a caixa de diálogo abre. O Mapiah nunca cria a pasta do projeto por conta própria: o projeto vai na pasta escolhida, e o nome da pasta é o nome do projeto. Ele dá nome aos arquivos e é o id da topografia, por isso precisa ser um id válido do Therion: apenas letras sem acento, dígitos, `_` e `-`, sem começar com `-`, com no máximo 64 caracteres. A caixa de diálogo mostra o nome do projeto e lista os arquivos antes de criá-los:

* `<nome>.thconfig`: `source <nome>.th` e `export map -output <nome>.pdf`;
* `<nome>.th`: a topografia vazia `<nome>`.

Cada arquivo começa com `encoding UTF-8`. Nenhum arquivo `.th2` é criado: para começar a desenhar, clique com o botão direito na topografia `<nome>` na árvore do projeto e escolha _Incluir novo arquivo dentro_ › _Arquivo .th2…_ (veja **Adicionar arquivos ao projeto** abaixo). A pasta pode já ter outros arquivos e subpastas, que são mantidos; ela só não pode ser usada quando já tem algo com o nome de um desses dois arquivos, e a caixa de diálogo diz qual. Nada que já existe é sobrescrito. Executar Therion funciona no projeto quando ele tiver um desenho com conteúdo.

**Adicionar arquivos ao projeto**: clique com o botão direito em uma linha da árvore do projeto para criar um novo arquivo `.th` ou `.th2` e adicionar a linha que faz o Therion lê-lo. O menu tem até três submenus, cada um com _Arquivo .th…_ e _Arquivo .th2…_:
* _Incluir novo arquivo antes_ e _Incluir novo arquivo depois_ põem a linha logo antes ou logo depois do elemento da linha da árvore (um bloco de topografia, poligonal, mapa ou croqui, ou a linha `source` ou `input` de um arquivo incluído), no mesmo nível: depois de uma topografia, o novo arquivo fica ao lado dela, não dentro dela. São oferecidos em toda linha da árvore que representa uma linha de um arquivo de configuração ou `.th`.
* _Incluir novo arquivo dentro_ põe a linha dentro do elemento, de modo que o novo arquivo pertença a ele. É oferecido no arquivo de configuração, nos arquivos `.th` e nas topografias. A linha vai logo depois da última linha `source` ou `input` do elemento, de modo que os arquivos incluídos fiquem juntos; sem nenhuma, ela vai no topo: logo depois da linha `survey` numa topografia, e no início do arquivo num arquivo de configuração ou `.th`, depois da sua linha `encoding`, já que o Therion exige que ela venha primeiro. Num arquivo `.th` que é uma única topografia, a linha vai dentro dessa topografia.

Num arquivo de configuração a linha é `source <caminho>`, num arquivo `.th` é `input <caminho>`, com o caminho relativo à pasta de onde o Therion o lê. Um arquivo `.th2` nunca vai num arquivo de configuração: ele é lido por um arquivo `.th`, então onde a sua linha ficaria num arquivo de configuração o submenu oferece só _Arquivo .th…_. Um bloco sem a sua linha de fechamento, como uma topografia sem `endsurvey`, não oferece nem _depois_ nem _dentro_.

A caixa de diálogo _Novo arquivo .th_ ou _Novo arquivo .th2_ pede o nome do arquivo, sem extensão, e a _Pasta_, que começa na pasta do arquivo que o inclui (_Procurar..._ escolhe outra). O nome segue as regras do **Novo projeto**, já que também é um id: um novo arquivo `.th` contém a topografia `<nome>`, e um novo arquivo `.th2` um croqui vazio, `<nome>-s1`, ou o próximo livre, `<nome>-s2`, `<nome>-s3`…, quando a topografia onde ele entra já tem esse croqui. Cada um começa com `encoding UTF-8`. A caixa de diálogo mostra o arquivo e a linha que ele adiciona, com o arquivo e o número da linha onde ela entra. Um arquivo que já existe nunca é sobrescrito.

O novo arquivo é gravado na hora e aberto. A linha é uma alteração não salva do arquivo que o inclui, feita no seu texto atual, alterações não salvas incluídas, e aparece na sua aba se ela estiver aberta: salve esse arquivo para que o Therion leia o novo arquivo.

Um arquivo `.th` ou `.th2` ausente, que uma linha `source` ou `input` menciona mas que não existe, tem _Criar arquivo_ no menu do botão direito da sua linha: cria o arquivo com o mesmo conteúdo inicial, com o nome dele, e as pastas no caminho, e não muda nenhum outro arquivo.

**Arquivos não incluídos no projeto**: os arquivos `.th` e `.th2` na pasta do projeto e nas suas subpastas que o projeto não lê aparecem no fim da árvore do projeto, sob _Não incluídos no projeto_, pelo caminho relativo à pasta do projeto, esmaecidos e em itálico. O Therion os ignora até que uma linha `source` ou `input` os leia. Pastas cujo nome começa com `.` (como `.git`) não são examinadas, nem links para pastas, nem pastas fora da pasta do projeto. Clique no título para recolher ou expandir a seção. A lista acompanha as mudanças do projeto; arquivos criados por outros programas aparecem depois da próxima mudança do projeto ou com _Atualizar_ no menu do botão direito do título. Numa pasta muito grande o Mapiah para de examinar depois de 10.000 entradas e avisa _Nem todas as pastas foram examinadas_.

Clique num arquivo `.th2` ali para abri-lo para desenho; um arquivo `.th` só abre depois de incluído. Para incluir um arquivo, clique no botão _+_ que aparece quando o ponteiro está sobre a sua linha, ou em _Incluir em <arquivo>_ no menu do botão direito: a linha vai dentro do arquivo `.th` do projeto na mesma pasta (para um arquivo `.th2`) ou na pasta mais próxima acima dele. Sem nenhum, um arquivo `.th` vai dentro do arquivo de configuração, enquanto um arquivo `.th2`, que nunca vai num arquivo de configuração, não tem lugar padrão: use _Incluir em…_. A entrada mostra o nome do arquivo antes de qualquer mudança. _Incluir em…_ no mesmo menu lista todos os outros arquivos de configuração (só para arquivos `.th`), arquivos `.th` e topografias em que ele pode entrar. As linhas do projeto também têm _Incluir arquivo existente antes_, _Incluir arquivo existente dentro_ e _Incluir arquivo existente depois_ ao lado dos submenus _Incluir novo arquivo_, com esses arquivos; a última entrada deles, _Escolher vários…_ (ou _Mais…_ quando a lista é cortada), abre a lista completa, com um filtro e uma caixa de seleção para cada arquivo: marque os arquivos a incluir, ou use a caixa acima da lista para marcar todos os arquivos mostrados, e clique em _Incluir_. Incluir um arquivo funciona como adicionar um novo, sem escrever o arquivo: a linha é uma mudança não salva do arquivo que o inclui. Quando um arquivo `.th2` tem um id de croqui já usado onde ele seria incluído, o Mapiah pergunta antes; o Therion reporta um erro até que os croquis sejam renomeados.

**Incluir vários arquivos de uma vez**: Ctrl+clique (Cmd+clique no macOS) numa linha de _Não incluídos no projeto_ a acrescenta à seleção ou a tira dela, e Shift+clique numa linha seleciona todas as linhas desde a última clicada até ela; nenhum dos dois abre arquivos. O botão _+_ e o menu do botão direito de uma linha selecionada passam a agir sobre todos os arquivos selecionados: quando todos têm o mesmo lugar padrão, _Incluir 2 arquivos em <arquivo>_ põe as linhas deles ali, uma depois da outra; senão, _Incluir 2 arquivos, cada um em seu lugar padrão_ põe cada um no seu, e diz quais arquivos não têm um. _Incluir em…_ lista os lugares em que todos os arquivos selecionados podem entrar. Os arquivos que vão para um mesmo lugar são incluídos numa única mudança do arquivo que os inclui. O menu de uma linha fora da seleção age só sobre essa linha.

_Remover do projeto_, no menu do botão direito de um arquivo `.th` ou `.th2` incluído ou de um arquivo ausente, comenta a linha `source` ou `input` que o lê, pondo `#` no início de cada uma das suas linhas. O arquivo continua no disco e passa para _Não incluídos no projeto_. Como ao incluir, a mudança é uma edição não salva do arquivo que o inclui: salve-o para mantê-la, ou desfaça-a com Ctrl+Z na aba desse arquivo, ou com _Alternar comentário_ (Ctrl+/) na linha. Remover um arquivo `.th` também tira os arquivos que só ele lê, então o Mapiah pergunta antes, dizendo quantos; quando algum deles tem mudanças não salvas, _Salvar e remover_ os salva antes. Se outra linha ainda lê o arquivo, o Mapiah diz onde.

### Equiparar bases

Diz ao Therion que duas ou mais bases são o mesmo ponto, geralmente onde topografias diferentes se encontram. O Mapiah escreve a linha `equate` para você.

1. Na árvore do projeto, clique com o botão direito em uma topografia, uma poligonal, um arquivo `.th` ou no arquivo raiz.
2. Escolha _Equiparar bases…_.
3. Digite ou escolha uma base em cada campo.
4. Confira a linha e o local em que ela vai ficar, mostrados abaixo dos campos.
5. Clique em _Equiparar_.
6. Salve o arquivo alterado.

Para equiparar mais de duas bases, clique em _Adicionar base_ para cada campo a mais. A mesma base não pode ser usada duas vezes no mesmo comando `equate`.

A linha é uma alteração não salva do seu arquivo até você salvá-lo. Só depois disso o Therion a lê.

#### Escolhendo as bases

Cada campo sugere as bases do projeto, com seu arquivo e linha. Elas aparecem pelo nome completo, como `2@first.main`.

* **Campo vazio**: lista as bases que podem ir nele. As de topografias ainda não citadas vêm primeiro.
* **Enquanto você digita**: as bases com o nome exatamente como digitado vêm primeiro, e depois as da topografia em que você clicou com o botão direito. Num arquivo `.th`, é a primeira topografia dele.
* **Parte de um nome**: basta quando só uma base corresponde.
* **Teclado**: _Seta para cima_ e _Seta para baixo_ percorrem as sugestões, e _Enter_ escolhe a destacada. _Esc_ fecha a lista, e um segundo _Esc_ fecha o diálogo.

Depois que você escolhe uma base, o cursor vai para o campo seguinte. Depois do último campo, vai para _Equiparar_, se o botão estiver habilitado.

Um nome que não corresponde a nenhuma base do projeto é escrito como você o digitou, com um aviso. O Mapiah o lê como nome completo, então a linha vai para o nível principal de um arquivo `.th`.

#### Onde a linha fica

O Mapiah escolhe o local:

* Se a topografia em que você clicou com o botão direito contém todas as bases, a linha fica nela.
* Senão, fica na topografia mais interna que contém todas elas.
* Se as bases são de topografias diferentes do nível principal, fica no nível principal do arquivo `.th` que lê todas elas.

Numa topografia, a linha fica logo antes do `endsurvey` dela. As bases são nomeadas a partir dessa topografia, como em `equate 2@first 1@second` dentro de `main`. No nível principal, elas têm o nome completo.

Para usar outro local, escolha-o em _Local_. Ele lista as outras topografias que contêm as bases e o nível principal de outros arquivos `.th`.

### Outros comandos do projeto

_Sistemas de coordenadas…_, no menu do botão direito do arquivo raiz do projeto, mostra e define os sistemas de coordenadas (`cs`) do projeto. _Sistema de coordenadas de saída_, mostrado quando a raiz é um arquivo de configuração, é o `cs` em que o Therion gera seus mapas: vazio, o Therion usa o primeiro de entrada que encontrar. Abaixo, cada poligonal com linhas `fix` tem uma linha com suas bases fixas, onde está o primeiro `fix` e o `cs` em que elas são lidas: vazio significa _local_, sem sistema de coordenadas. _Definir todos como_ preenche todas as linhas de uma vez. Os campos sugerem os sistemas que o Therion conhece (`UTM33S`, `EPSG:32733`, `lat-long`, `OSGB:SK`…), e um sistema que o Therion não conhece é recusado, assim como, para a saída, um em que ele não consegue gerar saída (`lat-long`, `long-lat`, `ETRS`, `JTSK`, `JTSK03`). Os `cs` de layouts, superfícies e importações aparecem só para leitura. O diálogo avisa quando alguns dados de localização têm `cs` e outros não, o que o Therion recusa, e quando o arquivo de configuração tem várias linhas `cs` no nível principal. O Mapiah edita no lugar a linha `cs` já em vigor, acrescenta `cs` antes do primeiro `fix` de uma poligonal que não tem, remove-o para _local_ e comenta a linha `cs` de saída quando esvaziada. Como ao incluir, as mudanças são edições não salvas dos seus arquivos: salve-os para mantê-las.

_Fixar base…_, no menu do botão direito de uma topografia, de uma poligonal, de um arquivo `.th` ou do arquivo raiz do projeto, escreve a linha `fix` de uma base, que dá ao Therion a posição dela, com uma linha `cs` logo antes. Digite a base, com as mesmas sugestões de _Equiparar bases…_; ela precisa ser uma base do projeto, já que o `fix` vai na poligonal que a nomeia. Escolhê-la nas sugestões, com clique ou Enter, leva o cursor a _X (leste)_. Depois digite _X (leste)_, _Y (norte)_ e _Z (altitude)_, nas unidades de comprimento da poligonal, metros a não ser que o comando `units` dela diga outra coisa, e o _Sistema de coordenadas_, com as mesmas sugestões dos campos de _Sistemas de coordenadas…_. Ele começa com o `cs` já em vigor onde a linha vai, senão com o que todas as linhas `fix` do projeto compartilham, senão `local`, e não pode ficar vazio. O Mapiah escreve `cs` e `fix` logo depois do último `fix` da poligonal, ou antes da primeira linha de dados dela, sempre com o `cs`, mesmo quando repete o que está em vigor, de modo que todo `fix` escrito pelo Mapiah tem o seu `cs` na linha anterior. Para uma base já fixa, o diálogo diz onde está a linha `fix` dela, preenche os campos com ela, e _Atualizar_ edita essa linha no lugar, mantendo os desvios padrão e o comentário dela, e a linha `cs` antes dela; um `fix` que vem depois mantém o próprio sistema. O diálogo avisa quando outras linhas `fix` não têm `cs`, ou quando um sistema local se mistura com geográficos, e mostra as linhas e onde elas vão antes de escrever qualquer coisa. Como ao incluir, as linhas são uma alteração não salva do arquivo: salve-o para mantê-las.

_Juntar…_ escreve uma linha `join`, que diz ao Therion que dois croquis, ou duas ou mais linhas ou pontos, geralmente de croquis diferentes, se conectam. Ele está no menu do botão direito de uma topografia, de um arquivo `.th` ou do arquivo raiz do projeto, e dos croquis, pontos e linhas da árvore; na área de desenho, o botão _Juntar…_ o abre. A partir de croquis, pontos e linhas, o diálogo começa com eles. Os que não têm ID recebem um quando você juntar, que _Desfazer_ no arquivo `.th2` deles retira separadamente da linha `join`. Isto não é _Juntar linhas em extremidades coincidentes_ (Ctrl+J), que transforma linhas de um croqui numa única linha.

O Mapiah primeiro lê os arquivos `.th2` do projeto, e diz quais não conseguiu ler. Digite cada item no seu campo (_Adicionar item_ adiciona mais), com o mesmo tipo de sugestões de _Equiparar bases…_. Um campo vazio já lista o que pode ser juntado aos itens preenchidos, primeiro os de outros croquis; _Esc_ fecha a lista. Para uma linha, _Ponto de linha_ escolhe o que é juntado: a ponta mais próxima, que o Therion encontra sozinho, o primeiro ou o último ponto, na ordem em que estão no arquivo, ou uma das marcas dela. _Juntar as linhas suavemente_ faz as linhas se encontrarem sem formar um canto. _Número de conexões_, só para croquis, diz em quantos lugares os dois croquis se conectam.

Um croqui só pode ser juntado a um outro croqui, e todos os itens precisam ter a mesma projeção: o diálogo diz por que um `join` não pode ser escrito. Um item não encontrado nos desenhos é escrito como digitado, com um aviso. O diálogo também avisa sobre pontos de linha que o Therion 6.3.4 e as versões anteriores interpretam errado em linhas invertidas e croquis espelhados, e diz quando o Therion já junta as linhas sozinho. A linha vai para onde iria uma linha `equate`, _Local_ funciona do mesmo jeito, e a linha é uma edição não salva do seu arquivo: salve-o para mantê-la.

_Joins…_, no menu do botão direito do arquivo raiz do projeto e das topografias, lista as linhas `join` do projeto, ou só as escritas naquela topografia, cada uma com sua topografia, arquivo e linha. Clicar numa delas abre o arquivo naquele ponto. _Editar_ abre o mesmo diálogo de _Juntar…_ com os itens e opções da linha: _Aplicar_ muda a linha onde ela está, mantendo seu comentário e suas outras opções. Um item que o Mapiah não encontra fica como está escrito. Quando um item está fora da topografia em que a linha está, que não pode nomeá-lo, a linha vai para onde _Juntar…_ a escreveria, em outro arquivo se preciso, e o diálogo avisa antes. _Remover_ tira a linha do arquivo. As duas são edições não salvas do arquivo, que _Desfazer_ na aba dele reverte: salve-o para mantê-las. As linhas `join` dos arquivos `.th2` vêm por último e não podem ser editadas nem removidas ali: clique numa delas para mudá-la no texto do arquivo. A árvore também as mostra, dentro do arquivo ou croqui delas.

_Renomear base…_ renomeia uma base no projeto inteiro: suas linhas de dados, as linhas `fix`, `equate`, `station`, `extend` e `mark`, e os pontos de base (`-name`, `-from`) e os `-stations` dos croquis nos desenhos. Ele está no menu do botão direito de uma topografia, de uma poligonal, de um arquivo `.th` ou `.th2` ou do arquivo raiz do projeto, no menu do botão direito de um ponto de base na árvore de elementos e, no desenho, na janela de opções de um único ponto de base selecionado (botão direito, ou O): a partir de um ponto, o diálogo começa com a base dele. Digite a base, com as mesmas sugestões de _Equiparar bases…_ (escolher uma, com clique ou Enter, leva o cursor ao novo nome), e o novo nome, sem a topografia: a base continua na sua topografia, e cada referência mantém a própria forma (`2@cave` vira `20@cave`). Um nome que o Therion não aceita é recusado, com o motivo, assim como um sem o prefixo ou sufixo que uma poligonal ou croqui acrescenta com `station-names`. Quando o novo nome já pertence a outra base, renomear faz das duas uma só base: o diálogo avisa, e _Renomear_ precisa de _Renomear mesmo assim_ marcado. O diálogo lista todas as mudanças antes de escrever qualquer coisa, e Enter no novo nome renomeia. Os arquivos `.th` recebem alterações não salvas, pela aba quando há uma aberta; cada arquivo `.th2` recebe uma alteração, desfeita com o seu próprio Desfazer (os desenhos não abertos são carregados, e as alterações deles também ficam sem salvar). Um arquivo `.th2` no modo texto sai dele, é renomeado e volta a ele; se o texto tiver problemas, nada é renomeado até que sejam corrigidos. Renomear de volta desfaz a renomeação inteira de uma vez.

_Renomear topografia…_ renomeia uma topografia no projeto inteiro: sua linha `survey`, sua linha `endsurvey` quando ela repete o nome, e toda referência cujo caminho de topografias passa por ela. São as bases citadas com `@` (`1@main`) em poligonais, linhas `equate` e no `-entrance` de topografias, os sufixos de `station-names` como `@main`, os itens de `map` e as opções `-survey` e `-preview` deles, as linhas `join`, as linhas `select` e `unselect` dos arquivos `thconfig` e, nos desenhos, o `-scrap` de pontos `section`, o `-name` e o `-from` de pontos, e os `-stations` e `-station-names` de croquis. Ele está no menu do botão direito de uma topografia, de um arquivo `.th` ou do arquivo raiz do projeto: a partir de uma topografia, o diálogo começa com ela. Digite a topografia, pelo nome completo (`main.cave`) ou, quando nenhuma outra topografia o tem, pelo próprio nome, com sugestões das topografias do projeto, todas elas enquanto o campo está vazio (escolher uma, com clique ou Enter, leva o cursor ao novo nome), e o novo nome dela. Só muda o nome da própria topografia, então ela continua onde está, e cada referência mantém a própria forma (`1@main.cave` vira `1@gallery.cave`). Uma referência escrita dentro da própria topografia não a cita, já que o Therion lê os caminhos a partir de onde estão escritos, e fica como está. Um nome que o Therion não aceita é recusado, com o motivo, assim como o nome de outra topografia no mesmo lugar. O diálogo lista todas as mudanças antes de escrever qualquer coisa, e Enter no novo nome renomeia. Os arquivos `.th` e `thconfig` recebem alterações não salvas, pela aba quando há uma aberta; cada arquivo `.th2` recebe uma alteração, desfeita com o seu próprio Desfazer, e os desenhos não abertos ou no modo texto são tratados como em _Renomear base…_. Renomear de volta desfaz a renomeação inteira de uma vez. Os nomes dos arquivos não mudam: uma topografia `main` em `main.th` mantém o nome do arquivo.

**Atualizar projeto**: o botão _Atualizar projeto_ (seta circular) na linha superior da árvore do projeto, mostrado enquanto há um projeto aberto, lê o projeto novamente do disco, por exemplo depois que seus arquivos foram alterados por outro programa ou pelo Therion. As abas dos arquivos do projeto são fechadas, como quando o projeto é aberto de novo; os arquivos fora do projeto mantêm suas abas.

Antes de abrir outro projeto, de atualizar o projeto carregado (_Atualizar projeto_) ou de fechá-lo (_Fechar projeto_), o Mapiah pergunta sobre cada arquivo do projeto com alterações não salvas, um de cada vez, na ordem da árvore do projeto. A aba de cada arquivo é mostrada enquanto se pergunta sobre ele; um arquivo editado pela árvore sem aba ganha uma. _Salvar_ salva o arquivo e segue, _Não salvar_ descarta suas alterações e segue, _Salvar todos_ salva esse e todos os arquivos restantes sem perguntar, e _Cancelar_ interrompe: o projeto e suas abas ficam como estavam e, ao abrir outro projeto, o diálogo de arquivo não abre. Se um salvamento falhar, o Mapiah interrompe como em _Cancelar_. Os arquivos fora do projeto não entram na pergunta, pois suas abas continuam abertas.

Enquanto algum arquivo tiver alterações não salvas, com ou sem aba, a barra de ferramentas mostra _Salvar todos_ (Ctrl+Alt+S, também no seu menu _Mais ações_), mesmo sem nenhuma aba aberta. Ele salva todos esses arquivos sem perguntar, inclusive os arquivos `.th` e de configuração que _Equiparar bases…_, _Sistemas de coordenadas…_, _Incluir novo arquivo_ e _Remover do projeto_ alteram sem abri-los; só um arquivo novo é mostrado antes, para o Salvar como. Se um salvamento falhar, o Mapiah diz qual arquivo e para.

Sair do Mapiah, fechando sua janela ou, no macOS, com Cmd+Q ou _Encerrar_ no Dock, pergunta da mesma forma sobre todos os arquivos com alterações não salvas, do projeto e de fora dele: primeiro os arquivos do projeto, na ordem da árvore do projeto, depois os outros arquivos na ordem das abas. _Cancelar_ mantém o Mapiah aberto.

A barra lateral contém nós de arquivos e nós lógicos. Nós de arquivos representam arquivos `thconfig`, `.th` e `.th2`; nós lógicos representam croquis, topografias, mapas e poligonais encontrados nesses arquivos. Use o campo _Filtrar árvore_ para mostrar só os nós cujo nome contém o texto digitado (ele não pesquisa dentro dos arquivos; para isso, use _Pesquisar nos arquivos_; o campo só aparece com um projeto ou um arquivo `.th2` aberto) e as setas para expandir ou recolher ramos. A largura da barra lateral é persistida nas configurações; a barra lateral sempre começa expandida. Um marcador de alteração indica alterações não salvas. Indicadores de erro identificam diagnósticos do analisador ou do compilador; passar o mouse sobre o ponto de erro de um arquivo lista os primeiros com suas linhas, e clicar nele abre o arquivo no primeiro, ou no primeiro do Therion quando o Therion relatou algum; arquivos ausentes e referências circulares são relatados como erros do projeto. O erro de um arquivo ausente fica no arquivo cuja linha `source` ou `input` o menciona. Clicar num arquivo ausente mostra, na área de desenho, em qual linha de qual arquivo ele é mencionado. Como no Therion, um caminho absoluto num `input` indica o arquivo como escrito só em arquivos cujo nome não tem pasta desde o arquivo de configuração, como um indicado por `source cave.th`; nos outros, o Therion o procura dentro da pasta do arquivo que o inclui, e a árvore do projeto também. Um arquivo indicado por uma linha `source`, ou por uma linha `input` de um arquivo `.th`, que não está onde é indicado é procurado, como faz o Therion, em `~/.therion` (no Windows, a pasta `.therion` da sua pasta pessoal), depois nas pastas do sistema do Therion, depois na pasta de cada arquivo de configuração que tem uma linha `source` e é incluído por um `input` com pasta no caminho. O `source-path` do `therion.ini` não é seguido. Uma linha `source` indica o seu arquivo a partir da pasta do arquivo de configuração com que o Therion é executado. Uma linha `source`, `input` ou `import` sem exatamente o único nome de arquivo que o Therion espera, como `input a b` ou `input` sozinho, recebe um aviso na sua linha: o Therion para com um erro nela, e o arquivo que ela deveria indicar não aparece na árvore. O mesmo vale para uma linha `survey`, `map` ou `scrap` sem o seu id, ou uma linha `equate` ou `join` com menos de dois pontos ou itens. Também há aviso para uma linha `survey`, `map` ou `scrap` com uma palavra que não é opção depois do id, ou uma linha `surface` ou `centreline` com qualquer uma, que o Therion lê como uma opção desconhecida. O mesmo vale para uma linha `endsurvey` com mais do que um id, que o Mapiah não lê como o fim da topografia. Uma linha cujo comando não está em minúsculas, como `INPUT cave.th`, também recebe um aviso: o Therion só conhece os comandos em minúsculas.

Clique em um arquivo `.th2` para abrir sua aba de desenho. Clique em um arquivo `thconfig` ou `.th` para abrir sua aba de texto. Clicar em um croqui, topografia, mapa ou poligonal seleciona a fonte correspondente e navega até sua posição quando há uma linha de origem.

Expandir a linha de um arquivo `.th2` carrega sua lista de croquis e elementos sem abrir uma aba; só os arquivos expandidos são carregados. Abrir um arquivo `.th2`, clicando na sua linha, mudando para a sua aba ou abrindo-o pelo menu Arquivo, também expande a sua linha, mostrando seus croquis; croquis expandidos antes continuam expandidos. A lista mostra a ordem de desenho do arquivo. Veja as seções **Ordem de desenho e árvore de elementos** e **Arquivos com problemas** da ajuda de edição de arquivos TH2 para mais detalhes.

Use **Executar Therion** para executar a configuração raiz do projeto carregado. No estado vazio, a ação Executar Therion da árvore abre um projeto e o executa; se você escolher um arquivo `.th` ou `.th2`, ele abre como **Abrir projeto/arquivo** o abre, sem executar o Therion, e uma mensagem diz por quê. Com um projeto carregado, a ação executa novamente esse projeto, a não ser que o projeto não tenha arquivo de configuração ou que a aba ativa seja um `.th2` fora dele. Os diagnósticos do compilador substituem os diagnósticos da execução anterior depois da próxima execução; editar o arquivo, por si só, não os remove.

## Arquivos `.th2` independentes

Desenhos independentes podem ser abertos clicando em um arquivo `.th2` na árvore de um projeto carregado, ou na inicialização usando um caminho posicional ou a opção `--th2`. `Ctrl/Cmd+O` abre um projeto no espaço de trabalho; não é um seletor de arquivos independentes.

```bash
mapiah arquivo.th2
mapiah --th2 arquivo.th2
```

## Barra superior

* **Abrir projeto/arquivo**: abre a configuração de um projeto, ou um arquivo `.th` ou `.th2`, no espaço de trabalho. `Ctrl/Cmd+O` e `Ctrl/Cmd+Shift+O` usam essa ação.
* **Executar Therion**: executa o projeto carregado ou, quando nenhum projeto está carregado, abre um projeto e o executa. Fica desabilitado enquanto a aba ativa for um `.th2` fora do projeto carregado, ou um arquivo de um projeto sem arquivo de configuração.
* **Página de configurações**: abre as configurações do aplicativo.
* **Página de atalhos de teclado**: mostra os atalhos disponíveis.
* **Ajuda**: mostra esta caixa de diálogo.
* **Sobre**: mostra informações do aplicativo.

## Tamanho e posição da janela

O Mapiah reabre a janela como ela estava quando foi fechada: maximizada, ou com o mesmo tamanho e posição.

No Linux com Wayland, os aplicativos não conseguem ler nem definir a posição da própria janela: só o ambiente gráfico posiciona as janelas. Nesse caso o Mapiah restaura o tamanho da janela, e o ambiente gráfico escolhe onde colocá-la. Para que ela reabra no mesmo lugar, peça ao ambiente gráfico que lembre a posição. No KDE Plasma: _Configurações do Sistema → Gerenciamento de janelas → Regras de janelas_, adicione uma regra para a janela do Mapiah e defina _Posição_ como _Lembrar_.

## Recuperação após travamento

Enquanto você trabalha, o Mapiah faz backup regularmente de cada arquivo com alterações não salvas numa pasta própria (veja **Intervalo do backup automático (minutos)** na ajuda das configurações). Se o Mapiah não for fechado normalmente, depois de um travamento ou de uma queda de energia, a próxima inicialização mostra a caixa de diálogo **Recuperar trabalho não salvo** antes de abrir qualquer outra coisa.

* A caixa de diálogo lista os arquivos com backup do projeto que travou e dos arquivos fora de projeto, cada um com a sua pasta (ou _Arquivo novo_), quando o backup foi feito e um aviso quando o arquivo mudou no disco depois do backup ou não existe mais.
* Há uma única decisão para todos eles: **Recuperar** traz todos de volta; **Descartar** apaga todos os seus backups, depois de perguntar.
* O trabalho recuperado volta como **alterações não salvas**: nada é gravado nos seus arquivos até você salvar. Os arquivos `.th2` abrem no modo texto com o texto recuperado, para que você possa conferi-lo; sair do modo texto aplica o texto ao desenho, e **Descartar alterações** volta ao arquivo do disco. Os arquivos de um projeto voltam depois que o Mapiah reabre esse projeto, os arquivos `thconfig` e `.th` nas suas abas de texto. Um arquivo `.th2` cujo original foi apagado volta como arquivo novo; ao salvá-lo, o Mapiah sugere o nome do original, na pasta dele quando essa pasta ainda existe.
* Quando o arquivo principal do projeto não existe mais, os seus arquivos `thconfig` e `.th` são salvos ao lado dos originais, com o nome deles acrescido de `.recovered-` e da data e hora do backup (por exemplo `cave.th.recovered-20261209-103000`), nunca sobre um arquivo existente; uma mensagem os lista. Os seus arquivos `.th2` ainda abrem como arquivos independentes.
* Só um projeto é recuperado por inicialização: quando há backups de vários projetos, o mais recente é oferecido, e os outros são oferecidos nas próximas inicializações.
* Quando a linha de comando indica outro projeto, ele não é aberto, para que o trabalho recuperado não se perca; uma mensagem avisa. Abra-o depois pela lista de projetos recentes.

Os backups ficam numa pasta `Autosave` do próprio Mapiah, nunca ao lado dos seus arquivos:

| Sistema | Pasta |
|---|---|
| Linux (nativo e AppImage) | `~/.local/state/org.mapiah.mapiah/Autosave` (`$XDG_STATE_HOME/org.mapiah.mapiah/Autosave` quando `XDG_STATE_HOME` está definida) |
| Linux (Flatpak) | `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah/Autosave` |
| macOS | `~/Library/Containers/org.mapiah.mapiah/Data/Library/Application Support/org.mapiah.mapiah/Autosave` |
| Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave` |

Cada Mapiah em execução guarda os seus backups numa pasta própria dentro dela, para que duas janelas do Mapiah abertas ao mesmo tempo nunca confundam os backups uma da outra com os de um Mapiah que travou. No Linux, o Flatpak e o Mapiah nativo ou AppImage usam pastas diferentes: o travamento de um só é recuperado pelo mesmo.

## Argumentos de linha de comando

Mapiah suporta argumentos de linha de comando para abrir arquivos diretamente ao iniciar.

### Argumentos posicionais

```bash
mapiah /caminho/para/arquivo.th2          # Abre desenho TH2 independente
mapiah /caminho/para/therion.cfg          # Abre o projeto, sem executar o Therion
mapiah a.th2 b.th2 caverna.thconfig       # Abre os dois desenhos e o projeto
```

O Mapiah detecta arquivos TH2 pela extensão `.th2` e abre cada um em uma aba de desenho. Um arquivo `.th` abre como um projeto sem arquivo de configuração, e qualquer outro arquivo como uma configuração de projeto, que se torna a raiz da árvore do projeto. Só um projeto pode estar aberto: quando vários são indicados, o primeiro é aberto.

### Argumentos nomeados

#### --th2: Abrir arquivos TH2 independentes

Esta opção pode aparecer várias vezes; cada arquivo abre em uma aba de desenho separada.

```bash
mapiah --th2 arquivo1.th2 --th2 arquivo2.th2
mapiah --th2 /caminho/para/topografia.th2
```

#### --thconfig: Carregar e executar um projeto

Use no máximo um `--thconfig` por comando. A árvore do projeto é carregada para a configuração selecionada, cujo nome não precisa terminar em `.thconfig`.

```bash
mapiah --thconfig projeto.cfg
mapiah --thconfig /caminho/para/therion.cfg
```

#### --therion_run_parameters: Definir opções de linha de comando do Therion

Define opções extras passadas ao Therion na compilação (por exemplo, `-d` para modo de depuração). O valor é persistido como a configuração `Main_TherionRunParameters`.

```bash
mapiah --therion_run_parameters "-d -q"
mapiah --thconfig projeto.cfg --therion_run_parameters "-d"
```

#### --ide_bridge: Conectar a uma IDE

Uma IDE (um editor para o Therion) que inicia o Mapiah pode se conectar a ele enquanto os dois estão abertos: `--ide_bridge=127.0.0.1:<porta>` (ou `--ide_bridge 127.0.0.1:<porta>`) faz o Mapiah se conectar à IDE que espera nessa porta do mesmo computador, usando a chave de uso único que a IDE coloca na variável de ambiente `MAPIAH_IDE_BRIDGE_TOKEN`. Só `127.0.0.1`, `::1` e `localhost` são aceitos. Um Mapiah iniciado assim sempre roda por conta própria, como com `--new_instance`, mesmo quando outro Mapiah já está aberto. Você não digita essa opção: a IDE a acrescenta.

Enquanto conectado, a barra de status de um desenho `.th2` mostra _Conectado a_ e o nome da IDE, e:

* selecionar elementos no desenho informa à IDE em que linhas do arquivo eles estão, para que ela possa mostrá-las;
* a IDE pode abrir um arquivo `.th2` no Mapiah e trazer a janela do Mapiah para a frente;
* a IDE pode selecionar os elementos das linhas que indica e mostrá-los no desenho;
* a IDE pode destacar elementos com halos coloridos, com uma dica quando o mouse está sobre eles: por exemplo as alterações desde o último commit, bases que ela não encontrou, ou seus marcadores de erro e de aviso;
* quando a IDE altera um arquivo no disco, o Mapiah o recarrega, mantendo o zoom e a posição. Se o arquivo tiver alterações não salvas, o Mapiah pergunta antes: _Manter minhas alterações_ ou _Carregar do disco_.

Se o Mapiah não conseguir se conectar, ou se a conexão for encerrada, ele continua funcionando normalmente e a barra de status mostra _Conexão com a IDE: desligada_. Sem `--ide_bridge`, nada muda.

```bash
MAPIAH_IDE_BRIDGE_TOKEN=<chave> mapiah --ide_bridge=127.0.0.1:41234 caverna.th2
```

Se faltar o valor de uma opção obrigatória, ou se mais de um `--thconfig` for fornecido, o Mapiah sairá com um erro.

#### --new_instance: Iniciar um Mapiah próprio

Inicia um novo Mapiah mesmo quando um já está em execução, em vez de enviar os arquivos para ele (veja **Abrir arquivos pelo gerenciador de arquivos** abaixo).

```bash
mapiah --new_instance /caminho/para/outro.thconfig
```

## Abrir arquivos pelo gerenciador de arquivos

O Mapiah abre os arquivos `.th`, `.th2` e `.thconfig` em que você clica duas vezes no gerenciador de arquivos (Linux), no Explorer (Windows) ou no Finder (macOS), e é oferecido como o aplicativo padrão para eles. No Linux, o AppImage precisa de um integrador de AppImage, como o Gear Lever ou o AppImageLauncher, para isso. No Windows, se outro aplicativo já abre esses arquivos, o Windows pergunta uma vez qual usar.

Quando o Mapiah já está em execução, os arquivos vão para ele em vez de iniciar outro Mapiah, e a janela dele vem para a frente:

* um arquivo `.th2` abre em uma aba de desenho, ou a aba dele vem para a frente;
* um arquivo `.th` ou de configuração do projeto aberto abre em uma aba de texto, como quando você clica nele na árvore do projeto; o próprio arquivo de configuração do projeto aberto não muda nada;
* sem projeto aberto, um arquivo `.th` ou de configuração abre como o projeto;
* um arquivo `.th` ou de configuração de outro projeto pergunta o que fazer, no diálogo _Abrir outro projeto?_:
  * _Substituir o projeto aberto_ fecha o projeto aberto, perguntando antes sobre os arquivos dele não salvos, e abre o novo;
  * _Abrir em uma nova janela do Mapiah_ inicia um segundo Mapiah com o novo projeto (não no macOS);
  * _Cancelar_ (ou Esc) não abre nada.

Um arquivo que não existe mais não é aberto; uma mensagem diz o nome dele. Iniciar o Mapiah sem um arquivo, pelo menu de aplicativos ou pelo menu Iniciar, continua iniciando um segundo Mapiah quando um já está em execução. Os arquivos abertos depois vão para o primeiro Mapiah. Versões de desenvolvimento (`flutter run`) sempre iniciam por conta própria.
