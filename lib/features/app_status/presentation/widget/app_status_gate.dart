import 'dart:io';

import 'package:falletter_mobile_v2/core/components/modal/default_modal.dart';
import 'package:falletter_mobile_v2/features/app_status/data/model/app_status_model.dart';
import 'package:falletter_mobile_v2/features/app_status/presentation/provider/app_status_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class AppStatusGate extends ConsumerStatefulWidget {
  final Widget child;

  const AppStatusGate({super.key, required this.child});

  @override
  ConsumerState<AppStatusGate> createState() => _AppStatusGateState();
}

class _AppStatusGateState extends ConsumerState<AppStatusGate>
    with WidgetsBindingObserver {
  static const _appStoreUrl =
      'https://apps.apple.com/kr/app/falletter/id6771680253';
  static const _playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.falletter.app';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() => ref.read(appStatusProvider.notifier).init());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(appStatusProvider.notifier).refresh();
    }
  }

  Future<void> _openStore() async {
    final url = defaultTargetPlatform == TargetPlatform.iOS
        ? _appStoreUrl
        : _playStoreUrl;
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('스토어 열기 실패: $e');
    }
  }

  void _exitApp() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      exit(0);
    }
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final appStatus = ref.watch(appStatusProvider);
    final blocked = appStatus.status != AppStatus.normal;

    ref.listen(appStatusProvider, (_, next) {
      if (next.status != AppStatus.normal) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });

    return Stack(
      children: [
        ExcludeFocus(
          excluding: blocked,
          child: ExcludeSemantics(excluding: blocked, child: widget.child),
        ),
        if (blocked)
          Positioned.fill(
            child: Material(
              color: Colors.black54,
              child: SafeArea(child: _modal(appStatus)),
            ),
          ),
      ],
    );
  }

  Widget _modal(AppStatusState appStatus) {
    final isUpdate = appStatus.status == AppStatus.update;
    final defaultTitle = isUpdate ? '새 버전이 나왔어요' : '서버 이전 중이에요';
    final defaultMessage = isUpdate
        ? '계속 이용하려면 최신 버전으로 업데이트해 주세요.'
        : '더 나은 서비스를 위해 서버를 이전하고 있어요.\n이전이 끝나면 다시 이용할 수 있어요.';
    final title = appStatus.title.isEmpty ? defaultTitle : appStatus.title;
    final description = appStatus.message.isEmpty
        ? defaultMessage
        : appStatus.message;

    return DefaultModal(
      title: title,
      description: description,
      leftButton: isUpdate ? '앱 종료' : null,
      rightButton: isUpdate ? '업데이트' : '앱 종료하기',
      onLeftPressed: isUpdate ? _exitApp : null,
      onRightPressed: isUpdate ? _openStore : _exitApp,
      rightButtonType: isUpdate
          ? ModalButtonType.theme
          : ModalButtonType.gray,
    );
  }
}
