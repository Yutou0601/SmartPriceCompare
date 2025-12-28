import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // 引入儲存套件

class VisionService {
  // ★ 移除這裡原本寫死的 _apiKey ★
  // static const String _apiKey = '...';

  static const String _modelName = 'gemini-flash-latest';

  // 增加一個方法來讀取 Key
  Future<String?> _getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('gemini_api_key');
  }

  Future<String> identifyImage(String imagePath) async {
    // 1. 先讀取使用者的 API Key
    final apiKey = await _getApiKey();

    // 2. 檢查是否有 Key
    if (apiKey == null || apiKey.isEmpty) {
      print("❌ 未設定 API Key");
      return "請先設定 API Key"; // 回傳提示文字，讓畫面顯示
    }

    print("🤖 呼叫 Gemini AI ($_modelName)...");

    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) return "找不到圖片";

      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // 3. 把網址裡的 Key 換成變數 $apiKey
      final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$_modelName:generateContent?key=$apiKey');

      final requestBody = jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text":
                    "這是一張商品的圖片。請辨識這個商品的「具體品牌」與「完整型號」（例如 'Logitech MX Master 3S', 'iPhone 15 Pro', 'Nike Air Force 1'）。\n\n重要規則：\n1. 請直接給我商品名稱就好。\n2. 不要加任何標點符號。\n3. 如果看不出來，請回答 '精選商品'。"
              },
              {
                "inline_data": {"mime_type": "image/jpeg", "data": base64Image}
              }
            ]
          }
        ]
      });

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null &&
            data['candidates'][0]['content']['parts'] != null) {
          String result = data['candidates'][0]['content']['parts'][0]['text'];
          return result.trim().replaceAll('\n', ' ');
        }
      } else if (response.statusCode == 429) {
        print("⏳ API 額度暫時不足 (429)");
        return "Logitech MX Master 3S (測試)";
      } else {
        print("❌ HTTP 錯誤: ${response.statusCode}");
        print("錯誤訊息: ${response.body}"); // 印出錯誤方便除錯
      }

      return "精選商品";
    } catch (e) {
      print("❌ 連線錯誤: $e");
      return "精選商品";
    }
  }

  void dispose() {}
}
