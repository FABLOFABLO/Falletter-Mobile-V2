import 'package:falletter_mobile_v2/core/components/button/content_card_button.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:falletter_mobile_v2/features/announcement/presentation/provider/announcement_provider.dart';
import 'package:falletter_mobile_v2/core/utils/time_utils.dart';
import 'package:falletter_mobile_v2/core/utils/text_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AnnouncementView extends ConsumerStatefulWidget {
  const AnnouncementView({super.key});

  @override
  ConsumerState<AnnouncementView> createState() => _AnnouncementViewState();
}

class _AnnouncementViewState extends ConsumerState<AnnouncementView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(announcementProvider.notifier).loadAnnouncementList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final metaTextStyle = FalletterTextStyle.body4;
    final notices = ref.watch(announcementProvider);
    final themeColors = appThemeColors[ref.watch(themeProvider)]!;
    return Scaffold(
      body: RefreshIndicator(
        backgroundColor: context.cardBg,
        color: themeColors.primaryColor,
        onRefresh: () async {
          await ref.read(announcementProvider.notifier).loadAnnouncementList();
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: notices.length,
          itemBuilder: (BuildContext context, int index) {
          final notice = notices[index];
          return ContentCardButton(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    toSingleLine(notice.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FalletterTextStyle.subTitle2,
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Text(notice.authorName, style: metaTextStyle),
                      SizedBox(width: 8),
                      Text(timeCheck(notice.createdAt), style: metaTextStyle),
                    ],
                  ),
                ],
              ),
            ),
            onTap: () {
              context.push('/notification/detail', extra: notice.id);
            },
          );
          },
        ),
      ),
    );
  }
}
