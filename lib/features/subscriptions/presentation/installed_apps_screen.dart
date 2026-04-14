import 'package:flutter/material.dart';
import 'package:device_apps/device_apps.dart';

class InstalledAppsScreen extends StatefulWidget {
  const InstalledAppsScreen({super.key});

  @override
  State<InstalledAppsScreen> createState() => _InstalledAppsScreenState();
}

class _InstalledAppsScreenState extends State<InstalledAppsScreen> {
  bool _includeSystemApps = false;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Select an App',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Color(0xFF8E8E93)),
        actions: [
          Row(
            children: [
              const Text('System Apps',
                  style: TextStyle(fontSize: 12, color: Colors.white54)),
              Switch(
                value: _includeSystemApps,
                activeThumbColor: const Color(0xFF8E8E93),
                onChanged: (val) => setState(() => _includeSystemApps = val),
              ),
            ],
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search apps...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF8E8E93)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Application>>(
              future: DeviceApps.getInstalledApplications(
                includeAppIcons: true,
                includeSystemApps: _includeSystemApps,
                onlyAppsWithLaunchIntent: true,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF8E8E93)));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child: Text('No apps found!',
                          style: TextStyle(color: Colors.white)));
                }

                List<Application> apps = snapshot.data!.where((app) {
                  return app.appName
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase());
                }).toList();

                apps.sort((a, b) =>
                    a.appName.toLowerCase().compareTo(b.appName.toLowerCase()));

                if (apps.isEmpty) {
                  return const Center(
                      child: Text('No results found.',
                          style: TextStyle(color: Colors.white54)));
                }

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: apps.length,
                  itemBuilder: (context, index) {
                    Application app = apps[index];
                    return ListTile(
                      leading: app is ApplicationWithIcon
                          ? CircleAvatar(
                              backgroundImage: MemoryImage(app.icon),
                              backgroundColor: Colors.transparent)
                          : const CircleAvatar(child: Icon(Icons.android)),
                      title: Text(app.appName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      subtitle: Text(app.packageName,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12)),
                      trailing: const Icon(Icons.arrow_forward_ios,
                          size: 16, color: Color(0xFF8E8E93)),
                      onTap: () {
                        // ✅ السر هنا: بنقفل الشاشة ونبعت بيانات التطبيق لورا
                        Navigator.pop(context, app);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
