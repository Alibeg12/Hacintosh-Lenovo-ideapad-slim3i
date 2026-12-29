# Lenovo Hackintosh (i5-13420H / Raptor Lake-P)

Working OpenCore EFI and setup notes for a Lenovo laptop running **macOS Tahoe 26.7.3** (25G342) on Intel 13th Gen.

> Status: **booting and usable** (graphics acceleration, audio, Wi-Fi/Bluetooth working).  
> A few proof screenshots will be added to [`images/`](./images/).

## Hardware

| Item | Details |
|---|---|
| CPU | Intel Core i5-13420H (Raptor Lake-P) |
| iGPU | Intel UHD Graphics (8086:A7A8 rev 04, 48 EU) |
| Audio | ALC257 (`pci8086,51ca`, subsystem `17AA3870`, HDEF `PciRoot(0x0)/Pci(0x1f,0x3)`) |
| Wi-Fi / BT | Realtek RTL8852BE (Wi-Fi) + Realtek USB Bluetooth (0x0BDA:0x4853) |
| Panel | NV153WUM-N41 1920x1200 (internal eDP) |
| Bootloader | OpenCore (internal EFI, `disk0s1`) |

## What works

- ✅ **Graphics acceleration** — Metal 2, 1536 MB dynamic VRAM, internal panel driven natively (WhateverXe contrib + patched `panelFacts`)
- ✅ **Audio** — internal speakers/mic via SimpleHDA 1.0.3 + AppleALC 1.9.9 + AMFIAnchor (layout-id 99)
- ✅ **Wi-Fi** — working
- ✅ **Bluetooth** — working (RealtekBluetoothFirmware 1.0.3 + RealtekBTPatcher 1.0.3 + BlueToolFixup)
- ✅ **Boot** — stable internal OpenCore EFI

## Repository layout

```text
.
├── EFI/                         # Working EFI (copy of internal disk EFI)
├── docs/
│   ├── audio-fix.md             # Audio issue root cause + permanent fix/checklist
│   └── graphics-acceleration.md # Metal acceleration guide (patched WhateverXe)
├── tools/
│   └── sim-ac.sh                # Helper script for optimized iOS Simulator launch
└── images/                      # Proof screenshots (to be added)
```

## Key notes

- **Audio:** do **not** enable `AMFIPass` together with this setup; keep `AMFIAnchor`/`AMFIAnchorInjector` enabled. Do **not** set `alcid=` in boot-args (layout is provided via DeviceProperties, layout-id 99). `IntelHybridCores`/`HybridPM` were found to break the audio chain on this machine.
- **Graphics:** uses a **patched custom build** of WhateverXe (contrib `xps-mobile-xelp`) — replacing it with stock WhateverXe breaks acceleration. See the graphics doc for the exact patch and build steps.
- **Bluetooth (Tahoe):** requires `RealtekBluetoothFirmware.kext` + `RealtekBTPatcher.kext` (Lilu plugin) + `BlueToolFixup.kext`; NVRAM Bluetooth keys and `-rtbtlefix` boot-arg are set.

## Proof / screenshots

Add screenshots to [`images/`](./images/) (e.g. "About This Mac", GPU Metal info, audio output device, Bluetooth connected).

<!-- Example:
![About This Mac](./images/about-this-mac.png)
![Graphics](./images/graphics-metal.png)
![Audio](./images/audio-working.png)
![Bluetooth](./images/bluetooth-working.png)
-->

## Credits / upstream

- [acidanthera](https://github.com/acidanthera) (OpenCore, Lilu, AppleALC, BlueToolFixup, WhateverGreen ecosystem)
- [jkbuha/WhateverXe-contrib](https://github.com/jkbuha/WhateverXe-contrib)
- [laobamac/SimpleHDA](https://github.com/laobamac/SimpleHDA)
- [Nguyen12345tt/RealtekBluetoothFirmware](https://github.com/Nguyen12345tt/RealtekBluetoothFirmware)

## Disclaimer

This EFI is tailored to this specific hardware. Use at your own risk, always keep a backup of your working EFI, and do not reuse SMBIOS serials.
# Hacintosh-Lenovo-ideapad-slim3i
