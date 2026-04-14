import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/usage_analyzer/data/repositories/usage_repo.dart';
import '../../features/usage_analyzer/installed_apps_repo.dart';
import '../../features/subscriptions/domain/subscription_detector.dart';

final detectorProvider = Provider((ref) => SubscriptionDetector(
      InstalledAppsRepository(),
      UsageRepository(),
    ));

final detectedSubscriptionsProvider = FutureProvider((ref) {
  final detector = ref.watch(detectorProvider);
  return detector.detectUnused();
});
