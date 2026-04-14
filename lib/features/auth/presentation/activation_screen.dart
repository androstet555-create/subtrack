import 'package:flutter/material.dart';
import 'package:subtrack/core/services/security_service.dart';
import 'package:subtrack/main.dart'; // عشان نروح للشاشة الرئيسية بعد التفعيل

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final TextEditingController _keyController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _activate() async {
    if (_keyController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final securityService = SecurityService();
    // هنا التطبيق بيكلم سيرفر جمرود يتأكد من الكود
    final result =
        await securityService.activateWithGumroad(_keyController.text);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result == 'success') {
      // لو الكود صح، نوديه للشاشة الرئيسية
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainNavigator()),
      );
    } else {
      // لو الكود غلط أو مستخدم قبل كدة، نطلعله رسالة الإيرور
      setState(() {
        _errorMessage = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2027),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.vpn_key, size: 80, color: Colors.cyanAccent),
              const SizedBox(height: 24),
              const Text(
                'Activate SubTrack',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter your Gumroad License Key',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 16),
              ),
              const SizedBox(height: 32),

              // مربع إدخال الكود
              TextField(
                controller: _keyController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'XXXX-XXXX-XXXX-XXXX',
                  hintStyle: const TextStyle(color: Colors.white24),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(Icons.key, color: Colors.cyanAccent),
                ),
              ),
              const SizedBox(height: 16),

              // رسالة الخطأ (لو الكود غلط)
              if (_errorMessage.isNotEmpty)
                Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                  textAlign: TextAlign.center,
                ),

              const SizedBox(height: 24),

              // زرار التفعيل
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isLoading ? null : _activate,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.black, strokeWidth: 2))
                    : const Text('Activate App',
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
              ),

              const SizedBox(height: 24),
              const Text(
                'Get your license key from Gumroad after purchase.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 12),
              )
            ],
          ),
        ),
      ),
    );
  }
}
