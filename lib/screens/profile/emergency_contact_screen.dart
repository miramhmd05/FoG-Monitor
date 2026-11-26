
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class EmergencyContactScreen extends StatefulWidget {
  const EmergencyContactScreen({super.key});

  @override
  State<EmergencyContactScreen> createState() =>
      _EmergencyContactScreenState();
}

class _EmergencyContactScreenState
    extends State<EmergencyContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasConsent = false;

  @override
  void initState() {
    super.initState();
    _loadContact();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadContact() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('emergencyContacts')
          .doc(user.uid)
          .get();

      if (snapshot.exists) {
        final data = snapshot.data()!;

        _nameController.text = data['name'] as String? ?? '';
        _phoneController.text = data['phone'] as String? ?? '';
        _hasConsent = data['consent'] == true;
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Could not load the emergency contact.',
        );
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_hasConsent) {
      _showMessage(
        'Please confirm that the contact agreed to receive emergency calls and SMS.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showMessage('Please sign in again.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance
          .collection('emergencyContacts')
          .doc(user.uid)
          .set({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'consent': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        _showMessage(
          'Emergency contact saved successfully.',
        );
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Could not save the contact. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppColors.secondaryText,
      ),
      prefixIcon: Icon(
        icon,
        color: AppColors.cyan,
      ),
      filled: true,
      fillColor: AppColors.navy,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.card,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.card,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.cyan,
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primaryText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: const Text('Emergency Contact'),
        backgroundColor: AppColors.primaryDark,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.emergency_outlined,
                        color: AppColors.cyan,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Emergency Contact Details',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'This person may be contacted when a confirmed '
                        'Freezing of Gait episode is detected.',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // CONTACT NAME
                      _fieldLabel('Contact Name'),
                      TextFormField(
                        controller: _nameController,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                        ),
                        decoration: _inputDecoration(
                          'Enter contact name',
                          Icons.person_outline,
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Please enter the contact name.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 22),

                      // PHONE NUMBER
                      _fieldLabel('Phone Number'),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                        ),
                        decoration: _inputDecoration(
                          '+9627XXXXXXXX',
                          Icons.phone_outlined,
                        ),
                        validator: (value) {
                          final phone = value?.trim() ?? '';

                          if (!RegExp(r'^\+[1-9]\d{7,14}$')
                              .hasMatch(phone)) {
                            return 'Enter a valid international number, e.g. +9627XXXXXXXX.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 22),

                      // CONSENT
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.navy,
                          borderRadius:
                              BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.card,
                          ),
                        ),
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _hasConsent,
                          activeColor: AppColors.cyan,
                          checkColor: AppColors.primaryDark,
                          controlAffinity:
                              ListTileControlAffinity.leading,
                          title: const Text(
                            'I confirm this person has agreed to receive '
                            'emergency calls and SMS messages.',
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 13,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _hasConsent = value ?? false;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 30),

                      // SAVE BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed:
                              _isSaving ? null : _saveContact,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.cyan,
                            foregroundColor:
                                AppColors.primaryDark,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Save Emergency Contact',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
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
  }
}
