import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryItem {
  final String keyword;
  final String date;

  HistoryItem({required this.keyword, required this.date});

  // 轉成 JSON 存起來
  Map<String, dynamic> toJson() => {
        'keyword': keyword,
        'date': date,
      };

  // 從 JSON 讀出來
  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      keyword: json['keyword'],
      date: json['date'],
    );
  }
}

class HistoryService {
  static const String _key = 'search_history';

  // 取得所有紀錄
  Future<List<HistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_key);
    if (jsonString == null) return [];

    List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => HistoryItem.fromJson(e)).toList();
  }

  // 新增一筆紀錄
  Future<void> addHistory(String keyword) async {
    final prefs = await SharedPreferences.getInstance();
    List<HistoryItem> list = await getHistory();

    // 避免重複：如果已經有，先移除舊的
    list.removeWhere((item) => item.keyword == keyword);

    // 加到第一筆
    list.insert(
        0,
        HistoryItem(
          keyword: keyword,
          date: DateTime.now().toString(),
        ));

    // 最多只留 50 筆
    if (list.length > 50) list = list.sublist(0, 50);

    await prefs.setString(
        _key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  // 刪除單筆
  Future<void> deleteHistory(int index) async {
    final prefs = await SharedPreferences.getInstance();
    List<HistoryItem> list = await getHistory();
    list.removeAt(index);
    await prefs.setString(
        _key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  // 清除全部
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
