class CleaningPackage {
  final int id;
  final String name;
  final String description;
  final int price;
  final String icon;

  // Untuk halaman detail layanan
  final String tagline;
  final String summary;
  final List<String> includes;
  final int minutes;
  final String note;

  const CleaningPackage({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.icon = '',
    this.tagline = '',
    this.summary = '',
    this.includes = const [],
    this.minutes = 60,
    this.note = '',
  });

  factory CleaningPackage.fromJson(Map<String, dynamic> j) => CleaningPackage(
    id: (j['id'] as num?)?.toInt() ?? 0,
    name: (j['name'] ?? '').toString(),
    description: (j['description'] ?? '').toString(),
    price: (j['price'] as num?)?.toInt() ?? 0,
    icon: (j['icon'] ?? '').toString(),
    tagline: (j['tagline'] ?? '').toString(),
    summary: (j['summary'] ?? '').toString(),
    includes: j['includes'] is List
        ? (j['includes'] as List).map((e) => e.toString()).toList()
        : const [],
    minutes: (j['minutes'] as num?)?.toInt() ?? 60,
    note: (j['note'] ?? '').toString(),
  );
}

/// 45000 -> "Rp45.000"
String rupiah(int v) {
  final s = v.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp$buf';
}
