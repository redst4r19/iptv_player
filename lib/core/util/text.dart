/// Küçük yardımcılar: Türkçe sadeleştirme, TR kategori tespiti, hash, tür dönüşümleri.

const _fold = <int, String>{
  0x130: 'i', 0x131: 'i', // İ ı
  0xC7: 'c', 0xE7: 'c', // Ç ç
  0x11E: 'g', 0x11F: 'g', // Ğ ğ
  0xD6: 'o', 0xF6: 'o', // Ö ö
  0x15E: 's', 0x15F: 's', // Ş ş
  0xDC: 'u', 0xFC: 'u', // Ü ü
};

/// Türkçe karakterleri ASCII'ye indirger ve küçük harfe çevirir.
/// Dart'ın toLowerCase()'i 'İ' için hatalı sonuç verdiği için elle yapılır.
String fold(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    b.write(_fold[r] ?? String.fromCharCode(r));
  }
  return b.toString().toLowerCase();
}

// "TR", "TR:", "TR |", "TUR", "Türkiye", "Turkish" ... kelime sınırıyla eşleşir.
// "TRT" veya "Entertainment" içindeki "tr" eşleşmez.
final _trRe = RegExp(
    r'(^|[^a-z0-9])(tr|tur|turk|turkce|turkey|turkiye|turkish)([^a-z0-9]|$)');

bool looksTurkish(String name) => _trRe.hasMatch(fold(name));

/// Kararlı 64-bit FNV-1a özeti (String.hashCode sürümler arası garanti değildir).
String fnv1a(String s) {
  var h = 0xcbf29ce484222325;
  for (final c in s.codeUnits) {
    h ^= c;
    h *= 0x100000001b3;
  }
  return h.toUnsigned(64).toRadixString(16);
}

String? str(dynamic v) {
  final t = v?.toString().trim();
  return (t == null || t.isEmpty || t == 'null') ? null : t;
}

int toInt(dynamic v) =>
    int.tryParse('${v ?? ''}') ?? double.tryParse('${v ?? ''}')?.toInt() ?? 0;

double toDouble(dynamic v) => double.tryParse('${v ?? ''}') ?? 0;

String _two(int n) => n.toString().padLeft(2, '0');

String fmtDuration(Duration d) {
  final h = d.inHours;
  return '${h > 0 ? '$h:' : ''}${_two(d.inMinutes % 60)}:${_two(d.inSeconds % 60)}';
}

String fmtClock(int epochSec) {
  final d = DateTime.fromMillisecondsSinceEpoch(epochSec * 1000);
  return '${_two(d.hour)}:${_two(d.minute)}';
}
