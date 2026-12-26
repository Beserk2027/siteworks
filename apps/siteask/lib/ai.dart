import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:site_core/site_core.dart';

import 'experts.dart';

/// Everything that may change after release lives in config/siteask.json on
/// the website: the relay address, the free daily allowance, the "use your
/// own key" providers, extra or sponsored expert packs and sponsored cards.
/// These defaults keep the app working if the file cannot be read.
final remote = RemoteConfig(configUrl('siteask.json'), {
  'relay': '',
  'free_daily': 20,
  'pro_daily': 200,
  'reward_bonus': 10,
  'rewarded_unit': 'ca-app-pub-1635442727740491/1184069514',
  'providers': defaultProviders,
  'experts': <dynamic>[],
  'sponsors': <dynamic>[],
  'disclosure': 'Sponsored. We may earn a fee at no extra cost to you.',
  'disclosure_ar': 'إعلان. قد نحصل على عمولة دون أي تكلفة إضافية عليك.',
});

/// Free "bring your own key" services that speak the OpenAI chat format.
const defaultProviders = [
  {
    'id': 'gemini',
    'name': 'Google Gemini',
    'base': 'https://generativelanguage.googleapis.com/v1beta/openai',
    'model': 'gemini-flash-latest',
    'key_url': 'https://aistudio.google.com/apikey',
  },
  {
    'id': 'groq',
    'name': 'Groq',
    'base': 'https://api.groq.com/openai/v1',
    'model': 'openai/gpt-oss-120b',
    'key_url': 'https://console.groq.com/keys',
  },
  {
    'id': 'openrouter',
    'name': 'OpenRouter (free models)',
    'base': 'https://openrouter.ai/api/v1',
    'model': 'openrouter/free',
    'key_url': 'https://openrouter.ai/keys',
  },
];

List<Map<String, dynamic>> get providers =>
    ((remote.data['providers'] as List?) ?? defaultProviders).cast<Map<String, dynamic>>();

/// Built-in experts, with entries from the config file replacing ones that
/// have the same id and new ones (such as sponsored packs) added at the end.
List<Expert> get experts {
  final list = [...defaultExperts];
  for (final raw in (remote.data['experts'] as List?) ?? const []) {
    try {
      final e = Expert.fromJson((raw as Map).cast<String, dynamic>());
      final i = list.indexWhere((x) => x.id == e.id);
      if (i >= 0) {
        list[i] = e;
      } else {
        list.add(e);
      }
    } catch (_) {}
  }
  return list;
}

class ChatMessage {
  ChatMessage(this.role, this.text);
  final String role; // user | assistant
  final String text;
  Map<String, dynamic> toJson() => {'role': role, 'text': text};
  static ChatMessage fromJson(Map<String, dynamic> j) => ChatMessage(j['role'] as String, j['text'] as String);
}

class AiError implements Exception {
  AiError(this.code);

  /// limit | key | network | busy
  final String code;
}

/// Messages a day: the free allowance, more with the Pro licence, plus any
/// bonus earned by watching a rewarded ad today.
class Quota {
  static String get _day {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  static int get limit {
    final s = Settings.instance;
    final base = s.proUnlocked
        ? (remote.data['pro_daily'] as num? ?? 200).toInt()
        : (remote.data['free_daily'] as num? ?? 20).toInt();
    return base + s.getInt('bonus_$_day');
  }

  static int get used => Settings.instance.getInt('used_$_day');
  static int get left => (limit - used).clamp(0, 1 << 30);

  /// Users with their own key are not counted: it costs us nothing.
  static bool get unlimited => OwnKey.active;

  static Future<void> use() => Settings.instance.setInt('used_$_day', used + 1);
  static Future<void> addBonus(int n) =>
      Settings.instance.setInt('bonus_$_day', Settings.instance.getInt('bonus_$_day') + n);
}

/// The user's own key for one of the free providers, stored on the device.
class OwnKey {
  static String get provider => Settings.instance.getString('own_provider') ?? 'gemini';
  static String get key => Settings.instance.getString('own_key') ?? '';
  static bool get active => key.isNotEmpty;

  static Future<void> save(String provider, String key) async {
    await Settings.instance.setString('own_provider', provider);
    await Settings.instance.setString('own_key', key.trim());
  }

  static Map<String, dynamic>? get config {
    for (final p in providers) {
      if (p['id'] == provider) return p;
    }
    return providers.isEmpty ? null : providers.first;
  }
}

/// Sends the conversation either to the user's own provider or to our relay,
/// which holds the free keys and switches to another service when one is
/// busy or out of quota.
class AiClient {
  static const _maxHistory = 16;

  static Future<String> reply(Expert expert, List<ChatMessage> history) async {
    final own = OwnKey.active;
    if (!own && !Quota.unlimited && Quota.left <= 0) throw AiError('limit');
    final lang = languageEnglishName(Settings.instance.languageCode);
    final currency = Settings.instance.chosenCurrency;
    final messages = [
      {
        'role': 'system',
        'content': '$basePrompt\nThe app is set to $lang; use it when the user\'s language is unclear.${currency == null ? '' : ' Write amounts in $currency unless the user names another currency.'}\n\n${expert.prompt}',
      },
      for (final m in history.skip(history.length > _maxHistory ? history.length - _maxHistory : 0))
        {'role': m.role, 'content': m.text},
    ];
    final String url;
    final headers = {'Content-Type': 'application/json'};
    final body = <String, dynamic>{'messages': messages, 'max_tokens': 1500, 'temperature': 0.4};
    if (own) {
      final p = OwnKey.config;
      if (p == null) throw AiError('key');
      url = '${p['base']}/chat/completions';
      headers['Authorization'] = 'Bearer ${OwnKey.key}';
      body['model'] = p['model'];
    } else {
      final relay = (remote.data['relay'] as String? ?? '').trim();
      if (relay.isEmpty) throw AiError('setup');
      url = '${relay.replaceAll(RegExp(r'/+$'), '')}/v1/chat/completions';
      headers['X-SiteAsk'] = '1';
    }
    http.Response res;
    try {
      res = await http
          .post(Uri.parse(url), headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 90));
    } catch (_) {
      throw AiError('network');
    }
    if (res.statusCode == 401 || res.statusCode == 403) throw AiError(own ? 'key' : 'busy');
    if (res.statusCode == 429 || res.statusCode >= 500) throw AiError('busy');
    try {
      final j = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final text = ((((j['choices'] as List).first as Map)['message'] as Map)['content'] as String?)?.trim() ?? '';
      if (text.isEmpty) throw AiError('busy');
      if (!own) await Quota.use();
      return _clean(text);
    } on AiError {
      rethrow;
    } catch (_) {
      throw AiError('busy');
    }
  }

  /// Sends an answer the user flagged to our relay, without leaving the app.
  /// Google Play requires this of apps with AI answers.
  static Future<bool> report({required String expert, required String question, required String answer}) async {
    final relay = (remote.data['relay'] as String? ?? '').trim();
    if (relay.isEmpty) return false;
    try {
      final res = await http
          .post(Uri.parse('${relay.replaceAll(RegExp(r'/+$'), '')}/v1/report'),
              headers: {'Content-Type': 'application/json', 'X-SiteAsk': '1'},
              body: jsonEncode({'expert': expert, 'question': question, 'answer': answer}))
          .timeout(const Duration(seconds: 30));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Removes hidden reasoning blocks some free models return.
  static String _clean(String t) => t.replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '').trim();
}

/// A sponsored card whose keywords match the conversation, if any.
Map<String, dynamic>? sponsorFor(String text) {
  final lower = text.toLowerCase();
  for (final raw in (remote.data['sponsors'] as List?) ?? const []) {
    final s = (raw as Map).cast<String, dynamic>();
    // These cards open our website, which sells full versions on Payhip.
    // Google Play doesn't allow that link.
    if (playBuild && !((s['url'] as String?) ?? '').startsWith('http')) continue;
    final words = ((s['keywords'] as List?) ?? const []).cast<String>();
    if (words.any((w) => lower.contains(w.toLowerCase()))) return s;
  }
  return null;
}
