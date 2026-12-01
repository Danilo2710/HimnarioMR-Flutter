class HymnCategoryRef {
  const HymnCategoryRef({
    required this.number,
    required this.name,
  });

  final int number;
  final String name;

  factory HymnCategoryRef.fromJson(Map<String, dynamic> json) {
    final rawNum = json['number'];
    return HymnCategoryRef(
      number: rawNum is int ? rawNum : int.tryParse('$rawNum') ?? 0,
      name: (json['name'] ?? '').toString(),
    );
  }
}

class HymnCategory {
  const HymnCategory({
    required this.id,
    required this.title,
    required this.hymns,
  });

  final String id;
  final String title;
  final List<HymnCategoryRef> hymns;

  factory HymnCategory.fromJson(Map<String, dynamic> json) {
    final list = json['hymns'] as List<dynamic>? ?? const [];
    return HymnCategory(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      hymns: list
          .whereType<Map>()
          .map((e) => HymnCategoryRef.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }
}
