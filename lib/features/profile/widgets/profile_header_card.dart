import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/user_model.dart';

/// Displays the user's avatar/initials, identity summary, edit profile trigger,
/// and activity metrics derived directly from [UserModel].
class ProfileHeaderCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onEditProfile;

  const ProfileHeaderCard({
    super.key,
    required this.user,
    this.onEditProfile,
  });

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);
    final displayName = user.name.trim().isNotEmpty
        ? user.name.trim()
        : 'Unnamed Commuter';
    final displayEmail = user.email.trim().isNotEmpty
        ? user.email.trim()
        : 'No email added';
    final initials = _initialsFor(user.name);
    final hasImage =
        user.profileImageUrl != null && user.profileImageUrl!.trim().isNotEmpty;
    final hasBio = user.bio != null && user.bio!.trim().isNotEmpty;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: tokens.primarySoft,
                  backgroundImage: hasImage
                      ? NetworkImage(user.profileImageUrl!.trim())
                      : null,
                  child: hasImage
                      ? null
                      : initials.isNotEmpty
                      ? Text(
                          initials,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: tokens.onPrimarySoft,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : Icon(
                          Icons.person_outline_rounded,
                          size: 32,
                          color: tokens.brandPrimary,
                        ),
                ),
                const SizedBox(width: AppConstants.defaultPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceSm),
                      Wrap(
                        spacing: AppConstants.spaceSm,
                        runSpacing: AppConstants.spaceXs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spaceSm,
                              vertical: AppConstants.spaceXs,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.surfaceSubtle,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                              border: Border.all(color: tokens.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 13,
                                  color: tokens.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Member since ${Formatters.formatDate(user.createdAt)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: tokens.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hasBio) ...[
              const SizedBox(height: AppConstants.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                ),
                child: Text(
                  user.bio!.trim(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ),
            ],
            if (onEditProfile != null) ...[
              const SizedBox(height: AppConstants.defaultPadding),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const ValueKey('profile_edit_button'),
                  onPressed: onEditProfile,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profile'),
                ),
              ),
            ],
            const SizedBox(height: AppConstants.defaultPadding),
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.spaceMd,
                horizontal: AppConstants.spaceSm,
              ),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                border: Border.all(color: tokens.border),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _StatMetric(
                        value: '${user.rating.toStringAsFixed(1)} ★',
                        label: 'Rating',
                      ),
                    ),
                    VerticalDivider(width: 1, color: tokens.divider),
                    Expanded(
                      child: _StatMetric(
                        value: '${user.totalRidesAsDriver}',
                        label: 'Offered',
                      ),
                    ),
                    VerticalDivider(width: 1, color: tokens.divider),
                    Expanded(
                      child: _StatMetric(
                        value: '${user.totalRidesAsPassenger}',
                        label: 'Taken',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  final String value;
  final String label;

  const _StatMetric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceXs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: tokens.brandPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: tokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
