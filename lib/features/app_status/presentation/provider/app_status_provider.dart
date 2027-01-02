import 'dart:async';

import 'package:falletter_mobile_v2/features/app_status/data/model/app_status_model.dart';
import 'package:falletter_mobile_v2/features/app_status/data/service/app_status_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppStatusState {
  final AppStatus status;
  final String title;
  final String message;

  const AppStatusState({
    this.status = AppStatus.normal,
    this.title = '',
    this.message = '',
  });
}

final appStatusServiceProvider = Provider<AppStatusService>(
  (ref) => AppStatusService(),
);

final appStatusProvider =
    StateNotifierProvider<AppStatusNotifier, AppStatusState>((ref) {
      return AppStatusNotifier(ref.read(appStatusServiceProvider));
    });

class AppStatusNotifier extends StateNotifier<AppStatusState> {
  final AppStatusService _service;
  StreamSubscription<void>? _subscription;
  String? _currentVersion;

  AppStatusNotifier(this._service) : super(const AppStatusState());

  Future<void> init() async {
    try {
      _currentVersion = (await PackageInfo.fromPlatform()).version;
      await _service.init();
      _apply();
      _listen();
    } catch (e) {
      debugPrint('앱 상태 초기화 실패: $e');
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (_currentVersion == null) return;
    try {
      await _service.fetch();
      _apply();
    } catch (e) {
      debugPrint('앱 상태 조회 실패: $e');
    }
  }

  void _listen() {
    if (!mounted) return;
    _subscription = _service.updates.listen((_) async {
      try {
        await _service.activate();
        _apply();
      } catch (e) {
        debugPrint('앱 상태 반영 실패: $e');
      }
    }, onError: (Object e) => debugPrint('앱 상태 수신 실패: $e'));
  }

  void _apply() {
    final version = _currentVersion;
    if (!mounted || version == null) return;
    final model = _service.read();
    state = AppStatusState(
      status: model.statusFor(version),
      title: model.title,
      message: model.message,
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
