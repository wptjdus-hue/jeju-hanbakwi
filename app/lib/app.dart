import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'brand.dart';
import 'i18n/i18n.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

/// 앱의 뿌리. api 와 사전을 밖에서 받으므로 테스트에서 가짜 서버를 넣을 수 있습니다.
class JejuApp extends StatefulWidget {
  const JejuApp({super.key, required this.api, required this.strings, this.onLangChanged});
  final ApiClient api;
  final Strings strings;

  /// 언어를 바꿀 때마다 불립니다. 앱은 기기에 기억하고(saveLang), 테스트는 비워 둡니다.
  final void Function(Lang)? onLangChanged;

  @override
  State<JejuApp> createState() => _JejuAppState();
}

class _JejuAppState extends State<JejuApp> {
  late final ShellController _shell = ShellController(widget.api);
  late final LangController _lang = LangController(widget.strings, onChanged: widget.onLangChanged);

  @override
  void dispose() {
    _shell.dispose();
    _lang.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: widget.api,
      shell: _shell,
      child: I18n(
        controller: _lang,
        child: MaterialApp(
          title: Brand.name,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: const HomeShell(),
        ),
      ),
    );
  }
}
