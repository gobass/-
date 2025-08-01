import 'package:flutter/material.dart';

class BackupRestoreScreen extends StatelessWidget {
  const BackupRestoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('النسخ الاحتياطي والاستعادة')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: null, // TODO: أضف منطق النسخ الاحتياطي
              child: const Text('حفظ نسخة احتياطية'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: null, // TODO: أضف منطق الاستعادة
              child: const Text('استعادة النسخة الاحتياطية'),
            ),
          ],
        ),
      ),
    );
  }
} 