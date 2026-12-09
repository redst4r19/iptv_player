import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import 'app/app.dart';
import 'core/db/app_database.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  // Bellek tasarrufu: poster önbelleğini sınırla (varsayılan 100 MB).
  PaintingBinding.instance.imageCache
    ..maximumSizeBytes = 60 << 20
    ..maximumSize = 300;

  final db = await AppDb.open(); // SQLite açılışı birkaç ms; hızlı başlangıç
  runApp(ProviderScope(
    overrides: [dbProvider.overrideWithValue(db)],
    child: const IptvApp(),
  ));
}
