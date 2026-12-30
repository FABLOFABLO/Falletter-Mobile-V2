import 'package:falletter_mobile_v2/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/components/progress/loading_circular_indicator.dart';
import 'package:falletter_mobile_v2/core/components/state/state_message.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/brick_count_provider.dart';
import 'package:falletter_mobile_v2/features/notice/data/model/notice_models.dart';
import 'package:falletter_mobile_v2/features/notice/presentation/provider/notice_provider.dart';
import 'package:falletter_mobile_v2/features/notice/presentation/view/hint_unlock_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NoticeHintView extends ConsumerStatefulWidget {
  final NoticeItem notice;

  const NoticeHintView({super.key, required this.notice});

  @override
  ConsumerState<NoticeHintView> createState() => _NoticeHintViewState();
}

class _NoticeHintViewState extends ConsumerState<NoticeHintView> {
  bool _isUnlocking = false;

  String get _noticeId => widget.notice.id.toString();
  int get _answerId => widget.notice.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(noticeDetailProvider(_noticeId).notifier).fetchHint(_answerId);
    });
  }

  Future<void> _onUnlock(NoticeDetail detail) async {
    if (_isUnlocking) return;
    setState(() => _isUnlocking = true);
    try {
      await performHintUnlock(
        context: context,
        ref: ref,
        detail: detail,
        answerId: _answerId,
        noticeId: _noticeId,
      );
    } finally {
      if (mounted) setState(() => _isUnlocking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;
    final brickCount = ref.watch(brickCountProvider).when(
          data: (data) => data.brickCount,
          loading: () => 0,
          error: (_, __) => 0,
        );
    final detailAsync = ref.watch(noticeDetailProvider(_noticeId));

    return Container(
      color: context.bgColor,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: context.bgColor,
          appBar: CustomAppBar(
            icon: true,
            appBarAction: AppBarAction.brickCount,
            count: brickCount,
          ),
          body: detailAsync.when(
            loading: () => loadingCircularIndicator(ref),
            error: (_, __) => stateMessage(StateMessages.loadFailed),
            data: (detail) {
              final hintData = detail.hintData;
              final unlockedCount = hintData?.unlockedCount ?? 0;
              final maxHints = maxHintCount(detail.name);
              final canUnlockMore = unlockedCount < maxHints;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      _buildHintTitle(unlockedCount),
                      textAlign: TextAlign.center,
                      style: FalletterTextStyle.title2,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "선택한 사람의 이름에 들어가는 초성입니다",
                      style: FalletterTextStyle.body2.copyWith(
                        color: context.textColor,
                      ),
                    ),
                    const SizedBox(height: 40),
                    if (hintData != null) _buildHintCircles(hintData, themeColors),
                    const Spacer(),
                    if (canUnlockMore) ...[
                      Text(
                        "더 궁금하다면?",
                        style: FalletterTextStyle.subTitle2,
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: CustomElevatedButton(
                          onPressed: (brickCount >= nextHintCost(hintData) &&
                                  !_isUnlocking)
                              ? () => _onUnlock(detail)
                              : null,
                          child: Text(
                            brickCount >= nextHintCost(hintData)
                                ? "브릭 사용으로 힌트 얻기"
                                : "브릭이 부족합니다",
                            style: TextStyle(color: context.reverseTextColor),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _buildHintTitle(int unlockedCount) {
    if (unlockedCount >= 3) {
      return "브릭 사용으로 얻은 마지막 힌트";
    }
    switch (unlockedCount) {
      case 2:
        return "브릭 사용으로 얻은 두번째 힌트";
      default:
        return "브릭 사용으로 얻은 힌트";
    }
  }

  Widget _buildHintCircles(HintData hintData, ThemeColors themeColors) {
    final unlockedHints = hintData.unlockedHints;
    final unlockedCount = unlockedHints.length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(unlockedCount, (index) {
        final double circleSize = unlockedCount == 1 ? 130 : 100;
        final hintText = hintData.hintAt(unlockedHints[index]) ?? '?';

        return Padding(
          padding: EdgeInsets.only(right: index < unlockedCount - 1 ? 16 : 0),
          child: _hintCircle(
            text: hintText,
            size: circleSize,
            themeColors: themeColors,
          ),
        );
      }),
    );
  }

  Widget _hintCircle({
    required String text,
    required double size,
    required ThemeColors themeColors,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.cardBg,
      ),
      alignment: Alignment.center,
      child: ShaderMask(
        shaderCallback: (bounds) => themeColors.button.createShader(bounds),
        child: Text(
          text,
          style: FalletterTextStyle.title1.copyWith(
            color: Colors.white,
            fontSize: 80,
            height: 1,
          ),
        ),
      ),
    );
  }
}
