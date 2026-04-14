import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:subtrack/features/subscriptions/domain/sub_item.dart';
import 'package:subtrack/core/services/analytics_service.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<SubItem>('subscriptions').listenable(),
      builder: (context, Box<SubItem> box, _) {
        if (box.isEmpty) {
          return const Center(
              child: Text('Add subscriptions to see insights!',
                  style: TextStyle(color: Color(0xFF8E8E93))));
        }

        // حساب البيانات للـ Chart
        double appCosts = 0;
        double externalCosts = 0;
        double totalMonthly = 0;

        for (var sub in box.values) {
          double monthlyPrice =
              sub.cycle == 'Yearly' ? sub.cost / 12 : sub.cost;
          totalMonthly += monthlyPrice;
          if (sub.isExternal) {
            externalCosts += monthlyPrice;
          } else {
            appCosts += monthlyPrice;
          }
        }

        return Scaffold(
          backgroundColor: const Color(0xFF121212), // Deep Dark Background
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Financial Insights',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE0E0E0))),
                  const SizedBox(height: 24),

                  // كارت الـ Chart المطور
                  _buildChartCard(appCosts, externalCosts),

                  const SizedBox(height: 32),
                  const Text('Potential Savings',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE0E0E0))),
                  const SizedBox(height: 16),

                  // قائمة التطبيقات "الميتة"
                  _buildWastedList(box.values.toList()),
                  const SizedBox(height: 40), // مساحة في الأسفل
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChartCard(double apps, double external) {
    // الألوان الجديدة للـ Chart
    const Color appsColor = Color(0xFF2ECC71); // Neon Green
    const Color externalColor = Color(0xFF555555); // Dark Gray

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E), // Card Background
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF333333))),
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4, // المسافة بين الأجزاء
                centerSpaceRadius: 60, // تفريغ المنتصف عشان يكون Donut Chart
                sections: [
                  PieChartSectionData(
                    value: apps,
                    color: appsColor,
                    title: '', // ❌ إزالة النص من الجراف
                    radius: 35, // سمك الحلقة
                  ),
                  PieChartSectionData(
                    value: external,
                    color: externalColor,
                    title: '', // ❌ إزالة النص من الجراف
                    radius: 35,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          // الـ Legend الأنيق
          _buildLegendItem('Digital Apps', appsColor, apps),
          const SizedBox(height: 12),
          _buildLegendItem('External Services', externalColor, external),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Text(label,
                style: const TextStyle(
                    color: Color(0xFF8E8E93),
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          ],
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: const TextStyle(
              color: Color(0xFFE0E0E0),
              fontSize: 16,
              fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildWastedList(List<SubItem> subs) {
    return Column(
      children: subs.map((sub) {
        if (sub.isExternal) return const SizedBox();
        return FutureBuilder<double>(
          future: AnalyticsService.getAppUsageInMinutes(sub.packageName),
          builder: (context, snapshot) {
            double mins = snapshot.data ?? 0;
            if (mins > 10) return const SizedBox();

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  // خلفية أحمر غامق جداً عشان تناسب الدارك مود
                  color: const Color(0xFF3A1212),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.3))),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.warning_amber_rounded,
                        color: Colors.redAccent, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(sub.name,
                            style: const TextStyle(
                                color: Color(0xFFE0E0E0),
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('0 mins usage this month',
                            style: TextStyle(
                                color: Color(0xFF8E8E93), fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Save',
                          style: TextStyle(
                              color: Color(0xFF8E8E93), fontSize: 10)),
                      Text(
                          '${sub.cost.toStringAsFixed(2)} ${sub.currency}', // ضفنا العملة هنا
                          style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
