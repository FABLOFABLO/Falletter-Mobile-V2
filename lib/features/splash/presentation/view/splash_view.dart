import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/components/gradient/gradient_text.dart';
import 'package:falletter_mobile_v2/core/components/state/state_message.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/suspend_guard.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/router/route_paths.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/splash/presentation/provider/slpashFromLogoutProvider.dart';
import 'package:falletter_mobile_v2/features/splash/presentation/provider/splash_gate_provider.dart';
import 'package:falletter_mobile_v2/features/user/presentation/provider/user_info_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_status_provider.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> {
  final DateTime _start = DateTime.now();
  bool _navStarted = false;
  static const _minSplash = Duration(milliseconds: 1000);

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(userInfoProvider.notifier).getUserInfo();
    });
  }

  Future<void> _ensureMinSplash() async {
    final elapsed = DateTime.now().difference(_start);
    if (elapsed < _minSplash) {
      await Future.delayed(_minSplash - elapsed);
    }
  }

  Future<void> _goMain() async {
    await _ensureMinSplash();
    if (!mounted) return;

    final suspensionResult = await enforceSuspensionCheck(context, ref);
    if (suspensionResult == SuspensionCheckResult.suspended) return;

    if (!mounted) return;
    final gate = ref.read(splashGateProvider.notifier);
    context.go(RoutePaths.main);
    await Future.delayed(const Duration(milliseconds: 400));
    gate.state = false;
  }

  Future<void> _reveal() async {
    await _ensureMinSplash();
    if (!mounted) return;
    ref.read(splashGateProvider.notifier).state = false;
  }

  void _scheduleOnce(Future<void> Function() action) {
    if (_navStarted) return;
    _navStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => action());
  }

  Widget _splashUI(themeColors) {
    return Scaffold(
      body: Center(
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
              child: IgnorePointer(child: _bottomControls(context, themeColors)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStatusProvider);
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;
    final fromLogout = ref.watch(splashFromLogoutProvider);

    if (fromLogout) {
      return _LogoutUI(context, themeColors);
    }

    return auth.when(
      loading: () => _splashUI(themeColors),
      data: (status) {
        final isLoggedIn = status == AuthStatus.logIn;

        if (isLoggedIn) {
          final init = ref.watch(appInitProvider);

          return init.when(
            loading: () => _splashUI(themeColors),

            data: (_) {
              _scheduleOnce(_goMain);
              return _splashUI(themeColors);
            },

            error: (_, __) {
              _scheduleOnce(_reveal);
              return _LogoutUI(context, themeColors);
            },
          );
        }

        _scheduleOnce(_reveal);
        return _LogoutUI(context, themeColors);
      },
      error: (error, stack) {
        return Scaffold(body: stateMessage(StateMessages.loadFailed));
      },
    );
  }

  Widget _LogoutUI(BuildContext context, themeColors) {
    return Scaffold(
      body: Center(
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

            _bottomControls(context, themeColors),
          ],
        ),
      ),
    );
  }

  Widget _bottomControls(BuildContext context, themeColors) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('아직 계정이 없으신가요?  ',
                style: FalletterTextStyle.body3.copyWith(
                  color: FalletterColor.gray700,
                ),
              ),
              GestureDetector(
                onTap: () {
                  context.push(RoutePaths.gender);
                },
                child: Text('회원가입', style: FalletterTextStyle.body3),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CustomElevatedButton(
            width: MediaQuery.of(context).size.width,
            onPressed: () => context.push('/signin'),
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
    );
  }
}