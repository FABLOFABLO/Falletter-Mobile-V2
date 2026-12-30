import 'dart:async';
import 'package:falletter_mobile_v2/core/network/dio.dart';
import 'package:falletter_mobile_v2/features/timer/data/service/timer_api_service.dart';
import 'package:falletter_mobile_v2/features/timer/data/model/timer_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final answerTimerApiServiceProvider = Provider<TimerApiService>((ref) {
  final dio = ref.read(dioClientProvider).dio;
  return TimerApiService(dio);
});

final answerTimerProvider = StateNotifierProvider<AnswerTimerNotifier, TimerModel?>(
    (ref) {
      final apiService = ref.read(answerTimerApiServiceProvider);
      return AnswerTimerNotifier(apiService);
    }
);

class AnswerTimerNotifier extends StateNotifier<TimerModel?> {
  final TimerApiService apiService;

  AnswerTimerNotifier(this.apiService) : super(null);

  void activateOptimistically() {
    state = TimerModel(
      userId: state?.userId ?? 0,
      remainingSeconds: 7200,
      isActive: true,
    );
  }

  Future<void> loadAnswerTimer() async {
    try {
      final timer = await apiService.getBrickTimer();
      state = timer;
    } catch(e) {
      throw Exception('답변 타이머 조회에 실패했습니다.');
    }
  }

  Future<void> startAnswerTimer() async {
    try {
      await apiService.startBrickTimer();
      state = await apiService.getBrickTimer();
    } catch(e) {
      throw Exception('답변 타이머 시작에 실패했습니다.');
    }
  }
 }

 final answerCountdownProvider = StateNotifierProvider<AnswerCountdownNotifier, int>(
     (ref) => AnswerCountdownNotifier()
 );

 class AnswerCountdownNotifier extends StateNotifier<int> {
   Timer? _timer;
   DateTime? _endTime;
   void Function()? _onExpire;

   AnswerCountdownNotifier() : super(0);

   void startTimer(int remainingSeconds, {void Function()? onExpire}) {
     _timer?.cancel();
     _onExpire = onExpire;
     _endTime = DateTime.now().add(Duration(seconds: remainingSeconds));
     _tick();
     _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
   }

   void sync() {
     if (_endTime != null) _tick();
   }

   void _tick() {
     if (!mounted) {
       _timer?.cancel();
       return;
     }
     final remaining = _endTime!.difference(DateTime.now()).inSeconds;
     if (remaining <= 0) {
       state = 0;
       _timer?.cancel();
       final callback = _onExpire;
       _onExpire = null;
       callback?.call();
       return;
     }
     state = remaining;
   }

   @override
   void dispose() {
     _timer?.cancel();
     super.dispose();
   }
 }