import 'package:falletter_mobile_v2/core/components/snack_bar/snack_bar.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/features/history/data/model/brick_use_check_model.dart';
import 'package:falletter_mobile_v2/features/history/presentation/provider/brick_history_provider.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/brick_count_provider.dart';
import 'package:falletter_mobile_v2/features/notice/data/model/notice_models.dart';
import 'package:falletter_mobile_v2/features/notice/presentation/provider/notice_provider.dart';
import 'package:falletter_mobile_v2/features/notice/presentation/widget/hint_unlock_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const List<String> _choseong = [
  'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ',
  'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
];

List<String> extractInitialHints(String name) {
  final initials = <String>[];
  for (final rune in name.runes) {
    if (rune >= 0xAC00 && rune <= 0xD7A3) {
      final choseongIndex = (rune - 0xAC00) ~/ 588;
      initials.add(_choseong[choseongIndex]);
    } else {
      final char = String.fromCharCode(rune).trim();
      if (char.isNotEmpty) {
        initials.add(char.substring(0, 1).toUpperCase());
      }
    }
  }
  return initials;
}

int maxHintCount(String name) {
  final count = extractInitialHints(name).length;
  if (count > 3) return 3;
  return count;
}

int nextHintCost(HintData? hintData) => (hintData?.unlockedCount ?? 0) + 1;

String _nextHintValue(String name, HintData? hintData) {
  final nextIndex = hintData?.unlockedCount ?? 0;
  final initials = extractInitialHints(name);
  if (nextIndex < initials.length) {
    return initials[nextIndex];
  }
  return '?';
}

String _hintDescription(HintData? hintData) {
  final nextIndex = (hintData?.unlockedCount ?? 0) + 1;
  switch (nextIndex) {
    case 1:
      return "첫 번째 힌트 열람";
    case 2:
      return "두 번째 힌트 열람";
    case 3:
      return "세 번째 힌트 열람";
    default:
      return "힌트 열람";
  }
}

Future<bool> performHintUnlock({
  required BuildContext context,
  required WidgetRef ref,
  required NoticeDetail detail,
  required int answerId,
  required String noticeId,
}) async {
  final hintData = detail.hintData;

  if ((hintData?.unlockedCount ?? 0) >= maxHintCount(detail.name)) {
    return false;
  }

  final nextCost = nextHintCost(hintData);
  final brickCount = ref.read(brickCountProvider).when(
        data: (data) => data.brickCount,
        loading: () => 0,
        error: (_, __) => 0,
      );

  if (brickCount < nextCost) {
    errorSnackBar(context, '브릭이 부족합니다');
    return false;
  }

  final bool? result = await showDialog<bool>(
    context: context,
    barrierColor: context.bgColor.withValues(alpha: 0.85),
    builder: (context) => HintUnlockDialog(requiredBricks: nextCost),
  );

  if (result != true) return false;

  final nextHintValue = _nextHintValue(detail.name, hintData);

  final request = SaveBrickModel(
    title: '힌트 사용',
    description: _hintDescription(hintData),
    amount: nextCost,
    type: 'QUESTION',
    questionId: detail.questionId,
    targetUserId: detail.writerUserId,
    writerUserId: detail.targetUserId,
  );

  await ref.read(brickHistoryProvider.notifier).saveBrickHistory(request);

  final notifier = ref.read(noticeDetailProvider(noticeId).notifier);
  bool success;
  if (hintData == null) {
    success = await notifier.saveHint(
      answerId: answerId,
      firstHint: nextHintValue,
    );
  } else {
    success = await notifier.unlockNextHint(
      hintId: hintData.id,
      currentHint: hintData,
      newHintValue: nextHintValue,
    );
  }

  if (success) {
    await ref.read(brickCountProvider.notifier).updateBrickCount(-nextCost);
  } else if (context.mounted) {
    errorSnackBar(context, '힌트 열기에 실패했습니다 다시 시도해 주세요');
  }

  return success;
}
