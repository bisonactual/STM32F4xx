# Flexi-HAL A7 firmware: networking on the W5500 chip, and hardware floating point

This is the stock grblHAL firmware for Expatria's Flexi-HAL A7 (STM32F446) with two changes:

1. **Ethernet runs on the W5500 chip's own TCP/IP** instead of the lwIP library. That gives back **about 30 KB of RAM** on
   a board that has 128 KB.
2. **Floating point runs on the processor's own unit** (FPU) instead of in software.

Everything else is as Expatria ships it: the same pins, plugins, build variants, motion settings, E-stop, door and probe
protection. Each change can be turned off on its own.

> **Bench tested, not machine tested.** All 17 variants have been started on a real A7 with nothing else connected, and answer over
> USB. Only `printnc_eth_sd` has also been through the full USB and Ethernet tests. Nothing has driven a machine. Treat it as a preview.

## Why

**Networking.** The stock firmware uses the W5500 as a plain network card and does all the TCP/IP work in the
microcontroller. lwIP needs a heap, a packet pool and buffers for that, about a quarter of the A7's RAM. The W5500 can do TCP/IP itself: it has 8
connections and 32 KB of its own memory. This firmware lets it.

**Floating point.** The STM32F446 has an FPU, and the driver's STM32CubeIDE project uses it. PlatformIO, which makes the
A7 builds, needs to be told, and the stock `platformio.ini` doesn't: the stock images contain no FPU instruction at all.
grblHAL plans its motion in floating point. In spool-motioncore's planner, measured on an A7, the same work took about a
ninth of the time with the FPU. How much stock grblHAL gains hasn't been measured: reading a file
from the SD card in check mode, which plans no motion, runs at the same speed either way (about 7,000 lines a second). The FPU does single precision, which
is what grblHAL uses nearly everywhere; double precision stays in software.

## What you get

| Variant | RAM, stock | RAM, here | RAM saved | Flash, stock | Flash, here |
|---|---:|---:|---:|---:|---:|
| [`ygang_eth_sd_prb_4x`](firmware/FLEXI_HAL_YGANG_ETH_SD_PRB_4X_20260225_220226_W5500NET_HF.uf2) | 74,052 | 43,776 | **30,276** | 353,920 | 327,376 |
| [`printnc_eth_sd`](firmware/FLEXI_HAL_PRINTNC_ETH_SD_20260225_220226_W5500NET_HF.uf2) | 74,504 | 44,244 | **30,260** | 352,104 | 325,520 |
| [`printnc_eth_sd_4x`](firmware/FLEXI_HAL_PRINTNC_ETH_SD_4X_20260225_220226_W5500NET_HF.uf2) | 74,080 | 43,808 | **30,272** | 354,064 | 327,512 |
| [`ygang_eth_sd_prb`](firmware/FLEXI_HAL_YGANG_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 73,956 | 43,700 | **30,256** | 351,632 | 325,296 |
| [`3axis_eth_sd_prb`](firmware/FLEXI_HAL_3AXIS_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 73,816 | 43,544 | **30,272** | 350,952 | 324,584 |
| [`4axis_eth_sd_prb`](firmware/FLEXI_HAL_4AXIS_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 73,964 | 43,688 | **30,276** | 353,496 | 326,952 |
| [`4axis_eth_sd_prb_door`](firmware/FLEXI_HAL_4AXIS_ETH_SD_PRB_DR_20260225_220226_W5500NET_HF.uf2) | 73,992 | 43,720 | **30,272** | 353,640 | 327,088 |
| [`5axis_eth_sd_prb`](firmware/FLEXI_HAL_5AXIS_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 74,308 | 44,052 | **30,256** | 354,696 | 328,144 |
| [`xgang_ygang_eth_sd_prb`](firmware/FLEXI_HAL_XGANG_YGANG_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 74,044 | 43,780 | **30,264** | 351,856 | 325,512 |
| [`xgang_eth_sd_prb`](firmware/FLEXI_HAL_XGANG_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 73,956 | 43,700 | **30,256** | 351,640 | 325,304 |
| [`5axis_billmill_jerk`](firmware/FLEXI_HAL_5AXIS_billmill_jerk_20260225_220226_W5500NET_HF.uf2) | 71,852 | 41,588 | **30,264** | 355,584 | 329,032 |
| [`3axis_billmill`](firmware/FLEXI_HAL_3AXIS_billmill_nojerk_20260225_220226_W5500NET_HF.uf2) | 72,720 | 42,444 | **30,276** | 361,840 | 335,512 |
| [`5axis_billmill`](firmware/FLEXI_HAL_5AXIS_billmill_nojerk_20260225_220226_W5500NET_HF.uf2) | 73,280 | 43,012 | **30,268** | 365,440 | 338,904 |
| [`printnc`](firmware/FLEXI_HAL_PRINTNC_20260225_220226_HF.uf2) | 30,476 | 30,476 | none | 267,736 | 266,176 |
| [`3axis_prb`](firmware/FLEXI_HAL_3AXIS_PRB_20260225_220226_HF.uf2) | 30,316 | 30,316 | none | 267,132 | 265,572 |
| [`4axis_prb`](firmware/FLEXI_HAL_4AXIS_PRB_20260225_220226_HF.uf2) | 30,448 | 30,448 | none | 269,460 | 267,692 |
| [`5axis_prb`](firmware/FLEXI_HAL_5AXIS_PRB_20260225_220226_HF.uf2) | 30,800 | 30,800 | none | 270,664 | 268,880 |

RAM and flash are what the linker reports, in bytes. The chip has 131,072 bytes of RAM and 458,752 bytes of flash after
the bootloader. RAM not used here is left for the heap and the stack.

Which change does what:

- **RAM:** all of the saving comes from the networking. Hardware floating point changes no RAM figure.
- **Flash:** about 25 KB of the saving comes from the networking, and 1.6 to 1.8 KB from hardware floating point.
- **Speed:** any gain in motion planning comes from hardware floating point.

The last four variants have no Ethernet, so they only get the floating point change.

## What works, and what doesn't

| | Stock | Here |
|---|---|---|
| Telnet | yes | yes |
| Websocket | yes | yes |
| FTP to the SD card | yes | yes, one client at a time. An upload that breaks off is deleted, and the file it was to replace stays |
| Static address, and handing an address to a PC plugged straight in | yes | yes, and `$795=0` turns the address server off |
| DHCP (`$301=1`) | yes | yes |
| AutoIP (`$301=2`) | listed | treated as DHCP |
| Ping | yes | yes, answered by the chip |
| WebUI, HTTP, WebDAV, mDNS, SSDP, MQTT, Modbus TCP | not in Expatria's A7 builds | not supported: the build stops with an error if you turn one on |

Two settings are new. `$795` is the address server on a static address (on, as stock does it): **turn it off if the board
is on a normal network with a router**, because two address servers on one network cause trouble. `$796` is a DNS server
for a static address (none by default).

`$NETW`, `$NETX` and `$NETS` print network counters, for fault finding. `$NETDNS=<name>` looks a name up, and only works
when the machine is idle.

Known limits:

- One pass of the network code has no time limit. With a slow SD card, an FTP transfer can hold up the main loop for as
  long as the card takes over a few blocks. Avoid FTP while the machine is moving.
- An FTP upload is written as `FTPTEMP.UPL` and gets its own name once it is complete. Replacing a file needs room on the
  card for both. A power cut during an upload can leave `FTPTEMP.UPL` behind; the next upload overwrites it.
- Don't start a job on a file while a new version of it is uploading. The job normally ends the upload and runs the old
  file. If the upload finishes in the instant the job starts, the file can be swapped under the job.
- The DHCP client is simple: it repeats its request at a fixed interval. If a router stops answering halfway, unplug the
  cable and plug it back in, or restart the board.
- A client that stays connected but stops reading makes the board wait once the buffers are full, until it reads or goes.
  The stock code waits in the same way.
- After an FTP session the network code can keep looking at the chip with nothing to do. That took about 4% of the processor on
  an idle board, until the next transfer, a cable pull or a restart.
- A command the W5500 doesn't take is counted (`cr_stuck` in `$NETW`), not tried again.

## Installing

1. **Save your settings.** Send `$$` and keep the answer. They should survive: the change adds its two settings after all
   the others and moves none of them. A test on one board kept all 147, but keep the copy.
2. Pick the file for your machine in [`firmware/`](firmware). Use the same variant you run now. `_W5500NET` in the name
   means the new networking, `_HF` hardware floating point. A variant with another number of axes puts every setting back to
   its default at the first start, as stock does.
3. Put the board in its bootloader: send `$UF2`, or double-press reset. A USB drive appears.
4. Copy the `.uf2` file onto that drive. The board restarts by itself.
5. Send `$I`. With Ethernet you should see `[PLUGIN:W5500 sockets network v1.0]`. Compare `$$` with your copy.

**To go back**, flash your old `.uf2` the same way.

## Building it yourself

You need [PlatformIO](https://platformio.org) (tested with 6.2.0, on Linux) and Python 3.

```sh
./build_all.sh                                    # every variant, into firmware/
./build_all.sh f446re_flexi_cnc_printnc_eth_sd    # one
```

To get Expatria's original networking, set `NET_W5500_SOCKETS=0` in `platformio.ini`. To get software floating point,
remove the `pre:flexi_hardfloat.py` line there.

## What was changed

- **`Src/net_w5500.c` and `Inc/net_w5500.h`**: the new networking.
- **`sdcard/fs_fatfs.c`**: one line, so that an error when a file is closed can be seen.
- **`Src/driver.c`**: starts it in place of the stock one (three places and an include).
- **`flexi_hardfloat.py`**: `-mfpu=fpv4-sp-d16 -mfloat-abi=hard` for the compiler and the linker.
- **`platformio.ini`**: `NET_W5500_SOCKETS=1`, and the line that runs `flexi_hardfloat.py`.
- **`keypad/keypad.c` and `flexihal_atc/flexihal_atc.c`**: a fix for a fault in the stock code. Both plugins use the spindle from
  1 second after power-up, but there is none until start-up is finished, and start-up takes longer than that when the settings go
  back to their defaults. The keypad plugin then read through an empty pointer. The stock
  4-axis file, in software floating point, started all the same; with the FPU the board crashed and answered nothing. Both now wait.
- **`rgb/status_light.c`**: one duplicate function removed. Expatria's source points at a version of this plugin that was
  never published. The newest published one doesn't compile with the rest without this. Your status lights may differ
  slightly from Expatria's own release for the same reason.
- `build_all.sh`, `firmware/`, this file and [`SOURCES.md`](SOURCES.md).

grblHAL's core is untouched. `git log` has each step on its own, starting from the unmodified source.

## What has been checked

- All 17 stock variants were built first, without the changes, then all 17 with them.
- No lwIP code is left in the Ethernet builds.
- All 17 use the FPU, and none calls a software single-precision add, subtract, multiply or divide. The start-up
  code (`SystemInit`) switches the FPU on before anything uses it.
- Every other plugin reserves its place in the settings before this code does, so none of them moves.
- **The SD card and the network share one bus.** The stock card driver finishes each transfer without letting anything
  else run, and all the network code runs in the same foreground loop, so neither can cut into the other.
- FTP refuses file commands while a job runs from the card, as stock does, and ends a transfer if a job starts.
- The code was reviewed separately, and what it found is fixed or listed under the known limits.
- Every `.uf2` starts at 0x08010000, after the bootloader, and is marked for the STM32F4.

On a real A7 (22 December 2026), the files in `firmware/`: each of the 17 was flashed and started, and answered `$I` with the right
number of axes, `?` and, for the 11 not started in an earlier round, `$$`. Most starts came after a change in the number of axes,
so with the settings put back to their defaults. `5axis_billmill_jerk` has 3 axes, whatever its name says: Expatria's
`platformio.ini` sets it so.

The tests below, with `printnc_eth_sd`, were done just before the keypad and tool changer fix, which is the only difference from the
file in `firmware/`. Over USB:

- It starts, and `$UF2` takes it back to the bootloader.
- Free memory in `$I`: 24K with stock, 54K here, with the default planner of 128 blocks.
- All 147 settings were the same after going from stock to this, back to stock, and to this again.
- A file sent to the SD card ran in check mode to its end (3,000 and 30,000 lines). An error put in
  near the end of another was reported at the right line.

On the same A7 and firmware, over Ethernet through a router, with a fixed address:

- Telnet and websocket: 10 connections each with the settings read whole; both at once.
- Hold, resume and reset got through over both with the board's input buffer full, and no line was lost on resume.
- FTP: 1 MB up and down the same (134 and 268 kB/s), 10-byte and empty files 20 times each, rename, replace. Uploads cut off
  left nothing behind, and the file they were to replace whole. A client that hung was dropped after a minute.
- A job from the SD card, in check mode, started during an upload of the same file: the upload ended and the job ran the old
  file to its end, with a telnet client asking for the status all the time.
- The cable out for about 2 s, about 30 s, and about 10 s during an upload: telnet, websocket and FTP worked again each time.
- DHCP (`$301=1`): an address from the router within 6 seconds of a restart; telnet, websocket, FTP and `$NETDNS` worked there.

Still to do on a real A7: real motion.

Not tested, and not planned: the board handing an address to a PC on a direct cable.

## Credits and licence

grblHAL is by Terje Io and contributors. The A7 board, its driver and several plugins are by Expatria Technologies.
The W5500 register access is WIZnet's ioLibrary. The W5500 networking here is by bisonactual.

GNU General Public License v3 or later: see [`COPYING`](COPYING). Some folders carry their own licence files.
This is not an official Expatria or grblHAL release.
