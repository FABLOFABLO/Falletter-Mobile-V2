import 'package:falletter_mobile_v2/core/components/progress/loading_circular_indicator.dart';
import 'package:falletter_mobile_v2/core/components/snack_bar/snack_bar.dart';
import 'package:falletter_mobile_v2/core/components/state/state_message.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/components/question/question_card_layout.dart';
import 'package:falletter_mobile_v2/features/answer/presentation/provider/answer_provider.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/answer/presentation/provider/progress_provider.dart';
import 'package:falletter_mobile_v2/features/answer/presentation/widget/answer_card_button.dart';
import 'package:falletter_mobile_v2/features/timer/presentation/provider/answer_timer_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

class QuestionView extends ConsumerStatefulWidget {

  const QuestionView({super.key});

  @override
  ConsumerState<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends ConsumerState<QuestionView> {
  bool _skipping = false;

  void _onTap(WidgetRef ref, int index) async {
    if (_skipping) return;
    final selectedNotifier = ref.read(selectedIndexProvider.notifier);
    final answerNotifier = ref.read(answerProvider.notifier);
    final progressNotifier = ref.read(progressProvider.notifier);
    final timerNotifier = ref.read(answerTimerProvider.notifier);

    final selected = ref.read(selectedIndexProvider);
    final question = ref.read(currentQuestionProvider);
    final choices = ref.read(currentChoicesProvider).value ?? [];
    final progress = ref.read(progressProvider).value;

    if (selected != null || question == null || progress == null) return;
    if (index >= choices.length) return;

    selectedNotifier.state = index;

    final isLast = progress.currentIndex + 1 >= progress.questionIds.length;

    try {
      await answerNotifier.chooseAnswer(question.id, choices[index].id);
      await Future.delayed(const Duration(milliseconds: 700));

      if (isLast) {
        timerNotifier.activateOptimistically();
        progressNotifier.reset();
        selectedNotifier.state = null;
        try {
          await progressNotifier.completeProgress();
          await timerNotifier.startAnswerTimer();
        } catch (_) {
          await timerNotifier.loadAnswerTimer();
          await progressNotifier.loadProgress();
        }
      } else {
        await _goNext(progressNotifier, timerNotifier, selectedNotifier);
      }
    } catch (e) {
      selectedNotifier.state = null;
      if (mounted) errorSnackBar(context, '답변 저장 실패');
    }
  }

  Future<void> _goNext(
    ProgressNotifier progressNotifier,
    AnswerTimerNotifier timerNotifier,
    StateController<int?> selectedNotifier,
  ) async {
    await progressNotifier.loadProgress();

    final updated = progressNotifier.currentProgress;

    if (updated != null &&
        (updated.isCompleted ||
            updated.currentIndex >= updated.questionIds.length)) {
      timerNotifier.activateOptimistically();
      progressNotifier.reset();
      try {
        await progressNotifier.completeProgress();
        await timerNotifier.startAnswerTimer();
      } catch (_) {
        await timerNotifier.loadAnswerTimer();
        await progressNotifier.loadProgress();
      }
    }

    selectedNotifier.state = null;
  }

  @override
  void initState() {
    super.initState();
    ref.read(progressProvider.notifier).loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;
    final buttonTextStyle = FalletterTextStyle.button;

    final selectedIndex = ref.watch(selectedIndexProvider);
    final progress = ref.watch(progressProvider);
    final question = ref.watch(currentQuestionProvider);
    final choicesAsync = ref.watch(currentChoicesProvider);
    final choices = choicesAsync.value ?? [];

    if (progress.hasError) {
      return stateMessage(StateMessages.loadFailed);
    }

    if (progress.isLoading || choicesAsync.isLoading) {
      return loadingCircularIndicator(ref);
    }

    if (question == null) {
      return stateMessage('질문이 없어요.');
    }

    if (choices.length < 4) {
      return stateMessage('선택지가 부족해요.');
    }

    final currentIndex = progress.value?.currentIndex ?? 0;
    final total = progress.value?.questionIds.length ?? 0;
    final displayStep = total == 0 ? 0 : (currentIndex + 1).clamp(1, total);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          child: Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: total == 0
                          ? 0.0
                          : (displayStep / total).clamp(0.0, 1.0),
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          gradient: themeColors.progressIndicator,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$displayStep',
                      style: buttonTextStyle.copyWith(color: context.textColor),
                    ),
                    TextSpan(
                      text: '/$total',
                      style: buttonTextStyle.copyWith(
                        color: FalletterColor.gray500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: QuestionCardLayout(
            emoji: question.emoji,
            question: question.question,
            circleColor: context.cardBg,
            cardBuilder: (index, cardHeight) => AnswerCardButton(
              name: choices[index].name,
              height: cardHeight,
              isSelected: selectedIndex == index,
              onTap: () => _onTap(ref, index),
            ),
            footer: GestureDetector(
              onTap: _skipping || selectedIndex != null
                  ? null
                  : () async {
                      final progressNotifier =
                          ref.read(progressProvider.notifier);
                      final timerNotifier =
                          ref.read(answerTimerProvider.notifier);
                      final selectedNotifier =
                          ref.read(selectedIndexProvider.notifier);
                      setState(() => _skipping = true);
                      try {
                        await progressNotifier.skipProgress();
                        await _goNext(
                          progressNotifier,
                          timerNotifier,
                          selectedNotifier,
                        );
                      } finally {
                        if (mounted) setState(() => _skipping = false);
                      }
                    },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _skipping ? '처리 중...' : '건너뛰기',
                    style: FalletterTextStyle.body3,
                  ),
                  if (!_skipping) const Icon(Symbols.double_arrow, size: 12),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
