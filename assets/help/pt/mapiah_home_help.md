<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Esta é a página principal do Mapiah. A árvore do projeto fica à esquerda, e os arquivos abertos ficam em abas ao lado dela.

É novo no Mapiah? Comece por [Abrir um projeto ou um arquivo](#abrir-um-projeto-ou-um-arquivo) ou [Novo projeto](#novo-projeto).

<!-- keys-note -->

_Observação: no macOS, use Command (⌘) onde aparece "Ctrl" abaixo. Alguns atalhos têm outras teclas nele: a ajuda dentro do Mapiah as mostra._

<!-- /keys-note -->

No macOS, Control+clique faz o que faz um clique com o botão direito, em todo o Mapiah. Para selecionar várias linhas, use Command+clique.

A documentação completa para impressão, incluindo instruções de instalação, páginas de ajuda e atalhos de teclado, está em `Mapiah-Guia_do_usuario-pt.pdf` na raiz do [repositório do Mapiah](https://github.com/rsevero/mapiah). Uma cópia acompanha cada versão lançada.

## Índice
- [Índice](#índice)
- [Abrir arquivos](#abrir-arquivos)
  - [Abrir um projeto ou um arquivo](#abrir-um-projeto-ou-um-arquivo)
  - [Projetos e arquivos recentes](#projetos-e-arquivos-recentes)
- [Novo projeto](#novo-projeto)
- [Árvore do projeto](#árvore-do-projeto)
  - [Abrir arquivos pela árvore](#abrir-arquivos-pela-árvore)
  - [Mostrar a árvore por pasta](#mostrar-a-árvore-por-pasta)
  - [Encontrar uma linha da árvore](#encontrar-uma-linha-da-árvore)
  - [Erros e avisos](#erros-e-avisos)
  - [Onde os arquivos são procurados](#onde-os-arquivos-são-procurados)
- [Arquivos do projeto](#arquivos-do-projeto)
  - [Adicionar um novo arquivo](#adicionar-um-novo-arquivo)
  - [Criar um arquivo ausente](#criar-um-arquivo-ausente)
  - [Arquivos não incluídos no projeto](#arquivos-não-incluídos-no-projeto)
  - [Incluir vários arquivos de uma vez](#incluir-vários-arquivos-de-uma-vez)
  - [Remover um arquivo do projeto](#remover-um-arquivo-do-projeto)
- [Comandos do projeto](#comandos-do-projeto)
  - [Equiparar bases](#equiparar-bases)
  - [Fixar uma base](#fixar-uma-base)
  - [Sistemas de coordenadas](#sistemas-de-coordenadas)
  - [Juntar](#juntar)
  - [Listar e editar joins](#listar-e-editar-joins)
  - [Renomear uma base](#renomear-uma-base)
  - [Renomear um croqui](#renomear-um-croqui)
  - [Renomear uma topografia](#renomear-uma-topografia)
  - [Renomear um arquivo](#renomear-um-arquivo)
  - [Desfazer um comando do projeto](#desfazer-um-comando-do-projeto)
- [Executar Therion](#executar-therion)
- [Salvar, atualizar e fechar](#salvar-atualizar-e-fechar)
  - [Salvar todos](#salvar-todos)
  - [Atualizar projeto](#atualizar-projeto)
  - [Alterações não salvas](#alterações-não-salvas)
- [Barra superior](#barra-superior)
  - [Localizar em uma página de ajuda](#localizar-em-uma-página-de-ajuda)
- [Tamanho e posição da janela](#tamanho-e-posição-da-janela)
- [Recuperação após travamento](#recuperação-após-travamento)
  - [Como o trabalho volta](#como-o-trabalho-volta)
  - [Vários projetos](#vários-projetos)
  - [Onde ficam os backups](#onde-ficam-os-backups)
- [Abrir arquivos pelo gerenciador de arquivos](#abrir-arquivos-pelo-gerenciador-de-arquivos)
- [Argumentos de linha de comando](#argumentos-de-linha-de-comando)
  - [Argumentos posicionais](#argumentos-posicionais)
  - [Argumentos nomeados](#argumentos-nomeados)

## Abrir arquivos

### Abrir um projeto ou um arquivo

Para abrir um projeto Therion, pressione Ctrl+O e escolha o arquivo de configuração dele. Sem projeto aberto, você também pode clicar em _Abrir projeto/arquivo_ na árvore do projeto. O Mapiah carrega esse arquivo e todos os arquivos que ele lê, e os mostra na árvore do projeto.

O que abre depende do arquivo:

* **Um arquivo `.th2`** abre numa aba para desenho. O projeto aberto continua aberto. Um arquivo que não faz parte dele aparece em _Arquivos abertos fora do projeto_.
* **Um arquivo `.th`** abre como um projeto sem arquivo de configuração. A árvore do projeto mostra as topografias e poligonais dele e os arquivos que ele lê com `input`.
* **Qualquer outro arquivo** abre como o arquivo de configuração de um projeto, seja qual for o nome ou a extensão.

O arquivo a partir do qual um projeto é aberto é o seu **arquivo raiz**. Ele é a primeira linha da árvore do projeto.

Só um projeto pode estar aberto. Abrir outro substitui o atual.

O Therion precisa de um arquivo de configuração, por isso _Executar Therion_ fica desabilitado num projeto aberto a partir de um arquivo `.th`. Também fica desabilitado enquanto a aba ativa for um arquivo `.th2` fora do projeto.

### Projetos e arquivos recentes

O Mapiah lembra os projetos e arquivos que você abre, do mais recente ao mais antigo. No macOS, eles também estão em _Arquivo → Abrir recente_, na barra de menus.

* **Sem projeto aberto**, eles aparecem na árvore do projeto, abaixo dos botões dela.
* **Com um projeto aberto**, clique em _Abrir projeto/arquivo recente_ (ícone de relógio), no topo da árvore do projeto.

O ícone diz o que cada um é: um relógio para um projeto, uma folha de texto para um arquivo `.th` e uma caneta para um arquivo `.th2`.

O projeto aberto fica marcado e não pode ser escolhido. Um arquivo `.th2` aberto pode, e a aba dele é então mostrada.

Abrir um projeto ou arquivo `.th` recente pergunta antes sobre as alterações não salvas do projeto aberto. Abrir um arquivo `.th2` não pergunta, já que o projeto aberto continua aberto.

Um arquivo que não é encontrado, por exemplo num disco que não está conectado, continua na lista. Ele fica desabilitado, com "Não encontrado" abaixo do nome.

Algumas coisas não são lembradas:

* um arquivo `.th2` aberto pela árvore do projeto, já que o projeto dele é lembrado;
* um projeto que não pôde ser carregado;
* um arquivo que não existe.

A configuração _Projetos/arquivos recentes_ diz quantos são guardados (5 por padrão). Para esvaziar a lista, escolha _Limpar lista_ no fim do menu do botão.

No Linux e no macOS, o Mapiah também os adiciona aos arquivos recentes do sistema. _Limpar lista_ não esvazia essa lista.

## Novo projeto

Cria um pequeno projeto Therion e o abre. O botão fica na árvore do projeto quando nenhum projeto está aberto.

Ctrl+N também funciona com um projeto aberto. O novo projeto então toma o lugar dele, e o Mapiah pergunta antes sobre as alterações não salvas.

1. Clique em _Novo projeto_, ou pressione Ctrl+N.
2. Clique em _Procurar…_ para escolher uma pasta que já existe, ou em _Criar pasta_ para criar uma nova.
3. Confira o nome do projeto e os arquivos listados.
4. Clique em _Criar_.

_Criar pasta_ cria a nova pasta dentro da escolhida. Se nenhuma foi escolhida ainda, usa a última pasta que você usou.

O nome da pasta é o nome do projeto. É também o ID da topografia, por isso precisa seguir as regras do Therion:

* só letras sem acento, dígitos, `_` e `-`;
* não pode começar com `-`;
* no máximo 64 caracteres.

Dois arquivos são criados, ambos começando com `encoding UTF-8`:

* `<nome>.thconfig`, com `source <nome>.th` e `export map -output <nome>.pdf`;
* `<nome>.th`, com a topografia vazia `<nome>`.

A pasta pode já ter outros arquivos, que são mantidos. O Mapiah nunca sobrescreve um arquivo. Se a pasta tiver algo com o nome de um dos dois arquivos, o diálogo avisa e você precisa escolher outra pasta.

Para começar a desenhar, adicione um arquivo `.th2`: clique com o botão direito na topografia na árvore do projeto e escolha _Incluir novo arquivo dentro_ › _Arquivo .th2…_ (veja [Adicionar um novo arquivo](#adicionar-um-novo-arquivo)). O Therion pode ser executado no projeto quando ele tiver um desenho com conteúdo.

## Árvore do projeto

A árvore do projeto mostra os arquivos do projeto (de configuração, `.th` e `.th2`). Dentro deles, mostra as suas topografias, poligonais, mapas e croquis.

Clique na seta de uma linha da árvore para expandi-la ou recolhê-la. Você pode mudar a largura da árvore, e o Mapiah a lembra. A árvore sempre aparece quando o Mapiah inicia, mesmo que você a tenha recolhido.

Pontos no fim da linha de um arquivo mostram o seu estado:

* Um ponto amarelo-escuro significa que o arquivo tem alterações não salvas.
* Um ponto vermelho significa que o arquivo tem problemas (veja [Erros e avisos](#erros-e-avisos)).

Deixe o ponteiro sobre um ponto para ver o que ele significa.

Muitos arquivos de um projeto podem ter o mesmo nome. Para saber qual deles é o de uma linha da árvore, deixe o ponteiro sobre o nome: o Mapiah mostra o caminho completo. Para copiar o caminho, clique na linha com o botão direito e escolha _Copiar caminho_.

Para encontrar um arquivo no disco, clique na linha dele com o botão direito e escolha _Abrir a pasta do arquivo_. O seu gerenciador de arquivos abre a pasta, em geral com o arquivo selecionado.

### Abrir arquivos pela árvore

* Clique em um arquivo `.th2` para abrir o desenho dele.
* Clique em um arquivo de configuração ou `.th` para abrir o texto dele.
* Clique em uma topografia, poligonal, mapa ou croqui para ir até ele no seu arquivo.

A linha de um arquivo `.th2` na árvore lista os seus croquis e elementos, na ordem de desenho. Expandi-la carrega a lista sem abrir uma aba. Só os arquivos que você expande ou abre são carregados.

Abrir um arquivo `.th2` também expande a linha dele. Os croquis que você expandiu antes continuam expandidos.

Para mais detalhes, veja _Ordem de desenho e árvore de elementos_ e _Arquivos com problemas_ na ajuda da página de edição de arquivos `.th2`.

### Mostrar a árvore por pasta

A árvore do projeto pode mostrar os arquivos de duas maneiras:

* **Pela estrutura do projeto**: cada arquivo fica abaixo do que o lê. É a maneira usual.
* **Por pasta**: cada arquivo fica na sua pasta no disco, uma só vez.

Para mudar de uma para a outra, clique no botão com uma pasta ou uma árvore, no topo da árvore do projeto, ou pressione Ctrl+Shift+B. O atalho também expande a árvore do projeto quando ela está recolhida.

Por pasta, a linha de um arquivo continua a mostrar as suas topografias, poligonais, mapas e croquis. Os arquivos que ele lê ficam nas pastas deles.

Uma pasta que só contém outra pasta divide a linha com ela, como em `data/2024`. Clique em uma pasta com o botão direito para copiar o caminho dela ou abri-la no seu gerenciador de arquivos.

O Mapiah lembra a maneira que você escolhe para cada projeto. Para escolher a dos outros projetos, use _Mostrar a árvore do projeto_ nas configurações.

### Encontrar uma linha da árvore

Digite em _Filtrar árvore_ para mostrar só as linhas cujo nome contém o texto. O campo aparece enquanto um projeto ou um arquivo `.th2` está aberto.

Com a árvore por pasta, digitar o nome de uma pasta mostra todos os arquivos dela, exceto o da pasta do topo.

O filtro não procura dentro dos arquivos. Para isso, use _Pesquisar nos arquivos_ (Ctrl+Shift+F).

### Erros e avisos

Um ponto vermelho num arquivo significa que ele tem problemas, encontrados pelo Mapiah ao ler o arquivo ou pelo Therion ao ser executado.

* Deixe o ponteiro sobre o ponto para ver os primeiros problemas, com as suas linhas.
* Clique no ponto para abrir o arquivo no primeiro problema. Se o Therion relatou algum, ele abre no primeiro do Therion.

Para ver todos, clique na linha vermelha acima da árvore. Cada um começa com o caminho do seu arquivo, a partir da pasta do projeto.

Os problemas encontrados pelo Therion ficam até a próxima execução, mesmo que você edite o arquivo.

Arquivos ausentes e referências circulares são erros do projeto. O erro de um arquivo ausente fica no arquivo cuja linha `source` ou `input` o menciona. Clique no arquivo ausente para ver, na área de desenho, qual linha o menciona.

O Mapiah também avisa sobre linhas que o Therion recusaria ou leria errado:

* uma linha `source`, `input` ou `import` que não tem exatamente um nome de arquivo, como `input a b` ou `input` sozinho. O Therion para ali, e o arquivo não aparece na árvore;
* uma linha `survey`, `map` ou `scrap` sem o seu ID;
* uma linha `survey`, `map` ou `scrap` com uma palavra depois do ID que não é uma opção;
* uma linha `surface` ou `centreline` com uma palavra que não é uma opção;
* uma linha `equate` ou `join` com menos de duas bases ou itens;
* uma linha `endsurvey` com mais do que um ID. O Mapiah não a lê como o fim da topografia;
* um comando que não está em minúsculas, como `INPUT cave.th`.

### Onde os arquivos são procurados

Isto só importa quando um arquivo existe, mas a árvore o mostra como ausente. O Mapiah segue as regras do Therion.

Uma linha `source` indica o seu arquivo a partir da pasta do arquivo de configuração com que o Therion é executado.

Quando um arquivo não está onde a sua linha indica, ele é procurado nestes lugares, nesta ordem:

1. A pasta `.therion` da sua pasta pessoal (`~/.therion` no Linux e no macOS).
2. As pastas do sistema do Therion.
3. A pasta de cada arquivo de configuração que tem uma linha `source` e é incluído por um `input` com pasta no caminho.

Isso vale para todas as linhas `source`, e para as linhas `input` dos arquivos `.th`. O `source-path` do `therion.ini` não é seguido.

Um caminho absoluto numa linha `input` só vale como está escrito se nenhum arquivo no trajeto desde o arquivo de configuração foi indicado com uma pasta, como em `source cave.th`. Senão, ele é procurado dentro da pasta do arquivo que o inclui.

## Arquivos do projeto

O Therion só lê um arquivo quando uma linha `source` ou `input` o menciona. O Mapiah escreve essas linhas para você.

Cada uma é uma **alteração não salva do arquivo que inclui**, aquele que tem a linha. Salve esse arquivo para que o Therion veja a alteração.

### Adicionar um novo arquivo

Cria um arquivo `.th` ou `.th2` e adiciona a linha que faz o Therion lê-lo.

1. Na árvore do projeto, clique com o botão direito na linha em que o novo arquivo deve entrar.
2. Escolha _Incluir novo arquivo antes_, _Incluir novo arquivo dentro_ ou _Incluir novo arquivo depois_.
3. Escolha _Arquivo .th…_ ou _Arquivo .th2…_.
4. Digite o nome do arquivo, sem extensão.
5. Para usar outra pasta, clique em _Procurar…_.
6. Confira o arquivo e a linha que será adicionada.
7. Clique em _Criar_.
8. Salve o arquivo que inclui.

O novo arquivo é gravado na hora e aberto. Um arquivo que já existe nunca é sobrescrito.

**Antes, dentro ou depois**

* _Dentro_ faz o novo arquivo pertencer ao elemento da linha da árvore. É oferecido em arquivos de configuração, arquivos `.th` e topografias.
* _Antes_ e _depois_ põem o novo arquivo ao lado do elemento, no mesmo nível. São oferecidos em toda linha da árvore que representa uma linha de um arquivo de configuração ou `.th`.

Algumas opções podem faltar no menu:

* Um arquivo `.th2` não pode ser lido por um arquivo de configuração, por isso _Arquivo .th2…_ não é oferecido onde a linha ficaria num deles.
* Um bloco sem a sua linha de fechamento, como uma topografia sem `endsurvey`, só oferece _antes_.

**O nome e o conteúdo**

O nome também é um ID, por isso segue as mesmas regras de [Novo projeto](#novo-projeto). A pasta inicial é a do arquivo que inclui.

* Um novo arquivo `.th` tem a topografia `<nome>`.
* Um novo arquivo `.th2` tem um croqui vazio, `<nome>-s1`. Se a topografia já tem um croqui com esse ID, é usado o próximo livre, como `<nome>-s2`.

Os dois começam com `encoding UTF-8`.

**Onde a linha fica**

A linha é `source <caminho>` num arquivo de configuração e `input <caminho>` num arquivo `.th`. O caminho é relativo à pasta de onde o Therion o lê.

Com _dentro_, a linha fica logo depois da última linha `source` ou `input` do elemento. Se não houver nenhuma, fica no topo:

* numa topografia, logo depois da linha `survey`;
* num arquivo, depois da sua linha `encoding`, que o Therion exige que seja a primeira;
* num arquivo `.th` que é uma única topografia, dentro dessa topografia.

### Criar um arquivo ausente

Um arquivo ausente é um que uma linha `source` ou `input` menciona, mas que não existe. Para criá-lo, clique com o botão direito na linha dele na árvore e escolha _Criar arquivo_.

O arquivo recebe o mesmo conteúdo inicial de um novo arquivo. As pastas que faltam no caminho também são criadas. Nenhum outro arquivo é alterado.

### Arquivos não incluídos no projeto

Os arquivos `.th` e `.th2` que estão na pasta do projeto, mas que o projeto não lê, aparecem no fim da árvore, em _Não incluídos no projeto_. O Therion os ignora.

Clique ali em um arquivo `.th2` para abrir o desenho dele. Um arquivo `.th` só abre depois que você o inclui.

**Para incluir um arquivo no lugar padrão dele**, deixe o ponteiro sobre a linha dele e clique no botão _+_. _Incluir em <arquivo>_, no menu do botão direito, faz o mesmo e mostra antes o nome do arquivo que inclui. O lugar padrão é:

* o arquivo `.th` do projeto na mesma pasta, para um arquivo `.th2`;
* senão, o arquivo `.th` na pasta mais próxima acima;
* sem nenhum, o arquivo de configuração. Isso vale só para arquivos `.th`: um arquivo `.th2` fica então sem lugar padrão.

**Para escolher o lugar**, clique com o botão direito no arquivo e escolha _Incluir em…_. Ele lista todos os outros arquivos e topografias em que o arquivo pode entrar.

**Para partir do lugar**, clique com o botão direito numa linha do projeto e escolha _Incluir arquivo existente antes_, _Incluir arquivo existente dentro_ ou _Incluir arquivo existente depois_. Depois escolha o arquivo. Para mais de um, use _Escolher vários…_ (ou _Mais…_, quando a lista é cortada), marque os arquivos e clique em _Incluir_. Você pode filtrar essa lista e marcar de uma vez todos os arquivos mostrados.

Só a linha é adicionada: o arquivo em si não muda.

Se um arquivo `.th2` tem um ID de croqui já usado onde ele entraria, o Mapiah pergunta antes. O Therion reporta um erro até que um dos croquis seja renomeado.

**O que a lista mostra**

Os arquivos aparecem pelo caminho a partir da pasta do projeto, esmaecidos e em itálico. Clique no título para recolher ou expandir a lista.

Estes lugares não são examinados:

* pastas cujo nome começa com `.`, como `.git`;
* links para pastas;
* pastas fora da pasta do projeto.

Arquivos criados por outros programas aparecem depois da próxima alteração do projeto. Para vê-los na hora, clique com o botão direito no título e escolha _Atualizar_.

Numa pasta muito grande, o Mapiah para depois de 10.000 entradas e mostra _Nem todas as pastas foram examinadas_.

### Incluir vários arquivos de uma vez

1. Em _Não incluídos no projeto_, use Ctrl+clique em cada arquivo para selecioná-lo.
2. Clique no botão _+_ de uma linha selecionada, ou clique nela com o botão direito e escolha onde incluir os arquivos.

Ctrl+clique num arquivo selecionado o tira da seleção. Shift+clique seleciona todas as linhas desde a última clicada. Nenhum dos dois abre um arquivo.

O menu do botão direito então oferece:

* _Incluir 2 arquivos em <arquivo>_, quando todos os arquivos têm o mesmo lugar padrão;
* _Incluir 2 arquivos, cada um em seu lugar padrão_, quando não têm. Ele diz quais arquivos não têm um;
* _Incluir em…_, com os lugares em que todos os arquivos selecionados podem entrar.

_Copiar 2 caminhos_ copia os caminhos dos arquivos selecionados, um por linha.

Os arquivos que vão para um mesmo lugar são incluídos numa única alteração, então um só desfazer reverte todos. O menu de uma linha fora da seleção age só sobre essa linha.

### Remover um arquivo do projeto

1. Clique com o botão direito no arquivo na árvore do projeto.
2. Escolha _Remover do projeto_.
3. Salve o arquivo que inclui.

Isso também funciona com um arquivo ausente.

O arquivo continua no disco e passa para _Não incluídos no projeto_. O Mapiah só comenta a linha que o lê, pondo `#` no início dela.

Para desfazer, pressione Ctrl+Z na aba do arquivo que inclui. Você também pode usar _Alternar comentário_ (Ctrl+/) na linha.

Remover um arquivo `.th` também tira os arquivos que só ele lê. O Mapiah pergunta antes e diz quantos são. Se algum deles tiver alterações não salvas, _Salvar e remover_ as salva antes.

Se outra linha ainda lê o arquivo, o Mapiah diz onde ela está.

## Comandos do projeto

Estes comandos escrevem comandos do Therion nos seus arquivos, ou os alteram. Eles ficam nos menus do botão direito da árvore do projeto. Cada diálogo mostra o que será escrito antes de qualquer alteração.

As alterações ficam sem salvar até você salvar os arquivos. Só depois disso o Therion as vê.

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

### Fixar uma base

Dá a uma base as suas coordenadas, com uma linha `fix`. O Mapiah também escreve o sistema de coordenadas (`cs`) na linha anterior.

1. Clique com o botão direito em uma topografia, uma poligonal, um arquivo `.th` ou no arquivo raiz.
2. Escolha _Fixar base…_.
3. Digite ou escolha a base.
4. Preencha _X (leste)_, _Y (norte)_ e _Z (altitude)_.
5. Confira o _Sistema de coordenadas_.
6. Clique em _Fixar_.
7. Salve o arquivo alterado.

A base precisa existir no projeto. As sugestões funcionam como em [Equiparar bases](#equiparar-bases). Depois que você escolhe uma, o cursor vai para _X (leste)_.

As coordenadas são na unidade de comprimento da poligonal: metros, a não ser que o comando `units` dela diga outra coisa.

**O sistema de coordenadas** não pode ficar vazio. O campo começa com o primeiro destes que existir:

1. o `cs` já em vigor onde a linha vai ficar;
2. o que todas as linhas `fix` do projeto compartilham;
3. `local`.

**Se a base já é fixa**, o diálogo diz onde, e preenche os campos com os valores dela. _Atualizar_ então altera essa linha `fix` e o `cs` antes dela. Os desvios padrão e o comentário da linha são mantidos. Um `fix` depois dela mantém o próprio sistema de coordenadas. Se a base tem várias linhas `fix`, a primeira é alterada.

**Senão**, as linhas ficam logo depois do último `fix` da poligonal que tem a base. Sem nenhum, ficam antes da primeira linha de dados dela. O `cs` é sempre escrito, mesmo que repita o que está em vigor.

O diálogo avisa quando outras linhas `fix` não têm `cs`, ou quando sistemas locais e geográficos se misturam.

### Sistemas de coordenadas

Mostra e define os sistemas de coordenadas (`cs`) do projeto inteiro num só lugar.

1. Clique com o botão direito no arquivo raiz do projeto.
2. Escolha _Sistemas de coordenadas…_.
3. Defina o _Sistema de coordenadas de saída_ e o de cada poligonal.
4. Clique em _Aplicar_.
5. Salve os arquivos alterados.

* _Sistema de coordenadas de saída_ é aquele em que o Therion gera os seus mapas. Se estiver vazio, o Therion usa o primeiro de entrada que encontrar. Ele só aparece quando o arquivo raiz é um arquivo de configuração.
* **Cada poligonal com linhas `fix`** tem uma linha. Ela mostra as bases fixas, onde está o primeiro `fix` e o sistema de coordenadas que elas usam. Vazio significa _local_: sem sistema de coordenadas.
* _Definir todos como_ preenche todas as poligonais de uma vez.

Os campos sugerem os sistemas que o Therion conhece, como `UTM33S`, `EPSG:32733`, `lat-long` ou `OSGB:SK`. Outros são recusados. A saída também recusa aqueles em que o Therion não consegue gerar saída: `lat-long`, `long-lat`, `ETRS`, `JTSK` e `JTSK03`.

Os `cs` de layouts, superfícies e importações são listados, mas não podem ser alterados aqui.

O diálogo avisa quando:

* alguns dados de localização têm `cs` e outros não, o que o Therion recusa;
* o arquivo de configuração tem várias linhas `cs` no nível principal.

**O que muda nos arquivos**

* Uma linha `cs` já em vigor é alterada onde está.
* Uma poligonal sem nenhuma ganha um `cs` antes do seu primeiro `fix`.
* Para _local_, a linha `cs` é removida.
* Se você esvaziar o campo de saída, a linha `cs` dele é comentada.

### Juntar

Diz ao Therion que dois croquis, ou duas ou mais linhas ou pontos, se conectam no mapa. Geralmente eles são de croquis diferentes. O Mapiah escreve a linha `join` para você.

1. Clique com o botão direito em uma topografia, um arquivo `.th`, no arquivo raiz, ou em um croqui, ponto ou linha.
2. Escolha _Juntar…_.
3. Digite ou escolha um item em cada campo.
4. Confira a linha e o local em que ela vai ficar.
5. Clique em _Juntar_.
6. Salve os arquivos alterados.

Na área de desenho, selecione os pontos ou linhas e clique no botão _Juntar…_. A partir de croquis, pontos ou linhas, o diálogo já começa com eles preenchidos.

Isto não é _Juntar linhas em extremidades coincidentes_ (Ctrl+J<!-- macos: ⇧⌘J -->), que transforma várias linhas de um croqui em uma só.

**Escolhendo os itens**

O Mapiah primeiro lê os arquivos `.th2` do projeto, e diz quais não conseguiu ler. As sugestões então funcionam como em [Equiparar bases](#equiparar-bases). Um campo vazio lista o que pode ser juntado aos outros itens, primeiro os de outros croquis.

* Clique em _Adicionar item_ para cada linha ou ponto a mais.
* Um croqui só pode ser juntado a um outro croqui.
* Todos os itens precisam ter a mesma projeção.
* Um item que não é encontrado é escrito como você o digitou, com um aviso.

Um item sem ID recebe um quando você junta. Para retirar os IDs e a linha `join` juntos, veja [Desfazer um comando do projeto](#desfazer-um-comando-do-projeto).

**Opções**

* _Ponto de linha_ diz qual ponto de uma linha é juntado: a ponta mais próxima (o Therion a encontra), o primeiro ponto, o último ponto ou uma marca. Primeiro e último seguem a ordem do arquivo.
* _Juntar as linhas suavemente_ faz as linhas se encontrarem sem formar um canto.
* _Número de conexões_ diz em quantos lugares dois croquis se conectam. É só para croquis. Deixe vazio para um.

**Avisos**

O diálogo diz por que um `join` não pode ser escrito. Ele também avisa quando:

* o Therion 6.3.4 ou anterior usaria o ponto de linha errado, o que acontece em linhas invertidas e croquis espelhados;
* o Therion já junta as linhas sozinho.

A linha fica onde ficaria uma linha `equate`, e _Local_ funciona do mesmo jeito (veja [Equiparar bases](#equiparar-bases)).

### Listar e editar joins

Lista as linhas `join` do projeto, com a topografia, o arquivo e a linha de cada uma.

Para abrir a lista, clique com o botão direito no arquivo raiz e escolha _Joins…_. A partir de uma topografia, ela lista só as linhas `join` escritas nessa topografia.

* **Clique em uma linha** para abrir o arquivo naquele ponto.
* _Editar_ altera os itens e as opções, no mesmo diálogo de [Juntar](#juntar). Clique em _Aplicar_ para terminar. O comentário e as outras opções da linha são mantidos, assim como um item que o Mapiah não encontra.
* _Remover_ tira a linha do arquivo.

Uma topografia não pode nomear um item que está fora dela. Se você adicionar um, a linha vai para onde _Juntar…_ a escreveria, o que pode ser em outro arquivo. O diálogo avisa antes.

Para reverter uma alteração, use _Desfazer_ na aba do arquivo. Se a linha foi para outro arquivo, veja [Desfazer um comando do projeto](#desfazer-um-comando-do-projeto).

As linhas `join` dos arquivos `.th2` ficam no fim da lista. Elas não podem ser editadas nem removidas ali: clique em uma para alterá-la no texto do arquivo dela. A árvore do projeto também as mostra, dentro do arquivo ou croqui delas.

### Renomear uma base

Renomeia uma base no projeto inteiro, inclusive nos desenhos.

1. Clique com o botão direito em uma topografia, uma poligonal, um arquivo `.th` ou `.th2`, no arquivo raiz ou em um ponto de base.
2. Escolha _Renomear base…_.
3. Digite ou escolha a base.
4. Digite o novo nome, sem a topografia.
5. Confira a lista de alterações.
6. Clique em _Renomear_, ou pressione Enter no novo nome.
7. Salve os arquivos alterados.

Na área de desenho, o comando fica na janela de opções de um ponto de base selecionado (clique nele com o botão direito, ou pressione O). A partir de um ponto, o diálogo começa com a base dele.

Num projeto grande, encontrar as alterações demora um pouco. Uma barra em movimento mostra que o Mapiah ainda está procurando.

A base continua na sua topografia, e cada referência mantém a sua forma: `2@cave` vira `20@cave`.

**O que muda**

* as linhas de dados, e as linhas `fix`, `equate`, `station`, `extend` e `mark`;
* o `-entrance` de topografias;
* os comandos `revise` de poligonais;
* os croquis escritos em arquivos `.th`, como nos desenhos;
* nos desenhos, o `-name` e o `-from` de pontos e o `-stations` de croquis.

**Nomes recusados**

O diálogo diz o motivo quando o Therion não aceita um nome. Um nome também é recusado sem o prefixo ou sufixo que uma poligonal ou croqui acrescenta com `station-names`.

Se outra base já tem o novo nome, renomear faz das duas **uma só base**. Para isso, marque antes _Renomear mesmo assim_.

**Desfazer e arquivos abertos**

* Os arquivos `.th` recebem alterações não salvas, mesmo que não estejam abertos numa aba.
* Cada arquivo `.th2` recebe uma alteração. Os desenhos que não estão abertos são carregados, e as alterações deles também ficam sem salvar.
* Um arquivo `.th2` no modo texto também é renomeado, e continua no modo texto. Se o texto dele tiver problemas, nada é renomeado até que você os corrija.

Para desfazer a renomeação em todos os arquivos de uma vez, veja [Desfazer um comando do projeto](#desfazer-um-comando-do-projeto).

### Renomear um croqui

Renomeia um croqui no projeto inteiro, inclusive nos desenhos.

1. Clique com o botão direito em um croqui, um arquivo `.th` ou `.th2`, ou no arquivo raiz.
2. Escolha _Renomear croqui…_.
3. Digite ou escolha o croqui.
4. Digite o novo ID.
5. Confira a lista de alterações.
6. Clique em _Renomear_, ou pressione Enter no novo ID.
7. Salve os arquivos alterados.

A partir de um croqui, o diálogo começa com ele. A janela de opções de um croqui também tem um botão _Renomear croqui…_.

Você pode digitar o nome completo do croqui, como `xs@main.cave`, ou só o ID dele, quando nenhum outro croqui o tem. Um campo vazio lista todos os croquis. A partir de um arquivo, os croquis dele vêm primeiro.

Só muda o ID do próprio croqui. Ele continua onde está, e cada referência mantém a sua forma: `xs@main` vira `entrance@main`.

Um ID é recusado, com o motivo, quando o Therion não o aceita ou quando outro objeto da mesma topografia já o tem. O objeto também pode ser um mapa, um ponto, uma linha, uma área, uma base ou outra topografia.

**O que muda**

* a linha `scrap`, e a linha `endscrap` dele, que recebe o novo ID mesmo que não tivesse nenhum, a menos que a configuração _Escrever o ID do croqui no endscrap_ esteja desligada;
* os itens de `map`;
* as linhas `join`;
* os objetos dos comandos `revise`;
* as linhas `select` e `unselect`, e as linhas das tabelas `lookup`, dos arquivos de configuração;
* nos desenhos, o `-scrap` de pontos `section`.

O Therion não aceita alguns IDs no `endscrap`, como `x.s`. Nesse caso, o diálogo avisa você, e o ID é removido dessa linha. Isso não muda mais nada, pois o ID ali é só informativo.

Os comandos dentro de um bloco `source` de um arquivo de configuração não são alterados. Confira-os você mesmo.

Desfazer e arquivos abertos funcionam como em [Renomear uma base](#renomear-uma-base). Os arquivos de configuração recebem alterações não salvas, como os arquivos `.th`.

### Renomear uma topografia

Renomeia uma topografia no projeto inteiro, inclusive nos desenhos.

1. Clique com o botão direito em uma topografia, um arquivo `.th` ou no arquivo raiz.
2. Escolha _Renomear topografia…_.
3. Digite ou escolha a topografia.
4. Digite o novo nome.
5. Confira a lista de alterações.
6. Clique em _Renomear_, ou pressione Enter no novo nome.
7. Salve os arquivos alterados.

A partir de uma topografia, o diálogo começa com ela. Você pode digitar o nome completo, como `main.cave`, ou só o próprio nome dela, quando nenhuma outra topografia o tem. Um campo vazio lista todas as topografias.

Só muda o nome da própria topografia. Ela continua onde está, e cada referência mantém a sua forma: `1@main.cave` vira `1@gallery.cave`. Os nomes dos arquivos também não mudam.

Um nome é recusado, com o motivo, quando o Therion não o aceita ou quando outra topografia no mesmo lugar já o tem.

**O que muda**

* a linha `survey`, e a linha `endsurvey` quando ela repete o nome;
* as bases citadas com `@`, como `1@main`, em poligonais, linhas `equate` e no `-entrance` de topografias;
* os sufixos de `station-names`, como `@main`;
* os itens de `map`, e as opções `-survey` e `-preview` deles;
* as linhas `join`;
* os objetos dos comandos `revise`;
* as linhas `select` e `unselect`, e as linhas das tabelas `lookup`, dos arquivos de configuração;
* nos desenhos, o `-scrap` de pontos `section`, o `-name` e o `-from` de pontos, e o `-stations` e o `-station-names` de croquis.

Uma referência dentro da própria topografia não a cita, por isso fica como está.

Desfazer e arquivos abertos funcionam como em [Renomear uma base](#renomear-uma-base). Os arquivos de configuração recebem alterações não salvas, como os arquivos `.th`.

### Renomear um arquivo

Renomeia um arquivo de configuração, `.th` ou `.th2` no disco e altera todas as linhas do projeto que o leem.

1. Clique com o botão direito no arquivo e escolha _Renomear arquivo…_.
2. Digite o novo nome.
3. Confira a lista de alterações.
4. Clique em _Renomear_, ou pressione Enter.
5. Salve os arquivos alterados.

Para renomear o arquivo da aba ativa, pressione Ctrl+Shift+N. Com o foco na linha de um arquivo na árvore do projeto, ele renomeia esse arquivo. No macOS, _Renomear arquivo…_ também está no menu _Projeto_ da barra de menus, para esse mesmo arquivo.

**Salve os arquivos alterados**

O arquivo recebe o novo nome no disco na hora. As linhas que o leem também mudam, mas ficam sem salvar, mesmo que os arquivos delas não estejam abertos numa aba.

Até você salvá-las, o projeto no disco ainda lê o nome antigo, e o Therion não encontra o arquivo. Se você as descartar, a árvore do projeto mostra o arquivo como ausente.

**O que não muda**

* O arquivo continua na pasta dele.
* Um arquivo `.th` ou `.th2` mantém a extensão, que aparece ao lado do nome. O nome de um arquivo de configuração é editado inteiro.
* O arquivo mantém a aba, o histórico de desfazer e as alterações não salvas.
* Os nomes das topografias e os IDs dos croquis não mudam.

**Nomes recusados**

O diálogo diz o motivo quando um nome não pode ser usado. Por exemplo:

* outro arquivo, ou um arquivo ausente do projeto, já tem o nome;
* o Therion leria outro arquivo com esse nome, em uma das pastas em que ele procura;
* o nome de um arquivo de configuração termina em `.th` ou `.th2`.

Um arquivo não pode ser renomeado enquanto o Therion está em execução. _Renomear arquivo…_ não está disponível para arquivos ausentes, nem para arquivos não incluídos no projeto.

Para devolver ao arquivo o nome antigo, veja [Desfazer um comando do projeto](#desfazer-um-comando-do-projeto).

### Desfazer um comando do projeto

Estes comandos podem alterar vários arquivos, e podem ser desfeitos em todos eles de uma vez:

* _Renomear base…_, _Renomear croqui…_ e _Renomear topografia…_;
* _Renomear arquivo…_, que também devolve ao arquivo o nome antigo no disco;
* _Juntar…_, quando também cria IDs, e _Editar join_, quando a linha vai para outro arquivo;
* _Sistemas de coordenadas…_;
* _Substituir todas_ em _Pesquisar nos arquivos_, que salva os arquivos que altera.

Para desfazer um deles:

1. Abra um dos arquivos que ele alterou.
2. Pressione Ctrl+Z, ou clique em _Desfazer_, até chegar ao comando. O Mapiah pergunta o que fazer e lista os arquivos.
3. Escolha _Desfazer nos … arquivos_.

* _Só neste arquivo_ deixa a alteração nos outros arquivos. A partir daí, cada arquivo é desfeito separadamente, sem pergunta.
* _Cancelar_ não altera nada.

Os arquivos que não estão abertos numa aba também são desfeitos. Nada é salvo: salve os arquivos depois. Salvar os arquivos depois do comando não impede de desfazê-lo.

Refazer (Ctrl+Shift+Z) faz a mesma pergunta.

**Pela árvore do projeto**

Você também pode desfazer o último desses comandos sem abrir um arquivo: clique com o botão direito no arquivo raiz e escolha, por exemplo, _Desfazer 'Renomear base'_. Ele é desfeito em todos os arquivos, sem pergunta. Depois disso, o menu também tem _Refazer 'Renomear base'_.

Com o foco na árvore do projeto, ou sem nenhum arquivo aberto, Ctrl+Z e Ctrl+Shift+Z fazem o mesmo, mas perguntam antes. Pressione F6 para levar o foco à árvore: clicar em um arquivo nela o abre e leva o foco para a aba dele.

A opção fica cinza quando um dos arquivos mudou depois do comando, ou quando um arquivo renomeado não pode receber o nome antigo de volta.

**Desfazer a renomeação de um arquivo**

O arquivo recebe o nome antigo de volta no disco na hora. As linhas que o leem são restauradas, e ficam sem salvar.

Você pode desfazê-la em um arquivo que lê o renomeado, ou no próprio arquivo renomeado. O Mapiah pergunta antes. A renomeação não pode ser desfeita em um arquivo só.

No arquivo renomeado, Ctrl+Z chega à renomeação na ordem em que você fez as coisas: primeiro ele desfaz o que você alterou depois dela. Se você tinha alterado o arquivo antes de renomeá-lo, a pergunta também tem _Desfazer a alteração anterior_. Essa opção mantém o novo nome e desfaz essa alteração. Depois disso, só a árvore do projeto pode desfazer a renomeação.

Se o arquivo não pode receber o nome antigo de volta, por exemplo porque outro arquivo tem esse nome, só a alteração do arquivo atual é desfeita. Uma mensagem então diz que o arquivo mantém o nome.

**Quando só um arquivo é desfeito**

O comando só pode ser desfeito em todos os arquivos enquanto é a última alteração de cada um deles. Se outro arquivo mudou depois, o Mapiah desfaz o comando só neste arquivo, e uma mensagem diz quais arquivos mudaram. Se você desfizer antes essas mudanças, o comando pode ser desfeito em todos.

O mesmo acontece se um desenho perdeu o histórico de desfazer, como quando ele foi recarregado.

## Executar Therion

Clique em _Executar Therion_ na barra superior, ou pressione T, para executar o Therion no projeto aberto.

Sem projeto aberto, clique em _Executar Therion_ na árvore do projeto, ou pressione Ctrl+T. Você escolhe um projeto, e o Mapiah o abre e executa o Therion nele. Se você escolher um arquivo `.th` ou `.th2`, ele só abre, e uma mensagem diz por que o Therion não foi executado.

O botão da barra superior fica desabilitado quando:

* nenhum projeto está aberto;
* o projeto não tem arquivo de configuração;
* a aba ativa é um arquivo `.th2` fora do projeto.

Os problemas que o Therion relata aparecem na árvore do projeto e nos arquivos (veja [Erros e avisos](#erros-e-avisos)). Cada execução substitui os da anterior.

## Salvar, atualizar e fechar

### Salvar todos

Clique em _Salvar todos_ (Ctrl+Shift+E) para salvar todos os arquivos com alterações não salvas, sem perguntas sobre cada um. O botão fica na barra de ferramentas, e no menu _Mais ações_ dela, enquanto há algo para salvar.

Isso inclui arquivos sem aba, como os alterados por um comando do projeto. Um arquivo novo é mostrado antes, para que você escolha o nome dele.

Se um arquivo não puder ser salvo, o Mapiah diz qual e para.

### Atualizar projeto

Clique em _Atualizar projeto_ (seta circular), no topo da árvore do projeto, para ler o projeto do disco de novo. Use-o quando outro programa alterou os arquivos.

As abas dos arquivos do projeto são fechadas. Os arquivos fora do projeto mantêm as suas abas.

### Alterações não salvas

O Mapiah pergunta sobre alterações não salvas antes de você abrir outro projeto, atualizar o projeto, fechá-lo (_Fechar projeto_) ou sair do Mapiah. Ele pergunta sobre um arquivo de cada vez e mostra a aba dele:

* _Salvar_ salva o arquivo e passa ao próximo.
* _Não salvar_ descarta as alterações dele e segue.
* _Salvar todos_ salva este arquivo e todos os que faltam.
* _Cancelar_ interrompe. O projeto e as suas abas continuam abertos.

Se um arquivo não puder ser salvo, o Mapiah interrompe como em _Cancelar_.

A pergunta segue a ordem da árvore do projeto. Quando você sai, o Mapiah pergunta depois sobre os arquivos fora do projeto, na ordem das abas. Nos outros casos esses arquivos continuam abertos, por isso ele não pergunta sobre eles.

Sair com Ctrl+Q também pergunta e, no macOS, sair pelo Dock também.

O título da janela mostra o nome do arquivo ativo. Enquanto algum arquivo da janela tem alterações não salvas, um `•` aparece antes dele. No macOS, o botão de fechar tem um ponto em vez disso.

## Barra superior

* _Salvar_ (Ctrl+S) e _Salvar como_ (Ctrl+Shift+S): salvam o arquivo da aba ativa. Aparecem quando há um arquivo aberto.
* _Salvar todos_ (Ctrl+Shift+E): salva todos os arquivos com alterações não salvas (veja [Salvar todos](#salvar-todos)).
* _Executar Therion_ (T): executa o Therion no projeto aberto (veja [Executar Therion](#executar-therion)).
* _Configurações_ (Ctrl+,): abre as configurações do Mapiah.
* _Atalhos de teclado_ (Ctrl+K): mostra os atalhos desta página ou, quando há um arquivo aberto, os do editor de desenho.
* _Ajuda_ (F1): mostra esta página ou, quando há um arquivo aberto, a ajuda do editor de desenho.
* _Sobre o Mapiah_: mostra a versão do Mapiah e outras informações.

Numa janela estreita, tudo isso fica no menu _Mais ações_.

No macOS, tudo isso também está na barra de menus, no alto da tela, com os comandos de projetos, arquivos, abas e janelas. Os menus agem na janela em uso, e ficam desabilitados enquanto um diálogo ou as configurações estão abertos.

Na barra de menus, _Editar_ age onde você está trabalhando: em um texto, no texto; fora dele, no desenho.

_Desenhar_ cria pontos, linhas e outras coisas no desenho, e _Elemento_ altera os elementos selecionados. Cada comando mostra ali o seu atalho. A maioria das teclas sem ⌘, ⌃ ou ⌥, como A para _Criar área_, só funciona na área de desenho.

### Localizar em uma página de ajuda

Você pode procurar uma palavra na página de ajuda que está lendo. Em uma página longa, é mais rápido que rolar.

1. Pressione Ctrl+F, ou clique na lupa no alto da página.
2. Digite o que procura. A página vai para a primeira ocorrência.
3. Pressione Enter para ir para a próxima ocorrência.

Todas as ocorrências ficam destacadas, a atual em outra cor. Os números ao lado do campo dizem qual é a ocorrência e quantas existem.

F3<!-- macos: ⌘G --> e Shift+F3<!-- macos: ⇧⌘G -->, ou os botões com setas, vão para a próxima ocorrência e para a anterior. _Diferenciar maiúsculas de minúsculas_ separa as letras maiúsculas das minúsculas.

Esc fecha a barra de localização. Pressione de novo para fechar a ajuda.

## Tamanho e posição da janela

O Mapiah reabre a janela como ela estava quando foi fechada: maximizada, ou com o mesmo tamanho e posição.

**No Linux com Wayland**, o Mapiah só consegue restaurar o tamanho da janela. O ambiente gráfico escolhe onde colocá-la, já que os aplicativos não podem definir a posição das próprias janelas.

Para que ela reabra no mesmo lugar, peça ao ambiente gráfico que lembre a posição. No KDE Plasma:

1. Abra _Configurações do Sistema → Gerenciamento de janelas → Regras de janelas_.
2. Adicione uma regra para a janela do Mapiah.
3. Defina _Posição_ como _Lembrar_.

## Recuperação após travamento

Enquanto você trabalha, o Mapiah faz backup regularmente de cada arquivo com alterações não salvas. Se o Mapiah não for fechado normalmente, depois de um travamento ou de uma queda de energia, a próxima inicialização mostra o diálogo _Recuperar trabalho não salvo_.

* _Recuperar_ traz todos os arquivos de volta.
* _Descartar_ apaga todos os backups, depois de perguntar.

A escolha vale para todos os arquivos listados. Cada um aparece com a sua pasta (ou _Arquivo novo_) e a hora do seu backup. Um aviso diz quando o arquivo no disco mudou depois do backup, ou não existe mais.

A configuração _Intervalo do backup automático (minutos)_ diz de quanto em quanto tempo os backups são feitos.

### Como o trabalho volta

O trabalho recuperado volta como **alterações não salvas**. Nada é gravado nos seus arquivos até você salvar.

* **Arquivos `.th2`** abrem no modo texto, para que você possa conferir o texto. Sair do modo texto o aplica ao desenho. _Descartar alterações do texto_ volta ao arquivo do disco.
* **Arquivos de configuração e `.th`** abrem nas suas abas de texto, depois que o Mapiah reabre o projeto.
* **Um arquivo `.th2` apagado do disco** volta como arquivo novo. Quando você o salva, o Mapiah sugere o nome antigo dele, e a pasta antiga se ela ainda existir.

Se o arquivo raiz do projeto não existe mais, o projeto não pode ser reaberto. Nesse caso:

* Os arquivos de configuração e `.th` dele são salvos como cópias ao lado dos originais, com `.recovered-` e a data e hora do backup no nome, como `cave.th.recovered-20261209-103000`. Uma mensagem os lista. Nenhum arquivo existente é sobrescrito.
* Os arquivos `.th2` dele ainda abrem, fora de projeto.

### Vários projetos

Só um projeto é recuperado a cada inicialização, o que tem o backup mais recente. Os outros são oferecidos nas próximas inicializações.

Se você iniciar o Mapiah com outro projeto na linha de comando, esse projeto não é aberto, para que o trabalho recuperado não se perca. Uma mensagem avisa. Abra-o depois pelos projetos recentes.

### Onde ficam os backups

Os backups ficam numa pasta `Autosave` do próprio Mapiah, nunca ao lado dos seus arquivos:

| Sistema | Pasta |
|---|---|
| Linux (nativo e AppImage) | `~/.local/state/org.mapiah.mapiah/Autosave` (`$XDG_STATE_HOME/org.mapiah.mapiah/Autosave` quando `XDG_STATE_HOME` está definida) |
| Linux (Flatpak) | `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah/Autosave` |
| macOS | `~/Library/Application Support/org.mapiah.mapiah/Autosave` |
| Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave` |

Cada Mapiah em execução tem a sua própria pasta ali dentro, por isso dois deles nunca misturam os seus backups.

No Linux, o Flatpak usa uma pasta diferente da das versões nativa e AppImage. O travamento de um só é recuperado pelo mesmo.

## Abrir arquivos pelo gerenciador de arquivos

Clique duas vezes em um arquivo `.th`, `.th2` ou `.thconfig` para abri-lo no Mapiah. Isso funciona no gerenciador de arquivos (Linux), no Explorer (Windows) e no Finder (macOS).

* **Linux, com o AppImage**: você precisa de um integrador de AppImage, como o Gear Lever ou o AppImageLauncher.
* **Windows**: se outro aplicativo já abre esses arquivos, o Windows pergunta uma vez qual usar.

Se o Mapiah já está em execução, o arquivo abre nele, e a janela dele vem para a frente:

* **Um arquivo `.th2`** abre numa aba para desenho.
* **Um arquivo `.th` ou de configuração do projeto aberto** abre numa aba de texto. O arquivo raiz do projeto não muda nada.
* **Um arquivo `.th` ou de configuração, sem projeto aberto**, abre como o projeto.
* **Um arquivo `.th` ou de configuração de outro projeto** mostra o diálogo _Abrir outro projeto?_:
  * _Substituir o projeto aberto_ o fecha e abre o novo. Ele pergunta antes sobre alterações não salvas.
  * _Abrir em uma nova janela do Mapiah_ inicia um segundo Mapiah com o novo projeto. Não está disponível no macOS.
  * _Cancelar_ (ou Esc) não abre nada.

Se o arquivo não existe mais, uma mensagem avisa.

Iniciar o Mapiah sem um arquivo, pelo menu de aplicativos ou pelo menu Iniciar, inicia um segundo Mapiah quando um já está em execução. Os arquivos que você abre depois vão para o primeiro.

Versões de desenvolvimento (`flutter run`) sempre iniciam por conta própria.

## Argumentos de linha de comando

Você pode abrir arquivos diretamente ao iniciar o Mapiah por um terminal.

### Argumentos posicionais

```bash
mapiah /caminho/para/arquivo.th2     # Abre um desenho
mapiah /caminho/para/therion.cfg     # Abre o projeto, sem executar o Therion
mapiah a.th2 b.th2 caverna.thconfig  # Abre os dois desenhos e o projeto
```

Os arquivos abrem conforme a extensão, como em [Abrir um projeto ou um arquivo](#abrir-um-projeto-ou-um-arquivo). Se você indicar vários projetos, só o primeiro abre.

Esses arquivos são ignorados quando você também usa `--th2`.

### Argumentos nomeados

#### --th2: Abrir desenhos

Abre um arquivo `.th2`. Repita a opção para mais arquivos: cada um abre na sua própria aba.

```bash
mapiah --th2 arquivo1.th2 --th2 arquivo2.th2
```

#### --thconfig: Abrir e executar um projeto

Abre um projeto e executa o Therion nele. O nome do arquivo não precisa terminar em `.thconfig`. Use esta opção só uma vez.

```bash
mapiah --thconfig /caminho/para/therion.cfg
```

#### --therion_run_parameters: Definir opções do Therion

Define opções extras para o Therion, como `-d` para o modo de depuração. O Mapiah as guarda para as próximas execuções, na configuração _Parâmetros de execução do Therion_.

```bash
mapiah --therion_run_parameters "-d -q"
mapiah --thconfig projeto.cfg --therion_run_parameters "-d"
```

#### --new_instance: Iniciar outro Mapiah

Inicia um novo Mapiah, mesmo quando um já está em execução. Sem ela, os arquivos abrem no que está em execução.

```bash
mapiah --new_instance /caminho/para/outro.thconfig
```

#### --ide_bridge: Conectar a uma IDE

Conecta o Mapiah a uma IDE (um editor para o Therion) enquanto os dois estão abertos. Você não digita esta opção: a IDE a acrescenta quando inicia o Mapiah.

Enquanto estão conectados, a barra de status de um desenho mostra _Conectado a_ e o nome da IDE:

* Quando você seleciona elementos na área de desenho, a IDE pode mostrar as linhas deles.
* A IDE pode abrir um arquivo `.th2` no Mapiah e trazer a janela do Mapiah para a frente.
* A IDE pode selecionar elementos no Mapiah e mostrá-los.
* A IDE pode destacar elementos com halos coloridos, e explicá-los quando o ponteiro está sobre eles. Ela pode marcar, por exemplo, as alterações desde o último commit, bases que não encontrou, erros e avisos.
* Quando a IDE altera um arquivo, o Mapiah o recarrega e mantém o zoom e a posição. Se o arquivo tiver alterações não salvas, o Mapiah pergunta antes: _Manter minhas alterações_ ou _Carregar do disco_.

Se a conexão falhar ou for encerrada, o Mapiah continua funcionando normalmente. A barra de status mostra _Conexão com a IDE: desligada_.

**Para desenvolvedores de IDEs**

```bash
MAPIAH_IDE_BRIDGE_TOKEN=<chave> mapiah --ide_bridge=127.0.0.1:41234 caverna.th2
```

* O Mapiah se conecta à IDE que espera nessa porta do mesmo computador. Só `127.0.0.1`, `::1` e `localhost` são aceitos.
* A chave de uso único vai na variável de ambiente `MAPIAH_IDE_BRIDGE_TOKEN`.
* `--ide_bridge 127.0.0.1:<porta>`, com um espaço, também funciona.
* Um Mapiah iniciado assim sempre roda por conta própria, como com `--new_instance`.

#### --help e --version

Escrevem a lista de opções, ou a versão do Mapiah, no terminal. O Mapiah não abre. `-h` é o mesmo que `--help`.

```bash
mapiah --help
mapiah --version
```

#### Erros

Uma opção que o Mapiah não conhece é ignorada, e os arquivos abrem mesmo assim. Uma mensagem no terminal diz qual é, a não ser que os arquivos abram em um Mapiah que já está em execução.

O Mapiah sai com um erro quando falta o valor de uma opção, ou quando `--thconfig` é usado mais de uma vez.
