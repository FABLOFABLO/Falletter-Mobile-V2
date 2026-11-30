import 'package:falletter_mobile_v2/core/providers/account_scope.dart';
import 'package:falletter_mobile_v2/core/providers/auth_status_provider.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/notification/data/model/suspend/suspend_model.dart';
import 'package:falletter_mobile_v2/features/notification/presentation/provider/suspend/suspend_provider.dart';
import 'package:falletter_mobile_v2/features/notification/presentation/widget/suspend_modal.dart';
import 'package:falletter_mobile_v2/features/splash/presentation/provider/slpashFromLogoutProvider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum SuspensionCheckResult { clear, suspended, checkFailed }

Future<SuspensionCheckResult> enforceSuspensionCheck(
  BuildContext context,
  WidgetRef ref, {
  bool blockOnFailure = false,
}) async {
  SuspendModel? suspend;
  try {
    suspend = await ref.read(suspendProvider.notifier).getActiveSuspension();
  } catch (_) {
    if (blockOnFailure) {
      await ref.read(tokenStorageProvider).clear();
    }
    return SuspensionCheckResult.checkFailed;
  }

  if (suspend == null) return SuspensionCheckResult.clear;

  await ref.read(tokenStorageProvider).clear();
  invalidateAccountScope(ref);
  ref.read(themeProvider.notifier).changeTheme(AppTheme.blue);
  ref.read(splashFromLogoutProvider.notifier).state = true;

  if (!context.mounted) return SuspensionCheckResult.suspended;

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => SuspendModal(
      suspend: suspend!,
      onConfirm: () => Navigator.of(dialogContext).pop(),
    ),
  );

  if (context.mounted) context.go('/splash');
  return SuspensionCheckResult.suspended;
}
