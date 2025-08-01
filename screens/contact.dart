import 'package:flutter/material.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تواصل معنا')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text('للدعم الفني أو الاقتراحات، راسلنا عبر النموذج أدناه:'),
            const SizedBox(height: 24),
            const TextField(
              decoration: InputDecoration(labelText: 'بريدك الإلكتروني'),
            ),
            const SizedBox(height: 16),
            const TextField(
              decoration: InputDecoration(labelText: 'رسالتك'),
              minLines: 3,
              maxLines: 5,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: null, // TODO: أضف منطق الإرسال
              child: Text('إرسال'),
            ),
          ],
        ),
      ),
    );
  }
} 