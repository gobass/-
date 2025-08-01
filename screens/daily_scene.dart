import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';
import 'package:audioplayers/audioplayers.dart';

class DailySceneScreen extends StatefulWidget {
  const DailySceneScreen({super.key});

  @override
  State<DailySceneScreen> createState() => _DailySceneScreenState();
}

class _DailySceneScreenState extends State<DailySceneScreen> {
  Map<String, dynamic>? _scene;
  String? _task;
  bool _loading = true;
  bool _playing = false;
  int _timer = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadScene();
  }

  Future<void> _loadScene() async {
    setState(() => _loading = true);
    final todayScene = await FirestoreService.getTodayScene();
    if (todayScene != null) {
      setState(() {
        _scene = todayScene;
        _loading = false;
      });
    } else {
      final generated = AiService.generateRandomScene();
      await FirestoreService.saveDailyScene(generated);
      setState(() {
        _scene = generated;
        _loading = false;
      });
    }
  }

  void _showTask() {
    setState(() {
      _task = AiService.generateRandomTask();
    });
  }

  Future<void> _startActing() async {
    if (_scene == null) return;
    setState(() {
      _playing = true;
      _timer = 10; // مؤقت 10 ثواني كمثال
    });
    // تشغيل المؤثر الصوتي (مؤقتًا من الأصول)
    await _audioPlayer.play(AssetSource('sounds/${_scene!['sound']}'));
    for (int i = 0; i < 10; i++) {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _timer = 9 - i);
    }
    setState(() => _playing = false);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المشهد اليومي')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _scene?['text'] ?? '',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Text('المزاج: ${_scene?['mood'] ?? ''}', style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _playing ? null : _startActing,
                    child: _playing
                        ? Text('المؤقت: $_timer')
                        : const Text('ابدأ تنفيذ المشهد (مؤثر صوتي + مؤقت)'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _showTask,
                    child: const Text('مهمتي اليوم'),
                  ),
                  if (_task != null) ...[
                    const SizedBox(height: 16),
                    Text(_task!, style: const TextStyle(fontSize: 18, color: Colors.deepPurple)),
                  ],
                ],
              ),
            ),
    );
  }
} 