class CleaningPackage {
  final int id;
  final String name;
  final String description;
  final int price;
  final String icon;

  const CleaningPackage({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.icon = '',
  });

  factory CleaningPackage.fromJson(Map<String, dynamic> j) => CleaningPackage(
    id: (j['id'] as num?)?.toInt() ?? 0,
    name: (j['name'] ?? '').toString(),
    description: (j['description'] ?? '').toString(),
    price: (j['price'] as num?)?.toInt() ?? 0,
    icon: (j['icon'] ?? '').toString(),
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
