/// A subcategory embedded in the `/categories` response.
class SubCategoryItem {
  final String id;
  final String slug;
  final String name;
  final String? icon;
  final int productCount;

  const SubCategoryItem({
    required this.id,
    required this.slug,
    required this.name,
    this.icon,
    this.productCount = 0,
  });

  factory SubCategoryItem.fromJson(Map<String, dynamic> json) =>
      SubCategoryItem(
        id: json['id'].toString(),
        slug: json['slug']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        icon: json['icon']?.toString(),
        productCount: (json['productCount'] as num?)?.toInt() ?? 0,
      );
}

/// A top-level category (`GET /categories` → `{ data: [...] }`). Subcategories
/// arrive embedded, so no separate subcategory fetch is needed.
class CategoryItem {
  final String id;
  final String slug;
  final String name;
  final String? icon;
  final String? tint;

  /// Optional picture. Screens show the name-based glyph when there is none.
  final String? imageUrl;
  final int productCount;
  final List<SubCategoryItem> subcategories;

  const CategoryItem({
    required this.id,
    required this.slug,
    required this.name,
    this.icon,
    this.tint,
    this.imageUrl,
    this.productCount = 0,
    this.subcategories = const [],
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) => CategoryItem(
        id: json['id'].toString(),
        slug: json['slug']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        icon: json['icon']?.toString(),
        tint: json['tint']?.toString(),
        imageUrl: json['imageUrl']?.toString(),
        productCount: (json['productCount'] as num?)?.toInt() ?? 0,
        subcategories: (json['subcategories'] as List?)
                ?.map((e) => SubCategoryItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
