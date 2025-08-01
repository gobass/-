import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home.dart';

class SplashLoginScreen extends StatefulWidget {
  const SplashLoginScreen({super.key});

  @override
  State<SplashLoginScreen> createState() => _SplashLoginScreenState();
}

class _SplashLoginScreenState extends State<SplashLoginScreen> {
  bool _loading = false;
  String? _error;

  void _login(bool asGuest) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final user = asGuest
        ? await AuthService.signInAsGuest()
        : await AuthService.signInWithGoogle();
    setState(() => _loading = false);
    if (user != null && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      setState(() => _error = 'فشل تسجيل الدخول. حاول مرة أخرى.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.movie_creation_outlined, size: 80, color: Colors.deepPurple),
              const SizedBox(height: 24),
              const Text(
                'مُخرج حياتك - Life Director AI',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              if (_loading) const CircularProgressIndicator(),
              if (!_loading) ...[
                ElevatedButton.icon(
                  icon: const Icon(Icons.login),
                  label: const Text('تسجيل دخول بحساب جوجل'),
                  style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _login(false),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.person_outline),
                  label: const Text('دخول كضيف'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _login(true),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 24),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }
} 