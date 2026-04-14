import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _usageTracking = true;
  String _notificationStyle = 'Sound & Vibrate';
  String _defaultReminderDays = '1 Day Before';
  TimeOfDay _alertTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings(); // ✅ أول ما الشاشة تفتح، نقرأ الداتا من Hive
  }

  void _loadSettings() {
    if (!Hive.isBoxOpen('settings')) return;

    final box = Hive.box('settings');
    setState(() {
      _usageTracking = box.get('usageTracking', defaultValue: true);
      _notificationStyle =
          box.get('notificationStyle', defaultValue: 'Sound & Vibrate');
      _defaultReminderDays =
          box.get('defaultReminderDays', defaultValue: '1 Day Before');

      final int hour = box.get('alertHour', defaultValue: 10);
      final int minute = box.get('alertMinute', defaultValue: 0);
      _alertTime = TimeOfDay(hour: hour, minute: minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Settings',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE0E0E0))),
              const SizedBox(height: 30),
              const Text('Preferences',
                  style: TextStyle(
                      color: Color(0xFF8E8E93),
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildSwitchCard(
                title: 'App Usage Tracking',
                subtitle: 'Analyze screen time for savings',
                icon: Icons.analytics_outlined,
                color: const Color(0xFF2ECC71),
                value: _usageTracking,
                onChanged: (val) {
                  setState(() => _usageTracking = val);
                  Hive.box('settings').put('usageTracking', val); // ✅ حفظ
                },
              ),
              const SizedBox(height: 12),
              _buildDropdownCard(
                title: 'Notification Style',
                icon: Icons.notifications_active_outlined,
                color: const Color(0xFF2ECC71),
                value: _notificationStyle,
                items: [
                  'Sound & Vibrate',
                  'Sound Only',
                  'Vibrate Only',
                  'Silent'
                ],
                onChanged: (val) {
                  setState(() => _notificationStyle = val!);
                  Hive.box('settings').put('notificationStyle', val); // ✅ حفظ
                },
              ),
              const SizedBox(height: 12),
              _buildDropdownCard(
                title: 'Default Reminder',
                icon: Icons.event_available_outlined,
                color: const Color(0xFF2ECC71),
                value: _defaultReminderDays,
                items: [
                  'Same Day',
                  '1 Day Before',
                  '3 Days Before',
                  '1 Week Before'
                ],
                onChanged: (val) {
                  setState(() => _defaultReminderDays = val!);
                  Hive.box('settings').put('defaultReminderDays', val); // ✅ حفظ
                },
              ),
              const SizedBox(height: 12),
              _buildSettingCard(
                title: 'Preferred Alert Time',
                subtitle: _alertTime.format(context),
                icon: Icons.access_time,
                color: const Color(0xFF2ECC71),
                trailing:
                    const Icon(Icons.edit, color: Color(0xFF8E8E93), size: 20),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _alertTime,
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: Color(0xFF2ECC71),
                            surface: Color(0xFF1E1E1E),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null) {
                    setState(() => _alertTime = picked);
                    // ✅ حفظ الوقت بالساعة والدقيقة
                    var box = Hive.box('settings');
                    box.put('alertHour', picked.hour);
                    box.put('alertMinute', picked.minute);
                  }
                },
              ),
              const SizedBox(height: 32),
              const Text('Account & Data',
                  style: TextStyle(
                      color: Color(0xFF8E8E93),
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildSettingCard(
                title: 'License Status',
                subtitle: 'Activated via Gumroad License',
                icon: Icons.verified_user,
                color: Colors.greenAccent,
                trailing:
                    const Icon(Icons.check_circle, color: Colors.greenAccent),
              ),
              const SizedBox(height: 12),
              _buildSettingCard(
                title: 'Clear All Data',
                subtitle: 'Delete all subscriptions',
                icon: Icons.delete_forever,
                color: Colors.redAccent,
                onTap: () => _showDeleteDialog(context),
              ),
              const SizedBox(height: 40),
              const Center(
                child: Text('SubTrack v2.0.0\nCreated by Caesar',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF555555), fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingCard(
      {required String title,
      required String subtitle,
      required IconData icon,
      required Color color,
      Widget? trailing,
      VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF333333))),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Color(0xFFE0E0E0),
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Color(0xFF8E8E93), fontSize: 12)),
                  ]),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchCard(
      {required String title,
      required String subtitle,
      required IconData icon,
      required Color color,
      required bool value,
      required Function(bool) onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF333333))),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      color: Color(0xFFE0E0E0), fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style:
                      const TextStyle(color: Color(0xFF8E8E93), fontSize: 12)),
            ]),
          ),
          Switch(
            value: value,
            activeThumbColor: const Color(0xFF2ECC71),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownCard(
      {required String title,
      required IconData icon,
      required Color color,
      required String value,
      required List<String> items,
      required Function(String?) onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF333333))),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    color: Color(0xFFE0E0E0), fontWeight: FontWeight.bold)),
          ),
          DropdownButton<String>(
            value: value,
            dropdownColor: const Color(0xFF1E1E1E),
            underline: const SizedBox(),
            style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 12),
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF8E8E93)),
            items: items.map((String item) {
              return DropdownMenuItem<String>(value: item, child: Text(item));
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) onChanged(newValue);
            },
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Are you sure?',
            style: TextStyle(color: Color(0xFFE0E0E0))),
        content: const Text(
            'This will permanently delete all your subscriptions.',
            style: TextStyle(color: Color(0xFF8E8E93))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: Color(0xFF8E8E93)))),
          ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () async {
                await Hive.box('subscriptions').clear();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Delete',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}
