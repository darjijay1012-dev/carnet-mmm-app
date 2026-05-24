import '../../../core/models/product.dart';

/// A home-screen collection group (`/products/collections`):
/// keys are `best_sellers`, `new_arrivals`, `back_to_school`.
class ProductCollection {
  final String key;
  final String title;
  final List<Product> products;

  const ProductCollection({
    required this.key,
    required this.title,
    required this.products,
  });

  factory ProductCollection.fromJson(Map<String, dynamic> json) =>
      ProductCollection(
        key: json['key']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        products: (json['products'] as List?)
                ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}

/// One page of the cursor-paginated `/products` list.
class ProductPage {
  final List<Product> items;
  final String? cursor;
  final bool hasMore;

  const ProductPage({
    required this.items,
    this.cursor,
    this.hasMore = false,
  });
}

class ProductVariantOption {
  final String id;
  final String name;
  final num salePrice;
  final int stock;

  const ProductVariantOption({
    required this.id,
    required this.name,
    required this.salePrice,
    required this.stock,
  });

  factory ProductVariantOption.fromJson(Map<String, dynamic> json) =>
      ProductVariantOption(
        id: json['id'].toString(),
        name: json['name']?.toString() ?? '',
        salePrice: (json['salePrice'] as num?) ?? 0,
        stock: (json['stock'] as num?)?.toInt() ?? 0,
      );
}

class ProductSpec {
  final String key;
  final String value;
  const ProductSpec({required this.key, required this.value});

  factory ProductSpec.fromJson(Map<String, dynamic> json) => ProductSpec(
        key: json['key']?.toString() ?? '',
        value: json['value']?.toString() ?? '',
      );
}

/// Full product detail (`GET /products/:id`) — the card fields plus
/// description, specs, features, variants and related products.
class ProductDetail {
  final Product card;
  final String? description;
  final List<ProductSpec> specifications;
  final List<String> features;
  final List<ProductVariantOption> variants;
  final List<Product> relatedProducts;
  final int freeShippingAt;
  final int returnPolicyDays;

  const ProductDetail({
    required this.card,
    this.description,
    this.specifications = const [],
    this.features = const [],
    this.variants = const [],
    this.relatedProducts = const [],
    this.freeShippingAt = 0,
    this.returnPolicyDays = 7,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) => ProductDetail(
        card: Product.fromJson(json),
        description: json['description']?.toString(),
        specifications: (json['specifications'] as List?)
                ?.map((e) => ProductSpec.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        features:
            (json['features'] as List?)?.map((e) => e.toString()).toList() ??
                const [],
        variants: (json['variants'] as List?)
                ?.map((e) =>
                    ProductVariantOption.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        relatedProducts: (json['relatedProducts'] as List?)
                ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        freeShippingAt: (json['freeShippingAt'] as num?)?.toInt() ?? 0,
        returnPolicyDays: (json['returnPolicyDays'] as num?)?.toInt() ?? 7,
      );
}
