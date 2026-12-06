import 'package:falletter_mobile_v2/core/components/header/main_header.dart';
import 'package:falletter_mobile_v2/features/announcement/presentation/view/announcement_view.dart';
import 'package:falletter_mobile_v2/features/notification/presentation/provider/notification_seen_provider.dart';
import 'package:falletter_mobile_v2/features/notification/presentation/view/notification_tab_view.dart';
import 'package:falletter_mobile_v2/features/notification/presentation/widget/custom_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationView extends ConsumerStatefulWidget {
  const NotificationView({super.key});

  @override
  ConsumerState<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends ConsumerState<NotificationView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      ref.read(lastSeenNotificationProvider.notifier).markAllSeen();
    });
  }

  @override
  void dispose() {
    super.dispose();
    _tabController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          MainHeader(leadingIcon: true),
          CustomTabBar(
            tabs: [
              Tab(text: '알림'),
              Tab(text: '안내'),
            ],
            controller: _tabController,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
                children: [
                  NotificationTabView(),
                  AnnouncementView()
                ]
            ),
          )
        ],
      ),
    );
  }
}
