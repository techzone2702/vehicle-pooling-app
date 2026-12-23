import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../models/user_model.dart';

/// Callback used to persist edited [UserModel] fields.
typedef ProfileSaveCallback = Future<UserModel> Function(UserModel updatedUser);

/// Modal bottom sheet form for editing supported [UserModel] fields.
class EditProfileSheet extends StatefulWidget {
  final UserModel user;
  final ProfileSaveCallback onSave;

  const EditProfileSheet({
    super.key,
    required this.user,
    required this.onSave,
  });

  /// Opens the edit profile modal bottom sheet and returns the saved [UserModel]
  /// or `null` if cancelled.
  static Future<UserModel?> show(
    BuildContext context, {
    required UserModel user,
    required ProfileSaveCallback onSave,
  }) {
    return showModalBottomSheet<UserModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
      builder: (_) => EditProfileSheet(user: user, onSave: onSave),
    );
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;

  bool _isSaving = false;
  String? _errorMessage;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phoneRegex = RegExp(r'^[+\d\s\-()]{7,20}$');

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _phoneController = TextEditingController(text: widget.user.phoneNumber);
    _bioController = TextEditingController(text: widget.user.bio ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final trimmedPhone = _phoneController.text.trim();
    final trimmedBio = _bioController.text.trim();
    final updatedUser = UserModel(
      id: widget.user.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: trimmedPhone,
      profileImageUrl: widget.user.profileImageUrl,
      bio: trimmedBio.isEmpty ? null : trimmedBio,
      rating: widget.user.rating,
      totalRidesAsDriver: widget.user.totalRidesAsDriver,
      totalRidesAsPassenger: widget.user.totalRidesAsPassenger,
      createdAt: widget.user.createdAt,
    );

    try {
      final saved = await widget.onSave(updatedUser);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Could not save profile changes. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.defaultPadding,
        AppConstants.spaceSm,
        AppConstants.defaultPadding,
        AppConstants.defaultPadding + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Edit Profile',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Update your personal contact details',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppConstants.spaceMd),
                  decoration: BoxDecoration(
                    color: tokens.errorSoft,
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadius,
                    ),
                    border: Border.all(
                      color: tokens.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: tokens.onErrorSoft,
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: tokens.onErrorSoft,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),
              ],
              CustomTextField(
                key: const ValueKey('edit_profile_name_field'),
                controller: _nameController,
                label: 'Full Name',
                hintText: 'Enter your full name',
                prefixIcon: Icons.person_outline_rounded,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Full name is required';
                  }
                  if (trimmed.length < 2) {
                    return 'Enter at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              CustomTextField(
                key: const ValueKey('edit_profile_email_field'),
                controller: _emailController,
                label: 'Email',
                hintText: 'Enter your email address',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Email is required';
                  }
                  if (!_emailRegex.hasMatch(trimmed)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              CustomTextField(
                key: const ValueKey('edit_profile_phone_field'),
                controller: _phoneController,
                label: 'Phone Number',
                hintText: 'e.g. +91 98765 43210',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Phone number is required';
                  }
                  final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
                  if (!_phoneRegex.hasMatch(trimmed) || digitsOnly.length < 7) {
                    return 'Enter a valid phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              CustomTextField(
                key: const ValueKey('edit_profile_bio_field'),
                controller: _bioController,
                label: 'Bio (Optional)',
                hintText: 'Share commute preferences or timing notes',
                prefixIcon: Icons.notes_outlined,
                maxLines: 3,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.length > 160) {
                    return 'Keep your bio under 160 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.largePadding),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      key: const ValueKey('edit_profile_cancel_button'),
                      text: 'Cancel',
                      isOutlined: true,
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: CustomButton(
                      key: const ValueKey('edit_profile_save_button'),
                      text: 'Save Changes',
                      isLoading: _isSaving,
                      onPressed: _submit,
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
