import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurityService {
  final _storage = const FlutterSecureStorage();

  // ✅ اسم المنتج بتاعك على جمرود (اللينك)
  final String gumroadProductPermalink = 'subtrack';

  Future<bool> isActivated() async {
    String? status = await _storage.read(key: 'is_activated');
    return status == 'true';
  }

  Future<String> activateWithGumroad(String licenseKey) async {
    // ✅ 1. الكود السري المعقد بتاعك إنت بس (Master Key)
    // اختار كود طويل وصعب التخمين عشان لو حد حاول يخترق التطبيق
    if (licenseKey.trim() == 'CAESAR-MASTER-99X-2026-VIP') {
      await _storage.write(key: 'is_activated', value: 'true');
      return 'success';
    }

    // ✅ 2. لو مش الكود بتاعك، هيروح يكلم جمرود عادي جداً
    try {
      final response = await http.post(
        Uri.parse('https://api.gumroad.com/v2/licenses/verify'),
        body: {
          'product_permalink': gumroadProductPermalink,
          'license_key': licenseKey.trim(),
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        int uses = data['uses'] ?? 0;
        if (uses > 1) {
          return 'This key has already been used. Please purchase a new license.';
        }

        await _storage.write(key: 'is_activated', value: 'true');
        return 'success';
      } else {
        return data['message'] ?? 'Invalid License Key.';
      }
    } catch (e) {
      return 'Connection error. Please check your internet connection.';
    }
  }

  Future<void> deactivate() async {
    await _storage.delete(key: 'is_activated');
  }
}
