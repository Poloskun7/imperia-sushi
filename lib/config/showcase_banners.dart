class ShowcaseBanner {
  const ShowcaseBanner({required this.asset, this.itemId});

  final String asset;
  final String? itemId;
}

// Add new campaign images under assets/images/ and list them here.
const showcaseBanners = [
  ShowcaseBanner(
    asset: 'assets/images/tataki-syake.webp',
    itemId: 'tataki-syake',
  ),
  ShowcaseBanner(asset: 'assets/images/luxe-36.webp', itemId: 'luxe-36'),
  ShowcaseBanner(
    asset: 'assets/images/kani-burger.webp',
    itemId: 'kani-burger',
  ),
];
