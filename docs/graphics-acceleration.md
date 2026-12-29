# Lenovo i5-13420H (UHD A7A8) Hackintosh — Metal Hızlandırma Rehberi

macOS Tahoe'da 13. nesil Intel i5-13420H'nin dahili grafiğini (Intel UHD, PCI ID `8086:A7A8` rev 04, 48 EU) **Metal 2 ile çalıştıran** kurulumun kaydıdır. Aynı kart/stepiğe sahip Lenovo laptop'larda denenebilir; başka anakart/panel kombinasyonlarında sonuç değişebilir.

Test edilen ortam: macOS **26.7.3 (25G342)**, OpenCore (USB EFI), panel `NV153WUM-N41` 1920x1200.

## Sonuç

- `VRAM (Dynamic, Max): 1536 MB`, `Metal Support: Metal 2`
- Dahili panel native sürülüyor, parlaklık servisi bağlı
- `kmutil showloaded` içinde `AppleIntelTGLGraphicsFramebuffer` + `AppleIntelTGLGraphics` yüklü

## Sorunun kökü

Stock WhateverXe ile ekran GOP/VESA fallback'te kalıyor (8 MB, "No Kext Loaded"). Tanılar:

- `WhateverXeFirmwarePanel` hep `valid=0`, `WEXDisplay13BootReady=No`, `N97NativeStartAllowed=No`
- VBT'de tek eDP kaydı var (DDI A, AUX A) ama `panelFacts()` paneli geçersiz sayıyor.

Sebep: Bu Lenovo'nun VBT'sinde **iki farklı panel profili grubu** var:

| Grup | Profiller | T12 gecikmesi | PWM |
|---|---|---|---|
| A | 0–4 | 41 ms | 900 Hz |
| B | 5–15 | 1 ms | 200 Hz |

`BDB40` requested profili `0xff` (EDID eşleşmesi) istiyor ama mailbox-5 EDID'si WEX'in doğrulamasından geçemiyor. Eşleşme olmayınca kod 16 profilin hepsini aday yapıyor; gruplar birbiriyle uyuşmadığı için panel geçersiz ilan ediliyor (`samePanelFacts` kontrolü).

**Çözüm:** Uyuşmazlıkta paneli çöpe atmak yerine **ilk profili koru**. Bu makinede grup A doğru çıktı.

## Çalışan bileşenler

| Bileşen | Sürüm / kaynak |
|---|---|
| Lilu | 1.7.3+ |
| WhateverXe (contrib) | `jkbuha/WhateverXe-contrib`, dal `contrib/xps-mobile-xelp` — aşağıdaki yama ile |
| WhateverXe Graphics pkg | 0.4.6 (Tahoe payload'ı), macOS içinden kurulur |
| AMFIAnchor | 0.1.2 + `AMFIAnchorInjector.kext` 1.0.0 |
| csr-active-config | `03080000` (0x803) |

⚠️ **AMFIPass kullanma.** Graphics paketinin imzaları AMFIAnchorInjector'ın güvendiği CA ile imzalı. AMFIPass girdisini config'de kapat, `-amfipassbeta` bayrağını kaldır. WhateverGreen ile WhateverXe aynı anda açık olmamalı.

## EFI ayarları

**boot-args** (generate edilmiş verbose bayrakları dışında):

```
-allow3d -disablegfxfirmware -igfxdvmt -wex-edp-keep
```

**DeviceProperties > Add > `PciRoot(0x0)/Pci(0x2,0x0)`** (DVMT 60 MB sabitse):

| Anahtar | Değer (Data, little-endian) |
|---|---|
| `framebuffer-patch-enable` | `01000000` |
| `framebuffer-stolenmem` | `0000C003` |

`device-id` spoof'u **yok** — kart kendi PCI ID'siyle seçiliyor.

**Kext yükleme sırası:** Lilu → AMFIAnchor → AMFIAnchorInjector → (diğerleri) → WhateverXe. Injector codeless kext'tir, `ExecutablePath` boş string.

**SMBIOS:** Bu makinede `MacBookPro16,2` kullanıldı (kendi seri numaralarınızı üretin, dokümanda paylaşmayın).

## Kaynaktan derleme

CI tarifi (repo `.github/workflows/ci.yml` ile aynı):

1. `jkbuha/WhateverXe-contrib` reposunu `contrib/xps-mobile-xelp` dalıyla klonla.
2. `WhateverXe/kern_vbt.hpp` içinde `panelFacts()` fonksiyonundaki satırı değiştir:

```diff
-        if(found && !samePanelFacts(ports.panel,p)){ports.panel={};return;}
+        if(found && !samePanelFacts(ports.panel,p))return; // ilk profili koru, paneli geçersiz sayma
```

3. Bağımlılıkları CI'daki gibi koy:
   - `acidanthera/MacKernelSDK` @ `05094e5e88cec7caedbfb35e8449ed0db94bf95b` → repo kökünde `MacKernelSDK/`
   - `acidanthera/Lilu` @ `1.7.2` → `build/dependencies/Lilu/` altına al, sonra:
     ```sh
     mkdir -p Lilu.kext/Contents/Resources
     ln -s "$PWD/build/dependencies/Lilu/Lilu/Headers" Lilu.kext/Contents/Resources/Headers
     ln -s "$PWD/build/dependencies/Lilu/Lilu/Library" Lilu.kext/Contents/Resources/Library
     ```
4. Derle:
   ```sh
   python3 tools/build.py --release --output build/RELEASE
   ```
5. `build/RELEASE/WhateverXe.kext`'i EFI'ndekiyle değiştir (önce yedekle!), boot-args'a `-wex-edp-keep` ekle, reboot.

Not: Panel siyah gelirse ilk grup senin panelin değildir. İkinci grubu denemek için yamayı şöyle değiştir (ilk uyuşmazlık profili = 5. profil, grup B'nin ilki kalır):

```diff
-        if(found && !samePanelFacts(ports.panel,p)){ports.panel={};return;}
+        if(found && !samePanelFacts(ports.panel,p)){ports.panel=p;return;}
```

## Doğrulama

```bash
system_profiler SPDisplaysDataType   # Metal 2, 1536 MB olmalı
kmutil showloaded | grep -i -E "TGL|WhateverXe"
ioreg -lw0 -r -n IGPU@2 | grep -E "BootReady|NativeStartAllowed|FirmwarePanel\""
```

Beklenen: `WEXDisplay13BootReady = Yes`, `N97NativeStartAllowed = Yes`, `WhateverXeFirmwarePanel = <01000000...>`.

## Uyarılar

- **Uyku/uyandırma test edilmedi.** İlk denemede yanında birileri olsun; sorun çıkarsa EFI yedeğinden dön.
- Bu kext **yamalı özel build**'dir. Stock WhateverXe ile değiştirirsen hızlandırma yine gider.
- Graphics pkg'yi güncellemeden önce EFI yedeği al.
- csr `0x803`'e çekmek, OCLP root-patch Wi-Fi kullanan kurulumlarda AMFIPass'i kaldıracağı için Wi-Fi'ı bozabilir. Bu makinede Wi-Fi kext'leri EFI'den enjekte edildiği için sorun olmadı.
- Panel grubunuz farklıysa (PWM/gecikme), bu yama tek başına yetmeyebilir; önce kendi VBT'nizden hangi grubun doğru olduğunu EDID ile eşleştirin.

## Geri dönüş (rollback)

1. Çalışan EFI'nin tamamının yedeğini alın (config.plist + Kexts klasörü).
2. Siyah ekran olursa: Windows/Linux'tan USB EFI'ye erişip yedekteki `config.plist` ve stock `WhateverXe.kext` ile değiştirin.

## Denenip çalışmayan yollar (tekrar denemeyin)

- **Stock WhateverXe 0.8.7:** panel `valid=0` kalıyor.
- **small-jp MSI-Thin15 yamalı build:** MSI'a özel VBT/watermark düzeltmeleri Lenovo'da işe yaramadı (aynı panel duvarı).
- **samranahmad09/WhateverXe-RaptorLakeP fork'u:** 48 EU yaması (DSS `0x7`) + upstream MMIO pattern-search portu ile `KernelReady=Yes`'e kadar geldik ama eski tabanı Graphics 0.4.6'nın framebuffer'ını yükleyemedi; üzerine rebase, upstream'in Display13 wiring modelini baştan yazması sebebiyle bu oturumda bitirilemedi.

## Kaynaklar / teşekkür

- `b00t0x/WhateverXe`, `b00t0x/WhateverXe-Graphics`, `b00t0x/AMFIAnchor`
- `jkbuha/WhateverXe-contrib` (xps-mobile-xelp dalı)
- Araştırma için: `samranahmad09/WhateverXe-RaptorLakeP`, small-jp MSI Thin 15 issue kaydı (#182)

---

*Bu rehber kişisel seri numaraları içermez; kendi SMBIOS bilgilerinizi üretip kullanın.*
