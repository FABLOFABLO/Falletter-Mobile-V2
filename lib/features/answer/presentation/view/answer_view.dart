import 'dart:async';
import 'package:falletter_mobile_v2/core/components/progress/loading_circular_indicator.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/features/timer/presentation/provider/answer_timer_provider.dart';
import 'package:falletter_mobile_v2/features/timer/presentation/view/answer_timer_view.dart';
import 'package:falletter_mobile_v2/features/answer/presentation/view/question_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FalletterAnswerView extends ConsumerStatefulWidget {
  const FalletterAnswerView({super.key});

  @override
  ConsumerState<FalletterAnswerView> createState() => _FalletterAnswerViewState();
}

class _FalletterAnswerViewState extends ConsumerState<FalletterAnswerView>
    with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() => _syncTimer());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncTimer();
    }
  }

  Future<void> _syncTimer() async {
    await ref.read(answerTimerProvider.notifier).loadAnswerTimer();
    ref.invalidate(answerCountdownProvider);
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(answerTimerProvider);

    return SafeArea(
      child: Scaffold(
        body: timer == null
            ? Container(
                color: context.bgColor,
                child: loadingCircularIndicator(ref),
              )
            : timer.isActive
                ? AnswerTimerView()
                : QuestionView(),
      ),
    );
  }
}
