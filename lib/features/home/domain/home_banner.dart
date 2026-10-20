/// A home banner (`/home/banners` → `{ hero, promoTiles }`). Backed by the
/// offer/banner collection on the server.
class HomeBanner {
  final String id;
  final String? title;
  final String? subtitle;
  final String? tag;
  final String? imageUrl;

  /// The label on the banner's button, e.g. "Shop Now →".
  final String? ctaText;
  final String? deepLink;
  final String? theme;

  const HomeBanner({
    required this.id,
    this.title,
    this.subtitle,
    this.tag,
    this.imageUrl,
    this.ctaText,
    this.deepLink,
    this.theme,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) => HomeBanner(
        id: json['id'].toString(),
        title: json['title']?.toString(),
        subtitle: json['subtitle']?.toString(),
        tag: json['tag']?.toString(),
        imageUrl: json['imageUrl']?.toString(),
        ctaText: json['ctaText']?.toString(),
        deepLink: json['deepLink']?.toString(),
        theme: json['theme']?.toString(),
      );
}

class HomeBanners {
  final List<HomeBanner> hero;
  final List<HomeBanner> promoTiles;
  const HomeBanners({this.hero = const [], this.promoTiles = const []});
}
