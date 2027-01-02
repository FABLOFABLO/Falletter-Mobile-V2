enum AppStatus { normal, maintenance, update }

class AppStatusModel {
  final AppStatus status;
  final String blockBelowVersion;
  final String maintenanceTitle;
  final String maintenanceMessage;
  final String updateTitle;
  final String updateMessage;

  const AppStatusModel({
    required this.status,
    required this.blockBelowVersion,
    this.maintenanceTitle = '',
    this.maintenanceMessage = '',
    this.updateTitle = '',
    this.updateMessage = '',
  });

  factory AppStatusModel.fromValues({
    required String status,
    required String blockBelowVersion,
    String maintenanceTitle = '',
    String maintenanceMessage = '',
    String updateTitle = '',
    String updateMessage = '',
  }) {
    return AppStatusModel(
      status: switch (status.trim().toLowerCase()) {
        'maintenance' => AppStatus.maintenance,
        'update' => AppStatus.update,
        _ => AppStatus.normal,
      },
      blockBelowVersion: blockBelowVersion.trim(),
      maintenanceTitle: _toText(maintenanceTitle),
      maintenanceMessage: _toText(maintenanceMessage),
      updateTitle: _toText(updateTitle),
      updateMessage: _toText(updateMessage),
    );
  }

  static String _toText(String value) => value.trim().replaceAll(r'\n', '\n');

  String get title =>
      status == AppStatus.update ? updateTitle : maintenanceTitle;

  String get message =>
      status == AppStatus.update ? updateMessage : maintenanceMessage;

  AppStatus statusFor(String currentVersion) {
    if (status == AppStatus.normal) return AppStatus.normal;
    final limit = parseVersion(blockBelowVersion);
    final current = parseVersion(currentVersion);
    if (limit == null || current == null) return AppStatus.normal;
    return compareVersions(current, limit) < 0 ? status : AppStatus.normal;
  }
}

List<int>? parseVersion(String version) {
  final parts = version.split('+').first.trim().split('.');
  final numbers = <int>[];
  for (final part in parts) {
    final number = int.tryParse(part);
    if (number == null) return null;
    numbers.add(number);
  }
  return numbers;
}

int compareVersions(List<int> a, List<int> b) {
  final length = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < length; i++) {
    final left = i < a.length ? a[i] : 0;
    final right = i < b.length ? b[i] : 0;
    if (left != right) return left.compareTo(right);
  }
  return 0;
}
