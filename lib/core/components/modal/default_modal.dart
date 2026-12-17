import 'dart:async';

import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:flutter/material.dart';

class DefaultModal extends StatefulWidget {
  final String title;
  final String description;
  final String leftButton;
  final String rightButton;
  final VoidCallback onLeftPressed;
  final FutureOr<void> Function() onRightPressed;

  const DefaultModal({
    super.key,
    required this.title,
    required this.description,
    required this.leftButton,
    required this.rightButton,
    required this.onLeftPressed,
    required this.onRightPressed,
  });

  @override
  State<DefaultModal> createState() => _DefaultModalState();
}

class _DefaultModalState extends State<DefaultModal> {
  bool _isProcessing = false;

  Future<void> _handleRightPressed() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      await widget.onRightPressed();
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: isDark ? FalletterColor.middleBlack : FalletterColor.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: FalletterTextStyle.subTitle2.copyWith(
                color: isDark ? FalletterColor.white : FalletterColor.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.description,
              style: FalletterTextStyle.body3.copyWith(
                color: isDark ? FalletterColor.gray400 : FalletterColor.gray700,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AbsorbPointer(
                    absorbing: _isProcessing,
                    child: CustomElevatedButton(
                      onPressed: _isProcessing ? null : widget.onLeftPressed,
                      gradient: LinearGradient(
                        colors: isDark ? [FalletterColor.gray600, FalletterColor.gray600] : [FalletterColor.gray200, FalletterColor.gray200],
                      ),
                      textColor: FalletterColor.white,
                      child: Text(widget.leftButton),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomElevatedButton(
                    onPressed: _handleRightPressed,
                    isLoading: _isProcessing,
                    gradient: const LinearGradient(
                      colors: [FalletterColor.error, FalletterColor.error],
                    ),
                    textColor: FalletterColor.white,
                    child: Text(widget.rightButton),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
