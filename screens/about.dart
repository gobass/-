import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('عن التطبيق')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('مُخرج حياتك - Life Director AI', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('فكرة: ...\nتطوير: ...\nسياسة الخصوصية: ...'),
            SizedBox(height: 32),
            Text('هذا التطبيق يحول حياتك اليومية إلى فيلم سينمائي بإبداع الذكاء الاصطناعي.'),
          ],
        ),
      ),
    );
  }
} 