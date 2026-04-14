import 'package:usage_stats/usage_stats.dart';

class AnalyticsService {
  // 1. فحص هل المستخدم مديني صلاحية التتبع ولا لأ
  static Future<bool> checkPermission() async {
    bool? isGranted = await UsageStats.checkUsagePermission();
    return isGranted ?? false;
  }

  // 2. فتح صفحة الإعدادات للمستخدم عشان يفعل الصلاحية
  static Future<void> openPermissionSettings() async {
    await UsageStats.grantUsagePermission();
  }

  // 3. أهم دالة: بتجيب عدد دقائق استخدام تطبيق معين في آخر شهر
  static Future<double> getAppUsageInMinutes(String packageName) async {
    DateTime endDate = DateTime.now();
    DateTime startDate = endDate.subtract(const Duration(days: 30));

    // بنجيب الإحصائيات من الأندرويد
    List<UsageInfo> usageStats =
        await UsageStats.queryUsageStats(startDate, endDate);

    try {
      // بندور على التطبيق بتاعنا في القائمة
      final appStats =
          usageStats.firstWhere((info) => info.packageName == packageName);
      double totalTimeInMs = double.parse(appStats.totalTimeInForeground!);
      return totalTimeInMs / 1000 / 60; // تحويل من ميلي ثانية لدقائق
    } catch (e) {
      return 0.0; // لو مش موجود يعني م تفتحش خالص
    }
  }
}
