import 'package:falletter_mobile_v2/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_v2/core/components/button/content_card_button.dart';
import 'package:falletter_mobile_v2/core/components/progress/loading_circular_indicator.dart';
import 'package:falletter_mobile_v2/core/components/state/state_message.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/announcement/presentation/provider/announcement_detail_provider.dart';
import 'package:falletter_mobile_v2/core/utils/time_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnnouncementDetailView extends ConsumerStatefulWidget {
  final int id;

  const AnnouncementDetailView({super.key, required this.id});

  @override
  ConsumerState<AnnouncementDetailView> createState() =>
      _AnnouncementDetailViewState();
}

class _AnnouncementDetailViewState
    extends ConsumerState<AnnouncementDetailView> {
  @override
  void initState() {
    Future.microtask(() {
      ref
          .read(announcementDetailProvider.notifier)
          .loadDetailAnnouncement(widget.id);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final metaTextStyle = FalletterTextStyle.body3;
    final state = ref.watch(announcementDetailProvider);
    final themeColors = appThemeColors[ref.watch(themeProvider)]!;

    if (state.isLoading) {
      return Container(
        color: context.bgColor,
        child: loadingCircularIndicator(ref)
      );
    }

    if (state.notFound || state.detail == null) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: CustomAppBar(icon: true),
        body: stateMessage('볼 수 없는 공지사항이에요.'),
      );
    }

    final notice = state.detail!;

    return Scaffold(
      body: Column(
        children: [
          CustomAppBar(icon: true),
          Expanded(
            child: RefreshIndicator(
              backgroundColor: context.cardBg,
              color: themeColors.primaryColor,
              onRefresh: () async {
                await ref
                    .read(announcementDetailProvider.notifier)
                    .loadDetailAnnouncement(widget.id);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ContentCardButton(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(notice.authorName, style: metaTextStyle),
                        SizedBox(width: 8),
                        Text(timeCheck(notice.createdAt), style: metaTextStyle),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        notice.title,
                        style: FalletterTextStyle.subTitle2,
                      ),
                    ),
                    Text(
                      notice.content,
                      style: metaTextStyle,
                    ),
                  ],
                ),
              ),
              onTap: () {},
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
