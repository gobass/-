import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class GalleryPickerScreen extends StatelessWidget {
  const GalleryPickerScreen({super.key});

  Future<void> _pickMedia(BuildContext context, {bool isVideo = false}) async {
    final picker = ImagePicker();
    final picked = isVideo
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      // TODO: أضف منطق رفع الملف
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم اختيار ملف من المعرض!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اختيار من المعرض')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _pickMedia(context, isVideo: false),
              child: const Text('اختيار صورة'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _pickMedia(context, isVideo: true),
              child: const Text('اختيار فيديو'),
            ),
          ],
        ),
      ),
    );
  }
} 