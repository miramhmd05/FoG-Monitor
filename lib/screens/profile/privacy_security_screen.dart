import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../theme/app_colors.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() =>
      _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState
    extends State<PrivacySecurityScreen> {
  bool isSendingReset = false;

  User? get user => FirebaseAuth.instance.currentUser;

  bool get usesPassword {
    return user?.providerData.any(
          (provider) => provider.providerId == 'password',
        ) ??
        false;
  }

  bool get usesGoogle {
    return user?.providerData.any(
          (provider) => provider.providerId == 'google.com',
        ) ??
        false;
  }

  String get signInMethod {
    if (usesGoogle && usesPassword) {
      return 'Email/Password + Google';
    }

    if (usesGoogle) {
      return 'Google';
    }

    if (usesPassword) {
      return 'Email & Password';
    }

    return 'Unknown';
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Future<void> sendPasswordReset() async {
    final String? email = user?.email;

    if (email == null || email.isEmpty) {
      showMessage(
        'No email address was found for this account.',
      );
      return;
    }

    if (!usesPassword) {
      showMessage(
        'This account uses Google Sign-In. Password management is handled through Google.',
      );
      return;
    }

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.navy,
          title: const Text(
            'Reset Password',
            style: TextStyle(
              color: AppColors.primaryText,
            ),
          ),
          content: Text(
            'Send a password reset link to:\n\n$email',
            style: const TextStyle(
              color: AppColors.secondaryText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.secondaryText,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Send',
                style: TextStyle(
                  color: AppColors.cyan,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      setState(() {
        isSendingReset = true;
      });

      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      showMessage(
        'Password reset email sent successfully.',
      );
    } on FirebaseAuthException catch (e) {
      String message =
          'Unable to send the password reset email.';

      if (e.code == 'network-request-failed') {
        message =
            'Network error. Please check your internet connection.';
      } else if (e.code == 'too-many-requests') {
        message =
            'Too many requests. Please try again later.';
      }

      if (!mounted) return;

      showMessage(message);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Something went wrong. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSendingReset = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String email =
        user?.email ?? 'No email available';

    final bool verified =
        user?.emailVerified ?? false;

    return Scaffold(
      backgroundColor: AppColors.primaryDark,

      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: AppColors.primaryText,
        ),
        title: const Text(
          'Privacy & Security',
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Account Security',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Review your account and authentication settings.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 25),

              infoCard(
                icon: Icons.email_outlined,
                title: 'Email Address',
                value: email,
              ),

              const SizedBox(height: 12),

              infoCard(
                icon: Icons.login_outlined,
                title: 'Sign-In Method',
                value: signInMethod,
              ),

              const SizedBox(height: 12),

              infoCard(
                icon: verified
                    ? Icons.verified_outlined
                    : Icons.info_outline,
                title: 'Email Status',
                value: verified
                    ? 'Verified'
                    : 'Not verified',
                valueColor: verified
                    ? AppColors.success
                    : AppColors.warning,
              ),

              const SizedBox(height: 30),

              const Text(
                'Password',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (usesPassword)
                securityButton(
                  icon: Icons.lock_reset_outlined,
                  title: 'Reset Password',
                  subtitle:
                      'Receive a secure reset link by email',
                  onTap: isSendingReset
                      ? null
                      : sendPasswordReset,
                  loading: isSendingReset,
                )
              else
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius:
                        BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.card,
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.g_mobiledata,
                        color: AppColors.cyan,
                        size: 30,
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'This account uses Google Sign-In. Password management is handled through your Google account.',
                          style: TextStyle(
                            color:
                                AppColors.secondaryText,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius:
                      BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.card,
                  ),
                ),
                child: const Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: AppColors.cyan,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'FoG Monitor uses Firebase Authentication to manage account sign-in securely. Never share your password or verification links with anyone.',
                        style: TextStyle(
                          color:
                              AppColors.secondaryText,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget infoCard({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.card,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.cyan,
            size: 25,
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color:
                        AppColors.secondaryText,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value,
                  style: TextStyle(
                    color: valueColor ??
                        AppColors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget securityButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    bool loading = false,
  }) {
    return Material(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.card,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: AppColors.cyan,
                size: 25,
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color:
                            AppColors.primaryText,
                        fontSize: 16,
                        fontWeight:
                            FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors
                            .secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              if (loading)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.cyan,
                  ),
                )
              else
                const Icon(
                  Icons.arrow_forward_ios,
                  color:
                      AppColors.secondaryText,
                  size: 17,
                ),
            ],
          ),
        ),
      ),
    );
  }
}