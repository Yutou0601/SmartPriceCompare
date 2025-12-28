import 'dart:convert'; // 用來解析 JSON (PChome 用)
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import '../models/product.dart';

class ScraperService {
  Future<List<Product>> searchProducts(String keyword) async {
    // 1. 處理關鍵字
    String searchKeyword = (keyword == "Pattern") ? "iPhone 15" : keyword;

    print("==================================================");
    print("🚀 啟動雙核心爬蟲搜尋: $searchKeyword");

    List<Product> products = [];

    // --- 第一關：嘗試 PChome 24h (JSON API) ---
    // PChome 的 API 回傳 JSON，比 HTML 爬蟲穩定非常多
    try {
      products = await _searchPChome(searchKeyword);
    } catch (e) {
      print("⚠️ PChome 搜尋失敗: $e");
    }

    // --- 第二關：如果 PChome 沒抓到，嘗試 Yahoo 購物 (HTML) ---
    if (products.isEmpty) {
      print("🔄 切換至 Yahoo 購物中心爬蟲...");
      try {
        products = await _searchYahoo(searchKeyword);
      } catch (e) {
        print("⚠️ Yahoo 搜尋失敗: $e");
      }
    }

    // --- 第三關：備用資料 (Mock Data) ---
    if (products.isEmpty) {
      print("❌ 所有爬蟲皆失敗，啟用備用資料庫");
      return _generateSmartMockData(searchKeyword);
    }

    print("✅ 最終抓取成功: ${products.length} 筆資料");
    return products;
  }

  // ---------------------------------------------------------------------------
  // 核心 1: PChome 24h 爬蟲 (使用隱藏 API)
  // ---------------------------------------------------------------------------
  Future<List<Product>> _searchPChome(String keyword) async {
    List<Product> results = [];
    // PChome 的隱藏 API 網址
    final url = Uri.parse(
        'https://ecshweb.pchome.com.tw/search/v3.3/all/results?q=$keyword&page=1&sort=sale/dc');

    print("📡 連線 PChome API...");
    final response = await http.get(url, headers: {
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    }).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      // 解析 JSON
      final Map<String, dynamic> data = json.decode(response.body);
      if (data.containsKey('prods') && data['prods'] != null) {
        List<dynamic> items = data['prods'];
        print("📦 PChome API 回傳 ${items.length} 筆資料");

        for (var item in items) {
          if (results.length >= 10) break;

          String title = item['name'] ?? "未知商品";
          String price = item['price']?.toString() ?? "0";
          String picCode = item['picS'] ?? "";
          String imageUrl = "https://cs-a.ecimg.tw$picCode"; // PChome 圖片前綴
          String id = item['Id'] ?? "";
          String productUrl = "https://24h.pchome.com.tw/prod/$id";

          results.add(Product(
            title: title,
            price: "\$$price", // PChome API 價格是純數字，補上 $
            platform: "PChome 24h",
            imageUrl: imageUrl,
            productUrl: productUrl,
          ));
        }
      }
    } else {
      print("❌ PChome API 狀態碼: ${response.statusCode}");
    }
    return results;
  }

  // ---------------------------------------------------------------------------
  // 核心 2: Yahoo 購物中心爬蟲 (修正 HTML 解析)
  // ---------------------------------------------------------------------------
  Future<List<Product>> _searchYahoo(String keyword) async {
    List<Product> results = [];
    // ★ 修正網址：products -> product (單數)
    final url = Uri.parse('https://tw.buy.yahoo.com/search/product?p=$keyword');

    print("📡 連線 Yahoo 網頁...");
    final response = await http.get(url, headers: {
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      'Accept':
          'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
    }).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      var document = parser.parse(response.body);

      // 抓取連結 (Yahoo 結構多變，用寬鬆抓法)
      var elements = document.querySelectorAll(
          'div.BaseGridItem__grid___, li.BaseGridItem__grid___, a[href*="/gdsale/"]');
      print("📦 Yahoo 偵測到 ${elements.length} 個區塊");

      for (var element in elements) {
        if (results.length >= 10) break;
        try {
          // 標題
          var imgEl = element.querySelector('img');
          String title = imgEl?.attributes['alt'] ??
              element.querySelector('.BaseGridItem__title___')?.text ??
              "";

          // 圖片
          String imageUrl =
              imgEl?.attributes['src'] ?? imgEl?.attributes['data-src'] ?? "";

          // 價格
          var priceEl =
              element.querySelector('[class*="price"], [class*="Price"]');
          String price = priceEl?.text ?? "";

          // 連結
          String productUrl = element.attributes['href'] ??
              element.querySelector('a')?.attributes['href'] ??
              "";
          if (productUrl.isNotEmpty && !productUrl.startsWith("http")) {
            productUrl = "https://tw.buy.yahoo.com$productUrl";
          }

          if (title.isNotEmpty && imageUrl.isNotEmpty) {
            // 清理價格字串
            if (!price.contains("\$")) price = "\$$price";

            results.add(Product(
              title: title,
              price: price,
              platform: "Yahoo購物",
              imageUrl: imageUrl,
              productUrl: productUrl,
            ));
          }
        } catch (e) {
          // 忽略單一解析錯誤
        }
      }
    }
    return results;
  }

  // ---------------------------------------------------------------------------
  // 核心 3: 備用 Mock Data (最後防線)
  // ---------------------------------------------------------------------------
  List<Product> _generateSmartMockData(String keyword) {
    List<Product> mockList = [];
    var rng = Random();
    String imgUrl = "https://via.placeholder.com/150";

    if (keyword.toLowerCase().contains("iphone")) {
      imgUrl =
          "https://s.yimg.com/zp/images/D6633644-E7F2-4299-9233-024887309228-upload.jpg";
    }

    for (int i = 1; i <= 5; i++) {
      int price = (rng.nextInt(50) + 10) * 100;
      mockList.add(Product(
        title: "$keyword (範例商品 - 網路連線逾時)",
        price: "\$$price",
        platform: "系統產生",
        imageUrl: imgUrl,
        productUrl: "",
      ));
    }
    return mockList;
  }
}
