import 'package:falletter_mobile_v2/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/components/button/selectable_button.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/user/presentation/provider/theme_change_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ThemeSelectView extends ConsumerStatefulWidget {
  const ThemeSelectView({super.key});

  @override
  ConsumerState<ThemeSelectView> createState() => _ThemeSelectViewState();
}

class _ThemeSelectViewState extends ConsumerState<ThemeSelectView> {
  static final double cardBetween = 24;
  late AppTheme _appTheme;

  @override
  void initState() {
    super.initState();
    _appTheme = ref.read(themeProvider);
  }

  void _selectTheme(AppTheme value) {
    setState(() {
      _appTheme = value;
    });
  }

  final List<AppTheme> appThemes = [
    AppTheme.blue,
    AppTheme.pink,
    AppTheme.purple,
  ];
  Map<AppTheme, Gradient> themeList = {
    AppTheme.blue: FalletterGradient.horizontal(FalletterColor.blueGradient),
    AppTheme.pink: FalletterGradient.horizontal(FalletterColor.pinkGradient),
    AppTheme.purple: FalletterGradient.horizontal(FalletterColor.purpleGradient,),
  };

  @override
  Widget build(BuildContext context) {
    final themeColor = ref.watch(themeProvider);
    final bool sameTheme = themeColor == _appTheme;
    final bool isApplying = ref.watch(themeChangeProvider).isLoading;
    return Scaffold(
      appBar: CustomAppBar(icon: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text('테마 설정', style: FalletterTextStyle.title2),
              SizedBox(height: cardBetween),
              Wrap(
                spacing: cardBetween,
                runSpacing: cardBetween,
                children: appThemes.map((theme) {
                  return themeButton(
                    theme.name.toUpperCase(),
                    _appTheme == theme,
                    () => _selectTheme(theme),
                    themeList[theme]!,
                  );
                }).toList(),
              ),
              const Spacer(),
              CustomElevatedButton(
                width: MediaQuery.of(context).size.width,
                isLoading: isApplying,
                onPressed: sameTheme
                    ? null
                    : () async {
                        await ref.read(themeChangeProvider.notifier).updateTheme(_appTheme);
                        if (!context.mounted) return;
                        context.pop();
                      },
                child: Text('적용하기', style: TextStyle(color: sameTheme ? FalletterColor.gray700: context.reverseTextColor)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget themeButton(
    final String label,
    bool isSelected,
    final void Function() onTap,
    final Gradient gradient,
  ) {
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - cardBetween - 40) / 2,
      child: SelectableButton(
        iconWidget: SizedBox(
          width: 100,
          height: 100,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
            ),
          ),
        ),
        iconGradient: gradient,
        label: label,
        isSelected: isSelected,
        onTap: onTap,
      ),
    );
  }
}
