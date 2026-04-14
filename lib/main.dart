import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:subtrack/features/home/presentation/home_screen.dart';
import 'package:subtrack/features/subscriptions/domain/sub_item.dart';
import 'package:subtrack/features/home/presentation/insights_screen.dart';
import 'package:subtrack/features/home/presentation/settings_screen.dart';
import 'package:subtrack/features/auth/presentation/splash_screen.dart'; // ✅ ضفنا الـ Splash هنا
import 'package:subtrack/core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // ✅ غيرنا الرقم لـ 2 عشان يتطابق مع التعديل اللي عملناه في sub_item.dart
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(SubItemAdapter());
  }

  try {
    await Hive.openBox<SubItem>('subscriptions');
  } catch (e) {
    debugPrint('Critical Hive Error: $e. Attempting to repair box...');
    // في حالة حدوث خطأ (مثل تلف الملف)، نقوم بحذفه وإعادة فتحه لضمان تشغيل التطبيق
    await Hive.deleteBoxFromDisk('subscriptions');
    await Hive.openBox<SubItem>('subscriptions');
  }

  // ✅ السطر السحري: نفتح صندوق الإعدادات هنا عشان يفتح دايماً في كل الحالات
  await Hive.openBox('settings');

  // ✅ تشغيل خدمة الإشعارات (مهم جداً عشان ترن)
  // حماية: الإشعارات المحلية قد تحتاج إعدادات خاصة على ويندوز
  if (Platform.isAndroid || Platform.isIOS) {
    await NotificationService.init();
  }

  // ملحوظة: الـ SecurityService دلوقتي بناديها جوه الـ Splash Screen عشان كدة مش محتاجينها هنا
  runApp(const ProviderScope(child: SubTrackApp()));
}

class SubTrackApp extends StatelessWidget {
  const SubTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SubTrack',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: const Color(0xFF2ECC71),
        cardColor: const Color(0xFF1E1E1E),
        dividerColor: const Color(0xFF333333),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2ECC71),
          surface: Color(0xFF1E1E1E),
          onSurface: Color(0xFFE0E0E0),
          onSurfaceVariant: Color(0xFF8E8E93),
          outline: Color(0xFF333333),
        ),
        textTheme:
            GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).apply(
          bodyColor: const Color(0xFFE0E0E0),
          displayColor: const Color(0xFFE0E0E0),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF1E1E1E),
          selectedItemColor: Color(0xFF2ECC71),
          unselectedItemColor: Color(0xFF8E8E93),
        ),
      ),
      // ✅ البداية دلوقتي بقت الـ Splash Screen هي اللي بتحدد هتروح فين
      home: const SplashScreen(),
    );
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});
  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const HomeScreen(),
    const InsightsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.insights), label: 'Insights'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
