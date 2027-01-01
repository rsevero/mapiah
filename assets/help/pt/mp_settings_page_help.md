<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Nesta página você muda como o Mapiah funciona. As configurações ficam em grupos, como _Principal_ e _Edição TH2_.

<!-- keys-note -->

_Observação: no macOS, use Command (⌘) onde aparece "Ctrl" abaixo. Alguns atalhos têm outras teclas nele: a ajuda dentro do Mapiah as mostra._

<!-- /keys-note -->

## Índice
- [Índice](#índice)
- [Usando as configurações](#usando-as-configurações)
  - [Redefinindo uma configuração individual](#redefinindo-uma-configuração-individual)
  - [Botões](#botões)
  - [Campos com botões para cima e para baixo](#campos-com-botões-para-cima-e-para-baixo)
  - [Números com decimais](#números-com-decimais)
  - [Onde ficam as configurações](#onde-ficam-as-configurações)
- [Seção Principal](#seção-principal)
  - [Compartilhar dados de uso anônimos](#compartilhar-dados-de-uso-anônimos)
  - [Idioma](#idioma)
  - [Intervalo do backup automático (minutos)](#intervalo-do-backup-automático-minutos)
  - [Projetos/arquivos recentes](#projetosarquivos-recentes)
- [Seção Editor de texto](#seção-editor-de-texto)
  - [Autocompletar](#autocompletar)
  - [Autocompletar acrescenta fins de bloco](#autocompletar-acrescenta-fins-de-bloco)
  - [Fonte](#fonte)
  - [Tamanho da fonte](#tamanho-da-fonte)
- [Seção Edição TH2](#seção-edição-th2)
  - [Abrir arquivos com avisos no modo texto](#abrir-arquivos-com-avisos-no-modo-texto)
  - [Ampliação da lupa](#ampliação-da-lupa)
  - [Ângulo preferencial](#ângulo-preferencial)
  - [Ativar ajuste](#ativar-ajuste)
  - [Ativar borda especial para ID definido](#ativar-borda-especial-para-id-definido)
  - [Ativar borda especial para linha slope sem l-size](#ativar-borda-especial-para-linha-slope-sem-l-size)
  - [Ativar borda especial para visibility off](#ativar-borda-especial-para-visibility-off)
  - [Ativar transformações de elementos](#ativar-transformações-de-elementos)
  - [Botão do mouse que move o desenho](#botão-do-mouse-que-move-o-desenho)
  - [Escrever o ID do croqui no endscrap](#escrever-o-id-do-croqui-no-endscrap)
  - [Espessura da linha](#espessura-da-linha)
  - [Expandir na árvore do projeto os croquis dos elementos selecionados](#expandir-na-árvore-do-projeto-os-croquis-dos-elementos-selecionados)
  - [Fator de ajuste](#fator-de-ajuste)
  - [Manter linhas inúteis](#manter-linhas-inúteis)
  - [Método de criação de nova linha](#método-de-criação-de-nova-linha)
  - [Método de visualização](#método-de-visualização)
  - [Mostrar botões dos últimos tipos PLA usados](#mostrar-botões-dos-últimos-tipos-pla-usados)
  - [Mostrar lupa](#mostrar-lupa)
  - [Mostrar marcas de direção em linhas não selecionadas](#mostrar-marcas-de-direção-em-linhas-não-selecionadas)
  - [Mostrar pontos das linhas](#mostrar-pontos-das-linhas)
  - [Opacidade do padrão de área (%)](#opacidade-do-padrão-de-área-)
  - [Raio do ponto](#raio-do-ponto)
  - [Tolerância de seleção](#tolerância-de-seleção)
  - [Unidade de símbolo de área](#unidade-de-símbolo-de-área)
  - [Unidade de símbolo de linha](#unidade-de-símbolo-de-linha)
  - [Unidade de símbolo de ponto](#unidade-de-símbolo-de-ponto)
  - [Velocidade do arrasto com dois dedos](#velocidade-do-arrasto-com-dois-dedos)
- [Seção Therion](#seção-therion)
  - [Caminho do executável do Therion](#caminho-do-executável-do-therion)
  - [Debug log 1](#debug-log-1)
  - [Parâmetros de execução do Therion](#parâmetros-de-execução-do-therion)
- [Seção Árvore do projeto](#seção-árvore-do-projeto)
  - [Largura da árvore do projeto](#largura-da-árvore-do-projeto)
  - [Mostrar a árvore do projeto](#mostrar-a-árvore-do-projeto)

## Usando as configurações

1. Mude as configurações que quiser.
2. Clique em _Salvar e fechar_, ou em _Aplicar_ para manter a página aberta.

Nada muda até que você faça o passo 2.

### Redefinindo uma configuração individual

Clique no botão de redefinir (↺) à direita de uma configuração para voltar ao valor padrão dela. Depois, salve ou aplique.

### Botões

* _Salvar e fechar_: aplica as alterações e fecha a página. Se um valor não é válido, a página continua aberta e mostra qual é.
* _Aplicar_: aplica as alterações e mantém a página aberta.
* _Cancelar_, ou Esc: descarta as alterações e fecha a página.
* _Redefinir todas as configurações_: põe o valor padrão em todas as configurações. Depois, salve ou aplique.

### Campos com botões para cima e para baixo

Alguns números podem ser mudados de um em um. Digite o número, ou use os botões, as setas para cima e para baixo do teclado ou a roda do mouse. As setas e a roda só funcionam depois que você clica no campo.

### Números com decimais

Digite vírgula ou ponto, como em 0,5 ou 0.5. O Mapiah muda a vírgula para ponto enquanto você digita.

### Onde ficam as configurações

No Linux, o Mapiah mantém dois arquivos. O `settings.json` tem o que você escolhe nesta página e as opções padrão dos elementos. O `state.json` tem o que o Mapiah lembra sozinho, como os projetos recentes e o lugar da janela.

| Sistema | Lugar |
|---|---|
| Linux (nativo e AppImage) | `~/.config/org.mapiah.mapiah/settings.json` e `~/.local/state/org.mapiah.mapiah/state.json` |
| Linux (Flatpak) | Os mesmos arquivos, em `~/.var/app/org.mapiah.mapiah/config/org.mapiah.mapiah` e `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah` |
| macOS | As preferências `org.mapiah.mapiah`, em `~/Library/Preferences` |
| Windows | `%APPDATA%\Mapiah developers\Mapiah\shared_preferences.json` |

No Linux, `XDG_CONFIG_HOME` e `XDG_STATE_HOME` substituem `~/.config` e `~/.local/state` quando estão definidas.

Até a versão 1.7.0, tudo ficava em `~/.local/share/org.mapiah.mapiah/shared_preferences.json` no Linux. O Mapiah copia as suas configurações de lá na primeira vez que você abre uma versão mais nova. Ele mantém o arquivo antigo, para que um Mapiah anterior continue funcionando, mas as mudanças posteriores não chegam a ele.

## Seção Principal

### Compartilhar dados de uso anônimos

Ligue para enviar dados anônimos sobre como você usa o Mapiah, para ajudar a melhorá-lo. Eles nunca incluem informações pessoais nem o conteúdo dos seus arquivos.

Para ver o que é coletado, clique em _Revisar detalhes de telemetria e consentimento_, abaixo da configuração.

### Idioma

O idioma do Mapiah. _Sistema_, o padrão, usa o idioma do seu computador.

As páginas que já estão abertas só mudam quando você as abre de novo.

### Intervalo do backup automático (minutos)

Com que frequência o Mapiah faz backup dos arquivos com alterações não salvas. Se o Mapiah ou o computador parar de repente, você pode recuperar o seu trabalho.

De 0 a 60 minutos. O padrão é 2, e 0 desliga os backups.

* Os backups nunca alteram os seus arquivos. Eles vão para uma pasta do próprio Mapiah.
* Só é feito backup dos arquivos que mudaram desde o último backup. Se você está arrastando algo na área de desenho, o backup espera.
* O backup de um arquivo é apagado quando você salva o arquivo, desfaz ou descarta as alterações dele, ou fecha a aba ou o projeto dele.
* Todos os backups são apagados quando você encerra o Mapiah normalmente, ou põe 0 aqui.

Para saber onde ficam os backups e como são recuperados, veja _Recuperação após travamento_ na ajuda da página principal.

### Projetos/arquivos recentes

Quantos projetos e arquivos o Mapiah guarda na lista dos recentes. De 1 a 20. O padrão é 5.

Se você diminuir o valor, os mais antigos saem da lista. Aumentá-lo de novo não os traz de volta.

## Seção Editor de texto

Estas configurações são para o texto dos arquivos de configuração, `.th` e `.th2`.

### Autocompletar

Quando a lista de sugestões abre:

* _Automático_ (o padrão): enquanto você digita, e com Ctrl+Espaço<!-- macos: ⌥Esc -->.
* _Só com Ctrl+Espaço<!-- macos: ⌥Esc -->_.
* _Desligado_: nunca.

Veja _Autocompletar_ na ajuda do editor de desenho.

### Autocompletar acrescenta fins de bloco

Quando você escolhe uma palavra que abre um bloco, como `survey`, o `endsurvey` que o fecha também é acrescentado. Fica ligada por padrão.

Desligue-a para inserir só a palavra. Ela não pode ser mudada enquanto _Autocompletar_ está _Desligado_.

### Fonte

A fonte do texto. O padrão, _Noto Sans Mono (embutida)_, vem com o Mapiah. Os números de linha sempre a usam.

Escolha uma fonte na lista, ou digite o nome dela. Digitar também encurta a lista. Uma amostra da fonte fica abaixo do campo.

A lista tem as fontes monoespaçadas que o Mapiah encontra no seu computador. Você pode digitar o nome de qualquer fonte instalada, mesmo que ela não esteja na lista.

Um aviso aparece em dois casos, mas você pode usar a fonte mesmo assim:

* **A fonte não foi encontrada**: a _Noto Sans Mono_ é usada no lugar dela.
* **A fonte não é monoespaçada**: colunas e indentação não ficam alinhadas.

### Tamanho da fonte

O tamanho do texto e dos números de linha, em pixels. De 6 a 48. O padrão é 13.

## Seção Edição TH2

Estas configurações são para o editor de desenho. Só _Manter linhas inúteis_ e _Escrever o ID do croqui no endscrap_ afetam o que é salvo nos seus arquivos.

### Abrir arquivos com avisos no modo texto

Abre um arquivo `.th2` no modo texto quando ele tem linhas que o Therion lê de outro modo. Marcadores mostram essas linhas. Fica desligada por padrão.

Isso acontece uma vez a cada carregamento do arquivo. Quando você sai do modo texto, o desenho aparece normalmente.

### Ampliação da lupa

Quantas vezes maior a lupa mostra o desenho. De 2 a 10. O padrão é 4.

Ela é relativa ao zoom da área de desenho. Com 4, a lupa sempre mostra o desenho 4 vezes maior que a área de desenho.

### Ângulo preferencial

O passo dos ângulos, em graus, quando você segura uma tecla para manter a direção. O padrão é 15, e 0 o desliga.

É usado quando você:

* rotaciona uma imagem ou os elementos selecionados com Ctrl;
* desenha uma linha com Shift, para colocar um ponto de linha ou um ponto de controle.

### Ativar ajuste

Faz o que você desenha ou move saltar para alvos próximos, como uma base ou um ponto de linha. Fica ligado por padrão.

Quando está desligado, nada é ajustado, em nenhum arquivo. Os alvos que você escolheu são mantidos. Shift+S, no editor de desenho, também o altera.

Veja _Ajuste_ na ajuda do editor de desenho.

### Ativar borda especial para ID definido

Desenha uma borda especial em volta dos elementos que têm um ID. Fica ligada por padrão.

### Ativar borda especial para linha slope sem l-size

Desenha uma borda especial em volta das linhas de declive sem nenhum `l-size`, para você ver quais ainda precisam dele. Fica ligada por padrão.

### Ativar borda especial para visibility off

Desenha uma borda especial em volta dos elementos com `visibility off`, que não aparecem no mapa. Fica ligada por padrão.

### Ativar transformações de elementos

Permite redimensionar, rotacionar e espelhar os elementos selecionados com o mouse e o teclado. Fica desligada por padrão.

Veja _Redimensionar, rotacionar e espelhar elementos_ na ajuda do editor de desenho.

### Botão do mouse que move o desenho

O botão do mouse que você arrasta para mover a vista: _Botão direito_ (o padrão) ou _Botão do meio_. O outro não a move.

Clicar com o botão direito, sem arrastar, funciona do mesmo jeito com os dois.

### Escrever o ID do croqui no endscrap

Acrescenta o ID de um croqui à linha `endscrap` dele, como em `endscrap s1`, quando o Mapiah cria, cola, duplica ou renomeia o croqui. Fica ligada por padrão. Desligue-a para ter só `endscrap`.

O ID ali é só informativo. O Mapiah o omite quando o Therion não o aceita no `endscrap`, como em `x.s`.

Mudar esta configuração não muda os croquis que já estão nos seus arquivos. Quando você renomeia um croqui cujo `endscrap` já tem um ID, esse ID é sempre atualizado, pois o Therion recusa um que não seja o do croqui.

O Mapiah 1.7.0 e os anteriores não conseguem abrir desenhos com um ID no `endscrap`. Desligue esta configuração se você compartilha arquivos com alguém que os usa.

### Espessura da linha

Com que espessura as linhas são desenhadas, em pixels. O padrão é 2.

### Expandir na árvore do projeto os croquis dos elementos selecionados

Quando você seleciona um elemento na área de desenho, o croqui dele se expande na árvore do projeto para mostrá-lo. Fica ligada por padrão.

Quando está desligada, um croqui recolhido continua recolhido. Um ícone na linha dele mostra que ele tem elementos selecionados. Para expandi-lo, clique na seta dele ou pressione Shift+K.

### Fator de ajuste

Quanto as setas do teclado movem o que está selecionado, em unidades do desenho. O padrão é 2. Com Shift, é dez vezes mais.

### Manter linhas inúteis

Linhas inúteis são partes de um arquivo `.th2` que não acrescentam nada ao desenho:

* linhas com menos de dois pontos de linha;
* áreas sem borda;
* pontos de linha repetidos: pontos de linha seguidos no mesmo lugar.

Quando esta configuração está desligada, o padrão, o Mapiah as apaga ao ler um arquivo. O arquivo em si só muda quando você o salva.

Quando está ligada, o Mapiah mantém o texto delas no arquivo, no mesmo lugar. Ligue-a se você não quer que o Mapiah mude partes do arquivo em que você não mexeu, por exemplo quando usa git.

Uma mudança nesta configuração vale para os arquivos que você abrir depois. Em um arquivo já aberto, ela só vale quando você muda o texto dele no modo texto.

### Método de criação de nova linha

Como arrastar faz uma curva enquanto você desenha uma linha:

* _Quadrático do Mapiah_ (o padrão): o ponteiro é o único ponto de controle da curva.
* _Cúbico suave do xTherion_: funciona como no XTherion. O ponteiro é o ponto de controle do próximo segmento de linha, e o atual o espelha.

Para as teclas que você pode usar com cada um, veja _Desenhando linhas_ na ajuda do editor de desenho.

### Método de visualização

Como os símbolos de pontos, linhas e áreas são desenhados:

* _Therion (padrão)_: os símbolos que o Therion usa quando o layout não tem `symbol-set`.
* _Therion AUT_, _Therion BCRA_, _Therion NSS_, _Therion NZSS_, _Therion SKBB_ e _Therion UIS_: os símbolos que o Therion usa com esse `symbol-set`. Os tipos sem símbolo no conjunto usam o padrão.
* _Marcador do Mapiah_: formas simples, em vez dos símbolos do Therion.

Os conjuntos são o austríaco (AUT), o britânico (BCRA), o americano (NSS), o neozelandês (NZSS), o eslovaco (SKBB) e o internacional (UIS).

Os conjuntos SBE e ASF do Therion não estão na lista, já que ficariam iguais a _Therion (padrão)_.

### Mostrar botões dos últimos tipos PLA usados

Mostra na área de desenho botões com os últimos tipos de ponto, linha e área que você usou. Clique em um para criar um elemento daquele tipo. Fica ligada por padrão.

### Mostrar lupa

Mostra a lupa, que amplia o desenho em volta do ponteiro. Fica ligada por padrão.

Você também pode pressionar Z na área de desenho.

* O ponteiro fica sempre no centro da lupa, marcado com uma pequena cruz.
* Quando o ponteiro sai da área de desenho, a lupa continua mostrando o último lugar. Antes de o ponteiro chegar lá pela primeira vez, ela mostra o meio da área de desenho.
* Se você mover a lupa, ela mantém o lugar em todos os arquivos, mesmo depois que você reinicia o Mapiah.
* A lupa não aparece no modo texto, nem quando a área de desenho é pequena demais para ela.

Para movê-la, veja _Lupa_ na ajuda do editor de desenho.

### Mostrar marcas de direção em linhas não selecionadas

Mostra as marcas de direção de todas as linhas do croqui ativo. Quando está desligada, o padrão, só as linhas selecionadas as têm.

Você também pode pressionar D na área de desenho.

### Mostrar pontos das linhas

Mostra cada ponto de linha como uma bolinha, 4 vezes mais larga que a linha. As bolinhas são pretas, ou mais claras em linhas escuras. Fica ligada por padrão.

As bolinhas aparecem em todas as linhas, também nas dos croquis inativos.

### Opacidade do padrão de área (%)

Quanto o preenchimento das áreas esconde o que está embaixo dele. Com 0 o preenchimento é invisível, e com 100 ele esconde tudo. O padrão é 35.

* O preenchimento é tudo o que fica dentro do contorno da área: o padrão, o fundo e as formas desenhadas nela.
* O contorno não é afetado.
* As áreas selecionadas não são afetadas: elas são preenchidas com um verde transparente.
* Não tem efeito com o método de visualização _Marcador do Mapiah_.

### Raio do ponto

Com que tamanho os pontos são desenhados, em pixels. O padrão é 7.

### Tolerância de seleção

A que distância de um elemento você pode clicar para selecioná-lo, em pixels. O padrão é 7. Aumente-a para facilitar o clique nos elementos.

### Unidade de símbolo de área

O tamanho dos padrões que preenchem as áreas, em pixels. O padrão é 20. Aumente-o para ter padrões maiores.

É o tamanho da unidade `u` do Therion. Não tem efeito com o método de visualização _Marcador do Mapiah_.

Os pontos e as linhas têm unidades próprias: _Unidade de símbolo de ponto_ e _Unidade de símbolo de linha_.

### Unidade de símbolo de linha

O tamanho dos símbolos ao longo das linhas, como as marcas dos abismos, em pixels. O padrão é 40. Aumente-o para ter símbolos maiores.

É o tamanho da unidade `u` do Therion. Não tem efeito com o método de visualização _Marcador do Mapiah_.

Os pontos e as áreas têm unidades próprias: _Unidade de símbolo de ponto_ e _Unidade de símbolo de área_.

### Unidade de símbolo de ponto

O tamanho dos símbolos dos pontos e do texto dos rótulos, em pixels. O padrão é 25. Aumente-o para que fiquem maiores.

É o tamanho da unidade `u` do Therion. Não tem efeito com o método de visualização _Marcador do Mapiah_.

As linhas e as áreas têm unidades próprias: _Unidade de símbolo de linha_ e _Unidade de símbolo de área_.

### Velocidade do arrasto com dois dedos

Quanto o desenho se move quando você arrasta com dois dedos em um trackpad. De 0,1 a 10. Com 1, o padrão, o desenho acompanha os seus dedos. Com 2, ele se move o dobro, e com 0,5, a metade.

Também muda quanto o desenho anda depois de um movimento rápido no macOS. O mouse não é afetado.

## Seção Therion

### Caminho do executável do Therion

Onde o Therion está no seu computador. O Mapiah precisa dele para executar o Therion.

Clique no campo e escolha o programa Therion.

### Debug log 1

Registra mais detalhes de como o Mapiah inicia e executa o Therion, para quando você relata um problema. Fica desligada por padrão.

### Parâmetros de execução do Therion

Opções para a linha de comando do Therion, usadas sempre que ele é executado. Por exemplo, `-d` é para depuração, e `-q` mostra menos saída. Separe-as com espaços. Por padrão não há nenhuma.

Você também pode mudá-las no diálogo _Executar Therion_, ou com a opção `--therion_run_parameters` ao iniciar o Mapiah.

## Seção Árvore do projeto

### Largura da árvore do projeto

A largura da árvore do projeto, em pixels, de 180 a 560. O padrão é 240. Um novo valor é usado na próxima vez que você abre o Mapiah.

É mais fácil arrastar a borda da árvore do projeto. A largura é então salva aqui.

### Mostrar a árvore do projeto

Como a árvore do projeto mostra os arquivos:

* _Pela estrutura do projeto_: cada arquivo fica abaixo do que o lê. É o padrão.
* _Por pasta_: cada arquivo fica na sua pasta no disco.

Um projeto para o qual você escolheu a maneira na própria árvore do projeto (Ctrl+Shift+B) mantém essa escolha.
