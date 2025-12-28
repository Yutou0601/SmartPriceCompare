import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/product.dart';
import '../../data/services/vision_service.dart';
import '../../data/services/scraper_service.dart';
import '../../data/services/history_service.dart'; // 引入歷史服務
import '../widgets/product_card.dart';

class ResultScreen extends StatefulWidget {
  final String imagePath;
  final String? manualKeyword; // 允許從歷史紀錄傳入關鍵字

  const ResultScreen({super.key, required this.imagePath, this.manualKeyword});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final VisionService _visionService = VisionService();
  final ScraperService _scraperService = ScraperService();
  final HistoryService _historyService = HistoryService(); // 歷史服務

  String _detectedKeyword = "正在分析影像...";
  List<Product> _products = [];
  bool _isLoading = true;
  String _currentSort = "預設"; // 目前的排序狀態

  @override
  void initState() {
    super.initState();
    _startProcess();
  }

  Future<void> _startProcess() async {
    String keyword;

    // 1. 決定關鍵字來源 (是從歷史紀錄來的，還是剛拍的?)
    if (widget.manualKeyword != null) {
      keyword = widget.manualKeyword!;
    } else {
      keyword = await _visionService.identifyImage(widget.imagePath);
    }

    if (!mounted) return;
    setState(() => _detectedKeyword = keyword);

    // ★ 成功辨識後，自動存入歷史紀錄
    if (keyword != "無法辨識" && keyword != "精選商品") {
      _historyService.addHistory(keyword);
    }

    // 2. 爬蟲
    List<Product> results = await _scraperService.searchProducts(keyword);
    if (!mounted) return;
    setState(() {
      _products = results;
      _isLoading = false;
    });
  }

  // ★ 排序邏輯
  void _sortProducts(String sortType) {
    setState(() {
      _currentSort = sortType;
      if (sortType == "價格: 低 → 高") {
        _products.sort(
            (a, b) => _parsePrice(a.price).compareTo(_parsePrice(b.price)));
      } else if (sortType == "價格: 高 → 低") {
        _products.sort(
            (a, b) => _parsePrice(b.price).compareTo(_parsePrice(a.price)));
      } else if (sortType == "名稱") {
        _products.sort((a, b) => a.title.compareTo(b.title));
      }
    });
  }

  // 價格字串轉數字 ($1,299 -> 1299)
  int _parsePrice(String priceStr) {
    String clean = priceStr.replaceAll(RegExp(r'[^\d]'), ''); // 只留數字
    return int.tryParse(clean) ?? 0;
  }

  // ★ 顯示精美排序選單
  void _showSortMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("排序方式",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _buildSortOption("預設", Icons.restore),
              _buildSortOption("價格: 低 → 高", Icons.arrow_upward),
              _buildSortOption("價格: 高 → 低", Icons.arrow_downward),
              _buildSortOption("名稱", Icons.sort_by_alpha),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortOption(String text, IconData icon) {
    bool isSelected = _currentSort == text;
    return ListTile(
      leading: Icon(icon,
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey),
      title: Text(text,
          style: TextStyle(
            color: isSelected ? Theme.of(context).primaryColor : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          )),
      trailing: isSelected
          ? Icon(Icons.check, color: Theme.of(context).primaryColor)
          : null,
      onTap: () {
        _sortProducts(text);
        Navigator.pop(context); // 關閉選單
      },
    );
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('無法開啟連結: $url')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("比價結果"),
        backgroundColor: Colors.black54,
        actions: [
          // ★ 排序按鈕
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _isLoading ? null : _showSortMenu,
          )
        ],
      ),
      body: Column(
        children: [
          Stack(
            alignment: Alignment.bottomLeft,
            children: [
              SizedBox(
                height: 250,
                width: double.infinity,
                child: Image.file(
                  File(widget.imagePath),
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(0.3),
                  colorBlendMode: BlendMode.darken,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("辨識結果",
                        style: TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(
                      _detectedKeyword,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _products.isEmpty
                      ? const Center(child: Text("找不到相關商品"))
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 10),
                          itemCount: _products.length,
                          itemBuilder: (context, index) {
                            final product = _products[index];
                            return ProductCard(
                              product: product,
                              onTap: () {
                                if (product.productUrl.isNotEmpty)
                                  _launchURL(product.productUrl);
                              },
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
