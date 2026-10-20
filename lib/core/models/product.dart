import '../widgets/hh_product_placeholder.dart';

class Product {
  final String id;
  final String name;
  final String brand;
  final num mrp;
  final num salePrice;
  final int stock;
  final double rating;
  final int reviewCount;
  final String imageLabel;
  final HhPlaceholderVariant imageVariant;
  final String? imageUrl;

  /// Full list of S3 image URLs (the first is the primary/thumbnail). Empty for
  /// demo products that rely on [assetPath].
  final List<String> images;
  final String? assetPath;
  final bool isNew;
  final List<String> variants;

  /// Shipping weight of one unit in kg; null = the store's default weight.
  final num? weightKg;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.mrp,
    required this.salePrice,
    required this.stock,
    required this.rating,
    this.reviewCount = 0,
    required this.imageLabel,
    this.imageVariant = HhPlaceholderVariant.defaultPattern,
    this.imageUrl,
    this.images = const [],
    this.assetPath,
    this.isNew = false,
    this.variants = const [],
    this.weightKg,
  });

  int get discountPercent =>
      mrp > salePrice ? ((mrp - salePrice) / mrp * 100).round() : 0;

  /// Brand followed by the product name, without repeating the brand when the
  /// name already starts with it.
  ///
  /// Most catalogue names already lead with the brand ("Classmate Spiral
  /// Notebook A5"), so prepending it unconditionally produced "Classmate
  /// Classmate Spiral Notebook A5" on the product page.
  String get displayTitle {
    final b = brand.trim();
    final n = name.trim();
    if (b.isEmpty) return n;
    if (n.isEmpty) return b;
    final alreadyLeads =
        n.toLowerCase() == b.toLowerCase() ||
        n.toLowerCase().startsWith('${b.toLowerCase()} ');
    return alreadyLeads ? n : '$b $n';
  }

  /// How the product's availability should read on the product page.
  ///
  /// [lowStockThreshold] mirrors the urgency the catalogue wants to signal;
  /// below it the exact count is shown so the customer can act on it.
  StockState stockState({int lowStockThreshold = 5}) {
    if (stock <= 0) return StockState.outOfStock;
    if (stock <= lowStockThreshold) return StockState.low;
    return StockState.inStock;
  }

  /// Maps a backend product-card payload (see product.service.js `toCard`)
  /// into the shared [Product] used by [ProductCard]. Network products carry a
  /// real [imageUrl]; the placeholder label falls back to the brand.
  factory Product.fromJson(Map<String, dynamic> json) {
    final images = (json['images'] as List?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const <String>[];
    final thumb = json['thumbnail']?.toString() ??
        (images.isNotEmpty ? images.first : null);
    return Product(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      mrp: (json['mrp'] as num?) ?? 0,
      salePrice: (json['salePrice'] as num?) ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      imageLabel: (json['brand']?.toString() ?? 'PRODUCT').toUpperCase(),
      imageUrl: thumb,
      images: images,
      isNew: json['isNew'] as bool? ?? false,
      variants: (json['variants'] as List?)
              ?.map((v) => (v is Map ? v['name'] : v).toString())
              .toList() ??
          const [],
      weightKg: json['weightKg'] as num?,
    );
  }
}

/// Availability of a product, derived from [Product.stock].
enum StockState { inStock, low, outOfStock }
