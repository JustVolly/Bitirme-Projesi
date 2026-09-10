# Bitirme Projesi

MATLAB/Simulink tabanlı kontrol projesi. Repo; PID, LQR ve Kayan Kipli Kontrol (SMC) çalışmalarını, rüzgâr bozucusu analizlerini, robot kol etkilerini, performans metriklerini ve üretilen grafik/tabloları düzenli bir yapıda tutar.

## Klasör yapısı

```text
Bitirme-Projesi/
├── models/        # Simulink modelleri ve eski model sürümleri
├── scripts/       # MATLAB analiz, kontrol, metrik ve çizim scriptleri
├── data/          # Simülasyon veri dosyaları (.mat)
├── figures/       # Sonuç grafikleri ve üretilen tablo çıktıları
├── tables/        # Excel karşılaştırma tabloları
├── docs/          # Model diyagramı ve dokümantasyon görselleri
├── setup_project.m
├── .gitignore
└── .gitattributes
```

## Başlangıç

MATLAB Current Folder olarak repo kökünü açın ve önce:

```matlab
setup_project
```

çalıştırın. Bu komut `scripts`, `models` ve `data` alt klasörlerini MATLAB path'e ekler ve çalışma klasörünü repo köküne ayarlar.

## Ana model grupları

- `models/base/`: temel/ana Simulink modeli
- `models/lqr/`: LQR modeli
- `models/smc/`: Sliding Mode / SMC modeli
- `models/archive/`: `.original` ve alternatif MATLAB sürümü model yedekleri

## Script grupları

- `scripts/pid/`: PID sonuç ve giriş grafikleri
- `scripts/lqr/`: LQR sonuç ve giriş grafikleri
- `scripts/smc/`: SMC ve rüzgâr bozuculu SMC analizleri
- `scripts/comparison/`: PID/LQR/SMC karşılaştırmaları
- `scripts/metrics/`: performans metrikleri
- `scripts/robot_arm/`: robot kol ve moment analizleri
- `scripts/core/`: simülasyon/ana çalışma scriptleri
- `scripts/utilities/`: ortak yardımcı fonksiyonlar

## Not

`figures/` klasörü bazı scriptlerin doğrudan çıktı hedefidir. Bu nedenle repo kökünden çalışmak önerilir.
