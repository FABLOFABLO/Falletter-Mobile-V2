import 'dart:ui';
import 'package:falletter_mobile_v2/core/components/state/state_message.dart';
import 'package:falletter_mobile_v2/core/components/progress/loading_circular_indicator.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_v2/core/components/button/answer_button.dart';
import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/components/question/question_card_layout.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/router/route_paths.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/brick_count_provider.dart';
import 'package:falletter_mobile_v2/features/notice/data/model/notice_models.dart';
import 'package:falletter_mobile_v2/features/user/presentation/provider/user_info_provider.dart';
import 'package:falletter_mobile_v2/features/notice/presentation/provider/notice_provider.dart';
import 'package:falletter_mobile_v2/features/notice/presentation/view/hint_unlock_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FalletterNoticeDetailView extends ConsumerStatefulWidget {
  final NoticeItem notice;

  const FalletterNoticeDetailView({super.key, required this.notice});

  @override
  ConsumerState<FalletterNoticeDetailView> createState() =>
      _FalletterNoticeDetailViewState();
}

class _FalletterNoticeDetailViewState
    extends ConsumerState<FalletterNoticeDetailView> {
  final List<String> _names = ['홍길동', '홍길동', '홍길동', '홍길동'];
  late final int _highlightedIndex;
  bool _isUnlocking = false;

  String get _noticeId => widget.notice.id.toString();
  int get _answerId => widget.notice.id;

  @override
  void initState() {
    super.initState();
    _highlightedIndex = widget.notice.id % _names.length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(noticeDetailProvider(_noticeId).notifier);
      notifier.initFromNoticeItem(widget.notice);
      notifier.fetchHint(_answerId);
    });
  }

  void _goToHint() {
    context.push(RoutePaths.noticeHint, extra: widget.notice);
  }

  Future<void> _firstUnlock(NoticeDetail detail) async {
    if (_isUnlocking) return;
    setState(() => _isUnlocking = true);
    bool success = false;
    try {
      success = await performHintUnlock(
        context: context,
        ref: ref,
        detail: detail,
        answerId: _answerId,
        noticeId: _noticeId,
      );
    } finally {
      if (mounted) setState(() => _isUnlocking = false);
    }
    if (success && mounted) {
      _goToHint();
    }
  }

  Future<void> _onRefresh() async {
    await ref
        .read(noticeDetailProvider(_noticeId).notifier)
        .fetchHint(_answerId);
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
          bottomNavigationBar: detailAsync.when(
            data: (detail) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: _buildBottomButton(detail),
            ),
            loading: () => SizedBox(),
            error: (_, __) => SizedBox(),
          ),
          body: RefreshIndicator(
            onRefresh: _onRefresh,
            backgroundColor: context.cardBg,
            color: themeColors.primaryColor,
            child: detailAsync.when(
              loading: () => loadingCircularIndicator(ref),
              error: (error, _) => stateMessage(StateMessages.loadFailed),
              data: (detail) => _buildInitialDetailBody(detail),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitialDetailBody(NoticeDetail detail) {
    return QuestionCardLayout(
      emoji: detail.emoji,
      question: detail.question,
      circleColor: context.middleColor,
      cardBuilder: _buildBlurredCard,
    );
  }

  Widget _buildBottomButton(NoticeDetail detail) {
    final unlockedCount = detail.hintData?.unlockedCount ?? 0;

    if (unlockedCount > 0) {
      return CustomElevatedButton(
        onPressed: _goToHint,
        child: Text(
          "초성 보러가기",
          style: TextStyle(color: context.reverseTextColor),
        ),
      );
    }

    final brickCount = ref.watch(brickCountProvider).when(
          data: (data) => data.brickCount,
          loading: () => 0,
          error: (_, __) => 0,
        );
    final nextCost = nextHintCost(detail.hintData);
    final hasEnough = brickCount >= nextCost;

    return CustomElevatedButton(
      onPressed:
          (hasEnough && !_isUnlocking) ? () => _firstUnlock(detail) : null,
      child: Text(
        hasEnough ? "브릭 사용으로 힌트 얻기" : "브릭이 부족합니다",
        style: TextStyle(color: context.reverseTextColor),
      ),
    );
  }

  Widget _buildBlurredCard(int index, double cardHeight) {
    final themeColors = appThemeColors[ref.watch(themeProvider)]!;
    final myInfo = ref.watch(userInfoProvider);
    final isHighlighted = index == _highlightedIndex;

    return SizedBox(
      height: cardHeight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnswerButton(
                label: isHighlighted ? myInfo.value?.name ?? '' : _names[index],
                isSelected: false,
                height: cardHeight,
                onPressed: () {},
                showBorder: isHighlighted,
                borderGradient: isHighlighted ? themeColors.text : null,
              ),
            ),
            if (!isHighlighted)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Container(color: Colors.transparent),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
