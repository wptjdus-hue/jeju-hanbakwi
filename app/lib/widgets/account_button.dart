import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/account_controller.dart';
import '../i18n/i18n.dart';
import '../theme.dart';

/// 위쪽 막대의 로그인 버튼 (웹 LoginButton 과 같음).
/// 로그인 전: 구글로 로그인 / 로그인 후: 이메일 첫 글자 동그라미 → 누르면 이메일 · 로그아웃.
/// Supabase 설정 값이 없으면 그리지 않습니다 — 찜 · 장바구니는 이 기기에 저장됩니다.
class AccountButton extends StatelessWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).shell.auth;
    final s = I18n.of(context);
    if (!auth.configured) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        if (!auth.loggedIn) {
          return IconButton(
            tooltip: s.t('auth.login_google'),
            icon: const Icon(Icons.login),
            onPressed: auth.signInWithGoogle,
          );
        }
        final email = auth.email ?? '';
        return PopupMenuButton<String>(
          tooltip: s.t('auth.account'),
          onSelected: (_) => auth.signOut(),
          itemBuilder: (context) => [
            PopupMenuItem(enabled: false, child: Text(s.t('auth.signed_in_as', {'email': email}))),
            PopupMenuItem(
              value: 'logout',
              child: Row(children: [const Icon(Icons.logout, size: 18), const SizedBox(width: 8), Text(s.t('auth.logout'))]),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: Text(
                email.isEmpty ? '?' : email.substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 계정 저장에 문제가 있을 때만 위쪽에 한 줄로 알립니다 (웹 AccountNotice 와 같음).
///  - 합치기 실패(서버 꺼짐 등): 지금은 이 기기에 저장 중 + 다시 시도
///  - 하나 저장 실패: 화면은 되돌렸다고 알림 + 닫기
class AccountNotice extends StatelessWidget {
  const AccountNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    final account = shell.account;
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: account,
      builder: (context, _) {
        final failed = account.status == AccountStatus.error;
        if (!failed && !account.saveFailed) return const SizedBox.shrink();
        return Material(
          color: AppColors.accent.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(s.t(failed ? 'auth.sync_failed' : 'auth.save_failed'),
                      style: const TextStyle(fontSize: 13, color: AppColors.ink)),
                ),
                if (failed)
                  TextButton(onPressed: shell.syncAccount, child: Text(s.t('auth.retry')))
                else
                  IconButton(
                    tooltip: s.t('auth.close'),
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: account.dismiss,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
