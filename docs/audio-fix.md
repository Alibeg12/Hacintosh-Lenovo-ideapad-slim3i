# Ses Sorunu — Kalıcı Çözüm Kaydı

**Makine:** Lenovo i5-13420H, macOS Tahoe 26.7.3, ALC257 codec (HDEF `pci8086,51ca`, subsystem `17AA3870`)
**Cihaz yolu:** `PciRoot(0x0)/Pci(0x1f,0x3)`

## Çalışan düzen (kalıcı)

### Kextler (sıra önemli)
- `AppleALC.kext` 1.9.9 — **AÇIK**
- `SimpleHDA.kext` 1.0.3 (laobamac) — **AÇIK, en sonda** (MaxKernel boş)
- `AMFIAnchor.kext` + `AMFIAnchorInjector.kext` — **AÇIK**
- `AMFIPass.kext` — **KAPALI** (Enabled=false olmalı!)

### layout-id
- DeviceProperties `Pci(0x1f,0x3)` → **99** (Data: `63000000`)
- boot-args'ta **alcid YOK** — yarış yapıp eziyor, tek kaynak DeviceProperties olmalı

### boot-args (temiz hâli)
```
keepsyms=1 -allow3d -disablegfxfirmware -igfxdvmt -wex-edp-keep shda-lang=tr -vi2c-force-polling ctrsmt=off TSC_sync_margin=0 hcmode=4 hcpower=4,2 -hpm hpmepp=64
```
(HybridFix argümanları `hcmode/hpm` durabilir — sorun onlar değil. Yukarıda ses için kritik olan: `alcid=` olmaması.)

## Ses giderse kontrol listesi (sırayla)

1. **Cihaz listesi boş mu?**
   ```bash
   system_profiler SPAudioDataType
   ```
   Boşsa → SimpleHDA motorları yayınlanmamış demektir.

2. **SimpleHDA durumu**
   ```bash
   ioreg -lw0 | grep SimpleHDAState
   ```
   - `audio-engine-published` = İYİ
   - `stack-registered` = bozuk (motor yayınlanmamış)

3. **AMFIPass açık mı?** (en sık sebep)
   ```bash
   kmutil showloaded | grep -i amfi
   ```
   AMFIPass yüklüyse → **config'te kapat**, AMFIAnchor'u aç, reboot.

4. **boot-args'ta alcid var mı?**
   ```bash
   nvram boot-args
   ```
   Varsa → **hem config'ten hem NVRAM'den sil**:
   ```
   nvram boot-args > ~/nvram-bootargs-backup.txt
   sudo nvram -d boot-args
   ```
   (OpenCore config'ten yeniden yazacak)

5. **Hybrid kext'leri açık mı?** (ikinci en sık sebep)
   - `IntelHybridCores.kext` / `HybridPM.kext` Enabled ise **KAPAT** — ses zincirini bozuyorlar.
   - Dosyalarını silme, sadece config'te `Enabled=false` yap.

6. **layout-id 99 mu?** DeviceProperties'te kontrol et; 18 veya başka bir değerdeyse 99'a çek.

## Çalışan ESP config yedekleri

- `~/config.plist.bak-before-hybridkapat-*` ← sesin düzeldiği config bu
- `~/config.plist.bak-before-audiofix2`
- `~/config.plist.bak-before-alcidfix`
- `~/nvram-bootargs-backup.txt`

## Geri alma

Config'i bozarsan:
```bash
sudo diskutil mount disk0s1
# /Volumes/NO NAME/EFI/OC/config.plist yerine yedegi koy
```

---

*Son güncelleme: 2026-12-19 — ses, Hybrid katmanı kapatılınca düzeldi.*
