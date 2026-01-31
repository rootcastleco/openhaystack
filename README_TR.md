# 🔍 ESP32-C3 Google Find My Device Tracker

Bu proje, ESP32-C3 mikrodenetleyicisini Google Find My Device ağında çalışan bir tracker'a dönüştürür. Yakındaki Android telefonlar cihazınızı algılar ve konumunu Google'a bildirir.

## 📋 İçindekiler

- [Özellikler](#özellikler)
- [Gereksinimler](#gereksinimler)
- [Kurulum](#kurulum)
- [Kullanım](#kullanım)
- [Sorun Giderme](#sorun-giderme)

## ⭐ Özellikler

- **Google Find My Device** ağı ile konum takibi
- **ESP32-C3** desteği (SuperMini, DevKitC vb.)
- **Düşük güç tüketimi** - pil ile uzun süre çalışma
- **Python script** ile konum görüntüleme

## 🔧 Gereksinimler

### Donanım
- ESP32-C3 modülü (SuperMini, DevKitC-02, vb.)
- USB-C veya Micro-USB kablosu (data destekli)
- USB-TTL adaptör (opsiyonel, USB-JTAG çalışmazsa)

### Yazılım
- **macOS / Linux / Windows**
- **Python 3.9+**
- **ESP-IDF v5.5** veya **PlatformIO**
- **Google Chrome** (kimlik doğrulama için)

## 🚀 Kurulum

### 1. Depoyu Klonlayın

```bash
git clone https://github.com/rootcastleco/openhaystack.git
cd openhaystack
```

### 2. Python Bağımlılıklarını Yükleyin

```bash
cd GoogleFindMyTools
pip3 install -r requirements.txt
```

### 3. ESP32-C3 Firmware Derleme

```bash
cd ESP32Firmware

# ESP-IDF ortamını aktif edin
export IDF_PATH="$HOME/.platformio/packages/framework-espidf"
export PATH="$HOME/.platformio/packages/tool-cmake/bin:$HOME/.platformio/packages/tool-ninja:$HOME/.platformio/packages/toolchain-riscv32-esp/bin:$PATH"

# Hedefi ayarlayın ve derleyin
export SDKCONFIG_DEFAULTS="sdkconfig.defaults.esp32c3"
python3 $IDF_PATH/tools/idf.py set-target esp32c3
python3 $IDF_PATH/tools/idf.py build
```

### 4. ESP32-C3'e Yükleme

```bash
# USB port'u bulun
ls /dev/cu.usb*

# Firmware'i yükleyin
python3 -m esptool --chip esp32c3 --port /dev/cu.usbmodem2101 -b 460800 \
  write_flash --flash_mode dio --flash_size 4MB --flash_freq 80m \
  0x0 build/bootloader/bootloader.bin \
  0x8000 build/partition_table/partition-table.bin \
  0x10000 build/ESPFindMy.bin
```

## 📍 Kullanım

### Cihazı Kaydetme ve Konum Görüntüleme

```bash
cd GoogleFindMyTools
python3 main.py
```

1. Script Chrome'u açar ve Google hesabınıza giriş yapmanızı ister
2. Giriş yaptıktan sonra cihaz listesi görüntülenir
3. ESP32 cihazınızın numarasını yazarak konumunu görebilirsiniz

### Önemli Notlar

> ⚠️ Script'i **her 4 günde bir** çalıştırmanız gerekir, aksi halde Google sunucuları cihazınızı unutur.

> 📍 İlk konum raporlarının gelmesi **birkaç saat** sürebilir.

## 🔌 USB-TTL ile Bağlantı (ESP32-C3 USB Çalışmıyorsa)

ESP32-C3'ün dahili USB-JTAG'ı çalışmıyorsa, USB-TTL adaptör kullanabilirsiniz:

| USB-TTL | ESP32-C3 |
|---------|----------|
| TX | RX (GPIO20) |
| RX | TX (GPIO21) |
| GND | GND |
| 3.3V | 3V3 |

**Boot Modu:**
1. GPIO9 (BOOT) → GND'ye bağlayın
2. RST'ye basıp bırakın
3. GPIO9'u serbest bırakın

## 🛠️ Sorun Giderme

### "Device Descriptor Failed" Hatası
- USB kablosu data desteklemiyor olabilir
- Farklı bir USB kablosu deneyin
- USB-TTL adaptör kullanın

### ESP32-C3 Görünmüyor
- Farklı USB port deneyin
- BOOT + RST kombinasyonunu deneyin
- USB-TTL adaptör kullanın

### Python Modül Hataları
```bash
pip3 install -r requirements.txt
```

### "GCM register request failed" Hatası
- İnternet bağlantınızı kontrol edin
- VPN kullanıyorsanız kapatın

## 📁 Proje Yapısı

```
openhaystack/
├── GoogleFindMyTools/
│   ├── ESP32Firmware/      # ESP32 firmware kaynak kodu
│   │   ├── main/
│   │   │   └── main.c      # Ana uygulama
│   │   ├── sdkconfig.defaults.esp32c3
│   │   └── CMakeLists.txt
│   ├── Auth/               # Kimlik doğrulama modülleri
│   ├── NovaApi/            # Google API iletişimi
│   ├── main.py             # Ana Python script
│   └── requirements.txt
└── README_TR.md
```

## 🔐 Güvenlik

- `Auth/secrets.json` dosyası Google hesap bilgilerinizi içerir
- Bu dosyayı **asla** paylaşmayın veya commit etmeyin
- `.gitignore` dosyası bu hassas dosyaları otomatik olarak hariç tutar

## 📄 Lisans

Bu proje GPL-3.0 lisansı altında lisanslanmıştır.

## 🙏 Teşekkürler

- [OpenHaystack](https://github.com/seemoo-lab/openhaystack) - Apple Find My araştırması
- [GoogleFindMyTools](https://github.com/leonboe1/GoogleFindMyTools) - Google Find My Device araçları
