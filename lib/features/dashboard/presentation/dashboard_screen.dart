import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subtrack/shared/providers/subscription_provider.dart';
import 'package:subtrack/features/subscriptions/domain/subscription_detector.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSubs = ref.watch(detectedSubscriptionsProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: asyncSubs.when(
            loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.cyanAccent)),
            error: (e, _) => Center(
                child: Text('Error: $e',
                    style: const TextStyle(color: Colors.white))),
            data: (subs) {
              final wasted = subs
                  .where((s) => s.status == SubscriptionStatus.possiblyWasted)
                  .toList();
              final monthly =
                  wasted.fold(0.0, (sum, s) => sum + s.estimatedPrice);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildSummaryCards(monthly),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      'All Subscriptions',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // قائمة التطبيقات
                  Expanded(
                    child: subs.isEmpty
                        ? Center(
                            child: Text('No apps found',
                                style:
                                    GoogleFonts.poppins(color: Colors.white54)))
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: subs.length,
                            itemBuilder: (context, index) {
                              return _SubscriptionTile(sub: subs[index]);
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SubTrack',
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
              Text('Your Subscriptions',
                  style: GoogleFonts.poppins(
                      color: Colors.cyanAccent, fontSize: 14)),
            ],
          ),
          const CircleAvatar(
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(double monthlyCost) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _SummaryCard(
            label: 'Wasted Monthly',
            value: '\$${monthlyCost.toStringAsFixed(2)}',
            icon: Icons.money_off, // تم تغيير الأيقونة
            color: Colors.redAccent,
          ),
          const SizedBox(width: 16),
          _SummaryCard(
            label: 'Yearly Loss',
            value: '\$${(monthlyCost * 12).toStringAsFixed(2)}',
            icon: Icons.warning, // تم تغيير الأيقونة
            color: Colors.orangeAccent,
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 16),
            Text(value,
                style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label,
                style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionTile extends StatelessWidget {
  final DetectedSubscription sub;
  const _SubscriptionTile({required this.sub});

  @override
  Widget build(BuildContext context) {
    final isWasted = sub.status == SubscriptionStatus.possiblyWasted;
    final themeColor = isWasted ? Colors.redAccent : Colors.greenAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 16, left: 20, right: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: themeColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(Icons.apps, color: themeColor),
        ),
        title: Text(sub.appName,
            style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            isWasted
                ? 'Not used for ${sub.daysSinceLastUse} days'
                : 'Active (used ${sub.daysSinceLastUse} days ago)',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${sub.estimatedPrice.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                  color: themeColor, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              '/month',
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
