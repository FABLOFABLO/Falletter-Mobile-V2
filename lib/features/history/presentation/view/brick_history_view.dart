import 'package:falletter_mobile_v2/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_v2/core/components/progress/loading_circular_indicator.dart';
import 'package:falletter_mobile_v2/core/components/snack_bar/snack_bar.dart';
import 'package:falletter_mobile_v2/core/components/state/state_message.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/history/data/model/brick_use_check_model.dart';
import 'package:falletter_mobile_v2/features/history/presentation/provider/brick_history_provider.dart';
import 'package:falletter_mobile_v2/features/history/presentation/widget/brick_history.dart';
import 'package:falletter_mobile_v2/features/notice/data/model/notice_models.dart';
import 'package:falletter_mobile_v2/features/notice/presentation/provider/notice_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class BrickHistoryView extends ConsumerStatefulWidget {
  const BrickHistoryView({super.key});

  @override
  ConsumerState<BrickHistoryView> createState() => _SelectState();
}

class _SelectState extends ConsumerState<BrickHistoryView> {
  static const double spacing = 20;
  bool _loading = true;
  bool _error = false;
  bool _opening = false;

  @override
  void initState() {
    Future.microtask(_load);
    super.initState();
  }

  Future<void> _load() async {
    try {
      await ref.read(brickHistoryProvider.notifier).loadBrickList();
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

  Future<void> _openQuestion(BrickUseCheckModel history) async {
    if (_opening) return;
    _opening = true;
    try {
      final NoticeItem? notice = await ref
          .read(noticeListProvider.notifier)
          .findHintedNotice(
            question: history.question,
            userIds: {history.targetUserId, history.writerUserId},
            usedAt: history.createdAt,
            hintAmount: history.amount,
          );
      if (!mounted) return;
      if (notice == null) {
        errorSnackBar(context, '해당 질문을 찾을 수 없어요');
        return;
      }
      await context.push('/notice/detail', extra: notice);
    } catch (_) {
      if (mounted) errorSnackBar(context, '질문을 불러오지 못했어요');
    } finally {
      _opening = false;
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
    final brickHistory = ref.watch(brickHistoryProvider);
    final reversedHistory = brickHistory.reversed.toList();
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
            : reversedHistory.isEmpty
            ? _refreshable(stateMessage('브릭 사용 내역이 없어요.'))
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: spacing),
                    Text('브릭 사용 내역', style: FalletterTextStyle.title2),
                    const SizedBox(height: 24),
                    Expanded(
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: reversedHistory.length,
                        itemBuilder: (BuildContext context, int index) {
                          final bricks = reversedHistory[index];
                          return BrickHistory(
                            title: bricks.description,
                            brick: bricks.amount,
                            question: bricks.question,
                            time: bricks.createdAt,
                            onTap: bricks.question.isEmpty
                                ? null
                                : () => _openQuestion(bricks),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return const SizedBox(height: 16);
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
