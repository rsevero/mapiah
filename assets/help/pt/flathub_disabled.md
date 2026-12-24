<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Atualização disponível

Há versões mais novas do Mapiah, mas não no Flathub. Esta versão, do Flathub, não é mais atualizada.

Para mudar para a versão atual, execute estes comandos em um terminal:

```
# Remova esta versão do Mapiah.
flatpak remove io.github.rsevero.mapiah
# Instale a versão mais recente do Mapiah do repositório oficial.
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
```

Veja também a página do [Mapiah no Flathub](https://flathub.org/apps/details/io.github.rsevero.mapiah).

## Por que o Mapiah saiu do Flathub

* **Tamanho**: o Flathub exigia que o Mapiah incluísse o Therion e tudo de que ele precisa. O pacote passou de cerca de 14 MB para mais de 950 MB.
* **Velocidade**: o Therion incluído é muito mais lento que um instalado no seu computador.
* **Trabalho**: cada nova versão demorava muito para ser compilada, com muitos passos manuais.
