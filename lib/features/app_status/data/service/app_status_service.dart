import 'package:falletter_mobile_v2/features/app_status/data/model/app_status_model.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

class AppStatusService {
  static const _statusKey = 'app_status';
  static const _blockBelowVersionKey = 'block_below_version';
  static const _maintenanceTitleKey = 'maintenance_title';
  static const _maintenanceMessageKey = 'maintenance_message';
  static const _updateTitleKey = 'update_title';
  static const _updateMessageKey = 'update_message';

  FirebaseRemoteConfig get _config => FirebaseRemoteConfig.instance;

  Future<void> init() async {
    await _config.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(minutes: 1),
      ),
    );
    await _config.setDefaults(const {
      _statusKey: 'normal',
      _blockBelowVersionKey: '',
      _maintenanceTitleKey: '',
      _maintenanceMessageKey: '',
      _updateTitleKey: '',
      _updateMessageKey: '',
    });
  }

  Future<void> fetch() => _config.fetchAndActivate();

  Future<void> activate() => _config.activate();

  Stream<RemoteConfigUpdate> get updates => _config.onConfigUpdated;

  AppStatusModel read() {
    return AppStatusModel.fromValues(
      status: _config.getString(_statusKey),
      blockBelowVersion: _config.getString(_blockBelowVersionKey),
      maintenanceTitle: _config.getString(_maintenanceTitleKey),
      maintenanceMessage: _config.getString(_maintenanceMessageKey),
      updateTitle: _config.getString(_updateTitleKey),
      updateMessage: _config.getString(_updateMessageKey),
    );
  }
}
