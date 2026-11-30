# Automato

Hardware and firmware for a greenhouse / plant-care controller. The board runs on an ESP32-C6, keeps a local control loop and a Norwegian web UI, and can also talk to the Automato cloud and to a local Home Assistant MQTT broker.


![3D render of the Automato v1.0 controller board](docs/images/automato-pcb.png)


This GitHub repository contains the KiCad designs and pulls in the firmware as a Git submodule. There is no existing README at the repository root besides this file; the firmware has its own, longer guide in [`firmware/README.md`](firmware/README.md).

## Repository layout

```
.
├── hardware/
│   ├── automato/      Controller PCB (silkscreen: "automato v1.0")
│   └── growLight/     24 V LED grow-light PCB
├── firmware/          ESP-IDF firmware (Git submodule)
├── LICENSE            MIT
└── .gitmodules
```

The firmware submodule is [`gitlab.com:Teodor-NA/automatoesp.git`](https://gitlab.com/Teodor-NA/automatoesp). It in turn depends on three component submodules (`espcpptools`, `espwebserver`, `json-lib`) from the same GitLab namespace. Clone or update with `--recurse-submodules`, or the `firmware/components/` directories will be empty and the firmware will not build.

The firmware currently checked out in this clone is version **1.3.0** (`PROJECT_VER` in `firmware/CMakeLists.txt`), built for **ESP-IDF 6.1.x** and **ESP32-C6**.

## Features

From the firmware in `firmware/`:

- Local control loop at about 1 Hz, with watering and time-of-day controllers
- Local web UI and Wi-Fi setup captive portal (pages in Norwegian, `lang="nb"`)
- I/O configuration per PCB revision (`1.0` and `1.1`), stored on LittleFS
- Sensors: capacitive moisture (ADC), AHT20 temperature/humidity, and VEML7700 light, on I2C
- Outputs: named relays and “motor” drivers (used for pumps in the example config)
- MQTT 3.1.1 to the Automato cloud (`mqtt.auto-mato.no:8883` over TLS by default)
- Optional second MQTT client for Home Assistant discovery (see [`firmware/docs/home-assistant.md`](firmware/docs/home-assistant.md))
- OTA updates from an HTTPS URL or a local upload, with rollback
- Factory identity and claim codes in a separate `factory_nvs` partition

Heating and cooling controller types appear in an enum in the firmware headers, but they are not implemented in the sources.

## Hardware

Both boards are KiCad 10 projects (2-layer, 1.6 mm). Fabrication outputs live under each project’s `production/` folder. There is no KiCad project in this repository for firmware PCB revision **1.1**.

### Controller board (`hardware/automato`)

Silkscreen: **automato v1.0**. Outline **100 × 90 mm**, four M3 mounting holes (3.2 mm), four fiducials.

- MCU: **ESP32-C6-DEVKITC-1-N8** development board, socketed as a module
- Power: barrel jack (J12) onto a rail named `+12V`, a **12V Bypass** header (J13), a SMAJ16CA TVS, a HY12P03C2 P-MOSFET in the input path, and a Traco **TSR2-2450N** regulator that produces 5 V. 3.3 V comes from the DevKit
- Two Omron **G5Q-1A-DC5** SPST-NO relays, with Phoenix MKDS 5.08 mm terminal blocks (J8, J9)
- Four low-side **AO3400A** MOSFET outputs with SS34 catch diodes and Phoenix 5.08 mm terminal blocks, labelled Motor 1–4 (J1, J2, J4, J3)
- Four 3-pin 2.54 mm servo headers (signal, 5 V, GND)
- One JST PH 4-pin I2C connector (J6): GND, 3.3 V, SDA, SCL
- Two switch/input terminal blocks, SW1 and SW2

GPIO connections on this v1.0 carrier, from the PCB nets to the DevKit pins:

| Board net / function | GPIO | Connector |
| --- | --- | --- |
| Relay 1 (`RELAY_1`) | 14 | J8 |
| Relay 2 (`RELAY_2`) | 1 | J9 |
| Motor 1 | 21 | J1 |
| Motor 2 | 20 | J2 |
| Motor 3 | 19 | J4 |
| Motor 4 | 18 | J3 |
| Servo 1–4 | 23, 22, 2, 3 | J5, J7, J10, J11 |
| SW1, SW2 | 4, 5 | J14, J15 |
| I2C SDA, SCL | 6, 7 | J6 |

The firmware drives a WS2812 status LED on **GPIO 8** (the DevKit onboard RGB LED). Hold the DevKit **BOOT** button (GPIO 9) for 5 seconds to reopen the Wi-Fi setup hotspot. Those two pins are left unconnected on the carrier, as are the USB-JTAG pins (GPIO 12/13).

This v1.0 PCB has no dedicated moisture-sensor headers. The firmware 1.0 defaults still define two moisture channels on GPIO 3 and 2, which this carrier already uses for Servo 4 and Servo 3. The current firmware also does not reference the servo headers or the SW1/SW2 inputs.

Firmware default pin maps (what a fresh device will use, from `firmware/config/pcb-1.0/io.json` and `pcb-1.1/io.json`) are not identical to the v1.0 silkscreen names:

| Output in firmware | PCB 1.0 default GPIO | PCB 1.1 default GPIO |
| --- | --- | --- |
| Relay 1 / Relay 2 | 1 / 14 | 14 / 22 |
| Motor 1 / 2 | 21 / 20 | 21 / 20 |
| Motor 3 / 4 | 19 / 18 | 16 / 17 |

On the v1.0 board, the nets named `RELAY_1` and `RELAY_2` are GPIO 14 and 1, which is the reverse of the firmware 1.0 default names. Check this when wiring loads. Firmware 1.1 also moves Motor 3/4 and Relay 2, and places five moisture inputs on GPIO 0–4; that carrier is described in the firmware profiles but is not in `hardware/`.

The firmware build is configured for **4 MB flash** (`CONFIG_ESPTOOLPY_FLASHSIZE_4MB` and a 4 MiB partition table). The module drawn on the schematic is an **ESP32-C6-DEVKITC-1-N8**, which is an 8 MB part. Confirm the flash size of the module you actually fit before flashing the partition table.

### Grow-light board (`hardware/growLight`)

![3D render of the Automato 24 V grow-light board](docs/images/growlight-pcb.png)

Outline **100 × 100 mm**. A 24 V LED panel:

- 42 white and 9 deep-red 2835 LEDs
- Schematic note: “HLG-150H-24AB or normal 24V dc power supply”
- JST PH 2.0 connector plus four solder-wire pads
- Paste-stencil sources (OpenSCAD, STL, DXF) under `hardware/growLight/stencil/`

There is no firmware in this repository for the grow-light board itself. The example time controller in the firmware is named “Vekstlys (eksempel)” and is set to drive `Relay 1`, but the wiring between the two boards is not documented here. On the PCB, resistor R7 is valued **28 R**; the schematic shows **27 R**.

## Requirements

**Hardware**

- KiCad 10 to open the projects under `hardware/`

**Firmware** (see [`firmware/README.md`](firmware/README.md) for the full procedure)

- ESP-IDF **v6.1.x** (the component manifest requires `>=6.1,<6.2`; verified with v6.1.0). The devcontainer uses `espressif/idf:v6.1`
- An ESP32-C6 board (USB serial is usually `/dev/ttyACM0`)
- Git submodule access to the GitLab firmware and component repositories

Activate 6.1, then do not reuse a CMake cache from another IDF version:

```sh
# EIM install, or: . "$IDF_PATH/export.sh" with IDF_PATH pointing at 6.1
. "$HOME/.espressif/tools/activate_idf_v6.1.sh"
idf.py --version
```

## Getting the sources

```sh
git clone --recurse-submodules git@github.com:Kjelland86/Automato.git
cd Automato
```

If the repository is already cloned:

```sh
git submodule update --init --recursive
```

## Build, flash, and run

Work in the `firmware/` directory. The commands below follow the firmware README; that file is the authority for flashing modes, partitions, and provisioning.

```sh
cd firmware
idf.py --version
idf.py -B build-idf61 -D IDF_TARGET=esp32c6 build
idf.py -B build-idf61 size
```

| What you want | Command |
| --- | --- |
| Update the app only (keeps Wi-Fi, settings, LittleFS, identity) | `tools/flash.sh --app -p /dev/ttyACM0` |
| Full install on a new board (erases NVS, table, app, LittleFS; keeps `factory_nvs`) | `tools/flash.sh --full -p /dev/ttyACM0` |
| Web UI and config only | `idf.py -p /dev/ttyACM0 storage-flash` |

`tools/flash.sh --full` asks you to type `ja` before it erases (or pass `-y`). Use `-B build-idf61` if you built into that directory. `tools/flash.sh --dry-run` prints the esptool commands without touching a board.

Every build produces a LittleFS image from `firmware/config/` and `firmware/www/`. It never copies `wifi.json`, and it refuses a config file that contains a password field. A full install therefore starts the open setup hotspot `Automato-XXXX`.

Factory identity (`device_id`, MQTT secret, claim code, optional `pcb_rev`) is written only by the provisioning tools, not by a normal flash. See the **Factory provisioning** section in [`firmware/README.md`](firmware/README.md). Do not put factory tokens or device secrets in this repository.

## Configuration

On the device, settings live on LittleFS (`/littlefs/...`):

| File | Role |
| --- | --- |
| `config/config.json` | Cloud MQTT enable, host, port, TLS, telemetry interval, timezone |
| `config/io.json` | Named analog inputs and digital outputs (migrated from older split files) |
| `config/controllers.json` | Watering and time controllers |
| `config/wifi.json` | Wi-Fi credentials (gitignored; set from the setup page) |
| `config/ha.json` | Home Assistant MQTT settings (password stored in NVS, not in this file) |
| `www/` | Local web UI |

Defaults in the repo:

- `firmware/config/config.json` — cloud on, `mqtt.auto-mato.no:8883`, TLS, 30 s telemetry, timezone `CET-1CEST,M3.5.0,M10.5.0`
- `firmware/config/pcb-1.0/io.json` and `pcb-1.1/io.json` — per-revision pin maps and default sensors
- `firmware/config/controllers.json` — two disabled examples: a watering controller (“Tomat”) on Motor 1, and a time controller (“Vekstlys”) on Relay 1, on 07:00–21:00

If no network is stored, or the stored network cannot be joined, the board starts an open setup AP named `Automato-XXXX` and serves `http://192.168.4.1/`. After a successful join the AP stops. Credentials are edited on that page or from the local **Sky** tab; they are not shown in the UI or in serial logs.

The PCB revision is stored in `factory_nvs` (`pcb_rev` = `1.0` or `1.1`). A board without the key uses the 1.0 defaults.

## Usage

### Local UI

The device web UI (`firmware/www/`, title “Automato · Enheten din”) is served from LittleFS once the board is on the network, or from the setup AP at `http://192.168.4.1/`. From there you can watch sensors, toggle outputs, edit controllers, configure cloud and Home Assistant, and upload an OTA image. The HTTP endpoints used by the page (for example `setRelay`, `getControllerData`, `setControllerData`, `saveController`, `getIoConfigStatus`, `resetIoConfig`) are posted to the device; they are not a documented public REST API beyond what the firmware README describes.

### Cloud MQTT

When a factory identity is present and cloud is enabled, the device uses MQTT 3.1.1, QoS 1, clean session off, against the host in `config.json`.

| Topic | Use |
| --- | --- |
| `automato/<id>/status` | Retained `{"online":true/false}` (birth and last will) |
| `automato/<id>/telemetry` | Periodic JSON (default every 30 s), and on output or controller-status changes |
| `automato/<id>/cmd` | Commands: `set_output`, `set_relay`, `update_controller_field`, `ota` |
| `automato/<id>/claim` | Website claim code, published from the local UI |

`<id>` is the factory device id (`atm_` plus 8 hex characters). It is also the MQTT client id and username. The MQTT password is the factory secret and is never exposed by the local UI.

Point the device at another broker from the Sky tab (or by editing `config.json`). Port 1883 with TLS off is the shape for a local plain broker; 8883 with TLS on is the production shape. TLS uses the ESP-IDF certificate bundle.

A live-broker helper is `firmware/tools/cloud_mqtt_check.py` (needs `DEVICE_ID` and `DEVICE_SECRET` in the environment). Details are in the firmware README.

### Home Assistant

A second MQTT client can publish MQTT discovery to a local Home Assistant broker. Setup, entities, and topics are documented in [`firmware/docs/home-assistant.md`](firmware/docs/home-assistant.md). Home Assistant can switch outputs; controller settings stay on the local page and in the cloud.

### OTA

The firmware reports version 1.3.0 and the ELF SHA-256 in telemetry and on the Sky page. An update is started either by an MQTT `ota` command with an HTTPS URL and SHA-256, or by uploading a `.bin` on the local Sky tab (`POST /ota/upload`). The image is checked (project name must be `automato`) before the boot partition is switched. Rollback is enabled: the new app is marked valid only after Wi-Fi and MQTT are both connected. Cloud-side OTA hosting is a design only; see [`firmware/docs/ota-cloud.md`](firmware/docs/ota-cloud.md).

## Development and testing

Firmware host tests (no board required for most of them):

```sh
cd firmware
bash tools/run_host_tests.sh
```

That script builds C++ checks for command parsing, telemetry, controllers, I/O migration and PCB profiles, and also runs the provisioning and flash-script checks. Activate ESP-IDF first if you want the NVS-image tests; otherwise those are skipped.

`firmware/tools/check_pcb_config.py` validates the PCB default `io.json` files against the same GPIO allow-lists the firmware uses. The storage-image build runs this check.

There are no automated tests for the KiCad projects in this repository. A suggested on-hardware checklist is in the **Hardware test** section of [`firmware/README.md`](firmware/README.md).

Optional helper: `firmware/tools/bridge.py` forwards MQTT messages into InfluxDB. It is configured only through environment variables (`MQTT_HOST`, `MQTT_USERNAME`, `INFLUX_HOST`, and so on).

## License

The contents of this repository are released under the MIT License. See [LICENSE](LICENSE) (Copyright (c) 2026 Kjelland86). The firmware submodule may carry its own notices; this clone does not include a separate `firmware/LICENSE`.
