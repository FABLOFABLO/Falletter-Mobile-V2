import 'package:falletter_mobile_v2/core/network/dio.dart';
import 'package:falletter_mobile_v2/features/answer/data/service/answer_api_service.dart';
import 'package:falletter_mobile_v2/features/answer/data/service/question_api_service.dart';
import 'package:falletter_mobile_v2/features/user/data/service/user_api_service.dart';
import 'package:falletter_mobile_v2/features/answer/data/model/question_model.dart';
import 'package:falletter_mobile_v2/features/user/data/model/student_model.dart';
import 'package:falletter_mobile_v2/features/user/presentation/provider/user_info_provider.dart';
import 'package:falletter_mobile_v2/features/answer/presentation/provider/progress_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final questionApiServiceProvider = Provider<QuestionApiService>((ref) {
  final dio = ref.read(dioClientProvider).dio;
  return QuestionApiService(dio);
});

final userApiServiceProvider = Provider<UserApiService>((ref) {
  final dio = ref.read(dioClientProvider).dio;
  return UserApiService(dio);
});

final answerApiServiceProvider = Provider<AnswerApiService>((ref) {
  final dio = ref.read(dioClientProvider).dio;
  return AnswerApiService(dio);
});

final questionListProvider = FutureProvider<List<QuestionModel>>((ref) async {
  final api = ref.read(questionApiServiceProvider);
  return await api.getQuestionList();
});

final selectQuestionListProvider = Provider<List<QuestionModel>>((ref) {
  final progress = ref.watch(progressProvider);
  final questions = ref.watch(questionListProvider);

  if (!progress.hasValue || progress.value == null) return [];

  return questions.when(
    data: (qList) {
      final map = {for (var q in qList) q.id: q};

      return progress.value!.questionIds
          .map((id) => map[id])
          .whereType<QuestionModel>()
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

final currentQuestionProvider = Provider<QuestionModel?>((ref) {
  final progress = ref.watch(progressProvider);
  final list = ref.watch(selectQuestionListProvider);

  if (!progress.hasValue || progress.value == null) return null;

  final index = progress.value!.currentIndex;

  if (list.isEmpty) return null;
  if (index >= list.length) return list.last;

  return list[index];
});

final allNamesProvider = FutureProvider<List<StudentModel>>((ref) async {
  final api = ref.read(userApiServiceProvider);
  return await api.getAllStudent();
});

final currentChoicesProvider = FutureProvider<List<StudentModel>>((ref) async {
  final progress = ref.watch(progressProvider).valueOrNull;
  final students = ref.watch(allNamesProvider).valueOrNull;
  final user = ref.watch(userInfoProvider).valueOrNull;

  if (progress == null || students == null || user == null) {
    return <StudentModel>[];
  }

  final filtered = students.where((e) => e.id != user.id).toList();
  if (filtered.isEmpty) return <StudentModel>[];

  final prefs = await SharedPreferences.getInstance();
  final key = 'question_choices_${progress.progressId}_${progress.currentIndex}';

  final saved = prefs.getStringList(key);
  if (saved != null) {
    final byId = {for (final s in filtered) s.id.toString(): s};
    final restored =
        saved.map((e) => byId[e]).whereType<StudentModel>().toList();
    if (restored.length == 4) return restored;
  }

  final pool = [...filtered]..shuffle();
  final result = <StudentModel>[];
  for (var i = 0; result.length < 4; i++) {
    result.add(pool[i % pool.length]);
  }
  await prefs.setStringList(
    key,
    result.map((s) => s.id.toString()).toList(),
  );
  return result;
});

final selectedIndexProvider = StateProvider<int?>((ref) => null);

final answerProvider = StateNotifierProvider<AnswerNotifier, AsyncValue<void>>((
  ref,
) {
  final apiService = ref.read(answerApiServiceProvider);
  return AnswerNotifier(apiService);
});

class AnswerNotifier extends StateNotifier<AsyncValue<void>> {
  final AnswerApiService apiService;

  AnswerNotifier(this.apiService) : super(AsyncValue.loading());

  Future<void> chooseAnswer(int questionId, int targetUser) async {
    try {
      await apiService.chooseAnswer(questionId, targetUser);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
