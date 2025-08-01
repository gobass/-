import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';

class AiMoodCheckScreen extends StatefulWidget {
  const AiMoodCheckScreen({super.key});

  @override
  State<AiMoodCheckScreen> createState() => _AiMoodCheckScreenState();
}

class _AiMoodCheckScreenState extends State<AiMoodCheckScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _result;
  bool _loading = false;

  Future<void> _analyzeMood() async {
    setState(() { _loading = true; _result = null; });
    final mood = AiService.mockAnalyzeMood(_controller.text);
    final scene = AiService.generateSceneForMood(mood);
    await FirestoreService.saveDailyScene(scene);
    setState(() {
      _result = scene['text'];
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Mood Check')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('كيف تشعر اليوم؟ (اكتب شعورك أو وصفك ليومك)', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              minLines: 1,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _analyzeMood,
              child: _loading ? const CircularProgressIndicator() : const Text('حلل مشاعري وولّد سيناريو (محلي)'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading
                  ? null
                  : () async {
                      setState(() { _loading = true; _result = null; });
                      final mood = await AiService.analyzeMoodWithOpenAI(_controller.text);
                      setState(() { _result = mood; _loading = false; });
                    },
              child: const Text('حلل مشاعري عبر OpenAI'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading
                  ? null
                  : () async {
                      // مثال: تحويل ملف صوتي ثابت لنص (استبدل المسار حسب الحاجة)
                      setState(() { _loading = true; _result = null; });
                      final text = await AiService.transcribeAudioWithWhisper('/path/to/audio.aac');
                      setState(() { _result = text; _loading = false; });
                    },
              child: const Text('حوّل صوت لنص (Whisper API)'),
            ),
            if (_result != null) ...[
              const SizedBox(height: 32),
              Text('سيناريو اليوم المناسب لمزاجك:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_result!, style: const TextStyle(fontSize: 20, color: Colors.deepPurple)),
            ],
          ],
        ),
      ),
    );
  }
} 