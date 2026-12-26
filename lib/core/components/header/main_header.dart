import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/features/timer/presentation/provider/roulette_timer_provider.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/features/timer/presentation/view/roulette_timer_view.dart';
import 'package:falletter_mobile_v2/features/roulette/presentation/view/roulette_view.dart';
import 'package:falletter_mobile_v2/features/notification/presentation/provider/main_notification_provider.dart';
import 'package:falletter_mobile_v2/features/notification/presentation/provider/notification_seen_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

class MainHeader extends ConsumerStatefulWidget {
  final double width;
  final double height;
  final bool leadingIcon;

  const MainHeader({
    super.key,
    this.width = 36,
    this.height = 36,
    this.leadingIcon = false,
  });

  @override
  ConsumerState<MainHeader> createState() => _MainHeaderState();
}

class _MainHeaderState extends ConsumerState<MainHeader> {
  bool _isOpeningRoulette = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        await ref.read(mainNotificationProvider.notifier).loadAll();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;
    final notifications = ref.watch(mainNotificationProvider);
    final lastSeen = ref.watch(lastSeenNotificationProvider);
    final hasUnreadNotices = notifications.any(
      (notification) =>
          lastSeen == null || notification.createdAt.isAfter(lastSeen),
    );

    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 40,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              if (widget.leadingIcon)
                GestureDetector(
                  onTap: () {
                    context.pop();
                  },
                  child: Icon(
                    Symbols.close,
                    color: context.textColor,
                    size: 24,
                  ),
                ),
              Spacer(),
              GestureDetector(
                child: SvgPicture.asset(
                  themeColors.rouletteCheckSvg,
                  width: widget.width,
                  height: widget.height,
                ),
                onTap: () async {
                  if (_isOpeningRoulette) return;
                  _isOpeningRoulette = true;
                  try {
                    await ref
                        .read(rouletteTimerProvider.notifier)
                        .loadRouletteTimer();

                    final timer = ref.read(rouletteTimerProvider)!;

                    if (!context.mounted) return;

                    await showGeneralDialog(
                      context: context,
                      barrierColor: Colors.transparent,
                      pageBuilder: (_, __, ___) => timer.isActive
                          ? RouletteTimerView()
                          : const RouletteView(),
                    );
                  } finally {
                    _isOpeningRoulette = false;
                  }
                },
              ),
              const SizedBox(width: 10),
              GestureDetector(
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    SvgPicture.asset(
                      themeColors.noticeSvg,
                      width: widget.width,
                      height: widget.height,
                    ),
                    if (hasUnreadNotices)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: FalletterColor.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                onTap: () {
                  if (GoRouterState.of(context).uri.toString() !=
                      '/notification') {
                    context.push('/notification');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
