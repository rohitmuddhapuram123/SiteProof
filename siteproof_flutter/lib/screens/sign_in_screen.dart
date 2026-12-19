// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F294A);
    const ink = Color(0xFF0B1C30);
    const muted = Color(0xFF44474D);
    const border = Color(0xFFC5C6CD);
    final theme = Theme.of(context);
    final texts = theme.textTheme;
    final formTheme = theme.copyWith(
      colorScheme: theme.colorScheme.copyWith(
        primary: navy,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerHighest: const Color(0xFFEBF1FA),
        outlineVariant: border,
      ),
      textTheme: texts.copyWith(
        headlineMedium: texts.titleLarge?.copyWith(
          color: ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFFF6F6F2),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: navy,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.verified_user_outlined,
                                    color: Color(0xFFF59E0B),
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'SiteProof',
                                        style: texts.titleLarge?.copyWith(
                                          color: ink,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'Field Evidence Verification',
                                        style: texts.bodySmall?.copyWith(
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Don't just report work. Prove it.",
                              style: texts.headlineSmall?.copyWith(
                                color: ink,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sign in with your email to manage contractor jobs '
                              'or verify work on site.',
                              style: texts.bodyMedium?.copyWith(color: muted),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Card(
                            margin: EdgeInsets.zero,
                            color: Colors.white,
                            surfaceTintColor: Colors.transparent,
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: border),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Theme(
                                data: formTheme,
                                child: SignInLocalizationProvider(
                                  email: context.emailSignInTexts.copyWith(
                                    emailLabel: 'Email address',
                                    backToSignIn: 'Change email',
                                  ),
                                  emailWithOtp: context.emailWithOtpSignInTexts
                                      .copyWith(
                                        startTitle: 'Sign in with email',
                                        sendCode: 'Send verification code',
                                        verifyTitle: 'Enter verification code',
                                        verificationMessage:
                                            'Enter the 6-digit code sent to your email.',
                                        verifyAction: 'Verify & continue',
                                      ),
                                  child: EmailOtpSignInWidget(client: client),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: border),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.lock_outline,
                              size: 18,
                              color: muted,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Passwordless sign-in. Choose your role after verification.',
                                style: texts.bodySmall?.copyWith(color: muted),
                              ),
                            ),
                          ],
                        ),
                      ],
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
}
