import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

import 'strings.dart';

export 'strings.dart';

/// 지금 언어를 가진 컨트롤러. 언어를 바꾸면 이 아래의 모든 화면이 다시 그려집니다.
/// [onChanged] 로 고른 언어를 기억합니다(앱은 lang_store.dart 의 saveLang). 테스트에서는 비워 둡니다.
class LangController extends ChangeNotifier {
  LangController(this._strings, {this.onChanged});

  Strings _strings;
  final void Function(Lang)? onChanged;
  Strings get strings => _strings;
  Lang get lang => _strings.lang;

  void setLang(Lang next) {
    if (next == lang) return;
    _strings = _strings.withLang(next);
    notifyListeners();
    onChanged?.call(next);
  }
}

/// 화면 어디서든 `I18n.of(context).t('키')` 로 지금 언어의 문장을 꺼내는 통로.
class I18n extends InheritedNotifier<LangController> {
  const I18n({super.key, required LangController controller, required super.child}) : super(notifier: controller);

  /// 지금 언어의 사전. 언어가 바뀌면 이걸 부른 위젯이 다시 그려집니다.
  static Strings of(BuildContext context) => controllerOf(context).strings;

  static LangController controllerOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<I18n>();
    assert(scope != null, 'I18n 이 위젯 트리에 없어요.');
    return scope!.notifier!;
  }
}

/// assets/i18n 의 사전 다섯 개를 읽어 [Strings] 를 만듭니다. (앱 시작 때 한 번)
Future<Strings> loadStrings({AssetBundle? bundle}) async {
  final b = bundle ?? rootBundle;
  Future<Map<String, dynamic>> read(String name) async =>
      jsonDecode(await b.loadString('assets/i18n/$name.json')) as Map<String, dynamic>;
  return stringsFromJson(
    dicts: {for (final lang in Lang.values) lang: await read(lang.name)},
    content: await read('content'),
  );
}
