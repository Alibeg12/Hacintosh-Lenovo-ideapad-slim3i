#!/bin/bash
# iOS Simulator'u optimize sekilde acar:
# - Diger tum cihazlari kapatir (tek cihaz: iPhone 17 Slim 2)
# - mediaanalysisd/photoanalysisd servislerini boot'ta kapatir (CPU dongusu yok)
# - Pencere olcegi plist'te %50'ye ayarlandi (SimulatorWindowGeometry)
UDID=6A30892B-F8F4-4DDF-A697-D0FC6A79056F

xcrun simctl shutdown all 2>/dev/null
sleep 1
xcrun simctl boot "$UDID" \
  --disabledJob=com.apple.mediaanalysisd \
  --disabledJob=com.apple.mediaanalysisd.service \
  --disabledJob=com.apple.photoanalysisd
open -a Simulator
echo "iPhone 17 Slim 2 optimize sekilde acildi (yuku az, dongu yok)."
