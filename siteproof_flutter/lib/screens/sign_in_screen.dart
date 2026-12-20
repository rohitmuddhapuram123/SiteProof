// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
// Reuse the SDK's resend countdown while replacing its restricted PIN input.
// ignore: implementation_imports
import 'package:serverpod_auth_idp_flutter/src/common/widgets/buttons/resend_code_button.dart';

import '../client.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late final _controller = EmailOtpAuthController(client: client);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SignInLocalizationProvider(
                  email: context.emailSignInTexts.copyWith(
                    emailLabel: 'Email address',
                    backToSignIn: 'Change email',
                  ),
                  emailWithOtp: context.emailWithOtpSignInTexts.copyWith(
                    startTitle: 'Sign in with email',
                    sendCode: 'Send verification code',
                    verifyTitle: 'Enter verification code',
                    verificationMessage:
                        'Enter the 6-digit code sent to your email.',
                    verifyAction: 'Verify & continue',
                  ),
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) =>
                        _controller.currentScreen == EmailOtpFlowScreen.verify
                        ? _VerificationForm(controller: _controller)
                        : EmailOtpSignInWidget(controller: _controller),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _VerificationForm extends StatelessWidget {
  const _VerificationForm({required this.controller});

  final EmailOtpAuthController controller;
  static const _codeLength = 6;

  void _verify() {
    if (!controller.isLoading &&
        controller.verificationCodeController.text.length == _codeLength) {
      controller.verifyOtpCode();
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.emailWithOtpSignInTexts;
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(texts.verifyTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(texts.verificationMessage),
        const SizedBox(height: 12),
        TextField(
          controller: controller.verificationCodeController,
          autofocus: true,
          readOnly: controller.isLoading,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.oneTimeCode],
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[1-9]')),
            LengthLimitingTextInputFormatter(_codeLength),
          ],
          decoration: InputDecoration(
            labelText: 'Verification code',
            errorText: controller.errorMessage,
            errorMaxLines: 3,
          ),
          onChanged: (_) => _verify(),
          onSubmitted: (_) => _verify(),
        ),
        ResendCodeButton(
          onResendPressed: controller.resendVerificationCode,
        ),
        FilledButton(
          onPressed: controller.isLoading ? null : _verify,
          child: Text(texts.verifyAction),
        ),
        TextButton(
          onPressed: controller.isLoading
              ? null
              : () => controller.navigateTo(EmailOtpFlowScreen.start),
          child: Text(context.emailSignInTexts.backToSignIn),
        ),
      ],
    );
  }
}
