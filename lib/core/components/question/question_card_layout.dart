import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/utils/text_utils.dart';
import 'package:flutter/material.dart';

class QuestionCardLayout extends StatelessWidget {
  final String emoji;
  final String question;
  final Color circleColor;
  final Widget Function(int index, double cardHeight) cardBuilder;
  final Widget? footer;

  const QuestionCardLayout({
    super.key,
    required this.emoji,
    required this.question,
    required this.circleColor,
    required this.cardBuilder,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        final circleSize = (maxHeight * 0.24).clamp(110.0, 190.0);
        final cardHeight = (maxHeight * 0.11).clamp(56.0, 80.0);
        final gap = (maxHeight * 0.038).clamp(16.0, 32.0);

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                emoji.isNotEmpty ? emoji : '🎧',
                style: TextStyle(fontSize: circleSize * 0.5),
              ),
            ),
            SizedBox(height: gap),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: BalancedText(
                question,
                style: FalletterTextStyle.title2,
              ),
            ),
            SizedBox(height: gap),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  for (var row = 0; row < 2; row++) ...[
                    if (row > 0) const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: cardBuilder(row * 2, cardHeight)),
                        const SizedBox(width: 20),
                        Expanded(child: cardBuilder(row * 2 + 1, cardHeight)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (footer != null) ...[
              SizedBox(height: gap),
              footer!,
            ],
          ],
        );
      },
    );
  }
}
