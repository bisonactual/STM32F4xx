# Flexi-HAL A7 firmware: lwIP removed in favour of networking on the W5500 chip, and hardware floating point enabled

This is the stock grblHAL firmware for Expatria's Flexi-HAL A7 (STM32F446) with two (+1?) changes:

Based on the expatria fork, and likely not available in the web builder.

1. **Ethernet runs on the W5500 chip's own TCP/IP** instead of the lwIP library. That gives back **about 30 KB of RAM** or about 25% of the total MCU RAM. Networking is around 30% faster, and doesn't harass the 446. It should also be more resistant to network drops, unplugging and replugging the cable will keep the board responsive.
2. **Floating point runs on the processor's own unit** (FPU) instead of in software. This is likely just fixing a bug nobody noticed as only the planner uses FP and very little other maths is done.
3. **A Secret feature from expatria that already existed** $UF2 enters UF2 mode.

Everything else is as Expatria ships. 

Expatria's Blurb: 

Optimized build for Flexi-HAL CNC Controller.

A grblHAL driver for the STM32F401xC, STM32F407xx, STM32F411xE and STM32F446xx ARM processors.

Loosely based on code from robomechs 6-AXIS-USBCNC-GRBL port, updated for STM32CubeIDE and the latest STM HAL drivers where appropriate.

## RAM and Flash Saved - Essentially 30KB on all builds unless networking is not present.

| Variant | RAM, stock | RAM, here | RAM saved | Flash, stock | Flash, here |
|---|---:|---:|---:|---:|---:|
| [`printnc_eth_sd`](firmware/FLEXI_HAL_PRINTNC_ETH_SD_20260225_220226_W5500NET_HF.uf2) | 74,504 | 44,244 | **30,260** | 352,104 | 325,520 |
| [`printnc_eth_sd_4x`](firmware/FLEXI_HAL_PRINTNC_ETH_SD_4X_20260225_220226_W5500NET_HF.uf2) | 74,080 | 43,808 | **30,272** | 354,064 | 327,512 |
| [`3axis_eth_sd_prb`](firmware/FLEXI_HAL_3AXIS_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 73,816 | 43,544 | **30,272** | 350,952 | 324,584 |
| [`4axis_eth_sd_prb`](firmware/FLEXI_HAL_4AXIS_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 73,964 | 43,688 | **30,276** | 353,496 | 326,952 |
| [`5axis_eth_sd_prb`](firmware/FLEXI_HAL_5AXIS_ETH_SD_PRB_20260225_220226_W5500NET_HF.uf2) | 74,308 | 44,052 | **30,256** | 354,696 | 328,144 |
| [`3axis_billmill`](firmware/FLEXI_HAL_3AXIS_billmill_nojerk_20260225_220226_W5500NET_HF.uf2) | 72,720 | 42,444 | **30,276** | 361,840 | 335,512 |
| [`5axis_billmill`](firmware/FLEXI_HAL_5AXIS_billmill_nojerk_20260225_220226_W5500NET_HF.uf2) | 73,280 | 43,012 | **30,268** | 365,440 | 338,904 |
| [`printnc`](firmware/FLEXI_HAL_PRINTNC_20260225_220226_HF.uf2) | 30,476 | 30,476 | none | 267,736 | 266,176 |
| [`3axis_prb`](firmware/FLEXI_HAL_3AXIS_PRB_20260225_220226_HF.uf2) | 30,316 | 30,316 | none | 267,132 | 265,572 |

Free RAM on the A7 is good. Very very good. 

Note the hardware FPU only saved flash, not RAM.

Everything works except:

WebUI, HTTP, WebDAV, mDNS, SSDP, MQTT, Modbus TCP - These are not in Expatria's A7 builds so I didn't bother. Let me know if you want one done.

Two settings are new. `$795` is the address server on a static address (on, as stock does it): **turn it off if the board
is on a normal network with a router**, because two address servers on one network cause trouble. `$796` is a DNS server
for a static address (none by default).

`$NETW`, `$NETX` and `$NETS` print network counters, for fault finding. `$NETDNS=<name>` looks a name up, and only works
when the machine is idle.

Small changes/warnings:

**A crash fix in Expatria's pendant and tool changer code.** Both could use the spindle before start-up had finished. With the FPU on, that could crash the board after switching to a variant with a different number of axes.

**Don't use FTP while the machine is moving.** A slow SD card can hold up the main loop during a transfer.

## Installing

1. **Save your settings.** They should survive: the change adds its two settings after all
   the others and moves none of them. A test on one board kept all 147, but always back up.
2. Pick the file for your machine in [`firmware/`](firmware). Use the same variant you run now. `_W5500NET` in the name
   means the new networking, `_HF` hardware floating point. 
3. Put the board into bootloader mode: `$UF2` in console, or double-press reset. A USB drive appears.
4. Copy the `.uf2` file onto that drive. The board restarts by itself.
5. Send `$I`. With Ethernet you should see `[PLUGIN:W5500 sockets network v1.0]`. Compare `$$` with your copy.



## Credits and licence

grblHAL is by Terje Io and contributors. The A7 board, its driver and several plugins are by Expatria Technologies.
The W5500 register access is WIZnet's ioLibrary. The W5500 networking here is by bisonactual.

GNU General Public License v3 or later: see [`COPYING`](COPYING). Some folders carry their own licence files.
This is not an official Expatria or grblHAL release.
