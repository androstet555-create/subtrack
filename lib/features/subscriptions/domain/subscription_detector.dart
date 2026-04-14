import '../../usage_analyzer/data/repositories/usage_repo.dart';
import '../../usage_analyzer/installed_apps_repo.dart';
import '../../../core/constants/subscription_apps.dart';

const int kUnusedThresholdDays = 14;

class SubscriptionDetector {
  final InstalledAppsRepository _appsRepo;
  final UsageRepository _usageRepo;

  SubscriptionDetector(this._appsRepo, this._usageRepo);

  Future<List<DetectedSubscription>> detectUnused() async {
    // 1. جلب بيانات الاستخدام
    final usageStats = await _usageRepo.getUsageStats();
    final usageMap = {for (var s in usageStats) s.packageName: s};

    // 2. جلب التطبيقات المرشحة للاشتراك
    final candidates = await _appsRepo.getSubscriptionCandidates();

    final detected = <DetectedSubscription>[];

    for (final app in candidates) {
      final usage = usageMap[app.packageName];
      final info = SubscriptionAppsList.knownPrices[app.packageName];

      // 3. تطبيق الخوارزمية
      final isUnused =
          usage == null || usage.daysSinceLastUse > kUnusedThresholdDays;

      detected.add(DetectedSubscription(
        packageName: app.packageName,
        appName: app.appName,
        lastOpened: usage?.lastTimeUsed,
        daysSinceLastUse: usage?.daysSinceLastUse ?? 9999,
        estimatedPrice: info?.price ?? 0.0,
        currency: info?.currency ?? 'USD',
        status: isUnused
            ? SubscriptionStatus.possiblyWasted
            : SubscriptionStatus.activelyUsed,
      ));
    }

    // 4. الترتيب: الأسوأ أولاً (اللي متفتحش من زمان يظهر فوق)
    detected.sort((a, b) => b.daysSinceLastUse.compareTo(a.daysSinceLastUse));

    return detected;
  }

  /// حساب إجمالي التكلفة الشهرية للاشتراكات غير المستخدمة
  double calcWastedMonthly(List<DetectedSubscription> subs) {
    return subs
        .where((s) => s.status == SubscriptionStatus.possiblyWasted)
        .fold(0.0, (sum, s) => sum + s.estimatedPrice);
  }
}

enum SubscriptionStatus { possiblyWasted, activelyUsed, unknown }

class DetectedSubscription {
  final String packageName;
  final String appName;
  final DateTime? lastOpened;
  final int daysSinceLastUse;
  final double estimatedPrice;
  final String currency;
  final SubscriptionStatus status;

  DetectedSubscription({
    required this.packageName,
    required this.appName,
    this.lastOpened,
    required this.daysSinceLastUse,
    required this.estimatedPrice,
    required this.currency,
    required this.status,
  });
}
