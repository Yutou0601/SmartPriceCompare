import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/services/history_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryService _historyService = HistoryService();
  List<HistoryItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final list = await _historyService.getHistory();
    setState(() => _items = list);
  }

  Future<void> _deleteItem(int index) async {
    await _historyService.deleteHistory(index);
    _loadHistory();
  }

  Future<void> _clearAll() async {
    await _historyService.clearAll();
    _loadHistory();
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('yyyy/MM/dd HH:mm').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("搜尋紀錄"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: "清除全部",
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("確定清除全部紀錄？"),
                  actions: [
                    TextButton(
                      child: const Text("取消"),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                    TextButton(
                      child:
                          const Text("清除", style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        _clearAll();
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey[800]),
                  const SizedBox(height: 16),
                  const Text("沒有歷史紀錄", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.separated(
              itemCount: _items.length,
              separatorBuilder: (ctx, i) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = _items[index];
                return Dismissible(
                  key: Key(item.keyword + index.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) => _deleteItem(index),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).primaryColor.withOpacity(0.2),
                      child: Icon(Icons.search,
                          color: Theme.of(context).primaryColor),
                    ),
                    title: Text(item.keyword,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(_formatDate(item.date)),
                    trailing: const Icon(Icons.arrow_forward_ios,
                        size: 14, color: Colors.grey),
                    onTap: () {
                      // 回傳點選的關鍵字給上一頁
                      Navigator.pop(context, item.keyword);
                    },
                  ),
                );
              },
            ),
    );
  }
}
