# Flexi-HAL A7 firmware with networking on the W5500 chip

This is the stock grblHAL firmware for Expatria's Flexi-HAL A7 (STM32F446) with one change: Ethernet runs on the
W5500 chip's own TCP/IP instead of the lwIP library. That gives back **about 30 KB of RAM** on a board that has 128 KB.

Everything else is as Expatria ships it: the same pins, plugins, build variants, motion settings, E-stop, door and probe
protection. Turn the change off and you get the original networking back.

> **Not yet tried on a board.** All 17 variants compile, and the checks below were done on the code and the built files.
> The networking code has run on an A7 inside another firmware (spool-motioncore), but this version and these files have not.
> Until that test is done, treat them as a preview.

## Why

The stock firmware uses the W5500 as a plain network card and does all the TCP/IP work in the microcontroller. lwIP needs
a heap, a packet pool and buffers for that, about a quarter of the A7's RAM. The W5500 can do TCP/IP itself: it has 8
connections and 32 KB of its own memory. This firmware lets it.

## What you get

| Variant | RAM, stock | RAM, here | RAM saved | Flash, stock | Flash, here |
|---|---:|---:|---:|---:|---:|
| [`ygang_eth_sd_prb_4x`](firmware/FLEXI_HAL_YGANG_ETH_SD_PRB_4X_20260225_220226_W5500NET.uf2) | 74,052 | 43,768 | **30,284** | 353,920 | 328,376 |
| [`printnc_eth_sd`](firmware/FLEXI_HAL_PRINTNC_ETH_SD_20260225_220226_W5500NET.uf2) | 74,504 | 44,236 | **30,268** | 352,104 | 326,568 |
| [`printnc_eth_sd_4x`](firmware/FLEXI_HAL_PRINTNC_ETH_SD_4X_20260225_220226_W5500NET.uf2) | 74,080 | 43,800 | **30,280** | 354,064 | 328,520 |
| [`ygang_eth_sd_prb`](firmware/FLEXI_HAL_YGANG_ETH_SD_PRB_20260225_220226_W5500NET.uf2) | 73,956 | 43,692 | **30,264** | 351,632 | 326,096 |
| [`3axis_eth_sd_prb`](firmware/FLEXI_HAL_3AXIS_ETH_SD_PRB_20260225_220226_W5500NET.uf2) | 73,816 | 43,536 | **30,280** | 350,952 | 325,416 |
| [`4axis_eth_sd_prb`](firmware/FLEXI_HAL_4AXIS_ETH_SD_PRB_20260225_220226_W5500NET.uf2) | 73,964 | 43,680 | **30,284** | 353,496 | 327,952 |
| [`4axis_eth_sd_prb_door`](firmware/FLEXI_HAL_4AXIS_ETH_SD_PRB_DR_20260225_220226_W5500NET.uf2) | 73,992 | 43,712 | **30,280** | 353,640 | 328,096 |
| [`5axis_eth_sd_prb`](firmware/FLEXI_HAL_5AXIS_ETH_SD_PRB_20260225_220226_W5500NET.uf2) | 74,308 | 44,044 | **30,264** | 354,696 | 329,160 |
| [`xgang_ygang_eth_sd_prb`](firmware/FLEXI_HAL_XGANG_YGANG_ETH_SD_PRB_20260225_220226_W5500NET.uf2) | 74,044 | 43,772 | **30,272** | 351,856 | 326,312 |
| [`xgang_eth_sd_prb`](firmware/FLEXI_HAL_XGANG_ETH_SD_PRB_20260225_220226_W5500NET.uf2) | 73,956 | 43,692 | **30,264** | 351,640 | 326,104 |
| [`5axis_billmill_jerk`](firmware/FLEXI_HAL_5AXIS_billmill_jerk_20260225_220226_W5500NET.uf2) | 71,852 | 41,580 | **30,272** | 355,584 | 330,048 |
| [`3axis_billmill`](firmware/FLEXI_HAL_3AXIS_billmill_nojerk_20260225_220226_W5500NET.uf2) | 72,720 | 42,436 | **30,284** | 361,840 | 336,288 |
| [`5axis_billmill`](firmware/FLEXI_HAL_5AXIS_billmill_nojerk_20260225_220226_W5500NET.uf2) | 73,280 | 43,004 | **30,276** | 365,440 | 339,896 |
| [`printnc`](firmware/FLEXI_HAL_PRINTNC_20260225_220226.uf2) | 30,476 | 30,476 | no change | 267,736 | 267,736 |
| [`3axis_prb`](firmware/FLEXI_HAL_3AXIS_PRB_20260225_220226.uf2) | 30,316 | 30,316 | no change | 267,132 | 267,132 |
| [`4axis_prb`](firmware/FLEXI_HAL_4AXIS_PRB_20260225_220226.uf2) | 30,448 | 30,448 | no change | 269,460 | 269,460 |
| [`5axis_prb`](firmware/FLEXI_HAL_5AXIS_PRB_20260225_220226.uf2) | 30,800 | 30,800 | no change | 270,664 | 270,664 |

RAM and flash are what the linker reports, in bytes. The chip has 131,072 bytes of RAM and 458,752 bytes of flash after
the bootloader. RAM not used here is left for the heap and the stack.

The four variants without Ethernet don't use the change. Their firmware is byte for byte the same as stock.

## What works, and what doesn't

| | Stock | Here |
|---|---|---|
| Telnet | yes | yes |
| Websocket | yes | yes |
| FTP to the SD card | yes | yes, one client at a time |
| Static address, and handing an address to a PC plugged straight in | yes | yes, and `$795=0` turns the address server off |
| DHCP (`$301=1`) | yes | yes |
| AutoIP (`$301=2`) | listed | treated as DHCP |
| Ping | yes | yes, answered by the chip |
| WebUI, HTTP, WebDAV, mDNS, SSDP, MQTT, Modbus TCP | not in Expatria's A7 builds | not supported: the build stops with an error if you turn one on |

Two settings are new. `$795` is the address server on a static address (on, as stock does it): **turn it off if the board
is on a normal network with a router**, because two address servers on one network cause trouble. `$796` is a DNS server
for a static address (none by default).

`$NETW`, `$NETX` and `$NETS` print network counters, for fault finding.

## Installing

1. **Save your settings.** Send `$$` and keep the answer. They should survive: the change adds its two settings after all
   the others and moves none of them. That is from reading the code, not from a test, so keep the copy.
2. Pick the file for your machine in [`firmware/`](firmware). Use the same variant you run now. Files with the change end in `_W5500NET`.
3. Put the board in its bootloader: send `$UF2`, or double-press reset. A USB drive appears.
4. Copy the `.uf2` file onto that drive. The board restarts by itself.
5. Send `$I`. You should see `[PLUGIN:W5500 sockets network v1.0]`. Compare `$$` with your copy.

**To go back**, flash your old `.uf2` the same way.

## Building it yourself

You need [PlatformIO](https://platformio.org) (tested with 6.2.0, on Linux) and Python 3.

```sh
./build_all.sh                                    # every variant, into firmware/
./build_all.sh f446re_flexi_cnc_printnc_eth_sd    # one
```

To get Expatria's original networking, set `NET_W5500_SOCKETS=0` in `platformio.ini`.

## What was changed

- **`Src/net_w5500.c` and `Inc/net_w5500.h`**: the new networking.
- **`Src/driver.c`**: starts it in place of the stock one (three places and an include).
- **`platformio.ini`**: `NET_W5500_SOCKETS=1`.
- **`rgb/status_light.c`**: one duplicate function removed. Expatria's source points at a version of this plugin that was
  never published. The newest published one doesn't compile with the rest without this. Your status lights may differ
  slightly from Expatria's own release for the same reason.
- `build_all.sh`, `firmware/`, this file and [`SOURCES.md`](SOURCES.md).

grblHAL's core is untouched. `git log` has each step on its own, starting from the unmodified source.

## What has been checked

- All 17 stock variants were built first, without the change, then all 17 with it.
- No lwIP code is left in the Ethernet builds.
- Every other plugin reserves its place in the settings before this code does, so none of them moves.
- **The SD card and the network share one bus.** The stock card driver finishes each transfer without letting anything
  else run, and all the network code runs in the same foreground loop, so neither can cut into the other.
- FTP refuses file commands while a job runs from the card, as stock does.
- Every `.uf2` starts at 0x08010000, after the bootloader, and is marked for the STM32F4.

Still to do on a real A7: start-up, settings kept across the flash, telnet, websocket, FTP, DHCP, and a job from the SD
card with a network client connected.

## Credits and licence

grblHAL is by Terje Io and contributors. The A7 board, its driver and several plugins are by Expatria Technologies.
The W5500 register access is WIZnet's ioLibrary. The W5500 networking here is by bisonactual.

GNU General Public License v3 or later: see [`COPYING`](COPYING). Some folders carry their own licence files.
This is not an official Expatria or grblHAL release.
