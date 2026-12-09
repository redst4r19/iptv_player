import 'package:sqlite3/sqlite3.dart' show Database;

import '../../core/models.dart';
import '../catalog_writer.dart';

/// "Yerleşik Yasal Kanallar" sağlayıcı katmanı — VARSAYILAN KAPALI ve GİZLİ.
///
/// Açmak için (yalnızca geliştirme/derleme zamanında):
///   flutter run --dart-define=BUILTIN_CHANNELS=true
///
/// Kapalıyken: bayrak derleme zamanı sabiti olduğundan release derlemede kod
/// ölü dal olarak atılır; sunucu listesine sanal sunucu eklenmez; arayüzde bu
/// modüle dair hiçbir ibare görünmez. Uygulama ilk açılışta hiçbir kanal sunmaz.
///
/// Yasal kanalları eklemek için [ChannelProvider] uygulayan bir sınıf yazıp
/// [BuiltinChannels.providers] listesine ekleyin (ör. lisanslı/ücretsiz yerel
/// yayıncıların resmi akış adreslerini bir JSON asset'inden okuyan sağlayıcı).
abstract class ChannelProvider {
  String get id;
  Future<List<ProvidedChannel>> load();
}

class ProvidedChannel {
  const ProvidedChannel({
    required this.name,
    required this.url,
    this.group = 'Yerleşik',
    this.logo,
    this.epgId,
  });
  final String name, url, group;
  final String? logo, epgId;
}

class BuiltinChannels {
  BuiltinChannels._();

  static const bool enabled = bool.fromEnvironment('BUILTIN_CHANNELS');
  static final List<ChannelProvider> providers = <ChannelProvider>[];
  static const server =
      Server(id: -1, name: 'Yerleşik Kanallar', type: SourceType.m3uUrl);

  /// Bayrak kapalıysa ya da sağlayıcı yoksa boş döner → arayüzde iz bırakmaz.
  static List<Server> extra() =>
      (enabled && providers.isNotEmpty) ? const [server] : const [];

  static Future<void> sync(Database db) async {
    final w = CatalogWriter(db, server.id);
    try {
      for (final p in providers) {
        for (final c in await p.load()) {
          final cat = w.category(Section.live, c.group, c.group);
          w.item(Section.live, cat, c.url, c.name,
              logo: c.logo, url: c.url, epgId: c.epgId);
        }
      }
      w.purgeStale([Section.live]);
    } finally {
      w.dispose();
    }
  }
}
