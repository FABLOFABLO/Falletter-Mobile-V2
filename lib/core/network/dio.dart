import 'package:dio/dio.dart';
import 'package:falletter_mobile_v2/core/network/api_endpoints.dart';
import 'package:falletter_mobile_v2/core/network/auth_interceptor.dart';
import 'package:falletter_mobile_v2/core/network/token_refresher.dart';
import 'package:falletter_mobile_v2/core/network/token_storage.dart';
import 'package:falletter_mobile_v2/core/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DioClient {
  final Dio dio;

  DioClient({required Ref ref})
      : dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {Headers.acceptHeader: Headers.jsonContentType},
    ),
  ) {
    final tokenStorage = TokenStorage(FlutterSecureStorage());
    final router = ref.read(goRouterProvider);
    dio.interceptors.add(
      AuthInterceptor(
          dio: dio,
          tokenStorage: tokenStorage,
          tokenRefresher: TokenRefresher(tokenStorage),
          onAuthFailed: () {
            final location =
                router.routerDelegate.currentConfiguration.uri.path;
            if (location != '/splash') {
              router.go('/splash');
            }
          }
      )
    );
  }
}

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(ref: ref);
});
