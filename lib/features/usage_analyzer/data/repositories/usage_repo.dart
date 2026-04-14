import 'package:flutter/services.dart';

class UsageRepository {
  static const _channel = MethodChannel('com.subtrack/usage_stats');

  Future<bool> hasPermission() async {
    return await _channel.invokeMethod<bool>('hasPermission') ?? false;
  }

  Future<void> requestPermission() async {
    await _channel.invokeMethod('requestPermission');
  }

  Future<List<AppUsageStat>> getUsageStats() async {
    final List<dynamic> raw = await _channel.invokeMethod('getUsageStats');

    return raw.map((item) {
      final map = Map<String, dynamic>.from(item);
      return AppUsageStat(
        packageName: map['packageName'] as String,
        lastTimeUsed:
            DateTime.fromMillisecondsSinceEpoch(map['lastTimeUsed'] as int),
        totalTimeMs: map['totalTime'] as int,
        launchCount: map['launchCount'] as int,
      );
    }).toList();
  }
}

class AppUsageStat {
  final String packageName;
  final DateTime lastTimeUsed;
  final int totalTimeMs;
  final int launchCount;

  AppUsageStat({
    required this.packageName,
    required this.lastTimeUsed,
    required this.totalTimeMs,
    required this.launchCount,
  });

  int get daysSinceLastUse => DateTime.now().difference(lastTimeUsed).inDays;

  bool get isUnused => daysSinceLastUse > 14;
}
