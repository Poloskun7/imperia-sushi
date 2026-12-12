enum MenuCategory { roll, streetFood, set }

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.priceAmd,
    required this.imageAsset,
    required this.sourceUrl,
  });

  final String id;
  final String name;
  final MenuCategory category;

  /// Price in whole Armenian drams as published in [sourceUrl].
  final int priceAmd;

  final String imageAsset;
  final Uri sourceUrl;
}
