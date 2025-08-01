import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import '../services/storage_service.dart';
import '../services/firestore_service.dart';

class CameraLogScreen extends StatefulWidget {
  const CameraLogScreen({super.key});

  @override
  State<CameraLogScreen> createState() => _CameraLogScreenState();
}

class _CameraLogScreenState extends State<CameraLogScreen> {
  bool _loading = false;
  String? _message;
  final ImagePicker _picker = ImagePicker();
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool _isRecording = false;
  String? _audioPath;

  Future<void> _pickMedia(ImageSource source, {bool isVideo = false}) async {
    setState(() { _loading = true; _message = null; });
    final picked = isVideo
        ? await _picker.pickVideo(source: source)
        : await _picker.pickImage(source: source);
    if (picked != null) {
      final file = File(picked.path);
      final url = await StorageService.uploadFile(file, isVideo ? 'videos' : 'images');
      if (url != null) {
        await FirestoreService.addMemory(url, isVideo ? 'video' : 'image');
        setState(() { _message = isVideo ? 'تم رفع الفيديو!' : 'تم رفع الصورة!'; });
      } else {
        setState(() { _message = 'فشل الرفع.'; });
      }
    }
    setState(() { _loading = false; });
  }

  Future<void> _toggleRecording() async {
    if (!_isRecording) {
      await _recorder.openRecorder();
      final dir = await getTemporaryDirectory();
      _audioPath = '${dir.path}/note_${DateTime.now().millisecondsSinceEpoch}.aac';
      await _recorder.startRecorder(toFile: _audioPath);
      setState(() { _isRecording = true; });
    } else {
      await _recorder.stopRecorder();
      setState(() { _isRecording = false; });
      if (_audioPath != null) {
        setState(() { _loading = true; });
        final file = File(_audioPath!);
        final url = await StorageService.uploadFile(file, 'audio');
        if (url != null) {
          await FirestoreService.addMemory(url, 'audio');
          setState(() { _message = 'تم رفع الملاحظة الصوتية!'; });
        } else {
          setState(() { _message = 'فشل رفع الصوت.'; });
        }
        setState(() { _loading = false; });
      }
    }
  }

  @override
  void dispose() {
    _recorder.closeRecorder();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('توثيق اللحظة')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _loading ? null : () async {
                final res = await showModalBottomSheet<String>(
                  context: context,
                  builder: (ctx) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.camera_alt),
                        title: const Text('التقط صورة'),
                        onTap: () => Navigator.pop(ctx, 'image'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.videocam),
                        title: const Text('سجل فيديو'),
                        onTap: () => Navigator.pop(ctx, 'video'),
                      ),
                    ],
                  ),
                );
                if (res == 'image') {
                  await _pickMedia(ImageSource.camera, isVideo: false);
                } else if (res == 'video') {
                  await _pickMedia(ImageSource.camera, isVideo: true);
                }
              },
              child: const Text('التقط صورة أو سجل فيديو'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _toggleRecording,
              child: Text(_isRecording ? 'إيقاف التسجيل الصوتي' : 'إضافة ملاحظة صوتية'),
            ),
            if (_loading) ...[
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
            ],
            if (_message != null) ...[
              const SizedBox(height: 24),
              Text(_message!, style: const TextStyle(color: Colors.green)),
            ],
          ],
        ),
      ),
    );
  }
} 