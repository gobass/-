import 'dart:math';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AiService {
  // TODO: إضافة دوال تحليل المزاج وتوليد السيناريوهات

  static final List<Map<String, String>> _scenes = [
    {'text': 'اليوم أنت بطل فيلم أكشن! واجه تحديًا جديدًا بابتسامة.', 'mood': 'حماس', 'sound': 'action.mp3'},
    {'text': 'اليوم مشهد رومانسي: عبّر عن تقديرك لشخص تحبه.', 'mood': 'حب', 'sound': 'romantic.mp3'},
    {'text': 'اليوم مشهد درامي: شارك قصة مؤثرة مع صديق.', 'mood': 'دراما', 'sound': 'drama.mp3'},
    {'text': 'اليوم مشهد كوميدي: حاول إضحاك من حولك!', 'mood': 'ضحك', 'sound': 'comedy.mp3'},
    {'text': 'اليوم مشهد هادئ: استمتع بلحظة تأمل واسترخاء.', 'mood': 'هدوء', 'sound': 'calm.mp3'},
  ];

  static final List<String> _tasks = [
    'احكي لشخص كلمة شكراً اليوم.',
    'اكتب ملاحظة إيجابية لنفسك.',
    'التقط صورة لشيء جميل حولك.',
    'شارك ابتسامة مع شخص غريب.',
    'استمع لموسيقى تحبها لمدة 5 دقائق.',
  ];

  static Map<String, String> generateRandomScene() {
    final rand = Random();
    return _scenes[rand.nextInt(_scenes.length)];
  }

  static String generateRandomTask() {
    final rand = Random();
    return _tasks[rand.nextInt(_tasks.length)];
  }

  static String mockAnalyzeMood(String text) {
    final t = text.toLowerCase();
    if (t.contains('سعيد') || t.contains('فرح')) return 'حب';
    if (t.contains('حزين') || t.contains('تعب')) return 'دراما';
    if (t.contains('حماس') || t.contains('نشاط')) return 'حماس';
    if (t.contains('ضحك') || t.contains('مزح')) return 'ضحك';
    if (t.contains('هدوء') || t.contains('استرخاء')) return 'هدوء';
    return 'دراما';
  }

  static Map<String, String> generateSceneForMood(String mood) {
    return _scenes.firstWhere((s) => s['mood'] == mood, orElse: () => _scenes.first);
  }

  /// تحليل مشاعر نصية عبر OpenAI
  static Future<String> analyzeMoodWithOpenAI(String text) async {
    // ضع مفتاح OpenAI الخاص بك هنا
    const apiKey = 'YOUR_OPENAI_API_KEY';
    const url = 'https://api.openai.com/v1/chat/completions';
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': 'gpt-3.5-turbo',
        'messages': [
          {'role': 'system', 'content': 'أنت محلل مشاعر.'},
          {'role': 'user', 'content': 'قيم مشاعري: $text'}
        ]
      }),
    );
    final data = jsonDecode(response.body);
    return data['choices'][0]['message']['content'];
  }

  /// تحويل صوت لنص عبر Whisper API
  static Future<String> transcribeAudioWithWhisper(String filePath) async {
    // ضع مفتاح OpenAI الخاص بك هنا
    const apiKey = 'YOUR_OPENAI_API_KEY';
    final url = Uri.parse('https://api.openai.com/v1/audio/transcriptions');
    final request = http.MultipartRequest('POST', url)
      ..headers['Authorization'] = 'Bearer $apiKey'
      ..files.add(await http.MultipartFile.fromPath('file', filePath))
      ..fields['model'] = 'whisper-1';
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final data = jsonDecode(response.body);
    return data['text'] ?? '';
  }
} 