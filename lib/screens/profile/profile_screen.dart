
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../theme/app_colors.dart';
import 'edit_profile_screen.dart';
import 'emergency_contact_screen.dart';
import 'privacy_security_screen.dart';
import 'support_chat_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? user;
  File? localProfileImage;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<File?> findLocalProfileImage(User currentUser) async {
    final Directory directory =
        await getApplicationDocumentsDirectory();

    final File file = File(
      '${directory.path}/profile_picture_${currentUser.uid}',
    );

    if (await file.exists()) {
      return file;
    }

    return null;
  }

  Future<void> loadUser() async {
    await FirebaseAuth.instance.currentUser?.reload();

    final User? currentUser = FirebaseAuth.instance.currentUser;

    File? profileImage;

    if (currentUser != null) {
      profileImage = await findLocalProfileImage(currentUser);
    }

    if (!mounted) return;

    setState(() {
      user = currentUser;
      localProfileImage = profileImage;
    });
  }

  Future<void> openEditProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EditProfileScreen(),
      ),
    );

    await loadUser();
  }

  void showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available soon.'),
      ),
    );
  }

  Future<void> signOut() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.navy,
          title: const Text(
            'Sign Out',
            style: TextStyle(
              color: AppColors.primaryText,
            ),
          ),
          content: const Text(
            'Are you sure you want to sign out?',
            style: TextStyle(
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
                'Sign Out',
                style: TextStyle(
                  color: AppColors.danger,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await FirebaseAuth.instance.signOut();

    if (!mounted) return;
  }

  String getInitials() {
    final String name = user?.displayName?.trim() ?? '';

    if (name.isEmpty) {
      return 'U';
    }

    final List<String> parts = name.split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Widget buildProfileAvatar() {
    // 1. User's custom uploaded image
    if (localProfileImage != null) {
      return CircleAvatar(
        radius: 34,
        backgroundColor: AppColors.cyan,
        backgroundImage: FileImage(localProfileImage!),
      );
    }

    // 2. Google profile image
    final String? googlePhoto = user?.photoURL;

    if (googlePhoto != null && googlePhoto.isNotEmpty) {
      return CircleAvatar(
        radius: 34,
        backgroundColor: AppColors.navy,
        backgroundImage: NetworkImage(googlePhoto),
      );
    }

    // 3. Initials
    return CircleAvatar(
      radius: 34,
      backgroundColor: AppColors.cyan,
      child: Text(
        getInitials(),
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String displayName =
        user?.displayName?.isNotEmpty == true
            ? user!.displayName!
            : 'FoG Monitor User';

    final String email = user?.email ?? 'No email available';

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 20,
          ),
          child: Column(
            children: [
              // USER CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.card,
                  ),
                ),
                child: Row(
                  children: [
                    buildProfileAvatar(),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            email,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // PERSONAL INFORMATION
              profileTile(
                icon: Icons.person_outline,
                title: 'Personal Information',
                onTap: openEditProfile,
              ),

              const SizedBox(height: 12),

              // WEARABLE DEVICE
              profileTile(
                icon: Icons.watch_outlined,
                title: 'Wearable Device',
                subtitle: 'Connected',
                subtitleColor: AppColors.success,
                onTap: () {
                  showComingSoon('Wearable Device settings');
                },
              ),

              const SizedBox(height: 12),

              // NOTIFICATIONS
              profileTile(
                icon: Icons.notifications_none_outlined,
                title: 'Notifications',
                onTap: () {
                  showComingSoon('Notification settings');
                },
              ),

              const SizedBox(height: 12),

              // EMERGENCY CONTACT
              profileTile(
                icon: Icons.emergency_outlined,
                title: 'Emergency Contact',
                subtitle: 'Manage your emergency contact',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const EmergencyContactScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              // LANGUAGE
              profileTile(
                icon: Icons.language_outlined,
                title: 'Language',
                subtitle: 'English',
                onTap: () {
                  showComingSoon('Language settings');
                },
              ),

              const SizedBox(height: 12),

              // PRIVACY & SECURITY
              profileTile(
                icon: Icons.lock_outline,
                title: 'Privacy & Security',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const PrivacySecurityScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              // HELP & SUPPORT
              profileTile(
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const SupportChatScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // SIGN OUT
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: signOut,
                  icon: const Icon(
                    Icons.logout,
                    color: AppColors.danger,
                  ),
                  label: const Text(
                    'Sign Out',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: AppColors.danger,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget profileTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? subtitleColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 17,
          ),
          decoration: BoxDecoration(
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: subtitleColor ??
                              AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.secondaryText,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
