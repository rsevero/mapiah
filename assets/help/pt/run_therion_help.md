<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Observação: no macOS, use Command (⌘) onde aparece "Ctrl" abaixo._

<!-- /keys-note -->

Este diálogo executa o Therion no projeto aberto, e mostra a saída dele enquanto executa. Ele usa o arquivo de configuração do projeto.

1. Espere até que a _Situação_ não seja mais _executando_.
2. Se há erros ou avisos, clique em um na lista abaixo da saída para vê-lo ali.
3. Para ver os resultados, clique em _Abrir arquivos gerados_.

Depois de corrigir um problema e salvar o arquivo, execute o Therion de novo com _Reexecutar Therion_.

## Situação

* _executando_: o Therion está sendo executado.
* _ok_: o Therion terminou, sem avisos nem erros.
* _aviso_: o Therion terminou, com um ou mais avisos.
* _erro_: o Therion terminou com erros, ou não pôde ser iniciado.

## Parâmetros de execução

São opções para a linha de comando do Therion. Por exemplo, `-d` é para depuração. Por padrão não há nenhuma.

O que você digita é salvo para as próximas execuções, e usado na próxima vez que você clica em _Reexecutar Therion_. É o mesmo que a configuração _Parâmetros de execução do Therion_.

Você também pode defini-los com a opção `--therion_run_parameters` ao iniciar o Mapiah.

## Saída

É o texto que o Therion escreve. Quando a execução termina, o arquivo de log do Therion é acrescentado no fim. Os horários de início e de fim também são mostrados.

Os erros e avisos ficam coloridos. Você pode selecionar e copiar o texto.

## Erros e avisos

A lista abaixo da saída tem os erros e avisos da execução. Ela só aparece se há algum. Clique em um para vê-lo na saída.

Eles também estão na árvore do projeto. Clique em um ali para abrir o arquivo na linha dele. Alguns não têm arquivo ou linha, então só estão aqui.

Eles ficam na árvore do projeto até que você execute o Therion de novo, mesmo que já tenha corrigido o arquivo.

## Tempo decorrido

Quanto tempo a execução levou. Para quando o Therion termina.

## Abrir arquivos gerados

_Abrir arquivos gerados_ abre os arquivos que o Therion escreveu nesta execução. Cada um abre no programa que o seu computador usa para o tipo dele, como o seu leitor de PDF para um mapa ou o Loch para um modelo `.lox`.

O botão fica desabilitado enquanto o Therion é executado, e quando a execução não escreveu nenhum arquivo. Deixe o ponteiro sobre ele para ver quais arquivos ele abre.

Alguns detalhes:

* Com mais de 5 arquivos, o Mapiah mostra a lista e pergunta antes de abri-los.
* Arquivos que sobraram de execuções anteriores não são abertos, nem os que esta execução não conseguiu escrever.
* Arquivos de log e pastas nunca são abertos. Uma exportação para shapefile é uma pasta.
* Se o seu computador não consegue abrir um arquivo, uma mensagem avisa. Os outros abrem mesmo assim.

**Quais são esses arquivos**: os dos comandos `export` do arquivo de configuração, e dos arquivos que ele lê com `input`. O nome de cada um está na opção `-o` ou `-output`. Sem ela, o Therion usa nomes como `cave.pdf` para um mapa e `cave.lox` para um modelo.

## Aviso de arquivos com problemas

O Therion pode falhar por causa de um arquivo `.th2` com problemas. Se o projeto tem algum, um aviso acima da saída mostra os caminhos deles. A execução começa mesmo assim.

Para corrigi-los, veja _Arquivos com problemas_ na ajuda do editor de desenho.

Alguns detalhes:

* O Therion lê os arquivos do disco. Um arquivo que você corrigiu mas não salvou continua na lista, marcado com "(correção não salva)".
* O Mapiah só conhece os arquivos que carregou: os que você expandiu na árvore do projeto ou abriu em uma aba.
* A lista é feita quando o diálogo abre. Um arquivo que você corrige e salva sai dela na próxima execução.
* Não há aviso quando você acabou de escolher o projeto a executar, já que ele ainda não foi carregado. Também não há quando você executa um arquivo de configuração que não é o projeto aberto.

## Botões e atalhos de teclado

* _Abrir arquivos gerados_ (O): abre os arquivos da última execução.
* _Reexecutar Therion_ (T): executa o Therion de novo, com o mesmo arquivo de configuração e os parâmetros de execução atuais. Fica desabilitado enquanto o Therion está sendo executado.
* _Fechar_ (Esc): fecha o diálogo. Se o Therion ainda está sendo executado, ele é interrompido.

Sem projeto aberto, pressione Ctrl+T na janela principal para escolher um projeto e executar o Therion nele.
