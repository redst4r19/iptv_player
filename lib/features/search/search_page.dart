import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models.dart';
import '../../core/providers.dart';
import '../../core/util/text.dart';
import '../../data/content_repository.dart';
import '../common/widgets.dart';
import '../detail/detail_page.dart';
import '../player/launch.dart';
import '../player/play_queue.dart';

/// Yazdıkça filtreleyen global arama: kanal, film, dizi ve yayın rehberi.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, required this.server});
  final Server server;
  @override
  ConsumerState<SearchPage> createState() => _State();
}

class _State extends ConsumerState<SearchPage> {
  late final ContentRepo repo = ref.read(repoProvider);
  final ctl = TextEditingController();
  Timer? _debounce;
  Map<Section, List<MediaItem>> found = {};
  List<({EpgProgram program, MediaItem channel})> epg = [];

  @override
  void dispose() {
    _debounce?.cancel();
    ctl.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    // 180 ms bekleme: her tuşta değil, yazma duraklayınca sorgula.
    _debounce = Timer(const Duration(milliseconds: 180), () {
      final t = q.trim();
      setState(() {
        if (t.length < 2) {
          found = {};
          epg = [];
          return;
        }
        final id = widget.server.id;
        found = {
          for (final s in [Section.live, Section.movie, Section.series])
            s: repo.search(id, t, section: s),
        };
        epg = repo.epgSearch(id, t);
      });
    });
  }

  void _open(MediaItem it) {
    if (it.section == Section.movie || it.section == Section.series) {
      Navigator.push(context,
          MaterialPageRoute<void>(builder: (_) => DetailPage(server: widget.server, item: it)));
    } else {
      final e = PlayEntry.fromItem(widget.server, it, liveFmt: ref.read(settingsProvider).liveFormat);
      launchPlayer(context, repo, ListQueue([e]), 0);
    }
  }

  Widget _header(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(t, style: Theme.of(context).textTheme.titleSmall),
      );

  @override
  Widget build(BuildContext context) {
    final empty = found.values.every((l) => l.isEmpty) && epg.isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: ctl,
          autofocus: true,
          onChanged: _onChanged,
          decoration: const InputDecoration(hintText: 'Kanal, film, dizi veya program ara', border: InputBorder.none),
        ),
      ),
      body: empty
          ? Center(child: Text(ctl.text.trim().length < 2 ? 'En az 2 harf yazın.' : 'Sonuç bulunamadı.'))
          : ListView(children: [
              for (final s in [Section.live, Section.movie, Section.series])
                if ((found[s] ?? const []).isNotEmpty) ...[
                  _header(s.label),
                  for (final it in found[s]!)
                    ListTile(
                      dense: true,
                      leading: SizedBox(width: 40, height: 40, child: PosterImage(it.logo, size: 40, fit: BoxFit.contain)),
                      title: Text(it.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () => _open(it),
                    ),
                ],
              if (epg.isNotEmpty) ...[
                _header('Yayın rehberi'),
                for (final r in epg)
                  ListTile(
                    dense: true,
                    title: Text(r.program.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${r.channel.name} • ${fmtClock(r.program.start)}'),
                    onTap: () => _open(r.channel),
                  ),
              ],
            ]),
    );
  }
}
