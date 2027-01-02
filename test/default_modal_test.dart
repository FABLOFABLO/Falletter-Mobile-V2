import 'package:falletter_mobile_v2/core/components/modal/default_modal.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_mode_provoder.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('문구가 길어도 버튼을 누를 수 있다', (tester) async {
    var pressed = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootThemeProvider.overrideWithValue(AppTheme.blue),
          bootThemeModeProvider.overrideWithValue(ThemeMode.dark),
        ],
        child: MaterialApp(
          home: DefaultModal(
            title: '제목',
            description: List.filled(100, '긴 문구').join('\n'),
            leftButton: '왼쪽',
            rightButton: '오른쪽',
            onLeftPressed: () => pressed++,
            onRightPressed: () => pressed++,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    await tester.tap(find.text('왼쪽'));
    await tester.tap(find.text('오른쪽'));
    await tester.pump();
    expect(pressed, 2);
  });
}
