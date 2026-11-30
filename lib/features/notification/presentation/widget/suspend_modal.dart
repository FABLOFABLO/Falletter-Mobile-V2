import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/features/notification/data/model/suspend/suspend_model.dart';
import 'package:flutter/material.dart';

class SuspendModal extends StatelessWidget {
  final SuspendModel suspend;
  final VoidCallback onConfirm;

  const SuspendModal({
    super.key,
    required this.suspend,
    required this.onConfirm,
  });

  String _formatDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year}.${two(date.month)}.${two(date.day)} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: isDark
            ? FalletterColor.middleBlack
            : FalletterColor.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '서비스 이용이 정지되었어요',
                style: FalletterTextStyle.subTitle2.copyWith(
                  color: isDark ? FalletterColor.white : FalletterColor.black,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '관리자에 의해 계정이 정지되었습니다.\n'
                '${_formatDate(suspend.endDate)}까지 로그인할 수 없어요.',
                style: FalletterTextStyle.body3.copyWith(
                  color: isDark
                      ? FalletterColor.gray400
                      : FalletterColor.gray700,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: CustomElevatedButton(
                  onPressed: onConfirm,
                  gradient: const LinearGradient(
                    colors: [FalletterColor.error, FalletterColor.error],
                  ),
                  textColor: FalletterColor.white,
                  child: const Text('확인'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
