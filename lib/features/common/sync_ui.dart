import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models.dart';
import '../../core/providers.dart';
import '../../data/builtin/builtin_channels.dart';
import '../../data/sync/sync_service.dart';
import 'widgets.dart';

/// İş bitene kadar engelleyici bir "bekleyin" penceresi gösterir.
Future<T> runWithSpinner<T>(BuildContext context, String text, Future<T> Function() job) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          const CircularProgressIndicator(),
          const SizedBox(width: 20),
          Expanded(child: Text(text)),
        ]),
      ),
    ),
  );
  try {
    return await job();
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
}

/// Sunucu içeriğini ayrı isolate'ta eşitler; sonucu bildirir.
Future<SyncResult?> syncWithDialog(BuildContext context, WidgetRef ref, Server s) async {
  final db = ref.read(dbProvider);
  final low = ref.read(settingsProvider).lowMemorySync;
  SyncResult r;
  try {
    r = await runWithSpinner(
      context,
      'Liste eşitleniyor…\nBüyük listelerde birkaç dakika sürebilir.',
      () async {
        if (s.id < 0) {
          await BuiltinChannels.sync(db.db);
          return const SyncResult({}, []);
        }
        return SyncService.syncServer(s, db.path, lowMemory: low);
      },
    );
  } catch (e) {
    r = SyncResult(const {}, ['$e']);
  }
  if (context.mounted) {
    final total = r.counts.values.fold<int>(0, (a, b) => a + b);
    snack(context, r.ok ? '$total içerik eşitlendi.' : 'Eşitleme sorunu: ${r.errors.first}');
  }
  return r;
}
