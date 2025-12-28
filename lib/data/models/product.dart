class Product {
  final String title;       // 名稱
  final String price;       // 價格
  final String platform;    // 平台 (蝦皮/Momo)
  final String imageUrl;    // 圖片
  final String productUrl;  // 連結

  Product({
    required this.title,
    required this.price,
    required this.platform,
    required this.imageUrl,
    required this.productUrl,
  });
}