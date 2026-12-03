import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../models/chat.dart';
import 'safe_notifier.dart';

// 기기에 기억하는 이름 (웹 localStorage 와 같은 이름)
const chatClientIdKey = 'gyulmeong.chat.client';
const chatOwnKeyKey = 'gyulmeong.chat.key';

/// 기기 id · 본인 키를 기기에 기억합니다. 저장소를 못 쓰는 환경이면 앱을 켠 동안만 기억합니다.
class ChatStore {
  final Map<String, String> _memory = {};

  Future<String?> read(String key) async {
    try {
      return (await SharedPreferences.getInstance()).getString(key);
    } catch (_) {
      return _memory[key];
    }
  }

  Future<void> write(String key, String? value) async {
    if (value == null) {
      _memory.remove(key);
    } else {
      _memory[key] = value;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      value == null ? await prefs.remove(key) : await prefs.setString(key, value);
    } catch (_) {}
  }
}

/// 무작위 기기 id (영문 · 숫자 · '-' 8~64자, 서버 규칙). 무료 횟수를 세는 데만 씁니다.
String newClientId([Random? random]) {
  final r = random ?? Random.secure();
  const hex = '0123456789abcdef';
  String part(int n) => List.generate(n, (_) => hex[r.nextInt(16)]).join();
  return '${part(8)}-${part(4)}-${part(4)}-${part(4)}-${part(12)}';
}

/// 귤멍 쉼 도우미 대화 (웹 hooks/useChat.ts 와 같은 일).
/// 질문 내용은 서버에 저장되지 않고, 이 컨트롤러도 화면을 닫으면 잊습니다.
class ChatController extends ChangeNotifier with SafeNotifier {
  ChatController(this.api, {ChatStore? store}) : store = store ?? ChatStore();

  final ApiClient api;
  final ChatStore store;

  final List<ChatMessage> messages = [];
  bool busy = false;
  String? errorKey; // 사전 키 (chat.error.*)
  ChatUsage? usage;
  String? ownKey;
  String _clientId = '';

  /// 처음 한 번: 기기 id · 저장한 키를 꺼내고 남은 무료 횟수를 물어봅니다 (서버가 꺼져 있으면 그냥 넘어감)
  Future<void> start() async {
    final saved = await store.read(chatClientIdKey);
    if (saved != null && RegExp(r'^[A-Za-z0-9-]{8,64}$').hasMatch(saved)) {
      _clientId = saved;
    } else {
      _clientId = newClientId();
      await store.write(chatClientIdKey, _clientId);
    }
    ownKey = await store.read(chatOwnKeyKey);
    notifyListeners();
    try {
      usage = await api.getChatUsage(_clientId);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> send(String text, String lang) async {
    final message = text.trim();
    if (!canSendChat(message) || busy) return;
    final history = toHistory(messages);
    messages.add(ChatMessage('user', message));
    busy = true;
    errorKey = null;
    notifyListeners();
    try {
      final reply = await api.sendChat(message: message, history: history, lang: lang, clientId: _clientId, ownKey: ownKey);
      messages.add(ChatMessage('assistant', reply.answer, picks: reply.picks, hotlines: reply.hotlines));
      if (reply.usage != null) usage = reply.usage;
    } on ApiException catch (e) {
      errorKey = chatErrorKey(e.statusCode, e.code);
      if (errorKey == 'chat.error.free_limit') usage = usage?.exhausted();
    } catch (_) {
      errorKey = 'chat.error.ai';
    }
    busy = false;
    notifyListeners();
  }

  Future<void> saveKey(String key) async {
    ownKey = key.trim();
    errorKey = null;
    notifyListeners();
    await store.write(chatOwnKeyKey, ownKey);
  }

  Future<void> clearKey() async {
    ownKey = null;
    notifyListeners();
    await store.write(chatOwnKeyKey, null);
  }

  void reset() {
    messages.clear();
    errorKey = null;
    notifyListeners();
  }
}
