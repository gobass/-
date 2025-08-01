import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ShareMemoryScreen extends StatelessWidget {
  final String url;
  const ShareMemoryScreen({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مشاركة الذكرى')),
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.share),
          label: const Text('مشاركة على وسائل التواصل'),
          onPressed: () => Share.share(url),
        ),
      ),
    );
  }
} 