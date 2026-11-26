import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,

      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: AppColors.primaryText,
        ),
        title: const Text(
          'Terms & Conditions',
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            24,
            15,
            24,
            35,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.description_outlined,
                color: AppColors.cyan,
                size: 42,
              ),

              const SizedBox(height: 16),

              const Text(
                'FoG Monitor',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Terms and Conditions',
                style: TextStyle(
                  color: AppColors.cyan,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 25),

              _section(
                title: '1. About FoG Monitor',
                text:
                    'FoG Monitor is a student-developed application designed as part of a graduation project. The system is intended to support monitoring of movement patterns related to Freezing of Gait using wearable-sensor technology.',
              ),

              _section(
                title: '2. Account Registration',
                text:
                    'Users are responsible for providing accurate account information and keeping their login credentials secure. You should not share your password or authentication information with another person.',
              ),

              _section(
                title: '3. Google Sign-In',
                text:
                    'FoG Monitor may allow users to sign in using a Google account. When Google Sign-In is used, authentication is handled through Google and Firebase Authentication.',
              ),

              _section(
                title: '4. Wearable Device Data',
                text:
                    'The planned FoG Monitor system may receive accelerometer and gyroscope information from a connected wearable device to support movement monitoring and Freezing of Gait prediction.',
              ),

              _section(
                title: '5. Medical Disclaimer',
                text:
                    'FoG Monitor is a prototype educational and research system. It is not a medical device and is not intended to diagnose, treat, cure, or replace professional medical care. Users should seek advice from qualified healthcare professionals for medical concerns.',
              ),

              _section(
                title: '6. Application Availability',
                text:
                    'Because FoG Monitor is currently a prototype, some features may be incomplete, unavailable, or changed during development and testing.',
              ),

              _section(
                title: '7. Privacy and Account Data',
                text:
                    'FoG Monitor uses Firebase services for account authentication. Account information such as the user name, email address, and authentication method may be used to provide application account functionality.',
              ),

              _section(
                title: '8. Acceptable Use',
                text:
                    'Users should use FoG Monitor only for its intended educational and monitoring purposes and should not attempt to misuse, disrupt, or gain unauthorized access to the application or another user\'s account.',
              ),

              _section(
                title: '9. Changes to These Terms',
                text:
                    'These terms may be updated as the FoG Monitor prototype develops and new features are introduced.',
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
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
                      Icons.info_outline,
                      color: AppColors.cyan,
                    ),

                    SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'By creating an account and selecting the agreement checkbox, you acknowledge that you have read and accepted these Terms and Conditions.',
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

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        AppColors.cyan,
                    foregroundColor:
                        AppColors.primaryDark,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Back to Sign Up',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _section({
    required String title,
    required String text,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            text,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}