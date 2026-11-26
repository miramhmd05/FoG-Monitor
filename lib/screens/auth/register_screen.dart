import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/app_colors.dart';
import '../profile/terms_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool agreeToTerms = false;
  bool isLoading = false;

  final TextEditingController fullNameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Future<void> createAccount() async {
    final String fullName =
        fullNameController.text.trim();

    final String email =
        emailController.text.trim();

    final String password =
        passwordController.text;

    final String confirmPassword =
        confirmPasswordController.text;

    // Check empty fields
    if (fullName.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showMessage(
        'Please fill in all fields.',
      );
      return;
    }

    // Basic email check
    if (!email.contains('@') ||
        !email.contains('.')) {
      showMessage(
        'Please enter a valid email address.',
      );
      return;
    }

    // Check password length
    if (password.length < 6) {
      showMessage(
        'Password must be at least 6 characters.',
      );
      return;
    }

    // Check passwords match
    if (password != confirmPassword) {
      showMessage(
        'Passwords do not match.',
      );
      return;
    }

    // Check Terms and Conditions
    if (!agreeToTerms) {
      showMessage(
        'Please agree to the Terms and Conditions.',
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      // Create user in Firebase
      final UserCredential userCredential =
          await FirebaseAuth.instance
              .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save the person's name
      await userCredential.user
          ?.updateDisplayName(fullName);

      // Reload so the updated name is available
      await userCredential.user?.reload();

      if (!mounted) return;
    } on FirebaseAuthException catch (e) {
      String message =
          'Registration failed. Please try again.';

      if (e.code ==
          'email-already-in-use') {
        message =
            'An account already exists with this email.';
      } else if (e.code ==
          'invalid-email') {
        message =
            'Please enter a valid email address.';
      } else if (e.code ==
          'weak-password') {
        message =
            'The password is too weak.';
      } else if (e.code ==
          'operation-not-allowed') {
        message =
            'Email and password registration is not enabled.';
      } else if (e.code ==
          'network-request-failed') {
        message =
            'Network error. Please check your internet connection.';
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
          isLoading = false;
        });
      }
    }
  }

  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: const TextStyle(
        color: AppColors.secondaryText,
      ),

      prefixIcon: Icon(
        icon,
        color: AppColors.secondaryText,
      ),

      suffixIcon: suffixIcon,

      filled: true,
      fillColor: AppColors.navy,

      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.card,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.cyan,
          width: 1.5,
        ),
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType =
        TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,

      style: const TextStyle(
        color: AppColors.primaryText,
      ),

      decoration: inputDecoration(
        hint: hint,
        icon: icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          AppColors.primaryDark,

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 28,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [
              // Back button
              Align(
                alignment:
                    Alignment.centerLeft,

                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color:
                        AppColors.primaryText,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Logo
              const Icon(
                Icons.monitor_heart_outlined,
                color: AppColors.cyan,
                size: 65,
              ),

              const SizedBox(height: 15),

              // App name
              Center(
                child: RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'FoG ',

                        style: TextStyle(
                          color: AppColors
                              .primaryText,
                          fontSize: 30,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      TextSpan(
                        text: 'Monitor',

                        style: TextStyle(
                          color:
                              AppColors.cyan,
                          fontSize: 30,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Title
              const Text(
                'Create Your Account',

                style: TextStyle(
                  color:
                      AppColors.primaryText,
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Join FoG Monitor to start tracking your movement.',

                style: TextStyle(
                  color:
                      AppColors.secondaryText,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 30),

              // Full Name
              buildTextField(
                controller:
                    fullNameController,
                hint: 'Full Name',
                icon:
                    Icons.person_outline,
              ),

              const SizedBox(height: 16),

              // Email
              buildTextField(
                controller:
                    emailController,
                hint: 'Email',
                icon:
                    Icons.email_outlined,
                keyboardType:
                    TextInputType
                        .emailAddress,
              ),

              const SizedBox(height: 16),

              // Password
              TextField(
                controller:
                    passwordController,

                obscureText:
                    hidePassword,

                style: const TextStyle(
                  color:
                      AppColors.primaryText,
                ),

                decoration:
                    inputDecoration(
                  hint: 'Password',
                  icon:
                      Icons.lock_outline,

                  suffixIcon:
                      IconButton(
                    onPressed: () {
                      setState(() {
                        hidePassword =
                            !hidePassword;
                      });
                    },

                    icon: Icon(
                      hidePassword
                          ? Icons
                              .visibility_off_outlined
                          : Icons
                              .visibility_outlined,

                      color: AppColors
                          .secondaryText,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Confirm Password
              TextField(
                controller:
                    confirmPasswordController,

                obscureText:
                    hideConfirmPassword,

                style: const TextStyle(
                  color:
                      AppColors.primaryText,
                ),

                decoration:
                    inputDecoration(
                  hint:
                      'Confirm Password',

                  icon:
                      Icons.lock_outline,

                  suffixIcon:
                      IconButton(
                    onPressed: () {
                      setState(() {
                        hideConfirmPassword =
                            !hideConfirmPassword;
                      });
                    },

                    icon: Icon(
                      hideConfirmPassword
                          ? Icons
                              .visibility_off_outlined
                          : Icons
                              .visibility_outlined,

                      color: AppColors
                          .secondaryText,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Terms
              Row(
  crossAxisAlignment:
      CrossAxisAlignment.center,
  children: [
    Checkbox(
      value: agreeToTerms,
      activeColor: AppColors.cyan,
      checkColor: AppColors.primaryDark,
      side: const BorderSide(
        color: AppColors.secondaryText,
      ),
      onChanged: (value) {
        setState(() {
          agreeToTerms = value ?? false;
        });
      },
    ),

    const Text(
      'I agree to the ',
      style: TextStyle(
        color: AppColors.secondaryText,
        fontSize: 14,
      ),
    ),

    Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const TermsScreen(),
            ),
          );
        },
        child: const Text(
          'Terms and Conditions',
          style: TextStyle(
            color: AppColors.cyan,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            decoration:
                TextDecoration.underline,
            decorationColor:
                AppColors.cyan,
          ),
        ),
      ),
    ),
  ],
),

              const SizedBox(height: 20),

              // Create Account button
              SizedBox(
                height: 56,

                child: ElevatedButton(
                  onPressed:
                      isLoading
                          ? null
                          : createAccount,

                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        AppColors.cyan,

                    foregroundColor:
                        AppColors
                            .primaryDark,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(14),
                    ),
                  ),

                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,

                          child:
                              CircularProgressIndicator(
                            strokeWidth:
                                2.5,

                            color:
                                AppColors
                                    .primaryDark,
                          ),
                        )
                      : const Text(
                          'Create Account',

                          style:
                              TextStyle(
                            fontSize: 17,

                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 30),

              // Login link
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [
                  const Text(
                    'Already have an account? ',

                    style: TextStyle(
                      color:
                          AppColors
                              .secondaryText,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.pop(
                          context);
                    },

                    child:
                        const Text(
                      'Login',

                      style: TextStyle(
                        color:
                            AppColors.cyan,

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}