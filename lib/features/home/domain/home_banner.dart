/// A home banner (`/home/banners` → `{ hero, promoTiles }`). Backed by the
/// offer/banner collection on the server.
class HomeBanner {
  final String id;
  final String? title;
  final String? subtitle;
  final String? tag;
  final String? imageUrl;
  final String? deepLink;
  final String? theme;

  const HomeBanner({
    required this.id,
    this.title,
    this.subtitle,
    this.tag,
    this.imageUrl,
    this.deepLink,
    this.theme,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) => HomeBanner(
        id: json['id'].toString(),
        title: json['title']?.toString(),
        subtitle: json['subtitle']?.toString(),
        tag: json['tag']?.toString(),
        imageUrl: json['imageUrl']?.toString(),
        deepLink: json['deepLink']?.toString(),
        theme: json['theme']?.toString(),
      );
}

class HomeBanners {
  final List<HomeBanner> hero;
  final List<HomeBanner> promoTiles;
  const HomeBanners({this.hero = const [], this.promoTiles = const []});
}
