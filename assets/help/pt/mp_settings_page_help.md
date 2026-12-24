<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Esta página permite configurar as preferências do Mapiah. As configurações são agrupadas em seções exibidas como cartões.

_Observação: no Mapiah as teclas Ctrl e Meta (Command no macOS) são intercambiáveis. Nas menções de atalhos abaixo usa-se "Ctrl" por brevidade._

## Índice
- [Índice](#índice)
- [Usando as configurações](#usando-as-configurações)
  - [Redefinindo uma configuração individual](#redefinindo-uma-configuração-individual)
  - [Botões](#botões)
- [Seção Principal](#seção-principal)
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
  - [Ativar borda especial para ID definido](#ativar-borda-especial-para-id-definido)
  - [Ativar borda especial para linha slope sem l-size](#ativar-borda-especial-para-linha-slope-sem-l-size)
  - [Ativar borda especial para visibility off](#ativar-borda-especial-para-visibility-off)
  - [Ativar transformações de elementos](#ativar-transformações-de-elementos)
  - [Botão do mouse que move o desenho](#botão-do-mouse-que-move-o-desenho)
  - [Espessura da linha](#espessura-da-linha)
  - [Expandir na árvore do projeto os croquis dos elementos selecionados](#expandir-na-árvore-do-projeto-os-croquis-dos-elementos-selecionados)
  - [Método de criação de nova linha](#método-de-criação-de-nova-linha)
  - [Método de visualização](#método-de-visualização)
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

## Usando as configurações

As alterações feitas na página de configurações não são aplicadas imediatamente. Elas ficam como valores em rascunho até que você as salve ou aplique explicitamente.

### Redefinindo uma configuração individual
Cada configuração possui um botão de redefinição (↺) à sua direita. Clicar nele reverte aquela configuração para seu valor padrão no rascunho, sem salvar.

### Botões
* **Salvar e fechar**: aplica todas as alterações do rascunho e fecha a página de configurações. Se algum campo contiver um valor inválido, o salvamento é bloqueado e os campos inválidos são destacados.
* **Aplicar**: aplica todas as alterações do rascunho, mas mantém a página de configurações aberta.
* **Cancelar**: descarta todas as alterações do rascunho e fecha a página de configurações.
* **Redefinir todas as configurações**: reverte todas as configurações para seus valores padrão no rascunho, sem salvar.

## Seção Principal

### Idioma
Seleciona o idioma usado em toda a interface do aplicativo. A opção padrão segue o idioma do sistema. A alteração desta configuração tem efeito após aplicar e reabrir as páginas atualmente abertas.

### Intervalo do backup automático (minutos)
Com que frequência o Mapiah faz backup dos arquivos com alterações não salvas, de 0 a 60 minutos; o padrão é 2, e 0 desliga os backups. O campo é um seletor numérico, como _Projetos/arquivos recentes_: digite o número, ou mude-o de um em um com seus botões para cima e para baixo ou, enquanto o campo tem o foco, com as setas para cima e para baixo do teclado ou com a roda do mouse. Os botões param nos extremos do intervalo. Cada backup guarda o trabalho não salvo de um arquivo, para que ele não se perca se o Mapiah ou o computador pararem de repente (um travamento, uma queda de energia). Os backups vão para uma pasta do próprio Mapiah e nunca sobre os seus arquivos: só Salvar grava os seus arquivos. Veja **Recuperação após travamento** na ajuda da página inicial do Mapiah para saber onde fica essa pasta e como os backups são recuperados. O Mapiah faz backup só dos arquivos que mudaram desde o último backup, e espera terminar um arraste no desenho antes. O backup de um arquivo é apagado quando o arquivo é salvo, quando suas alterações são desfeitas ou descartadas e quando sua aba ou seu projeto são fechados; todos são apagados quando o Mapiah é fechado normalmente ou quando esta configuração passa a ser 0.

### Projetos/arquivos recentes
Quantos projetos e arquivos a lista de projetos/arquivos recentes guarda, de 1 a 20; o padrão é 5. O campo é um seletor numérico: digite o número, ou mude-o de um em um com seus botões para cima e para baixo ou, enquanto o campo tem o foco, com as setas para cima e para baixo do teclado ou com a roda do mouse. Diminuir o valor tira da lista os itens mais antigos quando as configurações são aplicadas; aumentá-lo de novo não os traz de volta. Veja **Projetos/arquivos recentes** na ajuda da página inicial do Mapiah.

## Seção Editor de texto

### Autocompletar
Quando a lista de autocompletar dos editores de texto `.th` e `thconfig` abre: _Automático_ (o padrão), enquanto você digita e com _Ctrl+Espaço_; _Só com Ctrl+Espaço_; ou _Desligado_, nunca. Veja **Editor de texto do projeto** na ajuda da página de edição de arquivos TH2.

### Autocompletar acrescenta fins de bloco
Quando ligada (o padrão), escolher na lista de autocompletar uma palavra que abre um bloco, como `survey`, `scrap`, `line` ou `layout`, também acrescenta abaixo o `end…` que o fecha, como `endsurvey`. Desligue-a para inserir só a palavra. Não pode ser alterada enquanto _Autocompletar_ estiver _Desligado_.

### Fonte
Escolhe a fonte do texto dos arquivos nos editores de texto usados para arquivos `.th`, `thconfig` e `.th2`. Os números de linha e o resto do Mapiah continuam com a fonte embutida. O padrão é _Noto Sans Mono (embutida)_, a fonte que vem com o Mapiah.

O campo é uma lista suspensa em que também se pode digitar. Sua seta lista as fontes monoespaçadas instaladas no computador que o Mapiah consegue encontrar, e digitar filtra a lista: no Linux, as que o sistema informa, e em todas as plataformas, fontes comuns como _Consolas_, _Menlo_, _DejaVu Sans Mono_ ou _JetBrains Mono_ quando estão instaladas. Também é possível digitar o nome de qualquer fonte instalada, mesmo uma que a lista não mostre. Uma linha abaixo do campo mostra um texto de exemplo na fonte e no tamanho escolhidos.

Um aviso aparece abaixo do campo, sem impedir que a escolha seja aplicada, quando:
* a fonte não foi encontrada: o editor usa então a _Noto Sans Mono_;
* a fonte não é monoespaçada: a edição funciona, mas colunas e indentação não ficarão alinhadas.

A alteração tem efeito nos editores abertos assim que é aplicada.

### Tamanho da fonte
Controla o tamanho da fonte (em pixels) dos editores de texto usados para arquivos `.th`, `thconfig` e `.th2`, e de seus números de linha. O padrão é `13`. Os valores ficam limitados ao intervalo de `6` a `48`. A alteração tem efeito nos editores abertos assim que é aplicada.

## Seção Edição TH2

### Abrir arquivos com avisos no modo texto
Quando ativado, um arquivo TH2 com avisos (linhas que o Therion lê de forma diferente do Mapiah; veja a ajuda da edição de arquivo TH2) abre no modo texto, onde marcadores de aviso mostram essas linhas, em vez de abrir como desenho. Isso acontece uma vez a cada carregamento do arquivo: sair do modo texto mostra o desenho normalmente. O padrão é desativado (`false`).

### Ampliação da lupa
Quanto a lupa (veja **Mostrar lupa**) amplia o desenho, em relação ao zoom atual: com 4, a lupa mostra o desenho 4 vezes maior do que a área de desenho mostra, qualquer que seja o zoom. De 2 a 10; o padrão é 4.

### Ângulo preferencial
Controla o incremento angular (em graus) usado no ajuste da rotação da imagem e nas restrições ao desenhar novas linhas. Ao rotacionar uma imagem, mantenha _Ctrl_ pressionado para ajustar o ângulo a múltiplos deste valor. Ao desenhar uma linha, mantenha _Shift_ pressionado para restringir um novo nó ou um ponto de controle arrastado a múltiplos deste valor. Defina como `0` para desativar o ajuste mesmo com a tecla modificadora pressionada.

### Ativar borda especial para ID definido
Quando ativado (padrão), elementos com THID/ID definido são pintados com uma borda especial dedicada na área de desenho. Desative isto se preferir que esses elementos usem apenas sua simbologia normal.

### Ativar borda especial para linha slope sem l-size
Quando ativado (padrão), linhas do tipo slope cujos segmentos de linha não definem nenhum `l-size` são pintadas com uma borda especial dedicada na área de desenho. Isto pode ajudar a localizar linhas slope que ainda precisam de informação de `l-size`.

### Ativar borda especial para visibility off
Quando ativado (padrão), elementos com `visibility off` são pintados com uma borda especial dedicada na área de desenho. Desative isto se preferir que elementos invisíveis não recebam ênfase visual extra durante a edição.

### Ativar transformações de elementos
Quando ativado, elementos selecionados ganham ações de redimensionar, rotacionar e espelhar no modo de seleção. As alças da seleção podem ser arrastadas para redimensionar, clicar nos elementos selecionados entra no modo de rotação e _H_ / _V_ espelham a seleção atual. O padrão é desativado (`false`).

### Botão do mouse que move o desenho
Escolhe qual botão do mouse move o desenho (pan) quando arrastado: **Botão direito** (padrão) ou **Botão do meio**. O outro botão então não move o desenho. Um clique com o botão direito sem arrastar funciona como antes, qualquer que seja o botão que move o desenho.

### Espessura da linha
Controla a espessura visual (em pixels) das linhas desenhadas na área de desenho. Esta é uma configuração apenas de exibição e não afeta os dados armazenados no arquivo TH2.

### Expandir na árvore do projeto os croquis dos elementos selecionados
Quando ativado (padrão), selecionar um ponto, linha ou área no desenho expande o seu croqui na árvore do projeto, para mostrar a linha do elemento.

Quando desativado, um croqui recolhido continua recolhido. Um ícone de seleção na sua linha indica que ele contém elementos selecionados. Você ainda pode expandi-lo com a sua seta ou com _Shift+K_.

### Método de criação de nova linha
Controla o comportamento ao criar um novo segmento de linha clicando e arrastando:
* **Quadrático do Mapiah**: a posição do arrasto é usada como o único ponto de controle de uma aproximação de curva Bézier quadrática. Mantenha _Shift_ pressionado durante o arrasto para restringir esse ponto de controle ao múltiplo mais próximo do ângulo preferencial configurado em relação ao nó compartilhado.
* **Cúbico suave do xTherion**: a posição do arrasto torna-se o futuro ponto de controle do próximo segmento; o outro ponto de controle do segmento atual é espelhado em torno do ponto final compartilhado. Mantenha _Ctrl_ pressionado durante o arrasto para fixar a distância do ponto de controle espelhado, mantenha _Shift_ pressionado durante o arrasto para restringir esse futuro ponto de controle ao múltiplo mais próximo do ângulo preferencial configurado em relação ao nó compartilhado, mantenha _Shift_ pressionado ao definir um nó para restringi-lo ao múltiplo mais próximo do ângulo preferencial configurado em relação ao nó anterior, e mantenha _Alt_ pressionado depois de iniciar o arrasto para redefinir apenas o futuro ponto de controle do próximo segmento. Neste modo, _Shift_ também pode ser combinado com _Alt_. Este método tenta reproduzir o comportamento do XTherion.

Ao desenhar com qualquer um dos métodos, o último nó criado também pode ser ajustado com _Seta_, _Shift+Seta_, _Alt+Seta_ e _Alt+Shift+Seta_.

### Método de visualização
Seleciona como os símbolos de pontos, linhas e áreas TH2 são desenhados. **Therion (padrão)** renderiza exatamente o que uma execução real do Therion sem a opção de layout `symbol-set` produz (a tabela de tradução padrão `thTrans.mp` do próprio Therion) e é o padrão para novas instalações e reinicializações de configurações. **Therion UIS**, **Therion SKBB**, **Therion AUT**, **Therion BCRA**, **Therion NSS** e **Therion NZSS** são os equivalentes do Mapiah à opção de layout `symbol-set` do Therion com esse conjunto (o UIS, o eslovaco SKBB, o austríaco AUT, o britânico BCRA, o americano NSS e o neozelandês NZSS): cada um desenha o símbolo do conjunto escolhido onde esse conjunto definir um, mantendo o padrão do `thTrans.mp` em vigor em todos os outros casos. Conjuntos de símbolos que o **Therion (padrão)** já desenha em todos os casos, como o SBE e o ASF, não são oferecidos, pois teriam a mesma aparência. **Marcador do Mapiah** preserva a renderização geométrica existente em vez de qualquer conjunto de símbolos do Therion.

### Mostrar lupa
Quando ativado (padrão), uma lupa aparece no canto inferior esquerdo da área de desenho, acima da barra de escala, sempre que o desenho é exibido: uma pequena janela com o desenho ampliado em torno do cursor do mouse, que fica sempre no seu centro, marcado com uma pequena cruz. Ela acompanha o cursor, também durante um arrasto. Antes de o mouse passar pela primeira vez sobre a área de desenho, ela mostra o meio da área de desenho; quando o mouse sai da área de desenho, ela continua mostrando onde o cursor estava por último. A lupa em si fica no mesmo lugar enquanto o cursor se move. Para movê-la, arraste a aba na sua borda superior: ela pode ir para qualquer lugar sobre a área de desenho, e mantém esse lugar em todos os arquivos e depois de reiniciar o Mapiah. Clique duas vezes na aba para devolvê-la ao canto. Cliques e arrastos sobre a lupa agem no desenho embaixo dela. A lupa não aparece no modo texto nem quando a área de desenho é pequena demais para ela. Também pode ser alternado com **Ctrl+Alt+Z**. Veja **Ampliação da lupa** para quanto ela amplia.

### Mostrar marcas de direção em linhas não selecionadas
Quando ativado, as marcas de direção são desenhadas em todas as linhas do croqui ativo, independentemente da seleção. Quando desativado (padrão), apenas as linhas selecionadas mostram marcas de direção. Também pode ser alternado com **Ctrl+Alt+R**.

### Mostrar pontos das linhas
Quando ativado (padrão), cada ponto de linha é desenhado como um círculo preto cujo diâmetro é 1,5 vezes a espessura de linha configurada. Os pontos permanecem visíveis em linhas selecionadas e não selecionadas, inclusive em linhas de croquis inativos. Desative esta configuração para desenhar as linhas sem esses pontos persistentes.

### Opacidade do padrão de área (%)
Quão opaco é o preenchimento de cada área com um método de visualização do Therion, de 0 a 100 por cento; o padrão é 35. O preenchimento é tudo o que fica dentro do contorno da área: o seu padrão, o fundo que algumas áreas apagam sob o seu padrão (como água e sifão) e as formas com que algumas áreas são pintadas (como as estalagmites e os pilares do SBE). Abaixo de 100, o que está embaixo da área, como outras áreas, linhas e imagens, aparece através dela. O contorno em si é sempre desenhado opaco. O campo é um seletor numérico, como _Projetos/arquivos recentes_. Não afeta o método de visualização **Marcador do Mapiah**, cujas áreas são sempre levemente coloridas, nem as áreas selecionadas, que são preenchidas com um verde transparente. Esta é uma configuração apenas de exibição e não afeta os dados armazenados no arquivo TH2.

### Raio do ponto
Controla o raio visual (em pixels) dos pontos desenhados na área de desenho. Esta é uma configuração apenas de exibição e não afeta os dados armazenados no arquivo TH2.

### Tolerância de seleção
Controla o quão próximo o cursor do mouse deve estar de um elemento (em pixels) para que ele seja considerado clicado e selecionado. Aumentar este valor torna os elementos mais fáceis de clicar.

### Unidade de símbolo de área
Controla o tamanho (em pixels) de `u` nos padrões e preenchimentos de áreas do Therion, como a água do UIS, a argila do SKBB e o mudcrack e o pilar do SBE. É separada da **Unidade de símbolo de ponto** e da **Unidade de símbolo de linha**, para que os preenchimentos de áreas fiquem finos enquanto pontos e linhas continuam legíveis. Só afeta a área de desenho quando um método de visualização do Therion está selecionado. Esta é uma configuração apenas de exibição e não afeta os dados armazenados no arquivo TH2. O padrão é 20 pixels.

### Unidade de símbolo de linha
Controla o tamanho (em pixels) de `u` nos símbolos de linhas do Therion, como as marcas de abismos e paredes e o walkway do SBE. Os pontos usam a **Unidade de símbolo de ponto** e os preenchimentos de áreas a **Unidade de símbolo de área**, para que cada um possa ser dimensionado separadamente. Só afeta a área de desenho quando um método de visualização do Therion (diferente de **Marcador do Mapiah**) está selecionado. Esta é uma configuração apenas de exibição e não afeta os dados armazenados no arquivo TH2. O padrão é 40 pixels.

### Unidade de símbolo de ponto
Controla o tamanho (em pixels) de `u` nos símbolos de pontos do Therion e no texto dos rótulos do Therion. As linhas usam a **Unidade de símbolo de linha** e os preenchimentos de áreas a **Unidade de símbolo de área**, para que cada um possa ser dimensionado separadamente. Só afeta a área de desenho quando um método de visualização do Therion (diferente de **Marcador do Mapiah**) está selecionado. Esta é uma configuração apenas de exibição e não afeta os dados armazenados no arquivo TH2. O padrão é 25 pixels.

### Velocidade do arrasto com dois dedos
Quanto um arrasto com dois dedos em um trackpad move o desenho, como multiplicador do movimento dos dedos: com `1`, o padrão, o desenho acompanha os dedos; `0.5` o move metade da distância e `2`, o dobro. Os valores ficam limitados ao intervalo de `0.1` a `10`. Também ajusta o movimento do desenho após um movimento rápido no macOS. Não altera os botões do mouse nem a roda do mouse.

## Seção Therion

### Caminho do executável do Therion
O caminho completo para o executável do Therion no seu sistema. Necessário para que o recurso _Executar Therion_ funcione. Clique no ícone de pasta ou toque no campo para abrir um seletor de arquivo e navegar até o binário do Therion.

### Debug log 1
Quando ativado, o Mapiah mostra diagnósticos extras de inicialização e execução do Therion. O padrão é desativado (`false`).

### Parâmetros de execução do Therion
Opções extras opcionais de linha de comando passadas ao Therion a cada execução (ex.: `-d` para modo de depuração, `-q` para modo silencioso). Múltiplas opções podem ser inseridas separadas por espaço. O valor também pode ser editado diretamente no diálogo Executar Therion e pode ser predefinido pelo argumento de linha de comando `--therion_run_parameters` do Mapiah. O padrão é vazio (sem opções extras).
