import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/scanner_overlay.dart'; // 引入掃描框元件
import 'result_screen.dart'; // 引入結果頁
import 'history_screen.dart'; // 引入歷史紀錄頁
import 'settings_screen.dart'; // ★ 新增：引入設定頁面

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  List<CameraDescription> cameras = [];

  @override
  void initState() {
    super.initState();
    // 監聽 App 狀態
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  // 初始化相機流程
  Future<void> _initCamera() async {
    var status = await Permission.camera.request();
    if (status.isDenied) {
      debugPrint("相機權限被拒絕");
      return;
    }

    try {
      cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      if (!mounted) return;

      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint("相機啟動失敗: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  // 拍照並跳轉
  Future<void> _takePicture() async {
    if (!_controller!.value.isInitialized) return;
    if (_controller!.value.isTakingPicture) return;

    try {
      final XFile image = await _controller!.takePicture();

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(imagePath: image.path),
        ),
      );
    } catch (e) {
      print("拍照錯誤: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("拍照失敗: $e")),
        );
      }
    }
  }

  // 跳轉到歷史頁面
  Future<void> _openHistory() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HistoryScreen()),
    );

    if (result != null && result is String && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            imagePath: "",
            manualKeyword: result,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isCameraInitialized
          ? Stack(
              children: [
                // 1. 相機畫面
                SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: CameraPreview(_controller!),
                ),

                // 2. 掃描框
                const ScannerOverlay(),

                // 3. 拍照按鈕 (底部)
                Positioned(
                  bottom: 30,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: _takePicture,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey, width: 4),
                        ),
                        child: const Icon(Icons.camera_alt,
                            size: 40, color: Colors.black),
                      ),
                    ),
                  ),
                ),

                // 4. 頂部功能區 (返回、設定、歷史)
                Positioned(
                  top: 50,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 左邊：返回按鈕
                      IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: Colors.white, size: 30),
                        onPressed: () {
                          // 根據需求決定是否要退出 App
                          // SystemNavigator.pop();
                        },
                      ),

                      // 右邊：功能按鈕群組 (設定 + 歷史)
                      Row(
                        children: [
                          // ★ 新增：設定按鈕 (齒輪)
                          IconButton(
                            icon: const Icon(Icons.settings,
                                color: Colors.white, size: 30),
                            tooltip: "設定 API Key",
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const SettingsScreen()),
                              );
                            },
                          ),

                          const SizedBox(width: 10), // 按鈕間的間距

                          // 原本的：歷史紀錄按鈕 (時鐘)
                          IconButton(
                            icon: const Icon(Icons.history,
                                color: Colors.white, size: 30),
                            tooltip: "歷史紀錄",
                            onPressed: _openHistory,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(),
            ),
    );
  }
}
