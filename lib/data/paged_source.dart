import 'content_repository.dart';
import '../core/models.dart';

/// Sanal (lazy) listeleme: yalnız ekrana yakın sayfalar (60'ar satır) bellekte tutulur,
/// en fazla 8 sayfa. 50.000+ öğede de bellek ve kaydırma maliyeti sabittir.
/// Sayfa sorguları indeksli+LIMIT'li olduğundan senkron okunur (itemBuilder'da
/// yer tutucu/titreme olmaz).
class PagedSource {
  PagedSource(this.repo, this.spec) : total = repo.count(spec);

  final ContentRepo repo;
  final ListSpec spec;
  int total;

  static const pageSize = 60;
  static const _maxPages = 8;
  final _pages = <int, List<MediaItem>>{}; // ekleme sıralı Map → basit LRU

  MediaItem? at(int index) {
    if (index < 0 || index >= total) return null;
    final pn = index ~/ pageSize;
    final page = _pages.remove(pn) ?? repo.page(spec, pn * pageSize, pageSize);
    _pages[pn] = page; // en son kullanılan sona
    if (_pages.length > _maxPages) _pages.remove(_pages.keys.first);
    final i = index % pageSize;
    return i < page.length ? page[i] : null;
  }

  void refresh() {
    _pages.clear();
    total = repo.count(spec);
  }
}
