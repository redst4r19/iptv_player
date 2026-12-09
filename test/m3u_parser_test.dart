import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_player/core/models.dart';
import 'package:iptv_player/core/util/text.dart';
import 'package:iptv_player/data/parsers/m3u_parser.dart';

void main() {
  test('M3U ayrıştırma ve sınıflandırma', () async {
    const src = '''#EXTM3U url-tvg="http://x/epg.xml"
#EXTINF:-1 tvg-id="trt1" tvg-logo="http://x/l.png" group-title="TR | Ulusal",TRT 1, HD
http://h/live/1.ts
#EXTINF:-1 group-title="Filmler",Film A
http://h/movie/u/p/2.mkv
#EXTINF:-1 group-title="Diziler",Dizi B S01E01
http://h/series/u/p/3.mp4
''';
    final p = M3uParser();
    final list = await p.parse(Stream.fromIterable(src.split('\n'))).toList();
    expect(list.length, 3);
    expect(list[0].name, 'TRT 1, HD'); // başlıktaki virgül korunur
    expect(list[0].tvgId, 'trt1');
    expect(p.epgUrl, 'http://x/epg.xml');
    expect(M3uParser.classify(list[0]), Section.live);
    expect(M3uParser.classify(list[1]), Section.movie);
    expect(M3uParser.classify(list[2]), Section.series);
  });

  test('TR kategori algılama', () {
    for (final ok in ['TR | Ulusal', 'TR:', 'TÜRKİYE Dizi', 'TUR Filmler', 'Turkish Movies']) {
      expect(looksTurkish(ok), isTrue, reason: ok);
    }
    for (final no in ['TRT Çocuk', 'UK | Sports', 'Entertainment', 'Latino']) {
      expect(looksTurkish(no), isFalse, reason: no);
    }
  });

  test('fold: Türkçe karakterler', () {
    expect(fold('ÇAĞRI İŞÇİ ıüö'), 'cagri isci iuo');
  });
}
