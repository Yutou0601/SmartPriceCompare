import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 引入這個來控制狀態列顏色
import 'ui/screens/camera_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 設定手機最上方的狀態列為透明，讓 App 內容延伸上去，看起來更現代
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const SmartPriceApp());
}

class SmartPriceApp extends StatelessWidget {
  const SmartPriceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Price Compare',
      // ★ 定義全域深色主題
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        // 背景色：深灰偏黑
        scaffoldBackgroundColor: const Color(0xFF121212),
        // 卡片顏色：比背景稍亮
        cardColor: const Color(0xFF1E1E1E),
        // 主要色調：一個好看的藍紫色
        primaryColor: const Color(0xFFBB86FC),
        // 強調色：顯眼的橘紅色 (用於價格)
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFBB86FC),
          secondary: Color(0xFF03DAC6),
          error: Color(0xFFCF6679),
        ),
        // 設定 AppBar 樣式
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, // 透明背景
          elevation: 0, // 去掉陰影
          centerTitle: true,
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      home: const CameraScreen(),
    );
  }
}
