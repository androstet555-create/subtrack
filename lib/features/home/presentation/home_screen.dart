import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:device_apps/device_apps.dart';
import 'package:intl/intl.dart';
import 'package:subtrack/features/subscriptions/domain/sub_item.dart';
import 'package:subtrack/features/subscriptions/presentation/installed_apps_screen.dart';
import 'package:subtrack/core/services/analytics_service.dart';
import 'package:subtrack/core/services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isFabVisible = true;

  @override
  void initState() {
    super.initState();

    // ✅ لا تطلب صلاحيات Usage Stats إلا على أندرويد
    if (Platform.isAndroid) {
      _checkUsagePermission();
    }

    _scrollController.addListener(() {
      if (_scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isFabVisible) setState(() => _isFabVisible = false);
      } else if (_scrollController.position.userScrollDirection ==
          ScrollDirection.forward) {
        if (!_isFabVisible) setState(() => _isFabVisible = true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  DateTime _calculateNextNotificationTime({
    required DateTime startDate,
    required String cycle,
    required int preReminderDays,
    required TimeOfDay reminderTime,
  }) {
    DateTime nextDate = startDate;
    DateTime now = DateTime.now();

    while (true) {
      DateTime reminderDate = nextDate.subtract(Duration(days: preReminderDays));
      DateTime exactTime = DateTime(reminderDate.year, reminderDate.month,
          reminderDate.day, reminderTime.hour, reminderTime.minute);

      if (exactTime.isAfter(now)) return exactTime;

      if (cycle == 'Monthly') {
        nextDate = DateTime(nextDate.year, nextDate.month + 1, nextDate.day);
      } else if (cycle == 'Yearly') {
        nextDate = DateTime(nextDate.year + 1, nextDate.month, nextDate.day);
      } else if (cycle == 'Weekly') {
        nextDate = nextDate.add(const Duration(days: 7));
      }
    }
  }

  Future<void> _checkUsagePermission() async {
    bool hasPermission = await AnalyticsService.checkPermission();
    if (!hasPermission) {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title:
              const Text('Track Usage?', style: TextStyle(color: Colors.white)),
          content: const Text(
            'To find wasted subscriptions, we need permission to see app usage time. This data stays on your phone!',
            style: TextStyle(color: Color(0xFFE0E0E0)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later',
                  style: TextStyle(color: Color(0xFF8E8E93))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71)),
              onPressed: () async {
                Navigator.pop(context);
                await AnalyticsService.openPermissionSettings();
              },
              child: const Text('Enable',
                  style: TextStyle(
                      color: Color(0xFF121212), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  double _calculateUpcoming7DaysTotal(Iterable<SubItem> subs) {
    double totalUpcoming = 0;
    DateTime now = DateTime.now();
    DateTime nextWeek = now.add(const Duration(days: 7));

    for (var sub in subs) {
      DateTime nextPayment = sub.paymentDate;

      while (nextPayment.isBefore(now)) {
        if (sub.cycle.toLowerCase() == 'monthly') {
          nextPayment = DateTime(
              nextPayment.year, nextPayment.month + 1, nextPayment.day);
        } else if (sub.cycle.toLowerCase() == 'yearly') {
          nextPayment = DateTime(
              nextPayment.year + 1, nextPayment.month, nextPayment.day);
        } else if (sub.cycle.toLowerCase() == 'weekly') {
          nextPayment = nextPayment.add(const Duration(days: 7));
        } else {
          nextPayment = nextPayment.add(const Duration(days: 30));
        }
      }

      if (nextPayment.isBefore(nextWeek) ||
          nextPayment.isAtSameMomentAs(nextWeek)) {
        totalUpcoming += sub.cost;
      }
    }
    return totalUpcoming;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<SubItem>('subscriptions').listenable(),
      builder: (context, Box<SubItem> box, _) {
        Map<String, double> activeCostsByCurrency = {};
        for (var sub in box.values) {
          double monthlyPrice = sub.cost;
          if (sub.cycle == 'Yearly') monthlyPrice = sub.cost / 12;
          if (sub.cycle == 'Weekly') monthlyPrice = sub.cost * 4;

          activeCostsByCurrency[sub.currency] =
              (activeCostsByCurrency[sub.currency] ?? 0) + monthlyPrice;
        }

        var sortedCosts = activeCostsByCurrency.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        double upcomingTotal = _calculateUpcoming7DaysTotal(box.values);

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        const Text(
                          'Where is your money going?',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE0E0E0)),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Stop wasted subscriptions and start saving today!',
                          style: TextStyle(
                              color: Color(0xFF2ECC71),
                              fontSize: 12,
                              fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTopWidget(
                                title: 'Active Cost',
                                amounts: sortedCosts.isEmpty
                                    ? [const MapEntry('EGP', 0.0)]
                                    : sortedCosts,
                                subtitle: 'Per Month',
                                icon: Icons.account_balance_wallet,
                                color: const Color(0xFF2ECC71)),
                            const SizedBox(width: 12),
                            _buildTopWidget(
                                title: 'Savings',
                                amounts: [const MapEntry('', 0.0)],
                                subtitle: 'Coming Soon',
                                icon: Icons.savings,
                                color: const Color(0xFF8E8E93)),
                          ],
                        ),
                        if (upcomingTotal > 0) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E1E),
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: const Color(0xFF333333)),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF2ECC71).withOpacity(0.05),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                )
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2ECC71)
                                        .withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                      Icons.calendar_month_rounded,
                                      color: Color(0xFF2ECC71),
                                      size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Upcoming 7 Days',
                                        style: TextStyle(
                                            color: Color(0xFF8E8E93),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Due soon! Be prepared.',
                                        style: TextStyle(
                                            color: const Color(0xFFE0E0E0)
                                                .withOpacity(0.9),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  upcomingTotal.toStringAsFixed(2),
                                  style: const TextStyle(
                                      color: Color(0xFF2ECC71),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        const Text('Active Subscriptions',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE0E0E0))),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                box.isEmpty
                    ? const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text('No subscriptions yet. Add one!',
                              style: TextStyle(color: Color(0xFF8E8E93))),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final sub = box.getAt(index)!;
                              return _buildSubItem(
                                  sub: sub, box: box, index: index);
                            },
                            childCount: box.length,
                          ),
                        ),
                      ),
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
          floatingActionButton: AnimatedSlide(
            duration: const Duration(milliseconds: 300),
            offset: _isFabVisible ? Offset.zero : const Offset(0, 2),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _isFabVisible ? 1.0 : 0.0,
              child: FloatingActionButton.extended(
                onPressed: () => _showAddBottomSheet(context),
                backgroundColor: const Color(0xFF2ECC71),
                icon: const Icon(Icons.add, color: Color(0xFF121212)),
                label: const Text('Add Sub',
                    style: TextStyle(
                        color: Color(0xFF121212), fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopWidget(
      {required String title,
      required List<MapEntry<String, double>> amounts,
      required String subtitle,
      required IconData icon,
      required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF333333))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: amounts.asMap().entries.map((entry) {
                int index = entry.key;
                String currency = entry.value.key;
                double amount = entry.value.value;

                double fontSize = index == 0 ? 18.0 : 14.0;
                Color textColor = index == 0
                    ? const Color(0xFF2ECC71)
                    : const Color(0xFFE0E0E0);
                FontWeight weight =
                    index == 0 ? FontWeight.bold : FontWeight.w600;

                return Padding(
                  padding: EdgeInsets.only(
                      bottom: index == amounts.length - 1 ? 0 : 2.0),
                  child: Text(
                    currency.isEmpty
                        ? amount.toStringAsFixed(2)
                        : '${amount.toStringAsFixed(2)} $currency',
                    style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: weight,
                        color: textColor),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE0E0E0))),
            const SizedBox(height: 4),
            Text(subtitle,
                style: const TextStyle(fontSize: 9, color: Color(0xFF8E8E93))),
          ],
        ),
      ),
    );
  }

  Widget _buildSubItem(
      {required SubItem sub, required Box box, required int index}) {
    return GestureDetector(
      onTap: () =>
          _showSubscriptionForm(context, existingSub: sub, index: index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF333333))),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: sub.isExternal
                  ? Colors.orangeAccent.withOpacity(0.2)
                  : Colors.transparent,
              backgroundImage: sub.icon != null && sub.icon!.isNotEmpty
                  ? MemoryImage(sub.icon!)
                  : null,
              child: sub.icon == null || sub.icon!.isEmpty
                  ? Icon(sub.isExternal ? Icons.storefront : Icons.apps,
                      color: sub.isExternal
                          ? Colors.orangeAccent
                          : const Color(0xFF2ECC71))
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sub.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFFE0E0E0))),
                  Text(
                      '${sub.planType} • ${sub.cycle} • Started ${DateFormat('MMM dd').format(sub.paymentDate)}',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF8E8E93))),
                  const SizedBox(height: 4),
                  if (sub.intentToCancel)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4)),
                      child: const Text('Planning to cancel',
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                  if (sub.note != null && sub.note!.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.note_alt_outlined,
                            color: Color(0xFF8E8E93), size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(sub.note!,
                              style: const TextStyle(
                                  color: Color(0xFF8E8E93),
                                  fontSize: 11,
                                  fontStyle: FontStyle.italic)),
                        ),
                      ],
                    ),
                  const SizedBox(height: 4),
                  FutureBuilder<double>(
                    future: sub.isExternal
                        ? Future.value(-1.0)
                        : (!Platform.isAndroid)
                            ? Future.value(-1.0)
                            : AnalyticsService.getAppUsageInMinutes(
                                sub.packageName),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Text('Analyzing usage...',
                            style: TextStyle(
                                fontSize: 10, color: Color(0xFF8E8E93)));
                      }

                      double minutes = snapshot.data ?? 0.0;
                      if (minutes == -1.0) return const SizedBox();

                      String usageText;
                      Color usageColor;

                      if (minutes == 0) {
                        usageText = 'Not used this month!';
                        usageColor = Colors.redAccent;
                      } else if (minutes < 60) {
                        usageText =
                            'Used: ${minutes.toStringAsFixed(0)}m this month';
                        usageColor = Colors.orangeAccent;
                      } else {
                        usageText =
                            'Used: ${(minutes / 60).toStringAsFixed(1)}h this month';
                        usageColor = const Color(0xFF2ECC71);
                      }

                      return Text(usageText,
                          style: TextStyle(
                              fontSize: 11,
                              color: usageColor,
                              fontWeight: FontWeight.bold));
                    },
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${sub.cost.toStringAsFixed(2)} ${sub.currency}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFFE0E0E0))),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Color(0xFF8E8E93), size: 20),
                      onPressed: () => _showSubscriptionForm(context,
                          existingSub: sub, index: index),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent, size: 20),
                      onPressed: () {
                        NotificationService.cancelSubscriptionReminder(
                            sub.id.hashCode);
                        box.deleteAt(index);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBottomSheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (bottomSheetContext) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add New Subscription',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE0E0E0))),
            const SizedBox(height: 24),
            ListTile(
              leading:
                  const Icon(Icons.phone_android, color: Color(0xFF2ECC71)),
              title: const Text('Pick App from Phone',
                  style: TextStyle(color: Color(0xFFE0E0E0))),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                final selectedApp = await Navigator.push(
                    parentContext,
                    MaterialPageRoute(
                        builder: (context) => const InstalledAppsScreen()));

                if (selectedApp != null && parentContext.mounted) {
                  _showSubscriptionForm(parentContext,
                      app: selectedApp as Application);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.storefront, color: Colors.orangeAccent),
              title: const Text('Add External (e.g. Gym, Club)',
                  style: TextStyle(color: Color(0xFFE0E0E0))),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                _showSubscriptionForm(parentContext, app: null);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSubscriptionForm(BuildContext context,
      {Application? app, SubItem? existingSub, int? index}) {
    final bool isEditing = existingSub != null;
    final bool isExternal = isEditing ? existingSub.isExternal : app == null;

    final nameController = TextEditingController(
        text: isEditing ? existingSub.name : (app?.appName ?? ''));
    final priceController = TextEditingController(
        text: isEditing ? existingSub.cost.toString() : '');
    final customCurrencyController = TextEditingController();
    final noteController =
        TextEditingController(text: isEditing ? (existingSub.note ?? '') : '');

    String selectedCycle = isEditing ? existingSub.cycle : 'Monthly';
    String selectedCurrency = isEditing ? existingSub.currency : 'EGP';
    String selectedPlanType = isEditing ? existingSub.planType : 'Personal';
    DateTime selectedDate =
        isEditing ? existingSub.paymentDate : DateTime.now();
    bool intentToCancel = isEditing ? existingSub.intentToCancel : false;
    int preReminderDays = isEditing ? existingSub.preReminderDays : 1;

    // ✅ قراءة الوقت الافتراضي من الإعدادات عشان نستخدمه لو ده اشتراك جديد
    var settingsBox = Hive.box('settings');
    int defaultHour = settingsBox.get('alertHour', defaultValue: 10);
    int defaultMinute = settingsBox.get('alertMinute', defaultValue: 0);

    // ✅ الوقت المخصص للاشتراك ده بس
    TimeOfDay selectedTime = isEditing
        ? TimeOfDay(
            hour: existingSub.reminderHour, minute: existingSub.reminderMinute)
        : TimeOfDay(hour: defaultHour, minute: defaultMinute);

    final List<String> popularCurrencies = [
      'EGP',
      'USD',
      'EUR',
      'GBP',
      'SAR',
      'AED',
      'DZD',
      'MAD',
      'INR',
      'CAD',
      'AUD',
      'Other'
    ];

    if (isEditing && !popularCurrencies.contains(existingSub.currency)) {
      selectedCurrency = 'Other';
      customCurrencyController.text = existingSub.currency;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        final DateTime nextNotification = _calculateNextNotificationTime(
          startDate: selectedDate,
          cycle: selectedCycle,
          preReminderDays: preReminderDays,
          reminderTime: selectedTime,
        );

        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text(
              isEditing
                  ? 'Edit Subscription'
                  : (isExternal ? 'Add External Sub' : 'Add ${app?.appName}'),
              style: const TextStyle(color: Color(0xFFE0E0E0))),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isExternal || isEditing)
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Color(0xFFE0E0E0)),
                    decoration: const InputDecoration(
                        labelText: 'Subscription Name',
                        labelStyle: TextStyle(color: Color(0xFF8E8E93))),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Color(0xFFE0E0E0)),
                        decoration: const InputDecoration(
                            labelText: 'Cost',
                            labelStyle: TextStyle(color: Color(0xFF8E8E93))),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: DropdownButton<String>(
                        value: selectedCurrency,
                        dropdownColor: const Color(0xFF1E1E1E),
                        isExpanded: true,
                        style: const TextStyle(color: Color(0xFFE0E0E0)),
                        items: popularCurrencies.map((String value) {
                          return DropdownMenuItem<String>(
                              value: value, child: Text(value));
                        }).toList(),
                        onChanged: (newValue) =>
                            setState(() => selectedCurrency = newValue!),
                      ),
                    ),
                  ],
                ),
                if (selectedCurrency == 'Other') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: customCurrencyController,
                    style: const TextStyle(color: Color(0xFFE0E0E0)),
                    decoration: const InputDecoration(
                        labelText: 'Type Currency (e.g. KWD, JPY)',
                        labelStyle: TextStyle(color: Colors.orangeAccent)),
                  ),
                ],
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedPlanType,
                  dropdownColor: const Color(0xFF1E1E1E),
                  decoration: const InputDecoration(
                    labelText: 'Plan Type',
                    labelStyle: TextStyle(color: Color(0xFF8E8E93)),
                    prefixIcon: Icon(Icons.category_outlined,
                        color: Color(0xFF8E8E93), size: 20),
                  ),
                  style: const TextStyle(color: Color(0xFFE0E0E0)),
                  items: [
                    'Personal',
                    'Family',
                    'Business',
                    'Student',
                    'Free Trial',
                    'Shared',
                    'Pro / Freelance',
                    'Lifetime'
                  ]
                      .map((type) =>
                          DropdownMenuItem(value: type, child: Text(type)))
                      .toList(),
                  onChanged: (val) => setState(() => selectedPlanType = val!),
                ),
                const SizedBox(height: 16),
                DropdownButton<String>(
                  value: selectedCycle,
                  dropdownColor: const Color(0xFF1E1E1E),
                  isExpanded: true,
                  style: const TextStyle(color: Color(0xFFE0E0E0)),
                  items: ['Monthly', 'Yearly', 'Weekly'].map((String value) {
                    return DropdownMenuItem<String>(
                        value: value, child: Text(value));
                  }).toList(),
                  onChanged: (newValue) =>
                      setState(() => selectedCycle = newValue!),
                ),
                const SizedBox(height: 16),

                // ✅ Start Date
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Start Date',
                      style: TextStyle(color: Color(0xFF8E8E93), fontSize: 14)),
                  subtitle: Text(
                      DateFormat('MMM dd, yyyy').format(selectedDate),
                      style: const TextStyle(color: Color(0xFFE0E0E0))),
                  trailing: const Icon(Icons.calendar_today,
                      color: Color(0xFF8E8E93)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => selectedDate = picked);
                  },
                ),
                const Divider(color: Color(0xFF333333), height: 32),

                // ✅ Remind Me
                DropdownButtonFormField<int>(
                  initialValue: preReminderDays,
                  dropdownColor: const Color(0xFF1E1E1E),
                  decoration: const InputDecoration(
                    labelText: 'Remind Me',
                    labelStyle: TextStyle(color: Color(0xFF8E8E93)),
                    prefixIcon: Icon(Icons.event_available_outlined,
                        color: Color(0xFF8E8E93), size: 20),
                  ),
                  style: const TextStyle(color: Color(0xFFE0E0E0)),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('On payment day')),
                    DropdownMenuItem(value: 1, child: Text('1 Day before')),
                    DropdownMenuItem(value: 3, child: Text('3 Days before')),
                    DropdownMenuItem(value: 7, child: Text('1 Week before')),
                  ],
                  onChanged: (val) => setState(() => preReminderDays = val!),
                ),

                // ✅ اختيار الوقت المخصص للاشتراك
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reminder Time',
                      style: TextStyle(color: Color(0xFF8E8E93), fontSize: 14)),
                  subtitle: Text(selectedTime.format(context),
                      style: const TextStyle(color: Color(0xFFE0E0E0))),
                  trailing:
                      const Icon(Icons.access_time, color: Color(0xFF8E8E93)),
                  onTap: () async {
                    final picked = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                        builder: (context, child) => Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                    primary: Color(0xFF2ECC71),
                                    surface: Color(0xFF1E1E1E)),
                              ),
                              child: child!,
                            ));
                    if (picked != null) setState(() => selectedTime = picked);
                  },
                ),
                const SizedBox(height: 16),

                // 🎯 الرسالة الديناميكية اللي بتوضح ميعاد الإشعار الدقيق للعميل!
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xFF2ECC71).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFF2ECC71).withOpacity(0.3))),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active,
                          color: Color(0xFF2ECC71), size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Next Reminder:',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF2ECC71),
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                                DateFormat('MMM dd, yyyy • hh:mm a').format(nextNotification),
                                style: const TextStyle(
                                    color: Color(0xFFE0E0E0),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                TextField(
                  controller: noteController,
                  style:
                      const TextStyle(color: Color(0xFFE0E0E0), fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Add a Note (Optional)',
                    hintText: 'e.g., Cancel after free trial',
                    hintStyle: TextStyle(color: Color(0xFF555555)),
                    labelStyle: TextStyle(color: Color(0xFF8E8E93)),
                    prefixIcon: Icon(Icons.note_alt_outlined,
                        color: Color(0xFF8E8E93), size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: Colors.redAccent,
                  title: const Text('Intent to Cancel',
                      style: TextStyle(color: Color(0xFFE0E0E0), fontSize: 14)),
                  subtitle: const Text('We will remind you aggressively',
                      style: TextStyle(color: Color(0xFF8E8E93), fontSize: 10)),
                  value: intentToCancel,
                  onChanged: (val) => setState(() => intentToCancel = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel',
                    style: TextStyle(color: Color(0xFF8E8E93)))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71)),
              onPressed: () {
                if (nameController.text.isEmpty) return;
                final double cost =
                    double.tryParse(priceController.text) ?? 0.0;

                String finalCurrency = selectedCurrency;
                if (selectedCurrency == 'Other') {
                  finalCurrency = customCurrencyController.text.trim();
                  if (finalCurrency.isEmpty) finalCurrency = 'USD';
                }

                final newSub = SubItem(
                  id: isEditing ? existingSub.id : DateTime.now().toString(),
                  name: nameController.text,
                  packageName: isEditing
                      ? existingSub.packageName
                      : (app?.packageName ?? 'external'),
                  cost: cost,
                  currency: finalCurrency,
                  cycle: selectedCycle,
                  paymentDate: selectedDate, // بنحفظ Start Date في الداتا بيز
                  isExternal: isExternal,
                  icon: isEditing
                      ? existingSub.icon
                      : (app is ApplicationWithIcon ? app.icon : null),
                  note:
                      noteController.text.isEmpty ? null : noteController.text,
                  intentToCancel: intentToCancel,
                  preReminderDays: preReminderDays,
                  planType: selectedPlanType,
                  reminderHour: selectedTime.hour, // ✅ بنحفظ الساعة المخصصة
                  reminderMinute:
                      selectedTime.minute, // ✅ بنحفظ الدقيقة المخصصة
                );

                final box = Hive.box<SubItem>('subscriptions');
                if (isEditing) {
                  box.putAt(index!, newSub);
                } else {
                  box.add(newSub);
                }

                // 🚀 بنبعت التوقيت الدقيق المحسوب للإشعارات فوراً
                NotificationService.scheduleSubscriptionReminder(
                  id: newSub.id.hashCode,
                  title: intentToCancel
                      ? 'URGENT: Cancel ${newSub.name}?'
                      : 'Payment Reminder: ${newSub.name}',
                  body: intentToCancel
                      ? 'You planned to cancel this! It renews for ${newSub.cost} ${newSub.currency}.'
                      : 'Your payment is due soon!',
                  exactNotificationTime: nextNotification,
                );

                Navigator.pop(context);
              },
              child: const Text('Save',
                  style: TextStyle(
                      color: Color(0xFF121212), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }),
    );
  }
}
