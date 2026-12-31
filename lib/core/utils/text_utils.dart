import 'package:flutter/material.dart';

String toSingleLine(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

String balanceTwoLines(String text) {
  final trimmed = text.trim();
  final words = trimmed.split(RegExp(r'\s+'));
  if (words.length < 2) return trimmed;

  var best = trimmed;
  var bestDiff = 1 << 30;

  for (var i = 1; i < words.length; i++) {
    final left = words.sublist(0, i).join(' ');
    final right = words.sublist(i).join(' ');
    final diff = (left.length - right.length).abs();
    if (diff < bestDiff) {
      bestDiff = diff;
      best = '$left\n$right';
    }
  }

  return best;
}

class BalancedText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const BalancedText(this.text, {super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text.trim(), style: style),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();

        final fitsOneLine = painter.width <= constraints.maxWidth;
        final display = fitsOneLine ? text.trim() : balanceTwoLines(text);

        return Text(
          display,
          style: style,
          textAlign: TextAlign.center,
        );
      },
    );
  }
}
