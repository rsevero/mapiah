<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Portuguese translation glossary

The Portuguese texts of Mapiah (`lib/l10n/intl_pt.arb`, the Portuguese help pages in `assets/help/pt/`, `auxiliary/install_instructions/installation_pt.md` and `README.pt.md`) use one Portuguese term for each concept. Add a term here before using it, and change it everywhere at once.

Mapiah's Portuguese is Brazilian Portuguese: _arquivo_, _salvar_, _tela_, not _ficheiro_, _guardar_, _ecrã_.

## Rules

* Address the user as _você_. Prefer short sentences and everyday words: many users are cavers who know surveying, not computing.
* Buttons, menu entries and undo descriptions use the infinitive: _Adicionar ponto_. Instructions to the user use the imperative: _Selecione um tipo_, _Digite um nome_.
* Use sentence case: _Salvar como_, not _Salvar Como_. This includes symbol names: _Coluna com cortinas_.
* Therion keywords, file names, file extensions and option values stay as they are in the files: `survey`, `scrap`, `centreline`, `equate`, `fix`, `cs`, `thconfig`, `l-size`.
* A label quoted in a help page is the label of the interface, character by character.
* Typography: quotes are "…" (straight double quotes, as in the rest of the interface).
* Keys keep their English names, as printed on Brazilian keyboards: _Shift_, _Esc_, _Del_, _Enter_, _Ctrl_, _Alt_. The exception is _Espaço_ (Space).
* In plurals, Portuguese uses the `one` form only for 1, so it can show a fixed `1`; 0 uses `other`.

## Surveying and Therion

| English | Portuguese | Note |
|---|---|---|
| area | área | |
| area border | borda de área | |
| centreline | poligonal | `centreline` when it means the Therion command |
| default button | botão padrão | the button of a dialog that Enter presses |
| equate (stations) | equiparar (bases) | `equate` when it means the Therion command |
| extended elevation | perfil retificado | |
| fix (a station) | fixar (uma base) | `fix` when it means the Therion command |
| ID, IDs | ID, IDs | not _id_; `-id` when it means the option |
| join | juntar | `join` when it means the Therion command |
| line | linha | |
| line point | ponto de linha | |
| end point | ponto final | a line point, told apart from the control points |
| end (of a line) | extremidade | its first or last point |
| passage | passagem | as in _Altura da passagem_ |
| plan | planta baixa | |
| point | ponto | |
| projected elevation | perfil projetado | |
| projection | projeção | |
| scrap | croqui | `scrap` when it means the Therion command |
| shot | visada | |
| sketch | esboço | the image under the drawing, not the scrap |
| station | base | the everyday term of Brazilian cavers, not _estação_ |
| survey | topografia | `survey` when it means the Therion command, as in the project tree |
| to survey, surveyed | topografar, topografado | |

## Mapiah

| English | Portuguese | Note |
|---|---|---|
| autocomplete | autocompletar | |
| backup | backup | _salvar_ is for saving a file |
| branch (git) | branch | the git term, kept in English as _commit_ is; only in the About dialog |
| broken file | arquivo com problemas | |
| build mode | modo de compilação | its values, `debug`, `profile` and `release`, are Flutter's names and stay in English |
| commit (git) | commit | the git term, kept in English; only in the About dialog of development builds |
| by folder, by project structure (the project tree) | por pasta, pela estrutura do projeto | |
| canvas | área de desenho | not _canvas_ |
| configuration file (of Therion) | arquivo de configuração | not _THConfig_; `thconfig` only for a file with that name |
| control point | ponto de controle | |
| development build | versão de desenvolvimento | a debug or profile build, run from a checkout |
| delete, remove (an element) | apagar | _remover_ for taking something out of a list or a selection, such as an option, a station, an image; a scrap is an element: _Apagar croqui_ |
| discard | descartar | |
| encoding | codificação | `encoding` when it means the Therion command |
| file manager | gerenciador de arquivos | not _explorador de arquivos_ |
| find | localizar | _pesquisar_ for the search across files |
| folder | pasta | not _diretório_ |
| free software | software livre | |
| freehand line | linha à mão livre | |
| installer (of Mapiah, on Windows) | instalador | |
| junk lines | linhas inúteis | |
| issue (on GitHub) | issue | GitHub's term, kept in English; _problema_ for the bug or difficulty itself |
| loupe | lupa | |
| overview ruler | régua de visão geral | the strip at the right edge of the text editor that stands for the whole file |
| menu bar (of macOS) | barra de menus | |
| merge (areas) | mesclar | |
| pan | mover a vista | |
| project tree | árvore do projeto | |
| redo | refazer | |
| release (of Mapiah) | versão | as in _Versão {releaseName}_; _lançamentos do Mapiah_ for the GitHub releases page |
| reload | recarregar | |
| reverse (a line) | inverter | |
| run (Therion) | executar, execução | |
| save | salvar | |
| settings | configurações | |
| snap | ajuste, ajustar | _ângulo preferencial_ for the snap angle |
| split | dividir | |
| text mode | modo texto | |
| toggle | alternar | |
| undo | desfazer | |
| zoom in, zoom out | aproximar, afastar | |
| zoom rectangle | retângulo de zoom | not _janela de seleção_, the one that selects, nor _área_, the element |
