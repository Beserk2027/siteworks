import 'package:site_core/site_core.dart';

import 'ai.dart';

/// Conversations saved on the device only.
class Chat {
  Chat({required this.id, required this.expertId, required this.title, required this.updated, required this.messages});
  final String id;
  final String expertId;
  String title;
  int updated;
  final List<ChatMessage> messages;

  Map<String, dynamic> toJson() => {
        'id': id,
        'expert': expertId,
        'title': title,
        'updated': updated,
        'messages': [for (final m in messages) m.toJson()],
      };

  static Chat fromJson(Map<String, dynamic> j) => Chat(
        id: j['id'] as String,
        expertId: j['expert'] as String,
        title: j['title'] as String? ?? '',
        updated: (j['updated'] as num?)?.toInt() ?? 0,
        messages: [for (final m in (j['messages'] as List? ?? [])) ChatMessage.fromJson((m as Map).cast<String, dynamic>())],
      );
}

class ChatStore {
  static const _store = JsonStore('siteask_chats');
  static const _max = 100;

  static List<Chat> all() {
    final list = _store.load().map(Chat.fromJson).toList()..sort((a, b) => b.updated.compareTo(a.updated));
    return list;
  }

  static Future<void> save(Chat c) async {
    c.updated = DateTime.now().millisecondsSinceEpoch;
    final list = all()..removeWhere((x) => x.id == c.id);
    list.insert(0, c);
    await _store.save([for (final x in list.take(_max)) x.toJson()]);
  }

  static Future<void> delete(String id) async {
    await _store.save([for (final x in all()) if (x.id != id) x.toJson()]);
  }
}
