# IPTV Oynatıcı (Flutter) — 1. aşama iskeleti

Hafif, hızlı açılan, düşük bellek tüketen IPTV + yerel medya oynatıcı.
Uygulama **hiçbir hazır kanal/yayın içermez**; kullanıcı kendi kaynağını ekler (M3U dosyası, M3U URL, Xtream Codes).

> **Durum:** Bu kod, Flutter SDK'sı ve ağ erişimi olmayan bir ortamda yazıldı; **derlenmedi ve çalıştırılmadı**.
> İlk `flutter pub get && flutter analyze` küçük sürüm/API uyumsuzlukları (özellikle `media_kit` ayarları) gösterebilir;
> hata çıktısını paylaşırsanız hızla düzeltilir.

## Neden bu teknoloji?

| Seçim | Gerekçe |
|---|---|
| **Flutter (Dart)** | Tek kod tabanı: Android, **Android TV**, Windows, Linux, macOS, iOS. D-Pad odak sistemi hazır. |
| **media_kit (libmpv)** | Donanım çözme (`hwdec`), çoklu ses/altyazı izi, `.srt/.vtt/.ass`, altyazı gecikmesi, FFmpeg yeniden bağlanma, GPU tabanlı ölçekleme/deinterlace. |
| **SQLite (`sqlite3`)** | 50.000+ içerik için indeksli, sayfalı sorgu. İçe aktarma ayrı **isolate**'ta → arayüz donmaz. Kod üretimi (build_runner) gerekmez. |
| **Riverpod (sade)** | Hafif; yalnız servis/repo erişimi için kullanılır. |

Ağır bağımlılıklar (Firebase, ağır animasyon/ikon paketleri, görsel diski önbelleği eklentileri) bilinçli olarak yok.

## Klasör mimarisi

```
lib/
├─ main.dart                      açılış: libmpv + SQLite + görsel önbellek sınırı
├─ app/app.dart                   tema (animasyonsuz geçiş) + akıllı başlangıç (StartupGate)
├─ core/
│  ├─ models.dart                 Server, Category, MediaItem, Episode, EpgProgram …
│  ├─ db/app_database.dart        şema + WAL + sürümlü migrasyon
│  ├─ settings.dart               ayarlar + PIN (tuzlu SHA-256, 5 hatada 30 sn kilit)
│  ├─ providers.dart              Riverpod provider'ları
│  └─ util/text.dart              Türkçe sadeleştirme, TR tespiti, hash
├─ data/                          ← VERİ/API KATMANI (arayüzden bağımsız)
│  ├─ parsers/m3u_parser.dart     akış (streaming) M3U ayrıştırıcı
│  ├─ api/xtream_client.dart      Xtream Codes API
│  ├─ sync/sync_service.dart      isolate'ta içe aktarma + XMLTV (EPG)
│  ├─ catalog_writer.dart         toplu upsert (tercihleri korur)
│  ├─ content_repository.dart     tüm sorgular: listeler, trend, favori, geçmiş, arama
│  ├─ paged_source.dart           sanal listeleme (60'lık sayfa, 8 sayfa LRU)
│  └─ builtin/builtin_channels.dart  GİZLİ, bayrakla kapalı "Yerleşik Yasal Kanallar" katmanı
└─ features/                      ← ARAYÜZ
   ├─ player/                     player_service.dart (motor) • player_page.dart • play_queue • launch
   ├─ servers/  home/  browse/  categories/  detail/  epg/  search/  settings/  common/
test/m3u_parser_test.dart
```

**Katmanlar:** oynatıcı motoru (`player_service`) ↔ veri/API (`data/`) ↔ önbellek (`core/db`) ↔ arayüz (`features/`) birbirine yalnızca model ve repo üzerinden bağlanır.

## Performans tasarımı

- **Sanal listeleme:** `ListView.builder`/`GridView.builder` + `PagedSource`; bellekte en çok 8×60 öğe. Satırlar sabit yükseklikli (`itemExtent`).
- **İçe aktarma:** M3U satır satır akıtılır; Xtream JSON'u isolate'ta çözülür; 5.000'lik transaction'larla yazılır. "Düşük bellek modu" kategori kategori çeker.
- **Kullanıcı verisi korunur:** favori/geçmiş/kategori tercihleri içerik tablosundan ayrıdır; yeniden eşitleme bunları silmez.
- **Görsel:** `cacheWidth: 240` ile küçük çözülür; önbellek 60 MB ile sınırlı.
- **Oynatıcı:** `hwdec=auto-safe` (yoksa yazılıma düşer), ileri-okuma önbelleği takılma sayısına göre **uyarlanır**, FFmpeg `reconnect` + uygulama düzeyinde üstel geri çekilmeyle yeniden bağlanma, 4 sn'de bir kare kaybı izleyip kaliteyi **yüksek → dengeli → ham** kademeli düşürme.

## Gereksinim durumu

| Bölüm | Durum |
|---|---|
| M3U dosyası / M3U URL / Xtream ile ekleme, **en fazla 5** sunucu, düzenleme/silme | ✔ |
| Akıllı başlangıç (0 → sihirbaz, 1 → doğrudan ana menü, >1 → seçim) | ✔ |
| 5 modül: Canlı TV, Dizi, Film, Yayın Rehberi, Yerel Medya | ✔ (EPG: kanal bazlı "şu an/sırada" + 24 saatlik akış; **zaman çizelgesi ızgarası 2. aşama**) |
| TR kategorilerini öne alma, kategori simgesi (sunucu → varsayılan) | ✔ |
| Sürükle-bırak sıralama (kalıcı), tek tek/toplu silme (gizleme; yenilemede geri gelmez), geri getirme | ✔ |
| Trendler (en çok izlenen 5 kategori + içerikleri), Son Eklenenler | ✔ (yerel izleme sayısı; veri yoksa sunucu puanı) |
| Detay ekranı: poster/arka plan, özet, puan, yıl, tür, süre, yaş sınırı, sezon/bölüm | ✔ (Xtream'in verdiği kadarıyla) |
| Son izlenenler (20), favoriler, tek tek/toplu silme, tümünü temizle | ✔ |
| Oynatıcı: HW hızlandırma, adaptif tampon, otomatik yeniden bağlanma, kalite profilleri, oto-düşüş | ✔ |
| Altyazı: gömülü/harici (.srt .vtt .ass), gecikme ±, renk, boyut, yarı saydam kutu | ✔ |
| Çoklu ses izi geçişi, en-boy oranı (Sığdır/Doldur/Yakınlaştır/16:9/4:3/Orijinal) | ✔ |
| Global arama (kanal/film/dizi/rehber), kaldığın yerden devam, sonraki bölüm | ✔ |
| PIN (kategori + ayarlar), klavye/kumanda/dokunmatik, JSON yedek/geri yükleme | ✔ |
| Gizli "Yerleşik Yasal Kanallar" katmanı | ✔ iskelet (kapalı, arayüzde izi yok) |

## Kurulum

```bash
# 1) Flutter 3.22+ kurulu olmalı. Platform klasörlerini üretin (lib/ ve pubspec.yaml'a dokunmaz):
flutter create . --org com.example --project-name iptv_player --platforms=android,windows,linux,macos
flutter pub get
flutter analyze
flutter test
flutter run            # veya: flutter run -d windows
```

**Android / Android TV** (`android/app/src/main/AndroidManifest.xml`):
- `<uses-permission android:name="android.permission.INTERNET"/>`
- `<application android:usesCleartextTraffic="true" ...>` (IPTV panelleri çoğunlukla `http`)
- TV için: `<uses-feature android:name="android.software.leanback" android:required="false"/>`,
  `<uses-feature android:name="android.hardware.touchscreen" android:required="false"/>` ve ana aktiviteye
  `<category android:name="android.intent.category.LEANBACK_LAUNCHER"/>`
- `android/app/build.gradle` → `minSdkVersion 21`. Boyut için: `flutter build apk --split-per-abi`.

**Yerleşik kanal katmanını açmak (yalnızca geliştirmede):** `flutter run --dart-define=BUILTIN_CHANNELS=true`
ve `BuiltinChannels.providers` listesine bir `ChannelProvider` ekleyin. Bayrak kapalıyken arayüzde hiçbir iz yoktur.

## Bilinen sınırlar / 2. aşama önerileri

1. EPG **zaman çizelgesi ızgarası** (yatay kaydırmalı, kanal × zaman).
2. M3U'daki dizi bölümlerini `SxxExx` kalıbıyla diziye gruplama (şu an düz liste olarak oynatılır).
3. `#EXTVLCOPT` ile gelen özel User-Agent/Referer başlıklarını oynatıcıya aktarma.
4. Android'de yerel medya: `file_picker` dosyaları önbelleğe kopyalayabilir; büyük videolar için SAF/`content://` tabanlı erişim.
5. Altyazı şu an Flutter tarafında çizilir (renk/boyut/kutu tam çalışır); stilli `.ass` için libass'ı açmak gerekir.
6. İlerleme yüzdeli eşitleme göstergesi, FTS5 ile daha hızlı arama, diske görsel önbelleği.
7. Xtream'de IMDb kimliği her zaman gelmez; detaydaki puan sunucunun verdiği değerdir.
8. 4 haneli PIN bir ebeveyn kolaylığıdır, güvenlik sınırı değildir. Yedek JSON'unda sunucu şifreleri düz metindir.

