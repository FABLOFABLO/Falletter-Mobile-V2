import 'package:falletter_mobile_v2/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_v2/core/components/button/content_card_button.dart';
import 'package:falletter_mobile_v2/core/components/modal/letter_modal.dart';
import 'package:falletter_mobile_v2/core/components/progress/loading_circular_indicator.dart';
import 'package:falletter_mobile_v2/core/components/state/state_message.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/core/utils/date_time.dart';
import 'package:falletter_mobile_v2/features/letter/presentation/provider/get_letter_provider.dart';
import 'package:falletter_mobile_v2/core/utils/text_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetLetterView extends ConsumerStatefulWidget {
  const GetLetterView({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _GetLetterViewState();
}

class _GetLetterViewState extends ConsumerState<GetLetterView> {
  static final double spacing = 20;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    try {
      await ref.read(getLetterProvider.notifier).getLetterList();
      if (mounted) {
        setState(() {
          _loading = false;
          _error = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = true;
        });
      }
    }
  }

  Widget _refreshable(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [SizedBox(height: constraints.maxHeight, child: child)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final letters = ref.watch(getLetterProvider);
    final reversed = letters.reversed.where((l) => l.isDelivered).toList();
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;
    return Scaffold(
      appBar: CustomAppBar(icon: true),
      body: SafeArea(
        child: RefreshIndicator(
          backgroundColor: context.cardBg,
          color: themeColors.primaryColor,
          onRefresh: _load,
          child: _loading
              ? loadingCircularIndicator(ref)
              : _error
              ? _refreshable(stateMessage(StateMessages.loadFailed))
              : reversed.isEmpty
              ? _refreshable(stateMessage('받은 레터가 없어요.'))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: spacing),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: spacing),
                      child: Text('내가 받은 레터', style: FalletterTextStyle.title2),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: reversed.length,
                        itemBuilder: (BuildContext context, int idx) {
                          final letter = reversed[idx];
                          return ContentCardButton(
                            width: double.infinity,
                            height: null,
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) {
                                  return LetterModal(
                                    dear: 'dear',
                                    content: letter.content,
                                    bottom: '누군가 보냄',
                                    reportLetterId: letter.id,
                                    isCensored: letter.isCensored,
                                    censorHidesContent: true,
                                  );
                                },
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: spacing,
                                vertical: 16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        getLetterFormatDateTime(
                                          letter.createdAt,
                                        ),
                                        style: FalletterTextStyle.subTitle2,
                                      ),
                                    ],
                                  ),
                                  letter.isCensored
                                      ? Row(
                                          children: [
                                            Icon(
                                              Icons.visibility_off_outlined,
                                              size: 16,
                                              color: FalletterColor.error,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '검열된 레터',
                                              style: FalletterTextStyle.body4
                                                  .copyWith(
                                                    color: FalletterColor.error,
                                                  ),
                                            ),
                                          ],
                                        )
                                      : Text(
                                          toSingleLine(letter.content),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: FalletterTextStyle.body4
                                              .copyWith(
                                                color: FalletterColor.gray500,
                                              ),
                                        ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
