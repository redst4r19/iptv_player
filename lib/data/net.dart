import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/models.dart';

const kUserAgent = 'IPTVPlayer/1.0';

/// URL'yi akış olarak açar (tamamı belleğe alınmaz). Gzip otomatik açılır.
Stream<List<int>> openUrlBytes(String url) async* {
  final client = http.Client();
  try {
    final req = http.Request('GET', Uri.parse(url))
      ..headers['User-Agent'] = kUserAgent;
    final resp = await client.send(req).timeout(const Duration(seconds: 30));
    if (resp.statusCode != 200) throw Exception('Sunucu HTTP ${resp.statusCode} döndürdü.');
    yield* resp.stream;
  } finally {
    client.close();
  }
}

Stream<String> utf8Text(Stream<List<int>> bytes) =>
    bytes.transform(const Utf8Decoder(allowMalformed: true));

Stream<String> utf8Lines(Stream<List<int>> bytes) =>
    utf8Text(bytes).transform(const LineSplitter());

/// M3U kaynağının ham baytları (dosya ya da URL).
Stream<List<int>> openM3uBytes(Server s) =>
    s.type == SourceType.m3uFile ? File(s.filePath!).openRead() : openUrlBytes(s.url!);
