enum MenuCategory { roll, streetFood, set }

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.priceAmd,
    required this.imageAsset,
    required this.sourceUrl,
    this.weightGrams,
    this.nutrition,
  });

  final String id;
  final String name;
  final MenuCategory category;

  /// Price in whole Armenian drams as published in [sourceUrl].
  final int priceAmd;

  final String imageAsset;
  final Uri sourceUrl;
  final int? weightGrams;
  final ProductNutrition? nutrition;
}

class ProductNutrition {
  const ProductNutrition({this.kcal, this.protein, this.fat, this.carbs});

  final num? kcal;
  final num? protein;
  final num? fat;
  final num? carbs;
}
