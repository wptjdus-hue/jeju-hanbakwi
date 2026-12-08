// 귤멍 쉼 도우미(챗봇) 시험: 계산(순수 함수) · 서버 부르기 · 화면 흐름 (웹 /chat 과 같은지)
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/controllers/chat_controller.dart';
import 'package:jeju_hanbakwi/models/chat.dart';
import 'package:jeju_hanbakwi/screens/chat_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('계산', () {
    test('이전 대화는 최근 6개, 각 600자까지', () {
      final msgs = [for (var i = 0; i < 9; i++) ChatMessage(i.isOdd ? 'assistant' : 'user', i == 8 ? 'a' * 700 : '$i')];
      final h = toHistory(msgs);
      expect(h, hasLength(6));
      expect(h.first, {'role': 'assistant', 'text': '3'});
      expect(h.last['text'], hasLength(600));
    });

    test('빈칸 · 500자 넘는 글은 보내지 않는다', () {
      expect(canSendChat('  '), isFalse);
      expect(canSendChat('잠이 안 와요'), isTrue);
      expect(canSendChat('가' * 501), isFalse);
    });

    test('키 모양 확인 · 가리기', () {
      expect(looksLikeKey('짧음'), isFalse);
      expect(looksLikeKey('AIzaSyA-1234567890abcdefghij'), isTrue);
      expect(maskKey('AIzaSyA-1234567890abcdefghij'), 'AIza••••ghij');
    });

    test('서버 오류 code → 문구, 키 상자를 펼칠 오류', () {
      expect(chatErrorKey(null, null), 'chat.error.connect');
      expect(chatErrorKey(429, 'free_limit'), 'chat.error.free_limit');
      expect(chatErrorKey(429, 'too_fast'), 'chat.error.too_fast');
      expect(chatErrorKey(400, 'bad_key'), 'chat.error.bad_key');
      expect(chatErrorKey(503, 'server_key_error'), 'chat.error.no_server_key');
      expect(chatErrorKey(502, 'ai_error'), 'chat.error.ai');
      expect(needsOwnKey('chat.error.free_limit'), isTrue);
      expect(needsOwnKey('chat.error.too_fast'), isFalse);
    });

    test('추천: 프로그램 · 숙소는 앱 안, 카페 · 뷰티는 지도', () {
      const beauty = ChatPick(kind: 'beauty', id: 2, sourceId: 'JB002', title: '숲결', lat: 33.3, lng: 126.5);
      expect(beauty.opensInApp, isFalse);
      expect(beauty.mapUrl, contains('query=33.3,126.5'));
      expect(const ChatPick(kind: 'stay', id: 1, sourceId: 'JS001', title: 's').opensInApp, isTrue);
    });

    test('하루 코스용 분류: 겹치지 않게, 없으면 빈 목록', () {
      const a = ChatPick(kind: 'program', id: 1, sourceId: 'JW001', title: 'a', category: 'forest');
      const b = ChatPick(kind: 'beauty', id: 2, sourceId: 'JB002', title: 'b', category: 'forest');
      const c = ChatPick(kind: 'stay', id: 3, sourceId: 'JS003', title: 'c', category: 'sea');
      const d = ChatPick(kind: 'place', id: 4, sourceId: 'JP004', title: 'd');
      expect(courseCategories([a, b, c, d]), ['forest', 'sea']);
      expect(courseCategories([d]), isEmpty);
    });

    test('기기 id 는 서버 규칙(영문 · 숫자 · - 8~64자)에 맞다', () {
      expect(RegExp(r'^[A-Za-z0-9-]{8,64}$').hasMatch(newClientId(Random(1))), isTrue);
    });
  });

  group('서버 부르기', () {
    test('기기 id 머리글 · 본인 키 · 서버 까닭(code)', () async {
      final server = FakeServer();
      final reply = await server.api.sendChat(message: '쉬고 싶어요', history: const [], lang: 'ko', clientId: 'client-0001', ownKey: 'my-key');
      expect(reply.picks, hasLength(2));
      expect(reply.usage!.remaining, 2);
      final req = server.calls('/chat').single;
      expect(req.method, 'POST');
      expect(req.headers['X-Client-Id'], 'client-0001');
      expect(req.headers['X-Gemini-Key'], 'my-key');
      expect(jsonDecode(req.body), {'message': '쉬고 싶어요', 'history': [], 'lang': 'ko'});

      await server.api.getChatUsage('client-0001');
      expect(server.calls('/chat/usage').single.headers.containsKey('X-Gemini-Key'), isFalse);

      server.overrides['/chat'] = (429, {'detail': {'code': 'free_limit', 'message': '다 씀'}});
      final error = await server.api
          .sendChat(message: 'a', history: const [], lang: 'ko', clientId: 'client-0001')
          .then<Object?>((_) => null, onError: (Object e) => e);
      expect(error, isA<ApiException>().having((e) => e.code, 'code', 'free_limit').having((e) => e.statusCode, 'status', 429));
    });

    test('컨트롤러: 기기 id 를 기억하고, 무료가 끝나면 0 으로', () async {
      final server = FakeServer();
      final chat = ChatController(server.api);
      await chat.start();
      final firstId = server.calls('/chat/usage').single.headers['X-Client-Id'];
      expect(chat.usage!.remaining, 3);

      await chat.send('쉬고 싶어요', 'ko');
      expect(chat.messages.map((m) => m.role), ['user', 'assistant']);
      expect(chat.usage!.remaining, 2);

      server.overrides['/chat'] = (429, {'detail': {'code': 'free_limit', 'message': '다 씀'}});
      await chat.send('하나 더', 'ko');
      expect(chat.errorKey, 'chat.error.free_limit');
      expect(chat.usage!.remaining, 0);
      chat.dispose();

      // 다시 열어도 같은 기기 id
      final again = ChatController(server.api);
      await again.start();
      expect(server.calls('/chat/usage').last.headers['X-Client-Id'], firstId);
      again.dispose();
    });
  });

  group('화면', () {
    testWidgets('휴대폰 폭에서는 떠 있는 버튼이 아이콘만, 넓은 화면에서는 글자까지 (내용을 덜 가리게)', (tester) async {
      final server = FakeServer();
      await pumpApp(tester, server); // 폭 420
      expect(find.byTooltip('쉼 도우미에게 묻기'), findsOneWidget);
      expect(find.descendant(of: find.byType(FloatingActionButton), matching: find.text('쉼 도우미')), findsNothing);
      final fab = tester.getSize(find.byType(FloatingActionButton));
      expect(fab.width, lessThanOrEqualTo(56));

      await pumpApp(tester, server, size: const Size(1280, 900));
      expect(find.descendant(of: find.byType(FloatingActionButton), matching: find.text('쉼 도우미')), findsOneWidget);
    });

    testWidgets('떠 있는 버튼 → 예시 질문 → 추천 카드 · 남은 횟수', (tester) async {
      final server = FakeServer();
      await pumpApp(tester, server);
      await tester.tap(find.byTooltip('쉼 도우미에게 묻기'));
      await settle(tester);

      expect(find.text('무료 질문 3 / 3번 남았어요'), findsOneWidget);
      await tester.tap(find.text('몸이 지쳐서 혼자 조용히 쉬고 싶어요'));
      await settle(tester);

      expect(find.text('편안히 쉴 곳을 골라 보았어요.'), findsOneWidget);
      expect(find.text('사려니숲길 숲 명상 걷기'), findsOneWidget);
      expect(find.text('지도에서 보기'), findsOneWidget);
      expect(find.text('무료 질문 2 / 3번 남았어요'), findsOneWidget);
    });

    testWidgets('무료가 끝나면 키 상자가 펼쳐지고, 키를 넣으면 그 키로 묻는다', (tester) async {
      final server = FakeServer();
      server.overrides['/chat'] = (429, {'detail': {'code': 'free_limit', 'message': '다 씀'}});
      await pumpApp(tester, server);
      await tester.tap(find.byTooltip('쉼 도우미에게 묻기'));
      await settle(tester);

      await tester.enterText(find.byKey(const Key('chat-input')), '네 번째 질문');
      await tester.tap(find.byKey(const Key('chat-send')));
      await settle(tester);
      expect(find.textContaining('무료 질문 3번을 모두 썼어요'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('chat-key')));
      await tester.enterText(find.byKey(const Key('chat-key')), '짧음');
      await tester.tap(find.byKey(const Key('chat-key-save')));
      await settle(tester);
      expect(find.text('키 모양이 올바르지 않아요.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('chat-key')), 'test-key-00000000000000000000');
      await tester.tap(find.byKey(const Key('chat-key-save')));
      await settle(tester);
      expect(find.text('내 키로 이용 중 (횟수 제한 없음)'), findsOneWidget);

      server.overrides.remove('/chat');
      await tester.enterText(find.byKey(const Key('chat-input')), '다시 물어볼게요');
      await tester.tap(find.byKey(const Key('chat-send')));
      await settle(tester);
      expect(server.calls('/chat').last.headers['X-Gemini-Key'], 'test-key-00000000000000000000');
    });

    testWidgets('추천 → 이대로 하루 코스 만들기 → 맞춤 코스 탭에 분류가 채워짐', (tester) async {
      final server = FakeServer();
      await pumpApp(tester, server);
      await tester.tap(find.byTooltip('쉼 도우미에게 묻기'));
      await settle(tester);
      await tester.tap(find.text('몸이 지쳐서 혼자 조용히 쉬고 싶어요'));
      await settle(tester);

      await tester.ensureVisible(find.byKey(const Key('chat-to-course')));
      await tester.tap(find.byKey(const Key('chat-to-course')));
      await settle(tester);
      expect(find.textContaining('쉼 도우미가 고른 곳의 분류로 채웠어요'), findsOneWidget);
      expect(find.byType(ChatScreen), findsNothing);

      // 미리 골라진 '좋아요' 칩(숲)은 진한 바탕 위라 글자가 흰색이어야 읽힌다
      final chip = find.ancestor(of: find.text('숲').first, matching: find.byType(FilterChip));
      expect(tester.widget<FilterChip>(chip).selected, isTrue);
      expect(tester.widget<Text>(find.text('숲').first).style?.color, Colors.white);
    });

    testWidgets('위기 표현의 답은 상담 전화와 마음 돌봄 안내', (tester) async {
      final server = FakeServer();
      server.overrides['/chat'] = (200, chatJson(care: true, remaining: 3));
      await pumpApp(tester, server);
      await tester.tap(find.byTooltip('쉼 도우미에게 묻기'));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('chat-input')), '너무 힘들어요');
      await tester.tap(find.byKey(const Key('chat-send')));
      await settle(tester);

      expect(find.text('지금 많이 힘드시군요.'), findsOneWidget);
      expect(find.text('109'), findsOneWidget);
      expect(find.text('마음 돌봄 · 상담센터 더 보기'), findsOneWidget);
    });

    testWidgets('서버가 꺼져 있어도 죽지 않고 안내', (tester) async {
      final server = FakeServer()..down = true;
      await pumpApp(tester, server);
      await tester.tap(find.byTooltip('쉼 도우미에게 묻기'));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('chat-input')), '쉬고 싶어요');
      await tester.tap(find.byKey(const Key('chat-send')));
      await settle(tester);
      expect(find.textContaining('서버에 연결하지 못했어요'), findsOneWidget);
    });
  });
}
