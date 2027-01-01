import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/utils/time_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BrickHistory extends ConsumerWidget {
  final String title;
  final int brick;
  final String question;
  final DateTime time;
  final VoidCallback? onTap;

  const BrickHistory({
    super.key,
    required this.title,
    required this.brick,
    required this.question,
    required this.time,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highStyle = FalletterTextStyle.subTitle2;
    final rowStyle = FalletterTextStyle.body4;
    final color = FalletterColor.gray500;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: context.cardBg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: highStyle),
                Text(
                  '-$brick',
                  style: highStyle.copyWith(color: FalletterColor.error),
                ),
              ],
            ),
            if (question.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(question, style: rowStyle.copyWith(color: color)),
            ],
            const SizedBox(height: 4),
            Text(brickTime(time), style: rowStyle.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
