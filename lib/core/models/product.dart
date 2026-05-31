import '../constants/app_assets.dart';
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
  });

  int get discountPercent =>
      mrp > salePrice ? ((mrp - salePrice) / mrp * 100).round() : 0;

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
    );
  }
}

class DemoProducts {
  DemoProducts._();

  static const all = [
    Product(
      id: '1',
      name: 'Classmate Spiral Notebook A5 — 200 Pages',
      brand: 'Classmate',
      mrp: 120,
      salePrice: 85,
      stock: 12,
      rating: 4.2,
      reviewCount: 124,
      imageLabel: 'SPIRAL · A5',
      imageVariant: HhPlaceholderVariant.cream,
      assetPath: AppAssets.notebook,
      variants: ['Single Line', 'Squared', 'Unruled', 'Four-Line'],
    ),
    Product(
      id: '2',
      name: '045 Fine Carbure Pen — Pack of 10',
      brand: 'Reynolds',
      mrp: 200,
      salePrice: 140,
      stock: 85,
      rating: 4.5,
      reviewCount: 312,
      imageLabel: 'BALL PEN',
      imageVariant: HhPlaceholderVariant.navy,
      assetPath: AppAssets.ballPen,
    ),
    Product(
      id: '3',
      name: 'Geometry Box Premium Set',
      brand: 'Camlin',
      mrp: 320,
      salePrice: 260,
      stock: 24,
      rating: 4.4,
      reviewCount: 88,
      imageLabel: 'GEOMETRY',
      imageVariant: HhPlaceholderVariant.cream,
      assetPath: AppAssets.geometryBox,
    ),
    Product(
      id: '4',
      name: 'HD-10 Mini Stapler with Pins',
      brand: 'Kangaro',
      mrp: 110,
      salePrice: 85,
      stock: 40,
      rating: 4.1,
      imageLabel: 'STAPLER',
      assetPath: AppAssets.stapler,
    ),
    Product(
      id: '5',
      name: '48 Sketch Pens Premium Set',
      brand: 'Faber-Castell',
      mrp: 560,
      salePrice: 480,
      stock: 18,
      rating: 4.7,
      reviewCount: 67,
      imageLabel: 'SKETCH SET',
      imageVariant: HhPlaceholderVariant.navy,
      assetPath: AppAssets.sketchPens,
      isNew: true,
    ),
    Product(
      id: '6',
      name: 'A4 Copier Paper Ream — 500 Sheets',
      brand: 'JK Easy Copier',
      mrp: 350,
      salePrice: 290,
      stock: 200,
      rating: 4.6,
      imageLabel: 'A4 PAPER',
      assetPath: AppAssets.a4Paper,
    ),
    Product(
      id: '7',
      name: '2026 Executive Diary B5',
      brand: 'Nightingale',
      mrp: 500,
      salePrice: 420,
      stock: 14,
      rating: 4.3,
      imageLabel: 'DIARY 2026',
      imageVariant: HhPlaceholderVariant.cream,
      assetPath: AppAssets.diary,
    ),
    Product(
      id: '8',
      name: 'Watercolour Kit 12 Shades',
      brand: 'Camel',
      mrp: 250,
      salePrice: 180,
      stock: 33,
      rating: 4.5,
      imageLabel: 'ART KIT',
      imageVariant: HhPlaceholderVariant.cream,
      assetPath: AppAssets.watercolour,
    ),
  ];
}
