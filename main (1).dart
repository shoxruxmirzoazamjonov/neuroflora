import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Gemini kaliti build vaqtida (GitHub Secret) berilishi mumkin,
// yoki ilovaning Sozlamalar bo'limida kiritiladi.
const String kBuiltInKey = String.fromEnvironment('GEMINI_API_KEY');
const String kModel = 'gemini-flash-latest';

// ---------------------------------------------------------------- LOCALE

class L {
  static String lang = 'uz';

  static String t(String k) => _t[lang]?[k] ?? _t['en']![k] ?? k;

  static const Map<String, Map<String, String>> _t = {
    'uz': {
      'tab_diag': 'Tashxis',
      'tab_hist': 'Tarix',
      'tab_cal': 'Kalendar',
      'tab_set': 'Sozlamalar',
      'title_diag': 'O‘simlik tashxisi',
      'camera': 'Kamera',
      'gallery': 'Galereya',
      'analyze': 'Tahlil qilish',
      'analyzing': 'Tahlil qilinmoqda...',
      'pick_hint': 'O‘simlik yoki bargining rasmini oling yoki tanlang',
      'no_key': 'Gemini API kaliti kiritilmagan. Sozlamalar bo‘limida kalitni kiriting.',
      'err_net': 'Internetga ulanib bo‘lmadi. Aloqani tekshiring.',
      'err_generic': 'Xatolik yuz berdi',
      'plant': 'O‘simlik',
      'healthy': 'O‘simlik sog‘lom',
      'sick': 'Kasallik aniqlandi',
      'disease': 'Kasallik',
      'confidence': 'Ishonchlilik',
      'causes': 'Sabablari',
      'treatment': 'Davolash',
      'watering': 'Sug‘orish',
      'light': 'Yorug‘lik',
      'climate': 'Harorat va namlik',
      'nutrition': 'Oziqlantirish',
      'hist_empty': 'Hozircha tahlillar yo‘q',
      'delete': 'O‘chirish',
      'cal_empty': 'Parvarish vazifalari yo‘q. + tugmasi bilan qo‘shing.',
      'add_task': 'Vazifa qo‘shish',
      'task_title': 'Vazifa nomi',
      'plant_opt': 'O‘simlik nomi (ixtiyoriy)',
      'task_type': 'Turi',
      't_water': 'Sug‘orish',
      't_fert': 'Oziqlantirish',
      't_other': 'Boshqa',
      'repeat': 'Takrorlash',
      'no_repeat': 'Takrorlanmaydi',
      'every': 'Har',
      'days': 'kun',
      'date': 'Sana',
      'save': 'Saqlash',
      'cancel': 'Bekor qilish',
      'overdue': 'Muddati o‘tgan',
      'today': 'Bugun',
      'language': 'Til',
      'dark': 'Tungi rejim',
      'api_key': 'Gemini API kaliti',
      'api_hint': 'Kalit aistudio.google.com saytidan olinadi',
      'saved': 'Saqlandi',
      'clear_hist': 'Tarixni tozalash',
      'cleared': 'Tarix tozalandi',
      'disclaimer': 'Natija taxminiy. Jiddiy holatlarda mutaxassisga murojaat qiling.',
    },
    'ru': {
      'tab_diag': 'Диагноз',
      'tab_hist': 'История',
      'tab_cal': 'Календарь',
      'tab_set': 'Настройки',
      'title_diag': 'Диагностика растения',
      'camera': 'Камера',
      'gallery': 'Галерея',
      'analyze': 'Анализировать',
      'analyzing': 'Идёт анализ...',
      'pick_hint': 'Сфотографируйте или выберите фото растения или листа',
      'no_key': 'Не указан ключ Gemini API. Введите его в Настройках.',
      'err_net': 'Нет подключения к интернету. Проверьте связь.',
      'err_generic': 'Произошла ошибка',
      'plant': 'Растение',
      'healthy': 'Растение здорово',
      'sick': 'Обнаружена болезнь',
      'disease': 'Болезнь',
      'confidence': 'Уверенность',
      'causes': 'Причины',
      'treatment': 'Лечение',
      'watering': 'Полив',
      'light': 'Освещение',
      'climate': 'Температура и влажность',
      'nutrition': 'Подкормка',
      'hist_empty': 'Анализов пока нет',
      'delete': 'Удалить',
      'cal_empty': 'Задач по уходу нет. Добавьте кнопкой +.',
      'add_task': 'Добавить задачу',
      'task_title': 'Название задачи',
      'plant_opt': 'Название растения (необязательно)',
      'task_type': 'Тип',
      't_water': 'Полив',
      't_fert': 'Подкормка',
      't_other': 'Другое',
      'repeat': 'Повтор',
      'no_repeat': 'Не повторять',
      'every': 'Каждые',
      'days': 'дн.',
      'date': 'Дата',
      'save': 'Сохранить',
      'cancel': 'Отмена',
      'overdue': 'Просрочено',
      'today': 'Сегодня',
      'language': 'Язык',
      'dark': 'Тёмная тема',
      'api_key': 'Ключ Gemini API',
      'api_hint': 'Ключ можно получить на aistudio.google.com',
      'saved': 'Сохранено',
      'clear_hist': 'Очистить историю',
      'cleared': 'История очищена',
      'disclaimer': 'Результат приблизительный. В серьёзных случаях обратитесь к специалисту.',
    },
    'en': {
      'tab_diag': 'Diagnose',
      'tab_hist': 'History',
      'tab_cal': 'Calendar',
      'tab_set': 'Settings',
      'title_diag': 'Plant diagnosis',
      'camera': 'Camera',
      'gallery': 'Gallery',
      'analyze': 'Analyze',
      'analyzing': 'Analyzing...',
      'pick_hint': 'Take or choose a photo of the plant or leaf',
      'no_key': 'Gemini API key is missing. Enter it in Settings.',
      'err_net': 'Cannot connect to the internet. Check your connection.',
      'err_generic': 'Something went wrong',
      'plant': 'Plant',
      'healthy': 'The plant is healthy',
      'sick': 'Disease detected',
      'disease': 'Disease',
      'confidence': 'Confidence',
      'causes': 'Causes',
      'treatment': 'Treatment',
      'watering': 'Watering',
      'light': 'Light',
      'climate': 'Temperature and humidity',
      'nutrition': 'Nutrition',
      'hist_empty': 'No analyses yet',
      'delete': 'Delete',
      'cal_empty': 'No care tasks yet. Add one with the + button.',
      'add_task': 'Add task',
      'task_title': 'Task name',
      'plant_opt': 'Plant name (optional)',
      'task_type': 'Type',
      't_water': 'Watering',
      't_fert': 'Fertilizing',
      't_other': 'Other',
      'repeat': 'Repeat',
      'no_repeat': 'Does not repeat',
      'every': 'Every',
      'days': 'days',
      'date': 'Date',
      'save': 'Save',
      'cancel': 'Cancel',
      'overdue': 'Overdue',
      'today': 'Today',
      'language': 'Language',
      'dark': 'Dark mode',
      'api_key': 'Gemini API key',
      'api_hint': 'Get a key at aistudio.google.com',
      'saved': 'Saved',
      'clear_hist': 'Clear history',
      'cleared': 'History cleared',
      'disclaimer': 'The result is approximate. For serious cases consult a specialist.',
    },
  };
}

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

DateTime todayDate() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

// ----------------------------------------------------------------- MODELS

String _s(dynamic v) => v == null ? '' : v.toString();

class Analysis {
  String id;
  String imagePath;
  DateTime date;
  String plant;
  bool healthy;
  String disease;
  int confidence;
  String causes;
  List<String> treatment;
  String watering;
  String light;
  String climate;
  String nutrition;

  Analysis({
    required this.id,
    this.imagePath = '',
    required this.date,
    required this.plant,
    required this.healthy,
    required this.disease,
    required this.confidence,
    required this.causes,
    required this.treatment,
    required this.watering,
    required this.light,
    required this.climate,
    required this.nutrition,
  });

  factory Analysis.fromJson(Map<String, dynamic> m) {
    final tr = m['treatment'];
    List<String> treatment;
    if (tr is List) {
      treatment = tr.map((e) => e.toString()).toList();
    } else {
      final s = _s(tr);
      treatment = s.isEmpty ? <String>[] : <String>[s];
    }
    final conf = m['confidence'];
    final h = m['is_healthy'];
    return Analysis(
      id: m['id'] != null
          ? _s(m['id'])
          : DateTime.now().microsecondsSinceEpoch.toString(),
      imagePath: _s(m['image']),
      date: DateTime.tryParse(_s(m['date'])) ?? DateTime.now(),
      plant: _s(m['plant']).isEmpty ? '?' : _s(m['plant']),
      healthy: h == true || _s(h).toLowerCase() == 'true',
      disease: _s(m['disease']),
      confidence: conf is num ? conf.round() : (int.tryParse(_s(conf)) ?? 0),
      causes: _s(m['causes']),
      treatment: treatment,
      watering: _s(m['watering']),
      light: _s(m['light']),
      climate: _s(m['climate']),
      nutrition: _s(m['nutrition']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'image': imagePath,
        'date': date.toIso8601String(),
        'plant': plant,
        'is_healthy': healthy,
        'disease': disease,
        'confidence': confidence,
        'causes': causes,
        'treatment': treatment,
        'watering': watering,
        'light': light,
        'climate': climate,
        'nutrition': nutrition,
      };
}

class CareTask {
  String id;
  String title;
  String plant;
  String type; // water | fert | other
  DateTime due;
  int repeatDays;

  CareTask({
    required this.id,
    required this.title,
    required this.plant,
    required this.type,
    required this.due,
    required this.repeatDays,
  });

  factory CareTask.fromJson(Map<String, dynamic> m) => CareTask(
        id: _s(m['id']),
        title: _s(m['title']),
        plant: _s(m['plant']),
        type: _s(m['type']),
        due: DateTime.tryParse(_s(m['due'])) ?? todayDate(),
        repeatDays: m['repeat'] is num ? (m['repeat'] as num).toInt() : 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'plant': plant,
        'type': type,
        'due': due.toIso8601String(),
        'repeat': repeatDays,
      };
}

// ------------------------------------------------------------- GEMINI API

class GeminiService {
  static Future<Analysis> analyze(File image, String key, String lang) async {
    final bytes = await image.readAsBytes();
    final lower = image.path.toLowerCase();
    final mime = lower.endsWith('.png') ? 'image/png' : 'image/jpeg';
    final langName = {
          'uz': 'Uzbek (Latin script)',
          'ru': 'Russian',
          'en': 'English',
        }[lang] ??
        'English';

    final prompt = 'You are an expert plant pathologist and gardener. '
        'Analyze the plant in the photo. Reply ONLY with a JSON object with '
        'these keys: '
        '"plant" (common name of the plant), '
        '"is_healthy" (boolean), '
        '"disease" (name of the disease or pest, or "none"), '
        '"confidence" (integer 0-100), '
        '"causes" (short explanation of likely causes), '
        '"treatment" (array of short concrete treatment steps; empty if healthy), '
        '"watering" (watering advice), '
        '"light" (light advice), '
        '"climate" (temperature and humidity advice), '
        '"nutrition" (fertilizer and mineral nutrition advice). '
        'Write every text value in $langName. '
        'If the photo does not contain a plant, set "plant" to "?", '
        '"is_healthy" to true, "disease" to "none", "confidence" to 0 and '
        'explain this in "causes".';

    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$kModel:generateContent');

    final res = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': key,
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                  {
                    'inline_data': {
                      'mime_type': mime,
                      'data': base64Encode(bytes),
                    }
                  },
                ],
              }
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
              'temperature': 0.3,
            },
          }),
        )
        .timeout(const Duration(seconds: 90));

    if (res.statusCode != 200) {
      String msg = 'HTTP ${res.statusCode}';
      try {
        final e = jsonDecode(utf8.decode(res.bodyBytes));
        final m = e['error']?['message'];
        if (m != null) msg = '$msg: $m';
      } catch (_) {}
      throw Exception(msg);
    }

    final data = jsonDecode(utf8.decode(res.bodyBytes));
    final parts = data['candidates']?[0]?['content']?['parts'];
    if (parts is! List || parts.isEmpty) {
      throw Exception('Empty response');
    }
    var text = parts.map((p) => _s(p['text'])).join();
    text = text.trim();
    if (text.startsWith('```')) {
      text = text.replaceAll(RegExp(r'^```[a-zA-Z]*\s*'), '');
      text = text.replaceAll(RegExp(r'```\s*$'), '');
    }
    dynamic decoded = jsonDecode(text);
    if (decoded is List && decoded.isNotEmpty) decoded = decoded.first;
    if (decoded is! Map) throw Exception('Bad response format');
    final m = Map<String, dynamic>.from(decoded);
    m.remove('id');
    m.remove('image');
    m.remove('date');
    return Analysis.fromJson(m);
  }
}

// --------------------------------------------------------------- APP STATE

class AppState extends ChangeNotifier {
  late SharedPreferences _p;
  String lang = 'uz';
  bool dark = false;
  String apiKey = '';
  List<Analysis> history = [];
  List<CareTask> tasks = [];

  List<T> _decode<T>(String? s, T Function(Map<String, dynamic>) f) {
    if (s == null) return [];
    try {
      return (jsonDecode(s) as List)
          .map((e) => f(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    lang = _p.getString('lang') ?? 'uz';
    dark = _p.getBool('dark') ?? false;
    apiKey = _p.getString('key') ?? '';
    history = _decode(_p.getString('history'), Analysis.fromJson);
    tasks = _decode(_p.getString('tasks'), CareTask.fromJson);
    L.lang = lang;
  }

  Future<void> _saveHistory() => _p.setString(
      'history', jsonEncode(history.map((e) => e.toJson()).toList()));

  Future<void> _saveTasks() =>
      _p.setString('tasks', jsonEncode(tasks.map((e) => e.toJson()).toList()));

  Future<void> setLang(String v) async {
    lang = v;
    L.lang = v;
    await _p.setString('lang', v);
    notifyListeners();
  }

  Future<void> setDark(bool v) async {
    dark = v;
    await _p.setBool('dark', v);
    notifyListeners();
  }

  Future<void> setKey(String v) async {
    apiKey = v.trim();
    await _p.setString('key', apiKey);
    notifyListeners();
  }

  Future<Analysis> addAnalysis(Analysis a, File src) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/plants');
      if (!await folder.exists()) await folder.create(recursive: true);
      final dest = File('${folder.path}/${a.id}.jpg');
      await src.copy(dest.path);
      a.imagePath = dest.path;
    } catch (_) {
      a.imagePath = src.path;
    }
    history.insert(0, a);
    await _saveHistory();
    notifyListeners();
    return a;
  }

  Future<void> deleteAnalysis(String id) async {
    final i = history.indexWhere((e) => e.id == id);
    if (i < 0) return;
    try {
      final f = File(history[i].imagePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
    history.removeAt(i);
    await _saveHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    for (final a in history) {
      try {
        final f = File(a.imagePath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    history = [];
    await _saveHistory();
    notifyListeners();
  }

  Future<void> addTask(CareTask t) async {
    tasks.add(t);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> completeTask(String id) async {
    final i = tasks.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final t = tasks[i];
    if (t.repeatDays > 0) {
      var next = t.due.add(Duration(days: t.repeatDays));
      final today = todayDate();
      while (next.isBefore(today)) {
        next = next.add(Duration(days: t.repeatDays));
      }
      t.due = next;
    } else {
      tasks.removeAt(i);
    }
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    tasks.removeWhere((e) => e.id == id);
    await _saveTasks();
    notifyListeners();
  }
}

// -------------------------------------------------------------------- APP

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(NeuroFloraApp(state: state));
}

class NeuroFloraApp extends StatelessWidget {
  final AppState state;
  const NeuroFloraApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'NeuroFlora AI',
          themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF16834A)),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF16834A),
              brightness: Brightness.dark,
            ),
          ),
          home: RootScreen(state: state),
        );
      },
    );
  }
}

class RootScreen extends StatefulWidget {
  final AppState state;
  const RootScreen({super.key, required this.state});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🌿 NeuroFlora AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: IndexedStack(
        index: index,
        children: [
          DiagnoseTab(state: s),
          HistoryTab(state: s),
          CalendarTab(state: s),
          SettingsTab(state: s),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.local_florist), label: L.t('tab_diag')),
          NavigationDestination(
              icon: const Icon(Icons.history), label: L.t('tab_hist')),
          NavigationDestination(
              icon: const Icon(Icons.calendar_month), label: L.t('tab_cal')),
          NavigationDestination(
              icon: const Icon(Icons.settings), label: L.t('tab_set')),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- DIAGNOSE

class DiagnoseTab extends StatefulWidget {
  final AppState state;
  const DiagnoseTab({super.key, required this.state});

  @override
  State<DiagnoseTab> createState() => _DiagnoseTabState();
}

class _DiagnoseTabState extends State<DiagnoseTab> {
  final ImagePicker _picker = ImagePicker();
  File? _img;
  bool _loading = false;
  Analysis? _result;
  String? _error;

  Future<void> _pick(ImageSource source) async {
    try {
      final x = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );
      if (x != null) {
        setState(() {
          _img = File(x.path);
          _result = null;
          _error = null;
        });
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _run() async {
    final img = _img;
    if (img == null) return;
    final key =
        widget.state.apiKey.isNotEmpty ? widget.state.apiKey : kBuiltInKey;
    if (key.isEmpty) {
      setState(() => _error = L.t('no_key'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final r = await GeminiService.analyze(img, key, L.lang);
      final saved = await widget.state.addAnalysis(r, img);
      if (mounted) setState(() => _result = saved);
    } catch (e) {
      String msg;
      if (e is SocketException || e is http.ClientException) {
        msg = L.t('err_net');
      } else if (e is TimeoutException) {
        msg = L.t('err_net');
      } else {
        msg = '${L.t('err_generic')}: ${e.toString().replaceFirst('Exception: ', '')}';
      }
      if (mounted) setState(() => _error = msg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF126B3C), Color(0xFF38A866)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                L.t('title_diag'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                L.t('pick_hint'),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _loading ? null : () => _pick(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: Text(L.t('camera')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _loading ? null : () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: Text(L.t('gallery')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_img != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.file(
              _img!,
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _loading ? null : _run,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.biotech),
            label: Text(_loading ? L.t('analyzing') : L.t('analyze')),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _error!,
              style: TextStyle(color: cs.onErrorContainer),
            ),
          ),
        ],
        if (_result != null) ...[
          const SizedBox(height: 18),
          ResultView(a: _result!),
        ],
      ],
    );
  }
}

class ResultView extends StatelessWidget {
  final Analysis a;
  const ResultView({super.key, required this.a});

  Widget _section(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ok = a.healthy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ok ? cs.primaryContainer : cs.errorContainer,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(
                ok ? Icons.check_circle : Icons.warning_amber_rounded,
                size: 38,
                color: ok ? cs.primary : cs.error,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.plant,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(ok
                        ? L.t('healthy')
                        : '${L.t('sick')}: ${a.disease}'),
                    Text('${L.t('confidence')}: ${a.confidence}%'),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (a.causes.isNotEmpty)
          _section(Icons.help_outline, L.t('causes'), a.causes),
        if (a.treatment.isNotEmpty)
          _section(
            Icons.healing,
            L.t('treatment'),
            a.treatment.map((e) => '• $e').join('\n'),
          ),
        if (a.watering.isNotEmpty)
          _section(Icons.water_drop, L.t('watering'), a.watering),
        if (a.light.isNotEmpty)
          _section(Icons.wb_sunny, L.t('light'), a.light),
        if (a.climate.isNotEmpty)
          _section(Icons.thermostat, L.t('climate'), a.climate),
        if (a.nutrition.isNotEmpty)
          _section(Icons.eco, L.t('nutrition'), a.nutrition),
        const SizedBox(height: 18),
        Text(
          L.t('disclaimer'),
          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// --------------------------------------------------------------- HISTORY

class HistoryTab extends StatelessWidget {
  final AppState state;
  const HistoryTab({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        if (state.history.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Text(L.t('hist_empty')),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: state.history.length,
          itemBuilder: (context, i) {
            final a = state.history[i];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(10),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: Image.file(
                      File(a.imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.local_florist, size: 36),
                    ),
                  ),
                ),
                title: Text(
                  a.plant,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${a.healthy ? L.t('healthy') : a.disease}\n${fmtDate(a.date)}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: L.t('delete'),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => state.deleteAnalysis(a.id),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ResultPage(a: a)),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class ResultPage extends StatelessWidget {
  final Analysis a;
  const ResultPage({super.key, required this.a});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(a.plant)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.file(
              File(a.imagePath),
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox(
                height: 120,
                child: Center(child: Icon(Icons.local_florist, size: 60)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ResultView(a: a),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- CALENDAR

class CalendarTab extends StatelessWidget {
  final AppState state;
  const CalendarTab({super.key, required this.state});

  IconData _icon(String type) {
    if (type == 'water') return Icons.water_drop;
    if (type == 'fert') return Icons.eco;
    return Icons.event;
  }

  Future<void> _add(BuildContext context) async {
    final t = await showModalBottomSheet<CareTask>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddTaskSheet(),
    );
    if (t != null) await state.addTask(t);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final list = [...state.tasks]..sort((a, b) => a.due.compareTo(b.due));
        final today = todayDate();
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            tooltip: L.t('add_task'),
            onPressed: () => _add(context),
            child: const Icon(Icons.add),
          ),
          body: list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Text(
                      L.t('cal_empty'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final t = list[i];
                    final overdue = t.due.isBefore(today);
                    final isToday = t.due == today;
                    String when = fmtDate(t.due);
                    if (overdue) when = '${L.t('overdue')} · $when';
                    if (isToday) when = '${L.t('today')} · $when';
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          _icon(t.type),
                          color: overdue ? cs.error : Colors.green,
                          size: 30,
                        ),
                        title: Text(
                          t.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          [
                            when,
                            if (t.plant.isNotEmpty) t.plant,
                            if (t.repeatDays > 0)
                              '${L.t('every')} ${t.repeatDays} ${L.t('days')}',
                          ].join('\n'),
                          style: TextStyle(
                            color: overdue ? cs.error : null,
                          ),
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check_circle_outline),
                              onPressed: () => state.completeTask(t.id),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => state.deleteTask(t.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _plant = TextEditingController();
  String _type = 'water';
  int _repeat = 0;
  DateTime _date = todayDate();

  @override
  void dispose() {
    _title.dispose();
    _plant.dispose();
    super.dispose();
  }

  String _typeLabel(String t) {
    if (t == 'water') return L.t('t_water');
    if (t == 'fert') return L.t('t_fert');
    return L.t('t_other');
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: todayDate().subtract(const Duration(days: 1)),
      lastDate: todayDate().add(const Duration(days: 730)),
    );
    if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day));
  }

  void _save() {
    final title = _title.text.trim().isEmpty
        ? _typeLabel(_type)
        : _title.text.trim();
    Navigator.of(context).pop(
      CareTask(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        plant: _plant.text.trim(),
        type: _type,
        due: _date,
        repeatDays: _repeat,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L.t('add_task'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _title,
              decoration: InputDecoration(
                labelText: L.t('task_title'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _plant,
              decoration: InputDecoration(
                labelText: L.t('plant_opt'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('${L.t('task_type')}: '),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _type,
                  items: ['water', 'fert', 'other']
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(_typeLabel(e)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v ?? 'water'),
                ),
              ],
            ),
            Row(
              children: [
                Text('${L.t('repeat')}: '),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  value: _repeat,
                  items: [0, 1, 2, 3, 7, 14, 30]
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e == 0
                                ? L.t('no_repeat')
                                : '${L.t('every')} $e ${L.t('days')}'),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _repeat = v ?? 0),
                ),
              ],
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text('${L.t('date')}: ${fmtDate(_date)}'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(L.t('cancel')),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _save,
                  child: Text(L.t('save')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- SETTINGS

class SettingsTab extends StatefulWidget {
  final AppState state;
  const SettingsTab({super.key, required this.state});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  late final TextEditingController _key;

  @override
  void initState() {
    super.initState();
    _key = TextEditingController(text: widget.state.apiKey);
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          L.t('language'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'uz', label: Text('O‘zbek')),
            ButtonSegment(value: 'ru', label: Text('Русский')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {s.lang},
          onSelectionChanged: (v) => s.setLang(v.first),
        ),
        const SizedBox(height: 10),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(L.t('dark')),
          value: s.dark,
          onChanged: (v) => s.setDark(v),
        ),
        const Divider(),
        const SizedBox(height: 10),
        Text(
          L.t('api_key'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _key,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            helperText: L.t('api_hint'),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () async {
            await s.setKey(_key.text);
            _snack(L.t('saved'));
          },
          child: Text(L.t('save')),
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () async {
            await s.clearHistory();
            _snack(L.t('cleared'));
          },
          icon: const Icon(Icons.delete_sweep),
          label: Text(L.t('clear_hist')),
        ),
      ],
    );
  }
}
