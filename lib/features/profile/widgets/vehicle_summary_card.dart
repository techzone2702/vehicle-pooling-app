import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/vehicle_model.dart';

/// Displays registered vehicles from [VehicleService] along with a management action.
class VehicleSummaryCard extends StatelessWidget {
  final List<VehicleModel> vehicles;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onManageVehicles;
  final VoidCallback? onRetry;

  const VehicleSummaryCard({
    super.key,
    required this.vehicles,
    required this.isLoading,
    required this.onManageVehicles,
    this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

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
                    Icons.directions_car_outlined,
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
                        'Vehicle Information',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        vehicles.isEmpty
                            ? 'Registered cars used when offering rides'
                            : '${vehicles.length} registered ${vehicles.length == 1 ? 'vehicle' : 'vehicles'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onManageVehicles,
                  child: const Text('Manage'),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppConstants.defaultPadding),
                child: Center(
                  child: SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              )
            else if (errorMessage != null)
              _VehicleStatusMessage(
                icon: Icons.error_outline_rounded,
                message: errorMessage!,
                actionLabel: onRetry != null ? 'Retry' : null,
                onAction: onRetry,
              )
            else if (vehicles.isEmpty)
              _VehicleStatusMessage(
                icon: Icons.directions_car_outlined,
                message:
                    'No registered vehicles yet. Add a vehicle to offer rides.',
                actionLabel: 'Open Vehicles',
                onAction: onManageVehicles,
              )
            else
              Column(
                children: [
                  for (var i = 0; i < vehicles.length; i++) ...[
                    _VehicleTile(vehicle: vehicles[i]),
                    if (i < vehicles.length - 1)
                      const SizedBox(height: AppConstants.spaceSm),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _VehicleTile extends StatelessWidget {
  final VehicleModel vehicle;

  const _VehicleTile({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);
    final typeParts = <String>[
      if (vehicle.fuelType != null && vehicle.fuelType!.trim().isNotEmpty)
        vehicle.fuelType!.trim(),
      if (vehicle.color.trim().isNotEmpty) vehicle.color.trim(),
    ];

    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  vehicle.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              if (vehicle.isVerified) ...[
                const SizedBox(width: AppConstants.spaceSm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceSm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.successSoft,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 13,
                        color: tokens.onSuccessSoft,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: tokens.onSuccessSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Wrap(
            spacing: AppConstants.spaceMd,
            runSpacing: AppConstants.spaceXs,
            children: [
              _VehicleDetailChip(
                icon: Icons.confirmation_number_outlined,
                text: vehicle.licensePlate,
              ),
              if (typeParts.isNotEmpty)
                _VehicleDetailChip(
                  icon: Icons.local_gas_station_outlined,
                  text: typeParts.join(' • '),
                ),
              _VehicleDetailChip(
                icon: Icons.airline_seat_recline_normal_rounded,
                text: Formatters.formatSeats(vehicle.seatsCapacity),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VehicleDetailChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _VehicleDetailChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: tokens.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _VehicleStatusMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _VehicleStatusMessage({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: tokens.textSecondary),
          const SizedBox(width: AppConstants.spaceMd),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.textSecondary,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: AppConstants.spaceSm),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
