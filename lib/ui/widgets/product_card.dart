import 'package:flutter/material.dart';
import '../../data/models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap; // 點擊後的動作

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // 根據平台決定標籤顏色
    Color platformColor = Colors.grey;
    if (product.platform.contains("PChome")) {
      platformColor = Colors.redAccent;
    } else if (product.platform.contains("Yahoo")) {
      platformColor = Colors.purpleAccent;
    } else if (product.platform.contains("Momo")) {
      platformColor = Colors.pinkAccent;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4, // 增加陰影立體感
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)), // 圓角卡片
      child: InkWell(
        onTap: onTap, // 綁定點擊事件
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. 商品圖片區 ---
              ClipRRect(
                borderRadius: BorderRadius.circular(12), // 圖片圓角
                child: Container(
                  width: 90,
                  height: 90,
                  color: Colors.grey[900], // 圖片載入前的底色
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    // 圖片載入失敗時顯示的圖標
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 16), // 間距

              // --- 2. 文字資訊區 ---
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 標題
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis, // 太長顯示點點點
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // 平台標籤 (小晶片樣式)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: platformColor.withOpacity(0.2), // 半透明背景
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: platformColor.withOpacity(0.5)),
                      ),
                      child: Text(
                        product.platform,
                        style: TextStyle(
                          color: platformColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- 3. 價格區 ---
              const SizedBox(width: 8),
              Column(
                children: [
                  const SizedBox(height: 10), // 讓價格稍微往下對齊標題
                  Text(
                    product.price,
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .error, // 使用主題定義的強調色 (橘紅)
                      fontSize: 20,
                      fontWeight: FontWeight.w900, // 特粗體
                    ),
                  ),
                  // 可以加上 "前往購買" 的小提示圖標
                  if (product.productUrl.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Icon(Icons.open_in_new,
                          size: 18, color: Colors.grey[500]),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
