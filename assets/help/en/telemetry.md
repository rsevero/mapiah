<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Telemetry — Anonymous Usage Data

If you agree, Mapiah sends anonymous data about how it is used. This helps decide what to improve first. Without your agreement, no usage data is collected.

## What is collected

One record for each day you use Mapiah, with:

| Field                           | Description                                            |
| ------------------------------- | ------------------------------------------------------ |
| Date                            | date on your computer (e.g. 2026-03-20)                |
| OS type                         | linux, macos, or windows                               |
| OS version                      | version text, as the operating system gives it         |
| Processor type                  | x64 (Intel or AMD) or arm64, as Mapiah was built for   |
| Linux distro                    | distribution name (Linux only, e.g. "Fedora Linux 43") |
| Window manager                  | desktop environment (Linux only, e.g. "KDE")           |
| Mapiah version                  | the version of Mapiah you are running                  |
| Package type                    | AppImage, AUR, deb, Flatpak, rpm, tar.xz, or Other     |
| `.th2` files (different)        | number of different `.th2` files opened that day       |
| `.th2` open count               | total number of times a `.th2` file was opened         |
| `.th2` time (minutes)           | total minutes with at least one `.th2` file open       |
| Configuration files (different) | number of different configuration files used           |
| Therion run count               | number of times Therion was run                        |
| Therion time (seconds)          | total seconds spent running Therion                    |

## What is NOT collected

* Your name, email or any account information
* Device identifiers, IP addresses or location
* File names or file paths
* The content of your files
* Anything that could identify you or your computer

## How to change your choice

1. Open the settings.
2. In the _Main_ section, turn _Share anonymous usage data_ on or off.
3. Click _Save & close_.

To see the first question again, click _Review telemetry details and consent_, below the setting.

When you turn it off, all the usage data stored on your computer is deleted at once.

## How the data is handled

During the day, the data stays on your computer. The record of a day is sent only after the day ends, when you use Mapiah again. If it can't be sent, Mapiah tries again every 15 minutes while it is open.

To count different files, Mapiah keeps their paths on your computer. It deletes them the first time you use Mapiah on a later day. The paths are never sent, only how many there are.

Each time you accept or refuse, Mapiah also tells the server at once. This only counts how many people accept and refuse, and has no identifying information.

## For experts

Mapiah is open source, so you can check exactly what it does. The code is in `lib/src/controllers/mp_telemetry_controller.dart` and `lib/src/widgets/mp_telemetry_consent_dialog.dart`.

The data is stored in Mapiah's internal settings file. It is sent with HTTPS POST requests to these addresses:

* The records: `https://api.mapiah.org/v1/telemetry`
* Each time someone accepts: `https://api.mapiah.org/v1/telemetry/opt-in`
* Each time someone refuses: `https://api.mapiah.org/v1/telemetry/opt-out`
