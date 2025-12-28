import 'package:flutter/material.dart';

class ScannerOverlay extends StatefulWidget {
  const ScannerOverlay({super.key});

  @override
  State<ScannerOverlay> createState() => _ScannerOverlayState();
}

class _ScannerOverlayState extends State<ScannerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    // 1. 設定動畫控制器：2秒跑一次，並且會自動反覆 (reverse: true)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // 2. 設定動畫數值範圍 (0.0 ~ 1.0)
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose(); // 記得銷毀動畫，避免記憶體洩漏
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 掃描框大小 (螢幕寬度的 70%)
        final double scanWindowSize = constraints.maxWidth * 0.7;
        final double scanWindowHeight = scanWindowSize; // 正方形

        return Stack(
          children: [
            // --- 1. 半透明背景挖洞 (跟原本一樣) ---
            ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Colors.black54,
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      height: scanWindowHeight,
                      width: scanWindowSize,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- 2. 白色邊框 (跟原本一樣) ---
            Align(
              alignment: Alignment.center,
              child: Container(
                height: scanWindowHeight,
                width: scanWindowSize,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            // --- 3. ★★★ 動態雷射掃描線 (新增的部分) ★★★ ---
            Align(
              alignment: Alignment.center,
              child: SizedBox(
                height: scanWindowHeight,
                width: scanWindowSize,
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Stack(
                      children: [
                        // 計算線條的位置
                        Positioned(
                          top: _animation.value *
                              (scanWindowHeight - 10), // 減10避免跑出框框
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 4, // 線條粗細
                            decoration: BoxDecoration(
                              // 製作漸層效果：中間紅，兩邊透明
                              gradient: LinearGradient(
                                colors: [
                                  Colors.red.withOpacity(0),
                                  Colors.red,
                                  Colors.red.withOpacity(0),
                                ],
                                stops: const [0.0, 0.5, 1.0],
                              ),
                              boxShadow: [
                                // 加一點發光效果
                                BoxShadow(
                                  color: Colors.red.withOpacity(0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // --- 4. 提示文字 ---
            Positioned(
              bottom: constraints.maxHeight * 0.15,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  const Text(
                    "將商品對準框框內",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "自動搜尋比價中...",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
