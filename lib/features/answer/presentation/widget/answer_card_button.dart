import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnswerCardButton extends ConsumerWidget {
  final String name;
  final double? width;
  final double? height;
  final bool isSelected;
  final VoidCallback? onTap;

  const AnswerCardButton({
    super.key,
    required this.name,
    this.width,
    this.height,
    required this.isSelected,
    required this.onTap
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;
    final cardColor = Theme.of(context).cardColor;
    final effectiveHeight = height ?? 80;
    final fontSize = (FalletterTextStyle.title3.fontSize! * effectiveHeight / 80)
        .clamp(13.0, 20.0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
          width: width ?? double.infinity,
          height: effectiveHeight,
          decoration: BoxDecoration(
            color: cardColor,
            gradient: (isSelected) ? themeColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                  name, style: FalletterTextStyle.title3.copyWith(
                  fontSize: fontSize,
                  color: (isSelected) ? context.reverseTextColor : context.textColor)
              ),
            ),
          )
      ),
    );
  }
}