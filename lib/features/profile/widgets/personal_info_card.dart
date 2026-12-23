import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/user_model.dart';

/// Displays readable personal profile fields backed by [UserModel].
class PersonalInfoCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onEdit;

  const PersonalInfoCard({
    super.key,
    required this.user,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

    final hasName = user.name.trim().isNotEmpty;
    final hasEmail = user.email.trim().isNotEmpty;
    final hasPhone = user.phoneNumber.trim().isNotEmpty;
    final hasBio = user.bio != null && user.bio!.trim().isNotEmpty;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: tokens.primarySoft,
                  child: Icon(
                    Icons.badge_outlined,
                    size: 18,
                    color: tokens.brandPrimary,
                  ),
                ),
                const SizedBox(width: AppConstants.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personal Information',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Contact details shared with confirmed co-riders',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onEdit != null)
                  TextButton(
                    key: const ValueKey('personal_info_edit_button'),
                    onPressed: onEdit,
                    child: const Text('Edit'),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            _InfoRow(
              icon: Icons.person_outline_rounded,
              label: 'Full Name',
              value: hasName ? user.name.trim() : 'Not provided',
              isPlaceholder: !hasName,
            ),
            Divider(height: AppConstants.largePadding, color: tokens.divider),
            _InfoRow(
              icon: Icons.email_outlined,
              label: 'Email',
              value: hasEmail ? user.email.trim() : 'Not provided',
              isPlaceholder: !hasEmail,
            ),
            Divider(height: AppConstants.largePadding, color: tokens.divider),
            _InfoRow(
              icon: Icons.phone_outlined,
              label: 'Phone Number',
              value: hasPhone ? user.phoneNumber.trim() : 'Not added',
              isPlaceholder: !hasPhone,
            ),
            Divider(height: AppConstants.largePadding, color: tokens.divider),
            _InfoRow(
              icon: Icons.notes_outlined,
              label: 'Bio',
              value: hasBio
                  ? user.bio!.trim()
                  : 'Add a short note about your commute preferences',
              isPlaceholder: !hasBio,
            ),
            Divider(height: AppConstants.largePadding, color: tokens.divider),
            _InfoRow(
              icon: Icons.event_available_outlined,
              label: 'Member Since',
              value: Formatters.formatDate(user.createdAt),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isPlaceholder;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: tokens.textSecondary),
        ),
        const SizedBox(width: AppConstants.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isPlaceholder ? tokens.textMuted : tokens.textPrimary,
                  fontWeight: isPlaceholder ? FontWeight.w400 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
