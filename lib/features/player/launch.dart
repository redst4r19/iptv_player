import 'package:flutter/material.dart';

import '../../core/util/text.dart';
import '../../data/content_repository.dart';
import 'play_queue.dart';
import 'player_page.dart';

/// Oynatıcıyı açar. Kayıtlı bir ilerleme varsa "kaldığın yerden devam" sorar.
Future<void> launchPlayer(BuildContext context, ContentRepo repo, PlayQueue q, int index) async {
  final e = q.entryAt(index);
  Duration? start;
  final key = e.progressKey;
  final pr = key == null ? null : repo.progress(key);
  if (pr != null && pr.pos > 30000 && pr.pos < pr.dur * 0.95) {
    final resume = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(e.epTitle ?? e.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        content: Text('${fmtDuration(Duration(milliseconds: pr.pos))} noktasından devam edilsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Baştan')),
          FilledButton(autofocus: true, onPressed: () => Navigator.pop(c, true), child: const Text('Devam et')),
        ],
      ),
    );
    if (resume == null) return;
    if (resume) start = Duration(milliseconds: pr.pos);
  }
  if (!context.mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => PlayerPage(queue: q, index: index, start: start)),
  );
}
