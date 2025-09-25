class HomeSectionConfig {
  final String type; // banner, flash_sale, categories, recently_visited, discounted
  final String? title;
  final Map<String, dynamic> params;

  HomeSectionConfig({required this.type, this.title, required this.params});

  factory HomeSectionConfig.fromMap(Map<String, dynamic> map) {
    return HomeSectionConfig(
      type: map['type'] as String,
      title: map['title'] as String?,
      params: (map['params'] as Map<String, dynamic>?) ?? <String, dynamic>{},
    );
  }
}

class HomeConfig {
  final List<HomeSectionConfig> sections;

  HomeConfig({required this.sections});

  factory HomeConfig.fromDoc(Map<String, dynamic>? data) {
    final list = (data?['sections'] as List<dynamic>? ?? [])
        .map((e) => HomeSectionConfig.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    return HomeConfig(sections: list);
  }
}


