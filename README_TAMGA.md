# Tamga Play: geliştirme paketi

Bu kaynak paketi, paylaşılan `IPTV_SOURCE_CODE.txt` dosyasından oluşturuldu. Çalışan eski GitHub deponuzun üzerine doğrudan yazmak yerine **ayrı dalda** deneyin.

## Bu sürümde yapılanlar
- Flutter uygulama başlığı ve ana ekran adı: Tamga Play.
- Sağlanan görsel Flutter açılış sayfasına eklendi; Android launcher ikonları üretildi.
- Son kullanılan sunucu kaydediliyor; mevcut sunucu varsa açılışta ana menüye geçiliyor.
- Her sunucu ve Canlı TV/Film/Dizi bölümü için son seçilen alt kategori hatırlanıyor (kilitli kategoriler otomatik açılmıyor).
- Film ve Dizi menülerine, kayıtlı oynatma ilerlemesinden beslenen **İzlemeye devam et** listesi eklendi.
- APK üretmek için GitHub Actions workflow eklendi.

## Henüz tamamlanmayanlar
- M3U dizilerinin bölüm kayıtlarını dizi > sezon > bölüm yapısına dönüştürme.
- Platforma göre Son eklenenler/Trendler ayrımı. Platform bilgisi kaynak kategorilerinden doğrulanarak eşlenmeli; tahminle etiketlenmemeli.
- Tamamlanan bölümlerin dizi bazlı ilerleme kuralları ve otomatik sonraki bölüm.

## Derleme
1. Dosyaları **yeni bir GitHub dalına veya test deposuna** yükleyin.
2. Actions > Tamga Play APK Build > Run workflow.
3. Başarılıysa Artifacts > Tamga-Play-APK.

Not: Bu ortamda Flutter SDK mevcut olmadığı için derleme ve cihaz testi gerçekleştirilmedi. Mevcut uygulamayı kaldırmayın. Android uygulama kimliği `com.example.iptv_player` korunmuştur. Gerçek Android 12+ sistem splash ekranı ayrıca özelleştirilmelidir; eklenen görsel Flutter açılış sayfasında gösterilir. HTTP cleartext izni önceki çalışan yapılandırmayla uyumluluk için korunmuştur.
