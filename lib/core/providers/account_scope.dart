import 'package:falletter_mobile_v2/core/providers/auth_status_provider.dart';
import 'package:falletter_mobile_v2/features/answer/presentation/provider/answer_provider.dart';
import 'package:falletter_mobile_v2/features/answer/presentation/provider/progress_provider.dart';
import 'package:falletter_mobile_v2/features/block/presentation/provider/block_provider.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/brick_count_provider.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/letter_count_provider.dart';
import 'package:falletter_mobile_v2/features/letter/presentation/provider/get_letter_provider.dart';
import 'package:falletter_mobile_v2/features/letter/presentation/provider/send_letter_provider.dart';
import 'package:falletter_mobile_v2/features/notice/presentation/provider/notice_provider.dart';
import 'package:falletter_mobile_v2/features/notification/presentation/provider/main_notification_provider.dart';
import 'package:falletter_mobile_v2/features/post/presentation/provider/posts_provider.dart';
import 'package:falletter_mobile_v2/features/timer/presentation/provider/answer_timer_provider.dart';
import 'package:falletter_mobile_v2/features/timer/presentation/provider/roulette_timer_provider.dart';
import 'package:falletter_mobile_v2/features/user/presentation/provider/student_provider.dart';
import 'package:falletter_mobile_v2/features/user/presentation/provider/user_info_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void invalidateAccountScope(WidgetRef ref) {
  ref.invalidate(authStatusProvider);
  ref.invalidate(userInfoProvider);
  ref.invalidate(progressProvider);
  ref.invalidate(questionListProvider);
  ref.invalidate(allNamesProvider);
  ref.invalidate(selectQuestionListProvider);
  ref.invalidate(currentChoicesProvider);
  ref.invalidate(answerTimerProvider);
  ref.invalidate(answerCountdownProvider);
  ref.invalidate(rouletteTimerProvider);
  ref.invalidate(rouletteCountdownProvider);
  ref.invalidate(getLetterProvider);
  ref.invalidate(sendLetterProvider);
  ref.invalidate(letterProvider);
  ref.invalidate(brickCountProvider);
  ref.invalidate(postsProvider);
  ref.invalidate(blockListProvider);
  ref.invalidate(studentProvider);
  ref.invalidate(noticeListProvider);
  ref.invalidate(mainNotificationProvider);
}
