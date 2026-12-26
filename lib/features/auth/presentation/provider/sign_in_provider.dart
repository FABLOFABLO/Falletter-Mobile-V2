import 'package:falletter_mobile_v2/core/network/dio.dart';
import 'package:falletter_mobile_v2/core/network/token_storage.dart';
import 'package:falletter_mobile_v2/core/fcm/fcm_device_provider.dart';
import 'package:falletter_mobile_v2/core/fcm/fcm_service.dart';
import 'package:falletter_mobile_v2/features/user/data/service/user_api_service.dart';
import 'package:falletter_mobile_v2/core/utils/validator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SignInState {
  final bool isValid;
  final bool isLoading;

  SignInState({this.isValid = false, this.isLoading = false});

  SignInState copyWith({bool? isValid, bool? isLoading}) {
    return SignInState(
      isValid: isValid ?? this.isValid,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final loginApiServiceProvider = Provider<UserApiService>((ref) {
  final dio = ref.read(dioClientProvider).dio;
  return UserApiService(dio);
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(FlutterSecureStorage());
});

class SignInNotifier extends Notifier<SignInState> {
  late final UserApiService apiService;
  late final TokenStorage tokenStorage;

  @override
  SignInState build() {
    apiService = ref.read(loginApiServiceProvider);
    tokenStorage = ref.read(tokenStorageProvider);
    return SignInState();
  }

  void enabledButton(String email, String password) {
    final bool emailWrite = emailValid(email);
    final bool passwordWrite = password.isNotEmpty;

    state = state.copyWith(isValid: emailWrite && passwordWrite);
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (state.isLoading) return false;
    state = state.copyWith(isLoading: true);
    try {
      final token = await apiService.signin(
          email: email,
          password: password
      );

      await tokenStorage.saveTokens(
          accessToken: token.accessToken,
          refreshToken: token.refreshToken
      );

      try {
        final fcmApi = ref.read(fcmDeviceApiServiceProvider);
        await FcmService.instance.registerToken(fcmApi);
      } catch (_) {}

      return true;
    } catch(e) {
      return false;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}

final signInProvider = NotifierProvider<SignInNotifier, SignInState>(
    () => SignInNotifier()
);