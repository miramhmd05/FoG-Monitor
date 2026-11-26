import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../theme/app_colors.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends State<EditProfileScreen> {
  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  File? localProfileImage;

  bool isLoading = false;
  bool isPickingImage = false;

  User? get user => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();

    nameController.text =
        user?.displayName ?? '';

    emailController.text =
        user?.email ?? '';

    loadProfileImage();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Future<File> getProfileImageFile() async {
    final Directory directory =
        await getApplicationDocumentsDirectory();

    final String uid =
        user?.uid ?? 'user';

    return File(
      '${directory.path}/profile_picture_$uid',
    );
  }

  Future<void> loadProfileImage() async {
    final File file =
        await getProfileImageFile();

    final bool exists =
        await file.exists();

    if (!mounted) return;

    setState(() {
      localProfileImage =
          exists ? file : null;
    });
  }

  Future<void> chooseProfilePicture() async {
    try {
      setState(() {
        isPickingImage = true;
      });

      final XFile? pickedImage =
          await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (pickedImage == null) {
        return;
      }

      final File destination =
          await getProfileImageFile();

      if (await destination.exists()) {
        await destination.delete();
      }

      await File(pickedImage.path).copy(
        destination.path,
      );

      if (!mounted) return;

      setState(() {
        localProfileImage =
            destination;
      });

      showMessage(
        'Profile picture updated.',
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to select the image. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isPickingImage = false;
        });
      }
    }
  }

  Future<void> removeProfilePicture() async {
    final File file =
        await getProfileImageFile();

    if (await file.exists()) {
      await file.delete();
    }

    if (!mounted) return;

    setState(() {
      localProfileImage = null;
    });

    Navigator.pop(context);

    showMessage(
      'Custom profile picture removed.',
    );
  }

  void showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.navy,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 10,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  margin:
                      const EdgeInsets.only(
                    bottom: 10,
                  ),
                  decoration: BoxDecoration(
                    color:
                        AppColors.secondaryText,
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Profile Picture',
                    style: TextStyle(
                      color:
                          AppColors.primaryText,
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),

                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.cyan,
                  ),
                  title: const Text(
                    'Choose from Gallery',
                    style: TextStyle(
                      color:
                          AppColors.primaryText,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    chooseProfilePicture();
                  },
                ),

                if (localProfileImage != null)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: AppColors.danger,
                    ),
                    title: const Text(
                      'Remove Custom Photo',
                      style: TextStyle(
                        color:
                            AppColors.danger,
                      ),
                    ),
                    onTap:
                        removeProfilePicture,
                  ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> saveProfile() async {
    final String name =
        nameController.text.trim();

    if (name.isEmpty) {
      showMessage(
        'Please enter your full name.',
      );
      return;
    }

    if (name.length < 2) {
      showMessage(
        'Please enter a valid name.',
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      final User? currentUser =
          FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        showMessage(
          'No signed-in user was found.',
        );
        return;
      }

      await currentUser.updateDisplayName(
        name,
      );

      await currentUser.reload();

      if (!mounted) return;

      showMessage(
        'Profile updated successfully.',
      );

      await Future.delayed(
        const Duration(
          milliseconds: 400,
        ),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on FirebaseAuthException catch (e) {
      String message =
          'Unable to update your profile.';

      if (e.code ==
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

  String getInitials() {
    final String name =
        nameController.text.trim();

    if (name.isEmpty) {
      return 'U';
    }

    final List<String> parts =
        name.split(
      RegExp(r'\s+'),
    );

    if (parts.length == 1) {
      return parts.first[0]
          .toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'
        .toUpperCase();
  }

  Widget buildProfilePicture() {
    if (localProfileImage != null) {
      return CircleAvatar(
        radius: 52,
        backgroundColor:
            AppColors.cyan,
        backgroundImage:
            FileImage(
          localProfileImage!,
        ),
      );
    }

    final String? googlePhoto =
        user?.photoURL;

    if (googlePhoto != null &&
        googlePhoto.isNotEmpty) {
      return CircleAvatar(
        radius: 52,
        backgroundColor:
            AppColors.navy,
        backgroundImage:
            NetworkImage(
          googlePhoto,
        ),
      );
    }

    return CircleAvatar(
      radius: 52,
      backgroundColor:
          AppColors.cyan,
      child: Text(
        getInitials(),
        style: const TextStyle(
          color:
              AppColors.primaryDark,
          fontSize: 28,
          fontWeight:
              FontWeight.bold,
        ),
      ),
    );
  }

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
    bool readOnly = false,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color:
            AppColors.secondaryText,
      ),
      prefixIcon: Icon(
        icon,
        color: readOnly
            ? AppColors.secondaryText
            : AppColors.cyan,
      ),
      filled: true,
      fillColor: readOnly
          ? AppColors.card
          : AppColors.navy,
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide:
            const BorderSide(
          color: AppColors.card,
        ),
      ),
      focusedBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide:
            const BorderSide(
          color: AppColors.cyan,
          width: 1.5,
        ),
      ),
    );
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
        title: const Text(
          'Personal Information',
          style: TextStyle(
            color:
                AppColors.primaryText,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child:
            SingleChildScrollView(
          padding:
              const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .stretch,
            children: [
              const SizedBox(height: 10),

              // PROFILE PICTURE
              Center(
                child: GestureDetector(
                  onTap: isPickingImage
                      ? null
                      : showPhotoOptions,
                  child: Stack(
                    clipBehavior:
                        Clip.none,
                    children: [
                      buildProfilePicture(),

                      Positioned(
                        right: -2,
                        bottom: 0,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration:
                              BoxDecoration(
                            color:
                                AppColors.cyan,
                            shape:
                                BoxShape.circle,
                            border:
                                Border.all(
                              color: AppColors
                                  .primaryDark,
                              width: 3,
                            ),
                          ),
                          child: isPickingImage
                              ? const Padding(
                                  padding:
                                      EdgeInsets.all(
                                          9),
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth:
                                        2,
                                    color: AppColors
                                        .primaryDark,
                                  ),
                                )
                              : const Icon(
                                  Icons
                                      .camera_alt_outlined,
                                  size: 19,
                                  color: AppColors
                                      .primaryDark,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Center(
                child: TextButton.icon(
                  onPressed:
                      isPickingImage
                          ? null
                          : showPhotoOptions,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 17,
                  ),
                  label: const Text(
                    'Change Profile Picture',
                  ),
                  style:
                      TextButton.styleFrom(
                    foregroundColor:
                        AppColors.cyan,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // FULL NAME
              TextField(
                controller:
                    nameController,
                textCapitalization:
                    TextCapitalization
                        .words,
                onChanged: (_) {
                  setState(() {});
                },
                style:
                    const TextStyle(
                  color: AppColors
                      .primaryText,
                ),
                decoration:
                    inputDecoration(
                  label: 'Full Name',
                  icon:
                      Icons.person_outline,
                ),
              ),

              const SizedBox(height: 18),

              // EMAIL
              TextField(
                controller:
                    emailController,
                readOnly: true,
                style:
                    const TextStyle(
                  color: AppColors
                      .secondaryText,
                ),
                decoration:
                    inputDecoration(
                  label: 'Email',
                  icon:
                      Icons.email_outlined,
                  readOnly: true,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Your email address cannot be changed from this page.',
                style: TextStyle(
                  color: AppColors
                      .secondaryText,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 35),

              // SAVE
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : saveProfile,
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
                            color: AppColors
                                .primaryDark,
                          ),
                        )
                      : const Text(
                          'Save Changes',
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
            ],
          ),
        ),
      ),
    );
  }
}