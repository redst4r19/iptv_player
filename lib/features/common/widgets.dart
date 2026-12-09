import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/util/text.dart';
import '../../data/content_repository.dart';

/// Ağdan gelen küçük resim: düşük çözünürlükte çözülür (bellek tasarrufu).
class PosterImage extends StatelessWidget {
  const PosterImage(this.url, {super.key, this.size, this.fit = BoxFit.cover, this.icon = Icons.tv});
  final String? url;
  final double? size;
  final BoxFit fit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ph = Center(child: Icon(icon, size: (size ?? 48) * 0.5, color: Colors.white24));
    if (url == null || url!.isEmpty) return SizedBox(width: size, height: size, child: ph);
    return Image.network(
      url!,
      width: size,
      height: size,
      fit: fit,
      cacheWidth: 240,
      gaplessPlayback: true,
      filterQuality: FilterQuality.low,
      errorBuilder: (_, __, ___) => SizedBox(width: size, height: size, child: ph),
    );
  }
}

/// Kategori adına uygun temiz varsayılan simge (sunucu ikon vermezse).
IconData iconForCategory(String name, {bool isTr = false}) {
  final n = fold(name);
  bool has(List<String> k) => k.any(n.contains);
  if (has(['spor', 'sport', 'bein', 'futbol'])) return Icons.sports_soccer;
  if (has(['haber', 'news'])) return Icons.newspaper;
  if (has(['film', 'movie', 'sinema', 'cinema', 'vod'])) return Icons.movie_outlined;
  if (has(['dizi', 'series'])) return Icons.tv;
  if (has(['cocuk', 'kids', 'cartoon', 'cizgi', 'animasyon'])) return Icons.child_care;
  if (has(['muzik', 'music'])) return Icons.music_note;
  if (has(['belgesel', 'document'])) return Icons.public;
  if (isTr) return Icons.flag_outlined;
  return Icons.folder_outlined;
}

/// Sunucu kategori logosu verdiyse onu, yoksa varsayılan simgeyi gösterir.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.cat, {super.key});
  final Category cat;

  @override
  Widget build(BuildContext context) {
    final url = cat.iconUrl;
    if (url != null && url.isNotEmpty) {
      return SizedBox(width: 28, height: 28, child: PosterImage(url, size: 28, fit: BoxFit.contain, icon: Icons.folder_outlined));
    }
    return Icon(iconForCategory(cat.name, isTr: cat.isTr), size: 24);
  }
}

/// "Şu an" + "Sırada" ve kısa ilerleme çubuğu. Yalnız ekrandaki satırlar için
/// (indeksli, 2 satırlık) tek sorgu çalışır.
class NowNextBar extends StatelessWidget {
  const NowNextBar({super.key, required this.repo, required this.item});
  final ContentRepo repo;
  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final id = item.epgId;
    if (id == null || id.isEmpty) return const SizedBox.shrink();
    final p = repo.nowNext(item.serverId, id);
    if (p.isEmpty) return const SizedBox.shrink();
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.length > 1 ? '${p[0].title}   ›   ${p[1].title}' : p[0].title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
        const SizedBox(height: 2),
        LinearProgressIndicator(value: p[0].progress(nowSec), minHeight: 2),
      ],
    );
  }
}

Future<bool> confirm(BuildContext context, String message, {String action = 'Sil'}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(action)),
      ],
    ),
  );
  return ok ?? false;
}

void snack(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
