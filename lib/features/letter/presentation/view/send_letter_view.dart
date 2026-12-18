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
import 'package:falletter_mobile_v2/features/user/presentation/provider/student_provider.dart';
import 'package:falletter_mobile_v2/features/letter/presentation/provider/send_letter_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:falletter_mobile_v2/core/utils/date_time.dart';

class SendLetterView extends ConsumerStatefulWidget {
  const SendLetterView({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SendLetterViewState();
}

class _SendLetterViewState extends ConsumerState<SendLetterView> {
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
      await ref.read(sendLetterProvider.notifier).getSendLetters();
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
    final students = ref.watch(studentProvider);
    final letters = ref.watch(sendLetterProvider);
    final reversedLetters = letters.reversed.toList();
    final selectedTheme = ref.watch(themeProvider);
    final themeColors = appThemeColors[selectedTheme]!;

    return Scaffold(
      appBar: CustomAppBar(icon: true),
      body: RefreshIndicator(
        backgroundColor: context.cardBg,
        color: themeColors.primaryColor,
        onRefresh: _load,
        child: _loading
            ? loadingCircularIndicator(ref)
            : _error
            ? _refreshable(stateMessage(StateMessages.loadFailed))
            : reversedLetters.isEmpty
            ? _refreshable(stateMessage('보낸 레터가 없어요.'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: spacing),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: spacing),
                    child: Text('내가 보낸 레터', style: FalletterTextStyle.title2),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: reversedLetters.length,
                      itemBuilder: (BuildContext context, int index) {
                        final letter = reversedLetters[index];
                        final student =
                            students
                                .where((s) => s.id == letter.receptionId)
                                .isEmpty
                            ? null
                            : students.firstWhere(
                                (s) => s.id == letter.receptionId,
                              );
                        return ContentCardButton(
                          width: double.infinity,
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return LetterModal(
                                  dear: 'dear',
                                  content: letter.content,
                                  bottom: sendLetterFormatDateTime(
                                    letter.createdAt,
                                  ),
                                  isCensored: letter.isCensored,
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
                                Text(
                                  sendLetterFormatDateTime(letter.createdAt),
                                  style: FalletterTextStyle.body3.copyWith(
                                    color: FalletterColor.gray400,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        student != null
                                            ? '${student.schoolNumber} ${student.name}에게'
                                            : '알 수 없는 사용자',
                                        style: FalletterTextStyle.subTitle2,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                if (letter.isCensored) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    '부적절한 표현을 사용하여 레터가 검열되었습니다.',
                                    style: FalletterTextStyle.body4.copyWith(
                                      color: FalletterColor.error,
                                    ),
                                  ),
                                ],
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
    );
  }
}
