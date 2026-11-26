import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() =>
      _SupportChatScreenState();
}

class _SupportChatScreenState
    extends State<SupportChatScreen> {
  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  final List<ChatMessage> messages = [];

  bool isTyping = false;

  final List<String> quickReplies = [
    'Login problem',
    'Forgot password',
    'Google Sign-In',
    'Edit profile',
    'Wearable device',
  ];

  @override
  void initState() {
    super.initState();

    messages.add(
      ChatMessage(
        text:
            'Hi! 👋 I\'m the FoG Monitor Support Assistant.\n\nHow can I help you today?',
        isUser: false,
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void scrollToBottom() {
    Future.delayed(
      const Duration(milliseconds: 100),
      () {
        if (!scrollController.hasClients) return;

        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      },
    );
  }

  Future<void> sendMessage({
    String? quickMessage,
  }) async {
    final String text =
        quickMessage ??
        messageController.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add(
        ChatMessage(
          text: text,
          isUser: true,
        ),
      );

      messageController.clear();
      isTyping = true;
    });

    scrollToBottom();

    await Future.delayed(
      const Duration(milliseconds: 700),
    );

    final String response =
        generateResponse(text);

    if (!mounted) return;

    setState(() {
      isTyping = false;

      messages.add(
        ChatMessage(
          text: response,
          isUser: false,
        ),
      );
    });

    scrollToBottom();
  }

  String generateResponse(String message) {
    final String text =
        message.toLowerCase();

    if (text.contains('forgot') ||
        text.contains('reset') ||
        text.contains('password')) {
      return 'If you forgot your password, enter your email on the Login screen and tap "Forgot password?". FoG Monitor will send a password reset link to your registered email address.';
    }

    if (text.contains('login') ||
        text.contains('sign in') ||
        text.contains('can\'t enter') ||
        text.contains('cannot enter')) {
      return 'If you are having trouble logging in, check that your email and password are correct. You can also reset your password using "Forgot password?" or use Google Sign-In if your account is connected to Google.';
    }

    if (text.contains('google')) {
      return 'To sign in with Google, tap "Continue with Google" on the Login screen and choose your Google account. If you already used Google to create your account, continue using the same Google account.';
    }

    if (text.contains('profile') ||
        text.contains('name') ||
        text.contains('personal information') ||
        text.contains('edit')) {
      return 'You can update your name by opening Profile → Personal Information → Edit your information → Save Changes.';
    }

    if (text.contains('wearable') ||
        text.contains('device') ||
        text.contains('bluetooth') ||
        text.contains('band') ||
        text.contains('connect')) {
      return 'Wearable-device support is being developed for FoG Monitor. In the final system, the wearable will connect to the app and provide accelerometer and gyroscope data for movement monitoring.';
    }

    if (text.contains('fog') ||
        text.contains('freezing') ||
        text.contains('parkinson')) {
      return 'FoG Monitor is designed to support monitoring of movement patterns related to Freezing of Gait. This support assistant only provides help with using the application and does not provide medical advice.';
    }

    if (text.contains('privacy') ||
        text.contains('security')) {
      return 'You can review your account information and password options from Profile → Privacy & Security.';
    }

    if (text.contains('email')) {
      return 'Your registered email is shown in your Profile and Privacy & Security pages. Password-reset emails are also sent to that address.';
    }

    if (text.contains('sign out') ||
        text.contains('logout') ||
        text.contains('log out')) {
      return 'To sign out, open your Profile and tap the red "Sign Out" button at the bottom of the screen.';
    }

    if (text.contains('hello') ||
        text.contains('hi') ||
        text.contains('hey')) {
      return 'Hi! 👋 How can I help you with FoG Monitor? You can ask me about login, password reset, Google Sign-In, your profile, or the wearable device.';
    }

    if (text.contains('thank')) {
      return 'You\'re welcome! 💙 If you need anything else, I\'m here to help.';
    }

    if (text.contains('contact') ||
        text.contains('human') ||
        text.contains('support')) {
      return 'For additional support, please contact the FoG Monitor project team. A full customer-support contact service can be added in a future version of the application.';
    }

    return 'I\'m not sure about that yet. I can currently help with login, password reset, Google Sign-In, profile settings, account security, and wearable-device support.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          AppColors.primaryDark,

      appBar: AppBar(
        backgroundColor:
            AppColors.primaryDark,

        elevation: 0,

        iconTheme:
            const IconThemeData(
          color: AppColors.primaryText,
        ),

        title: const Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor:
                  AppColors.cyan,
              child: Icon(
                Icons.support_agent,
                color:
                    AppColors.primaryDark,
                size: 21,
              ),
            ),

            SizedBox(width: 12),

            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'FoG Support',
                  style: TextStyle(
                    color:
                        AppColors.primaryText,
                    fontSize: 17,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                Text(
                  'Support Assistant',
                  style: TextStyle(
                    color:
                        AppColors.secondaryText,
                    fontSize: 11,
                    fontWeight:
                        FontWeight.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller:
                    scrollController,

                padding:
                    const EdgeInsets.all(18),

                itemCount:
                    messages.length +
                    (isTyping ? 1 : 0),

                itemBuilder:
                    (context, index) {
                  if (isTyping &&
                      index ==
                          messages.length) {
                    return typingBubble();
                  }

                  return messageBubble(
                    messages[index],
                  );
                },
              ),
            ),

            // Quick reply buttons
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.only(
                left: 14,
                right: 14,
                bottom: 8,
              ),

              child:
                  SingleChildScrollView(
                scrollDirection:
                    Axis.horizontal,

                child: Row(
                  children:
                      quickReplies.map(
                    (reply) {
                      return Padding(
                        padding:
                            const EdgeInsets
                                .only(
                          right: 8,
                        ),

                        child:
                            ActionChip(
                          label:
                              Text(reply),

                          backgroundColor:
                              AppColors.navy,

                          side:
                              const BorderSide(
                            color:
                                AppColors.card,
                          ),

                          labelStyle:
                              const TextStyle(
                            color: AppColors
                                .primaryText,
                            fontSize: 13,
                          ),

                          onPressed: () {
                            sendMessage(
                              quickMessage:
                                  reply,
                            );
                          },
                        ),
                      );
                    },
                  ).toList(),
                ),
              ),
            ),

            // Message input
            Container(
              padding:
                  const EdgeInsets.fromLTRB(
                14,
                8,
                14,
                14,
              ),

              decoration:
                  const BoxDecoration(
                color:
                    AppColors.primaryDark,

                border: Border(
                  top: BorderSide(
                    color:
                        AppColors.card,
                  ),
                ),
              ),

              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller:
                          messageController,

                      style:
                          const TextStyle(
                        color: AppColors
                            .primaryText,
                      ),

                      textInputAction:
                          TextInputAction
                              .send,

                      onSubmitted: (_) {
                        sendMessage();
                      },

                      decoration:
                          InputDecoration(
                        hintText:
                            'Type a message...',

                        hintStyle:
                            const TextStyle(
                          color: AppColors
                              .secondaryText,
                        ),

                        filled: true,

                        fillColor:
                            AppColors.navy,

                        contentPadding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),

                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            25,
                          ),

                          borderSide:
                              BorderSide
                                  .none,
                        ),

                        enabledBorder:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            25,
                          ),

                          borderSide:
                              const BorderSide(
                            color:
                                AppColors.card,
                          ),
                        ),

                        focusedBorder:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            25,
                          ),

                          borderSide:
                              const BorderSide(
                            color:
                                AppColors.cyan,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                      width: 10),

                  Container(
                    decoration:
                        const BoxDecoration(
                      shape:
                          BoxShape.circle,

                      color:
                          AppColors.cyan,
                    ),

                    child: IconButton(
                      onPressed: () {
                        sendMessage();
                      },

                      icon:
                          const Icon(
                        Icons.send_rounded,

                        color:
                            AppColors
                                .primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget messageBubble(
      ChatMessage message) {
    return Align(
      alignment:
          message.isUser
              ? Alignment.centerRight
              : Alignment.centerLeft,

      child: Container(
        constraints:
            BoxConstraints(
          maxWidth:
              MediaQuery.of(context)
                      .size
                      .width *
                  0.78,
        ),

        margin:
            const EdgeInsets.only(
          bottom: 14,
        ),

        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),

        decoration:
            BoxDecoration(
          color:
              message.isUser
                  ? AppColors.cyan
                  : AppColors.navy,

          borderRadius:
              BorderRadius.only(
            topLeft:
                const Radius.circular(
                    18),

            topRight:
                const Radius.circular(
                    18),

            bottomLeft:
                Radius.circular(
              message.isUser
                  ? 18
                  : 4,
            ),

            bottomRight:
                Radius.circular(
              message.isUser
                  ? 4
                  : 18,
            ),
          ),

          border:
              message.isUser
                  ? null
                  : Border.all(
                      color:
                          AppColors.card,
                    ),
        ),

        child: Text(
          message.text,

          style: TextStyle(
            color:
                message.isUser
                    ? AppColors
                        .primaryDark
                    : AppColors
                        .primaryText,

            fontSize: 14,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  Widget typingBubble() {
    return Align(
      alignment:
          Alignment.centerLeft,

      child: Container(
        margin:
            const EdgeInsets.only(
          bottom: 14,
        ),

        padding:
            const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 14,
        ),

        decoration:
            BoxDecoration(
          color: AppColors.navy,

          borderRadius:
              BorderRadius.circular(
            18,
          ),

          border: Border.all(
            color:
                AppColors.card,
          ),
        ),

        child: const Row(
          mainAxisSize:
              MainAxisSize.min,

          children: [
            SizedBox(
              width: 16,
              height: 16,

              child:
                  CircularProgressIndicator(
                strokeWidth: 2,

                color:
                    AppColors.cyan,
              ),
            ),

            SizedBox(width: 10),

            Text(
              'Typing...',

              style: TextStyle(
                color: AppColors
                    .secondaryText,

                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({
    required this.text,
    required this.isUser,
  });
}