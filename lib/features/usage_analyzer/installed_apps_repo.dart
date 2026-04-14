import 'package:device_apps/device_apps.dart';
import 'package:subtrack/core/constants/subscription_apps.dart';

class InstalledAppsRepository {
  /// جلب كل التطبيقات المثبتة (تستثني تطبيقات النظام)
  Future<List<Application>> getInstalledApps() async {
    return await DeviceApps.getInstalledApplications(
      includeAppIcons: true,
      includeSystemApps: false,
      onlyAppsWithLaunchIntent: true,
    );
  }

  /// تصفية التطبيقات التي قد تحتوي على اشتراكات
  Future<List<Application>> getSubscriptionCandidates() async {
    final allApps = await getInstalledApps();
    final knownPackages = SubscriptionAppsList.packages;

    return allApps.where((app) {
      return knownPackages.contains(app.packageName);
    }).toList();
  }
}
