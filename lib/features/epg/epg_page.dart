import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models.dart';
import '../../core/providers.dart';
import '../../core/util/text.dart';
import '../../data/content_repository.dart';
import '../../data/paged_source.dart';
import '../../data/sync/sync_service.dart';
import '../common/sync_ui.dart';
import '../common/widgets.dart';

/// Yayın rehberi: kategori seçip kanalların "şu an / sırada" bilgisini görür,
/// kanala dokununca 24 saatlik akışı açar. (Tam zaman çizelgesi ızgarası 2. aşamada.)
class EpgPage extends ConsumerStatefulWidget {
  const EpgPage({super.key, required this.server});
  final Server server;
  @override
  ConsumerState<EpgPage> createState() => _State();
}

class _State extends ConsumerState<EpgPage> {
  late final ContentRepo repo = ref.read(repoProvider);
  late List<Category> cats = repo.categories(widget.server.id, Section.live);
  int sel = 0;
  PagedSource? src;

  @override
  void initState() {
    super.initState();
    _pick(0);
  }

  void _pick(int i) {
    if (cats.isEmpty) return;
    sel = i;
    src = PagedSource(repo, ListSpec(widget.server.id, Section.live, ListKind.category, cats[i].id));
  }

  Future<void> _update() async {
    String msg;
    try {
      final n = await runWithSpinner(context, 'Yayın rehberi indiriliyor…',
          () => SyncService.syncEpg(widget.server, ref.read(dbProvider).path));
      msg = '$n program yüklendi.';
    } catch (e) {
      msg = '$e'.replaceFirst('Exception: ', '');
    }
    if (mounted) {
      snack(context, msg);
      setState(() {});
    }
  }

  void _schedule(MediaItem ch) {
    final id = ch.epgId;
    final list = (id == null || id.isEmpty) ? <EpgProgram>[] : repo.schedule(ch.serverId, id);
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: list.isEmpty
            ? const Padding(padding: EdgeInsets.all(24), child: Text('Bu kanal için rehber verisi yok.'))
            : ListView(shrinkWrap: true, children: [
                for (final p in list)
                  ListTile(
                    dense: true,
                    selected: p.start <= now && now < p.end,
                    leading: Text(fmtClock(p.start)),
                    title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: p.descr == null ? null : Text(p.descr!, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
              ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = src;
    return Scaffold(
      appBar: AppBar(title: const Text('Yayın rehberi'), actions: [
        IconButton(tooltip: 'Rehberi güncelle', icon: const Icon(Icons.refresh), onPressed: _update),
      ]),
      body: cats.isEmpty || s == null
          ? const Center(child: Text('Önce Canlı TV içeriği yüklenmeli.'))
          : Column(children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: sel,
                  items: [for (var i = 0; i < cats.length; i++) DropdownMenuItem(value: i, child: Text(cats[i].name))],
                  onChanged: (i) => setState(() => _pick(i ?? 0)),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: s.total,
                  itemExtent: 72,
                  itemBuilder: (c, i) {
                    final it = s.at(i);
                    if (it == null) return const SizedBox();
                    return ListTile(
                      leading: SizedBox(width: 44, height: 44, child: PosterImage(it.logo, size: 44, fit: BoxFit.contain)),
                      title: Text(it.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: NowNextBar(repo: repo, item: it),
                      onTap: () => _schedule(it),
                    );
                  },
                ),
              ),
            ]),
    );
  }
}
