import 'package:flutter/material.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الاشتراك المميز')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('اشترك في الباقة المميزة واحصل على مزايا إضافية!'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: null, // TODO: أضف منطق الدفع
              child: const Text('اشترك الآن'),
            ),
          ],
        ),
      ),
    );
  }
} 