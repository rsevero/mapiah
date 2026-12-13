<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Esta caixa de diálogo executa o Therion com o arquivo de configuração raiz do projeto carregado e exibe sua saída em tempo real.

## Status

Mostra o estado atual da execução do Therion:

* **Executando** — o Therion está sendo executado.
* **Ok** — o Therion terminou sem avisos ou erros.
* **Aviso** — o Therion terminou, mas reportou um ou mais avisos.
* **Erro** — o Therion terminou com um ou mais erros, ou não pôde ser iniciado.

## Parâmetros de execução do Therion

Opções extras opcionais de linha de comando passadas ao Therion a cada execução (ex.: `-d` para modo de depuração). O valor é salvo como uma configuração persistente e também pode ser definido via:

* A **página de Configurações** (campo `Therion_RunParameters`).
* O argumento de linha de comando `--therion_run_parameters` do Mapiah (veja a [ajuda da página principal](mapiah_home_help) para detalhes).

## Aviso de arquivos com problemas

Quando você executa o projeto carregado e alguns de seus arquivos `.th2` que o Mapiah já carregou estão com problemas no disco, que é o que o Therion lê, um aviso acima da saída lista seus caminhos. O Therion pode falhar por causa deles, mas a execução começa mesmo assim. Os caminhos são texto selecionável, e uma lista longa pode ser rolada.

* Só são listados arquivos do projeto carregado que está sendo executado, e apenas os já carregados, expandindo-os na árvore do projeto ou abrindo-os em uma aba. O Mapiah não lê outros arquivos para procurar problemas.
* Nenhum aviso aparece quando você executa um arquivo de configuração que não é o projeto carregado, ou logo após escolher um projeto para executar, antes que ele seja carregado.
* Um arquivo corrigido no modo texto mas ainda não salvo continua listado, marcado com "(correção não salva)".
* A lista é obtida quando a caixa de diálogo abre. Depois que uma correção é salva, ou depois de corrigir um arquivo em outro lugar e recarregá-lo, a execução seguinte não o lista mais.

## Saída

O texto completo produzido pelo Therion durante a execução. Após o término, o arquivo de log do Therion é anexado, seguido dos horários de início e fim.

* As palavras **Warning** (aviso) e **Error** (erro) são destacadas em cores.
* A área de saída é rolável e seu texto pode ser selecionado.
* Clicar em um item da lista de problemas (veja abaixo) rola a saída até a linha correspondente.
* Um diagnóstico com arquivo do projeto e linha reconhecidos pode abrir essa aba de texto na linha indicada. Diagnósticos sem arquivo ou linha permanecem visíveis aqui, mas não podem ser mapeados para uma linha da árvore.

## Tempo decorrido

Mostra o tempo decorrido desde o início da execução. Atualiza ao vivo a cada segundo enquanto o Therion está executando e para quando a execução termina.

## Lista de problemas

Quando o Therion reporta avisos ou erros, eles aparecem como uma lista rolável abaixo da área de saída. Clicar em qualquer item rola a saída até aquela linha.

## Abrir arquivos gerados

Após uma execução, **Abrir arquivos gerados** abre os arquivos que essa execução gravou, cada um com o aplicativo padrão do seu sistema para o tipo dele: o mapa em PDF no seu leitor de PDF, o modelo `.lox` no Loch, e assim por diante.

* Os arquivos são as saídas dos comandos `export` do arquivo de configuração executado e dos arquivos de configuração que ele lê com `input`: o arquivo de `-o`/`-output` ou, quando não há, o nome padrão do Therion (`cave.pdf` para um mapa, `cave.lox` para um modelo…).
* Só são abertos os arquivos que esta execução gravou ou regravou. Um arquivo que sobrou de uma execução anterior, ou que esta execução não conseguiu gravar, não é aberto.
* Arquivos de log, como o `therion.log`, nunca são abertos, nem pastas, como a de uma exportação para shapefile.
* Com mais de 5 arquivos, o Mapiah os lista e pergunta antes de abri-los.
* Um arquivo que o sistema não consegue abrir, por exemplo por não haver aplicativo definido para o tipo dele, é informado na parte de baixo da janela; os outros são abertos mesmo assim.
* O botão fica desabilitado enquanto o Therion executa e após uma execução que não gravou nenhum arquivo; sua dica lista os arquivos que ele abre.

## Botões e atalhos de teclado

* **Abrir arquivos gerados** (teclado: **O**) — abre os arquivos que a última execução gravou, como descrito acima.
* **Reexecutar Therion** (teclado: **T**) — executa o Therion novamente com o mesmo THConfig e os parâmetros de execução atuais. Habilitado somente quando o Therion não está em execução.
* **Fechar** (teclado: **Escape**) — interrompe qualquer execução em andamento e fecha a caixa de diálogo.
* **Ctrl/Cmd+T** — quando nenhum projeto está carregado, abre um projeto e inicia o Therion. Não fica disponível para trocar de projeto depois que um projeto é carregado ou enquanto esta caixa de diálogo está ativa.

Os diagnósticos do compilador permanecem até que uma execução posterior os substitua; editar um arquivo, por si só, não comprova que o erro foi corrigido.
