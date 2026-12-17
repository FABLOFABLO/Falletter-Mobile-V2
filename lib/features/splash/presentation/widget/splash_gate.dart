import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/components/gradient/gradient_text.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/splash/presentation/provider/splash_gate_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SplashGate extends ConsumerStatefulWidget {
  final Widget child;

  const SplashGate({super.key, required this.child});

  @override
  ConsumerState<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends ConsumerState<SplashGate> {
  double _fadeIn = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _fadeIn = 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final show = ref.watch(splashGateProvider);
    final themeColors = appThemeColors[ref.watch(themeProvider)]!;
    final opacity = show ? _fadeIn : 0.0;

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !show,
            child: AnimatedOpacity(
              opacity: opacity,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: _overlay(context, themeColors),
            ),
          ),
        ),
      ],
    );
  }

  Widget _overlay(BuildContext context, themeColors) {
    return Container(
      color: context.bgColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: SvgPicture.asset(
                  themeColors.onBoardingSvg,
                  width: (MediaQuery.of(context).size.width * 0.6).clamp(0.0, 240.0),
                ),
              ),
            ),
            Opacity(
              opacity: 0,
              child: IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '아직 계정이 없으신가요?  ',
                            style: FalletterTextStyle.body3.copyWith(
                              color: FalletterColor.gray700,
                            ),
                          ),
                          Text('회원가입', style: FalletterTextStyle.body3),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: CustomElevatedButton(
                        width: MediaQuery.of(context).size.width,
                        onPressed: () {},
                        gradient: LinearGradient(
                          colors: [context.cardBg, context.cardBg],
                        ),
                        child: GradientText(
                          text: '로그인하기',
                          gradient: themeColors.text,
                          style: FalletterTextStyle.button,
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
