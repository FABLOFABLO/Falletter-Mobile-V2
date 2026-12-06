import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/brick_count_provider.dart';
import 'package:falletter_mobile_v2/features/roulette/presentation/provider/roulette_provider.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/item/presentation/provider/letter_count_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_custom_roulette/flutter_custom_roulette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class Reward {
  final RewardType type;
  final int amount;
  final int weight;

  const Reward(this.type, this.amount, this.weight);
}

class Roulette extends ConsumerStatefulWidget {
  const Roulette({super.key});

  @override
  ConsumerState<Roulette> createState() => _RouletteState();
}

class _RouletteState extends ConsumerState<Roulette> {
  final RouletteController _controller = RouletteController();
  int selectedIndex = 0;
  bool _applied = false;

  final rewards = const [
    Reward(RewardType.letter, 1, 18),
    Reward(RewardType.brick, 3, 15),
    Reward(RewardType.letter, 2, 10),
    Reward(RewardType.brick, 5, 5),
    Reward(RewardType.letter, 4, 3),
    Reward(RewardType.miss, 0, 26),
    Reward(RewardType.rewardSet, 2, 2),
    Reward(RewardType.brick, 1, 21),
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onSpinComplete);
  }

  @override
  void dispose() {
    _controller.removeListener(_onSpinComplete);
    _controller.dispose();
    super.dispose();
  }

  void _onSpinComplete() {
    final result = _controller.result;
    if (result == null) return;
    if (_applied) return;
    _applied = true;
    _finishSpin(result.index);
  }

  void spin(List<RouletteItem> items) {
    final manager = ref.read(rouletteManagerProvider.notifier);

    if (ref.read(rouletteManagerProvider).isSpinning) return;

    manager.startSpin();
    _applied = false;

    final prizeIndex = manager.getRandomIndex();
    _controller.spinToIndex(prizeIndex, items);
  }

  Future<void> _finishSpin(int prizeIndex) async {
    if (!mounted) return;

    setState(() {
      selectedIndex = prizeIndex;
    });

    await applyReward();

    if (!mounted) return;
    ref.read(rouletteManagerProvider.notifier).stopSpin();
  }

  Future<void> applyReward() async {
    final reward = rewards[selectedIndex];
    final letterNotifier = ref.read(letterProvider.notifier);
    final brickNotifier = ref.read(brickCountProvider.notifier);

    switch (reward.type) {
      case RewardType.brick:
        await brickNotifier.updateBrickCount(reward.amount);
        break;

      case RewardType.letter:
        await letterNotifier.updateLetterCount(reward.amount);
        break;

      case RewardType.rewardSet:
        await brickNotifier.updateBrickCount(reward.amount);
        await letterNotifier.updateLetterCount(reward.amount);
        break;

      case RewardType.miss:
        break;
    }

    context.push('/reward', extra: reward);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;
    final rouletteState = ref.watch(rouletteManagerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = _buildItems(themeColors, isDark);

    return RouletteWheel(
      items: items,
      controller: _controller,
      size: 300,
      itemRadius: 0.67,
      spinDuration: const Duration(milliseconds: 4000),
      spinCurve: Curves.easeOutCubic,
      borderWidth: 6,
      borderColor: isDark ? FalletterColor.gray200 : null,
      borderGradient: isDark ? null : themeColors.progressIndicator,
      alternatingColors: isDark
          ? const [FalletterColor.gray800, FalletterColor.gray900]
          : const [FalletterColor.gray100, FalletterColor.gray200],
      pointerOffset: 0,
      pointer: RoulettePointer(
        width: 30,
        height: 40,
        color: isDark ? FalletterColor.gray200 : null,
        gradient: isDark ? null : themeColors.primaryGradient,
      ),
      centerWidget: GestureDetector(
        onTap: rouletteState.isSpinning ? null : () => spin(items),
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: themeColors.button,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              'GO',
              style: FalletterTextStyle.title1.copyWith(
                color: context.bgColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<RouletteItem> _buildItems(ThemeColors themeColors, bool isDark) {
    return rewards.map((reward) {
      return RouletteItem(
        label: _labelFor(reward),
        weight: reward.weight,
        backgroundColor: Colors.transparent,
        rotateWithWheel: false,
        labelStyle: _labelStyleFor(reward),
        content: _contentFor(reward, themeColors),
        contentSize: _contentSizeFor(reward),
      );
    }).toList();
  }

  String _labelFor(Reward reward) {
    switch (reward.type) {
      case RewardType.brick:
      case RewardType.letter:
        return 'X${reward.amount}';
      case RewardType.rewardSet:
        return '선물세트';
      case RewardType.miss:
        return '';
    }
  }

  TextStyle _labelStyleFor(Reward reward) {
    if (reward.type == RewardType.rewardSet) {
      return FalletterTextStyle.body2.copyWith(
        fontWeight: FontWeight.bold,
        color: context.textColor,
      );
    }
    return FalletterTextStyle.subTitle2.copyWith(color: context.textColor);
  }

  double _contentSizeFor(Reward reward) {
    switch (reward.type) {
      case RewardType.brick:
        return 42;
      case RewardType.letter:
        return 32;
      case RewardType.miss:
        return 46;
      case RewardType.rewardSet:
        return 56;
    }
  }

  Widget _contentFor(Reward reward, ThemeColors themeColors) {
    switch (reward.type) {
      case RewardType.brick:
        return SvgPicture.asset(themeColors.brickSvg);
      case RewardType.letter:
        return SvgPicture.asset(themeColors.letterSvg);
      case RewardType.miss:
        return SvgPicture.asset(themeColors.missSvg);
      case RewardType.rewardSet:
        return SvgPicture.asset(themeColors.rewardSetSvg);
    }
  }
}
