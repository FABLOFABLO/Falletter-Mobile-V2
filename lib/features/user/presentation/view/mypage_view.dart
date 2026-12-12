import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/components/modal/default_modal.dart';
import 'package:falletter_mobile_v2/core/components/progress/loading_circular_indicator.dart';
import 'package:falletter_mobile_v2/core/components/snack_bar/snack_bar.dart';
import 'package:falletter_mobile_v2/core/components/state/state_message.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/account_scope.dart';
import 'package:falletter_mobile_v2/core/providers/auth_status_provider.dart';
import 'package:falletter_mobile_v2/core/providers/bottom_nav_provider.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/router/route_paths.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/splash/presentation/provider/slpashFromLogoutProvider.dart';
import 'package:falletter_mobile_v2/features/user/presentation/widget/menu_button.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/brick_count_provider.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/letter_count_provider.dart';
import 'package:falletter_mobile_v2/features/user/data/model/my_info_model.dart';
import 'package:falletter_mobile_v2/features/user/presentation/provider/user_info_provider.dart';
import 'package:falletter_mobile_v2/features/item/presentation/widget/item_container.dart';
import 'package:falletter_mobile_v2/features/user/presentation/widget/my_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FalletterMypageView extends ConsumerStatefulWidget {
  const FalletterMypageView({super.key});

  @override
  ConsumerState<FalletterMypageView> createState() =>
      _FalletterMypageViewState();
}

class _FalletterMypageViewState extends ConsumerState<FalletterMypageView> {
  static const SizedBox betweenHeight = SizedBox(height: 12);
  static const SizedBox titleHeight = SizedBox(height: 32);
  static const SizedBox betweenWidth = SizedBox(width: 12);
  static final style = FalletterTextStyle.button.copyWith(
    color: FalletterColor.gray400,
  );

  Future<void> _Exit(BuildContext context) async {
    final tokenStorage = ref.read(tokenStorageProvider);

    await tokenStorage.clear();

    invalidateAccountScope(ref);

    ref.read(themeProvider.notifier).changeTheme(AppTheme.blue);
    ref.read(splashFromLogoutProvider.notifier).state = true;

    if (context.mounted) {
      context.pop();
      context.go('/splash');
    }
  }

  late ScrollController _scrollController;
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    Future.microtask(() {
      ref.read(letterProvider.notifier).loadLetterCount();
      ref.read(brickCountProvider.notifier).loadBrickCount();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void resetScroll() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _refreshMypage() async {
    try {
      await Future.wait([
        ref.read(userInfoProvider.notifier).getUserInfo(),
        ref.read(letterProvider.notifier).loadLetterCount(),
        ref.read(brickCountProvider.notifier).loadBrickCount(),
      ]);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;
    final myInfo = ref.watch(userInfoProvider);
    final letterState = ref.watch(letterProvider);
    final brickState = ref.watch(brickCountProvider);
    final letterCount = letterState.value?.count.letterCount ?? 0;
    final brickCount = brickState.value?.brickCount ?? 0;

    ref.listen(tabReselectProvider, (previous, current) {
      if (current.index == 4) {
        Future.microtask(() {
          resetScroll();
          _refreshKey.currentState?.show();
        });
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: myInfo.when(
            error: (Object error, StackTrace stackTrace) {
              return stateMessage(StateMessages.loadFailed);
            },
            loading: () => loadingCircularIndicator(ref),
            data: (UserInfoModel data) {
              return RefreshIndicator(
                key: _refreshKey,
                color: themeColors.primaryColor,
                onRefresh: _refreshMypage,
                child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleHeight,
                    MyContainer(name: data.name, image: data.profileImage),
                    titleHeight,
                    Row(
                      children: [
                        ItemContainer(
                          item: themeColors.letterSvg,
                          count: letterCount,
                        ),
                        betweenWidth,
                        ItemContainer(
                          item: themeColors.brickSvg,
                          count: brickCount,
                        ),
                      ],
                    ),
                    titleHeight,
                    Text('내역', style: style),
                    betweenHeight,
                    MenuButton(
                      title: '보낸 레터',
                      onTap: () {
                        context.push(RoutePaths.sendLetter);
                      },
                    ),
                    betweenHeight,
                    MenuButton(
                      title: '받은 레터',
                      onTap: () {
                        context.push(RoutePaths.getLetter);
                      },
                    ),
                    betweenHeight,
                    MenuButton(
                      title: '브릭 사용 내역',
                      onTap: () {
                        context.push(RoutePaths.brickHistory);
                      },
                    ),
                    betweenHeight,
                    MenuButton(
                      title: '차단 내역',
                      onTap: () {
                        context.push(RoutePaths.block);
                      },
                    ),
                    titleHeight,
                    Text('시스템', style: style),
                    betweenHeight,
                    MenuButton(
                      title: '테마 설정',
                      onTap: () {
                        context.go('${RoutePaths.themeSelect}');
                      },
                    ),
                    betweenHeight,
                    MenuButton(
                      title: '알림 설정',
                      onTap: () {
                        context.go('${RoutePaths.notificationSetting}');
                      },
                    ),
                    betweenHeight,
                    MenuButton(
                      title: '문의하기',
                      onTap: () => _showContactDialog(context),
                    ),
                    titleHeight,
                    Text('계정', style: style),
                    betweenHeight,
                    accountButton(
                      context: context,
                      redText: false,
                      title: '로그아웃',
                      description:
                          '기기내 계정에서 로그아웃 할 수 있어요\n다음 이용 시에는 다시 로그인 해야합니다.\n정말 로그아웃하시겠어요?',
                      rightButtonText: '로그아웃',
                      onConfirm: () async {
                        try {
                          final apiService = ref.read(userInfoApiService);
                          await apiService.logout();
                          await _Exit(context);
                        } catch (e) {
                          await _Exit(context);
                        }
                      },
                    ),
                    betweenHeight,
                    accountButton(
                      context: context,
                      redText: true,
                      title: '회원 탈퇴',
                      description:
                          '회원을 탈퇴하시면 지금까지의 진행 상황을 잃고\n다시 복구할 수 없어요\n정말 회원 탈퇴 하시겠습니까?',
                      rightButtonText: '탈퇴',
                      onConfirm: () async {
                        try {
                          final apiService = ref.read(userInfoApiService);
                          await apiService.withdraw();
                          await _Exit(context);
                        } catch (e) {
                          errorSnackBar(context, '회원탈퇴에 실패했습니다');
                          return;
                        }
                      },
                    ),

                    const SizedBox(height: 76),
                  ],
                ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeColors = appThemeColors[ref.read(themeProvider)]!;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: isDark
            ? FalletterColor.middleBlack
            : FalletterColor.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '문의하기',
                style: FalletterTextStyle.subTitle2.copyWith(
                  color: isDark ? FalletterColor.white : FalletterColor.black,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '서비스 이용 중 불편하거나 부적절한 콘텐츠를 발견하셨나요?\n아래 이메일로 문의해 주세요.',
                style: FalletterTextStyle.body3.copyWith(
                  color: isDark
                      ? FalletterColor.gray400
                      : FalletterColor.gray700,
                ),
              ),
              const SizedBox(height: 12),
              SelectableText(
                'hx.un0707@gmail.com',
                style: FalletterTextStyle.body2.copyWith(
                  color: isDark ? FalletterColor.white : FalletterColor.black,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: CustomElevatedButton(
                  onPressed: () => context.pop(),
                  gradient: themeColors.button,
                  textColor: FalletterColor.white,
                  child: const Text('확인'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget accountButton({
    required BuildContext context,
    required bool redText,
    required String title,
    required String description,
    required String rightButtonText,
    required VoidCallback onConfirm,
  }) {
    return MenuButton(
      redText: redText,
      title: title,
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => DefaultModal(
            title: title,
            description: description,
            leftButton: '취소',
            rightButton: rightButtonText,
            onLeftPressed: () => context.pop(),
            onRightPressed: onConfirm,
          ),
        );
      },
    );
  }
}
