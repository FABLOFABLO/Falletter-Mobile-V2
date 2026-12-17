import 'dart:ui';
import 'package:falletter_mobile_v2/core/components/gradient/gradient_text.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/features/roulette/presentation/provider/roulette_provider.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/roulette/presentation/widget/roulette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RouletteView extends ConsumerWidget {
  const RouletteView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final themeColors = appThemeColors[theme]!;
    final rouletteState = ref.watch(rouletteManagerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
              child: Container(
                color: context.bgColor.withAlpha(204),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final gap = (constraints.maxHeight * 0.02).clamp(8.0, 30.0);

                return Column(
                  children: [
                    SizedBox(height: constraints.maxHeight * 0.08),
                    Text('누군지 알 수 있는', style: FalletterTextStyle.title3),
                    GradientText(
                        text: '출석체크 랜덤 블록',
                        gradient: themeColors.text,
                        style: FalletterTextStyle.title1
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: gap),
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Roulette(),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: rouletteState.isSpinning ? null
                      : () {
                        context.pop();
                      },
                      child: Text('닫기',
                          style: FalletterTextStyle.subTitle2
                      ),
                    ),
                    SizedBox(height: gap * 2),
                  ],
                );
              },
            )
          ),
        ]
      ),
    );
  }
}
