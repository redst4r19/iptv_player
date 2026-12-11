# Tamga Play v1.1 (test paketi)

Güncel `TAMGA_PLAY_SOURCE.txt` temel alınmıştır. `lib/`, `test/`, `pubspec.yaml`, `assets/`, `launcher_icons/` klasörlerini geliştirme dalına yükleyin. **.github/workflows/flutter-apk.yml dosyanızı değiştirmeyin.**

## Yenilikler
- M3U bölüm adlarında S01 E01, S01E01, 1x01 veya Sezon 1 Bölüm 1 biçimlerini ayrıştırma.
- SQLite v2 eklemeli migrasyon; eski favori/geçmiş/progress kayıtları korunur.
- Aynı kategori içindeki bölüm kayıtları tek dizi kartına indirgenir; detayda sezon ve bölüm listesi açılır.
- Trendler ve Son Eklenenler listelerinde de aynı dizi kartları tekrarlanmaz.
- Sunucunun Netflix/HBO/Disney/Prime vb. adı taşıyan kategorileri için ayrı Son Eklenenler ve Trendler menüleri.
- Film ve Dizi için İzlemeye Devam Et menüsü.

## Sınırlar ve testler
- Sadece açık sezon/bölüm işaretli M3U girdileri birleştirilir; belirsiz başlıklar yanlış birleşmesin diye ayrı kalır.
- Aynı isimli diziler farklı kategorilerdeyse ayrı kalır.
- Trendler gerçek platform izlenme verisi değil, yerel play_count ve sunucu rating sıralamasıdır.
- Platform eşleme sunucunun kategori adına dayanır, harici veri servisi kullanılmaz.
- Flutter SDK bu çalışma ortamında yoktur; gerçek derleme ve Android testi yapılmadı.
- Önce `tamga-play-v1` geliştirme dalında derleyin; çalışan uygulamayı kaldırmayın.
