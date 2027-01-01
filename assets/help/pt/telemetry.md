<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Telemetria — Dados de uso anônimos

Se você concordar, o Mapiah envia dados anônimos sobre como ele é usado. Isso ajuda a decidir o que melhorar primeiro. Sem a sua concordância, nenhum dado de uso é coletado.

## O que é coletado

Um registro para cada dia em que você usa o Mapiah, com:

| Campo                                 | Descrição                                                   |
| ------------------------------------- | ----------------------------------------------------------- |
| Data                                  | Data no seu computador (ex.: 2026-03-20)                    |
| Tipo de SO                            | linux, macos ou windows                                     |
| Versão do SO                          | texto da versão, como o sistema operacional o informa       |
| Tipo de processador                   | x64 (Intel ou AMD) ou arm64, para o qual o Mapiah foi feito |
| Distribuição Linux                    | nome da distribuição (apenas Linux, ex.: "Fedora Linux 43") |
| Gerenciador de janelas                | ambiente de desktop (apenas Linux, ex.: "KDE")              |
| Versão do Mapiah                      | a versão do Mapiah que você está usando                     |
| Tipo de pacote                        | AppImage, AUR, deb, Flatpak, rpm, tar.xz ou Other           |
| Arquivos `.th2` (diferentes)          | número de arquivos `.th2` diferentes abertos naquele dia    |
| Aberturas de arquivos `.th2`          | total de vezes que um arquivo `.th2` foi aberto             |
| Tempo em arquivos `.th2` (minutos)    | total de minutos com pelo menos um arquivo `.th2` aberto    |
| Arquivos de configuração (diferentes) | número de arquivos de configuração diferentes usados        |
| Execuções do Therion                  | número de vezes que o Therion foi executado                 |
| Tempo no Therion (segundos)           | total de segundos gastos executando o Therion               |

## O que NÃO é coletado

* Seu nome, e-mail ou qualquer informação de conta
* Identificadores de dispositivo, endereços IP ou localização
* Nomes ou caminhos de arquivos
* O conteúdo dos seus arquivos
* Qualquer coisa que possa identificar você ou o seu computador

## Como mudar a sua escolha

1. Abra as configurações.
2. Na seção _Principal_, ligue ou desligue _Compartilhar dados de uso anônimos_.
3. Clique em _Salvar e fechar_.

Para ver de novo a pergunta inicial, clique em _Revisar detalhes de telemetria e consentimento_, abaixo da configuração.

Quando você desliga, todos os dados de uso guardados no seu computador são apagados na hora.

## Como os dados são tratados

Durante o dia, os dados ficam no seu computador. O registro de um dia só é enviado depois que o dia termina, quando você usa o Mapiah de novo. Se ele não puder ser enviado, o Mapiah tenta de novo a cada 15 minutos enquanto está aberto.

Para contar arquivos diferentes, o Mapiah guarda os caminhos deles no seu computador. Ele os apaga na primeira vez que você usa o Mapiah em um dia posterior. Os caminhos nunca são enviados, só quantos são.

Cada vez que você aceita ou recusa, o Mapiah também avisa o servidor na hora. Isso só conta quantas pessoas aceitam e recusam, e não tem nenhuma informação que identifique você.

## Para especialistas

O Mapiah é de código aberto, então você pode conferir exatamente o que ele faz. O código está em `lib/src/controllers/mp_telemetry_controller.dart` e `lib/src/widgets/mp_telemetry_consent_dialog.dart`.

Os dados são guardados no arquivo interno de configurações do Mapiah. Eles são enviados com solicitações HTTPS POST para estes endereços:

* Os registros: `https://api.mapiah.org/v1/telemetry`
* Cada vez que alguém aceita: `https://api.mapiah.org/v1/telemetry/opt-in`
* Cada vez que alguém recusa: `https://api.mapiah.org/v1/telemetry/opt-out`
