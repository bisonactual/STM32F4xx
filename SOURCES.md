# Where this source comes from

The firmware is Expatria Technologies' grblHAL for the Flexi-HAL A7 (STM32F446), copied file for file from
[Expatria-Technologies/STM32F4xx](https://github.com/Expatria-Technologies/STM32F4xx), branch `F446_Flexi_HAL`, commit
`a1c9bf48b63b0c77d5f037b4cc5d37c6f0f9458f` (12 December 2026).

Upstream keeps grblHAL's core and the plugins as git submodules. Here they are plain folders, at the commits that
driver commit records, so a clone or a ZIP download builds as it is:

| Folder | Repository | Commit |
|---|---|---|
| `atci` | https://github.com/Expatria-Technologies/sienci-atci-plugin.git | `bcdc804073a313190003acfb1aacbb73c0484be3` |
| `bluetooth` | https://github.com/grblHAL/Plugins_Bluetooth | `29c1c115eef9d1dae1b11c488805576ee8718953` |
| `eeprom` | https://github.com/grblHAL/Plugin_EEPROM | `8dca7c127ee98911490454a3d7d1cd365f8ac3b4` |
| `embroidery` | https://github.com/grblHAL/Plugin_embroidery | `93e447d902020c19ce105a49d511426640a8e02b` |
| `encoder` | https://github.com/grblHAL/Plugin_encoder | `3e103ff35794731c8c54982ef1c466a8adfa232d` |
| `fans` | https://github.com/grblHAL/Plugin_fans/ | `c5c3613c8d311b43427ec32d551a1e62a5a68531` |
| `flexihal_atc` | https://github.com/Expatria-Technologies/flexihal_atc.git | `031d59cac5db9c4acc179a5919a17698c3219326` |
| `grbl` | https://github.com/Expatria-Technologies/core/ | `f652cdb42ff113a4ed4ca9938fa1db55a1291ba6` |
| `keypad` | https://github.com/Expatria-Technologies/Plugin_I2C_keypad | `199ca7e28ffb92eabea6493beeafcb67e49936db` |
| `laser` | https://github.com/grblHAL/Plugins_laser | `3110715da1eb34b5448c5be3de00b4d65b7e22f5` |
| `motors` | https://github.com/grblHAL/Plugins_motor | `d33fceef34490a56ad5db6dc0b5d38553f9883a3` |
| `networking` | https://github.com/grblHAL/Plugin_networking | `302fc11e16550b28625b5f152ef97430a73d8b78` |
| `odometer` | https://github.com/grblHAL/Plugin_odometer | `1b72cfa883c514e006128ae43335107ab7b8c6e0` |
| `openpnp` | https://github.com/grblHAL/Plugin_OpenPNP/ | `76dbbc1420dd9773b1008a21f9d97b266f564bc9` |
| `plasma` | https://github.com/grblHAL/Plugin_plasma/ | `a5e94494542f881f57a2833c75426461d7480a8d` |
| `plugins` | https://github.com/grblHAL/Plugins_misc/ | `b0eead8529bee0884a49b2669009f5bfadb2e0fc` |
| `probe_plugin` | https://github.com/Expatria-Technologies/grblhal_probe_plugin | `5361980ab14b87617d876fc4c4c572107db3acde` |
| `rgb` | https://github.com/Expatria-Technologies/grblhal-rgb-plugin | `672ebd8beeed746b5c668be18b4e4c48b6c14883` |
| `sdcard` | https://github.com/grblHAL/Plugin_SD_card | `b56a2dab9721e92f585fdc8da76dd85f53e63684` |
| `spindle` | https://github.com/Expatria-Technologies/Plugins_spindle/ | `f193c7dca1e2fa4f1fa2395ca8ec3c1a801e7637` |
| `trinamic` | https://github.com/terjeio/Trinamic-library | `e0ab000b5a27d99ca67221a2d25b9ac247ae685a` |
| `webui` | https://github.com/grblHAL/Plugin_WebUI/ | `7474c46de587cfde140d7a8507dda3fdc2ded479` |

One differs from what the driver commit records: `rgb` is recorded at `e370cb801619fa1955ef7031bb8fe332fc561d7b`, which was never published. The newest
published commit is used instead.

Seven files (a linker script, `flexihal_atc/CMakeLists.txt` and five macro and table files under `flexihal_atc`) have Windows line
endings upstream. The driver's `.gitattributes` turns them into Unix ones here. Nothing else differs.
