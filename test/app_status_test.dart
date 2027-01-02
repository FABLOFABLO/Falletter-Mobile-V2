import 'package:falletter_mobile_v2/features/app_status/data/model/app_status_model.dart';
import 'package:flutter_test/flutter_test.dart';

AppStatusModel _model(String status, String version) =>
    AppStatusModel.fromValues(status: status, blockBelowVersion: version);

void main() {
  test('기준보다 낮은 버전만 막는다', () {
    for (final status in ['maintenance', 'update']) {
      final model = _model(status, '1.1.0');
      expect(model.statusFor('1.0.5'), model.status);
      expect(model.statusFor('1.1.0'), AppStatus.normal);
      expect(model.statusFor('1.10.0'), AppStatus.normal);
    }
  });

  test('normal이거나 값이 잘못되면 막지 않는다', () {
    expect(_model('normal', '1.1.0').statusFor('1.0.5'), AppStatus.normal);
    expect(_model('update', '').statusFor('1.0.5'), AppStatus.normal);
    expect(_model('maintenance', 'abc').statusFor('1.0.5'), AppStatus.normal);
    expect(_model('오타', '1.1.0').statusFor('1.0.5'), AppStatus.normal);
  });

  test('상태에 맞는 문구를 쓰고 줄바꿈을 바꾼다', () {
    AppStatusModel model(String status) => AppStatusModel.fromValues(
      status: status,
      blockBelowVersion: '1.1.0',
      maintenanceTitle: '점검',
      maintenanceMessage: r'첫 줄\n둘째 줄',
      updateTitle: '업데이트',
      updateMessage: '새 버전',
    );

    expect(model('maintenance').title, '점검');
    expect(model('maintenance').message, '첫 줄\n둘째 줄');
    expect(model('update').title, '업데이트');
    expect(model('update').message, '새 버전');
  });
}
