import 'package:dio/dio.dart';
import 'package:falletter_mobile_v2/core/network/dio.dart';
import 'package:falletter_mobile_v2/features/announcement/presentation/provider/announcement_provider.dart';
import 'package:falletter_mobile_v2/features/announcement/data/service/announcement_api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:falletter_mobile_v2/features/announcement/data/model/announcement_detail_model.dart';

final announcementApiService = Provider<AnnouncementApiService>((ref) {
  final dio = ref.read(dioClientProvider).dio;
  return AnnouncementApiService(dio);
});

class AnnouncementDetailState {
  final AnnouncementDetailModel? detail;
  final bool isLoading;
  final bool notFound;

  const AnnouncementDetailState({
    this.detail,
    this.isLoading = false,
    this.notFound = false,
  });
}

final announcementDetailProvider =
    StateNotifierProvider<AnnouncementDetailNotifier, AnnouncementDetailState>(
      (ref) {
        final apiService = ref.read(announcementApiServiceProvider);
        return AnnouncementDetailNotifier(apiService);
      },
    );

class AnnouncementDetailNotifier
    extends StateNotifier<AnnouncementDetailState> {
  final AnnouncementApiService apiService;

  AnnouncementDetailNotifier(this.apiService)
    : super(const AnnouncementDetailState(isLoading: true));

  Future<void> loadDetailAnnouncement(int announcementId) async {
    state = const AnnouncementDetailState(isLoading: true);
    try {
      final announcement = await apiService.getNotice(announcementId);
      state = AnnouncementDetailState(detail: announcement);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        state = const AnnouncementDetailState(notFound: true);
        return;
      }
      state = const AnnouncementDetailState();
      throw Exception('공지사항 조회에 실패했습니다.');
    }
  }
}
