import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../features/home/home_page.dart';
import '../features/servers/server_form_page.dart';
import '../features/servers/server_select_page.dart';

class IptvApp extends StatelessWidget {
  const IptvApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'IPTV Oynatıcı',
        debugShowCheckedModeBanner: false,
        theme: _theme,
        home: const StartupGate(),
      );
}

final _theme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorSchemeSeed: const Color(0xFF2F80ED),
  visualDensity: VisualDensity.compact,
  // TV kumandası/klavye odağı belirgin olsun.
  focusColor: const Color(0x33FFFFFF),
  // Gereksiz animasyon yok: sayfa geçişleri anlık (düşük donanımda akıcılık).
  pageTransitionsTheme: const PageTransitionsTheme(builders: {
    TargetPlatform.android: _NoTransition(),
    TargetPlatform.iOS: _NoTransition(),
    TargetPlatform.windows: _NoTransition(),
    TargetPlatform.linux: _NoTransition(),
    TargetPlatform.macOS: _NoTransition(),
  }),
);

class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
          Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      child;
}

/// Akıllı başlangıç:
///  • sunucu yok  → kurulum sihirbazı
///  • tek sunucu  → doğrudan ana menü
///  • çok sunucu  → sunucu seçim ekranı
class StartupGate extends ConsumerWidget {
  const StartupGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servers = ref.read(repoProvider).servers();
    if (servers.isEmpty) return const ServerFormPage(firstRun: true);
    if (servers.length == 1) return HomePage(server: servers.first);
    return const ServerSelectPage();
  }
}
