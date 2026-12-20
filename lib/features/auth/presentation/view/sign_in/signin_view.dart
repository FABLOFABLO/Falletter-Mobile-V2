import 'package:falletter_mobile_v2/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_v2/core/components/button/elevated_button.dart';
import 'package:falletter_mobile_v2/core/components/icon/field_icon.dart';
import 'package:falletter_mobile_v2/core/components/text_form_field/text_form_field.dart';
import 'package:falletter_mobile_v2/core/components/text_form_field/text_form_field_label.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/color_extension.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:falletter_mobile_v2/core/providers/account_scope.dart';
import 'package:falletter_mobile_v2/core/providers/auth_status_provider.dart';
import 'package:falletter_mobile_v2/core/providers/suspend_guard.dart';
import 'package:falletter_mobile_v2/core/providers/theme/theme_state.dart';
import 'package:falletter_mobile_v2/core/router/route_paths.dart';
import 'package:falletter_mobile_v2/features/letter/presentation/provider/get_letter_provider.dart';
import 'package:falletter_mobile_v2/features/letter/presentation/utils/letter_check_util.dart';
import 'package:falletter_mobile_v2/features/user/presentation/provider/student_provider.dart';
import 'package:falletter_mobile_v2/features/auth/presentation/provider/sign_in_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SigninView extends ConsumerStatefulWidget {
  const SigninView({super.key});

  @override
  ConsumerState<SigninView> createState() => _SigninViewState();
}

class _SigninViewState extends ConsumerState<SigninView> {
  final baseStyle = FalletterTextStyle.body3;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool pwObsText = true;
  String errorMessage = '';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(enabled);
    _passwordController.addListener(enabled);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  static const SizedBox spacing = SizedBox(height: 32);
  static const SizedBox smallSpacing = SizedBox(height: 8);

  void enabled() {
    ref
        .read(signInProvider.notifier)
        .enabledButton(_emailController.text.trim(), _passwordController.text);
  }

  Widget pwCheck() {
    return pwObsText
        ? FieldIcon.hidePwIcon(onPressed: toggle)
        : FieldIcon.showPwIcon(onPressed: toggle);
  }

  void toggle() {
    setState(() {
      pwObsText = !pwObsText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = ref.watch(
      signInProvider.select((enabled) => enabled.isValid),
    );
    final isLoading = ref.watch(signInProvider.select((s) => s.isLoading));
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: CustomAppBar(icon: true),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          spacing,
                          Text(
                            '로그인하고\n팔레터 사용하기',
                            style: FalletterTextStyle.title2,
                          ),
                          const SizedBox(height: 40),
                          CustomTextFormFieldLabel(
                            labelText: '이메일',
                            labelStyle: TextStyle(color: context.textColor),
                          ),
                          smallSpacing,
                          CustomTextFormField(
                            controller: _emailController,
                            maxLines: 1,
                            decoration: InputDecoration(
                              hintText: '이메일을 입력해주세요.',
                              suffixIconConstraints: const BoxConstraints(
                                minWidth: 60,
                              ),
                              suffixIcon: FieldIcon.emailText(),
                            ),
                          ),
                          spacing,
                          CustomTextFormFieldLabel(
                            labelText: '비밀번호',
                            labelStyle: TextStyle(color: context.textColor),
                          ),
                          smallSpacing,
                          CustomTextFormField(
                            maxLines: 1,
                            obscureText: pwObsText,
                            controller: _passwordController,
                            decoration: InputDecoration(
                              hintText: '비밀번호를 입력해주세요.',
                              suffixIcon: pwCheck(),
                            ),
                          ),
                          smallSpacing,
                          Text(
                            errorMessage,
                            style: FalletterTextStyle.body2.copyWith(
                              color: FalletterColor.error,
                            ),
                          ),
                          Expanded(child: SizedBox()),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '아직 계정이 없으신가요?  ',
                                style: baseStyle.copyWith(
                                  color: FalletterColor.gray700,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.push(RoutePaths.gender);
                                },
                                child: Text('회원가입', style: baseStyle),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: CustomElevatedButton(
                              isLoading: isLoading || _submitting,
                              onPressed: isEnabled && !_submitting
                                  ? () async {
                                      setState(() {
                                        errorMessage = '';
                                        _submitting = true;
                                      });
                                      try {
                                        final success = await ref
                                            .read(signInProvider.notifier)
                                            .signIn(
                                              email: _emailController.text
                                                  .trim(),
                                              password: _passwordController.text
                                                  .trim(),
                                            );
                                        if (success) {
                                          if (!context.mounted) return;
                                          final suspensionResult =
                                              await enforceSuspensionCheck(
                                                context,
                                                ref,
                                                blockOnFailure: true,
                                              );
                                          if (suspensionResult ==
                                              SuspensionCheckResult.suspended) {
                                            return;
                                          }
                                          if (suspensionResult ==
                                              SuspensionCheckResult
                                                  .checkFailed) {
                                            if (!context.mounted) return;
                                            setState(() {
                                              errorMessage =
                                                  '일시적인 오류로 로그인할 수 없어요.\n잠시 후 다시 시도해주세요.';
                                            });
                                            return;
                                          }
                                          invalidateAccountScope(ref);
                                          final user = await ref
                                              .read(userApiService)
                                              .getUserInfo();
                                          final theme =
                                              AppThemeParser.fromString(
                                                user.theme,
                                              );
                                          ref
                                              .read(themeProvider.notifier)
                                              .changeTheme(theme);
                                          try {
                                            await ref
                                                .read(
                                                  getLetterProvider.notifier,
                                                )
                                                .getLetterList()
                                                .timeout(
                                                  const Duration(seconds: 5),
                                                );
                                            await markAllAsSeen(
                                              ref.read(getLetterProvider),
                                            );
                                          } catch (_) {}
                                          if (!context.mounted) return;
                                          context.go(RoutePaths.main);
                                        } else {
                                          setState(() {
                                            errorMessage =
                                                '이메일 또는 비밀번호가 일치하지 않습니다.';
                                          });
                                        }
                                      } finally {
                                        if (mounted) {
                                          setState(() {
                                            _submitting = false;
                                          });
                                        }
                                      }
                                    }
                                  : null,
                              child: Text(
                                '로그인하기',
                                style: TextStyle(
                                  color: context.reverseTextColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
