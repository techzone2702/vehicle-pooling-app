import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/ride_model.dart';
import '../services/ride_service.dart';
import '../widgets/ride_result_card.dart';

/// Arguments passed into [FindRideScreen] from Quick Search or external triggers.
class FindRideArgs {
  final String? source;
  final String? destination;
  final DateTime? date;
  final int? passengers;

  const FindRideArgs({
    this.source,
    this.destination,
    this.date,
    this.passengers,
  });
}

/// Sorting criteria for displayed ride search results.
enum RideSortOption { earliest, lowestPrice, mostSeats }

/// Screen allowing passengers to search for rides by pickup location,
/// destination, travel date, and passenger count, with location swapping,
/// result sorting, detailed result cards, and responsive mobile/tablet/desktop layouts.
class FindRideScreen extends StatefulWidget {
  final RideService? rideService;

  const FindRideScreen({super.key, this.rideService});

  /// In-memory cache to retain search queries and results across screen transitions.
  static FindRideArgs? lastSearchArgs;
  static RideSearchResult? lastSearchResult;

  @override
  State<FindRideScreen> createState() => _FindRideScreenState();
}

class _FindRideScreenState extends State<FindRideScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _sourceController = TextEditingController();
  final _destinationController = TextEditingController();

  late DateTime _selectedDate;
  int _passengers = 1;
  RideSortOption _sortOption = RideSortOption.earliest;

  bool _isSearching = false;
  bool _hasSearched = false;
  bool _hasError = false;
  String? _errorMessage;
  RideSearchResult? _searchResult;
  bool _initializedWithArgs = false;

  RideService get _rideService =>
      widget.rideService ?? PlaceholderRideService.instance;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedWithArgs) {
      _initializedWithArgs = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is FindRideArgs) {
        if (args.source != null && args.source!.trim().isNotEmpty) {
          _sourceController.text = args.source!.trim();
        }
        if (args.destination != null && args.destination!.trim().isNotEmpty) {
          _destinationController.text = args.destination!.trim();
        }
        if (args.date != null) {
          _selectedDate = DateTime(
            args.date!.year,
            args.date!.month,
            args.date!.day,
          );
        }
        if (args.passengers != null) {
          _passengers = args.passengers!.clamp(1, 6);
        }

        // Auto-run search if both locations are present
        if (_sourceController.text.trim().isNotEmpty &&
            _destinationController.text.trim().isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _performSearch();
            }
          });
        }
      } else if (FindRideScreen.lastSearchArgs != null &&
          FindRideScreen.lastSearchResult != null) {
        // Restore cached search
        final cached = FindRideScreen.lastSearchArgs!;
        _sourceController.text = cached.source ?? '';
        _destinationController.text = cached.destination ?? '';
        if (cached.date != null) {
          _selectedDate = cached.date!;
        }
        if (cached.passengers != null) {
          _passengers = cached.passengers!.clamp(1, 6);
        }
        _searchResult = FindRideScreen.lastSearchResult;
        _hasSearched = true;
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _sourceController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _swapLocations() {
    final temp = _sourceController.text;
    setState(() {
      _sourceController.text = _destinationController.text;
      _destinationController.text = temp;
    });

    // Re-run search if already searched and both fields are valid
    if (_hasSearched &&
        _sourceController.text.trim().isNotEmpty &&
        _destinationController.text.trim().isNotEmpty &&
        _sourceController.text.trim().toLowerCase() !=
            _destinationController.text.trim().toLowerCase()) {
      _performSearch();
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
      if (_hasSearched) {
        _performSearch();
      }
    }
  }

  void _updatePassengers(int delta) {
    final next = (_passengers + delta).clamp(1, 6);
    if (next == _passengers) return;
    setState(() {
      _passengers = next;
    });
  }

  Future<void> _performSearch() async {
    final formState = _formKey.currentState;
    if (formState != null) {
      final isValid = formState.validate();
      if (!isValid) return;
    } else {
      final src = _sourceController.text.trim();
      final dest = _destinationController.text.trim();
      if (src.isEmpty ||
          dest.isEmpty ||
          src.toLowerCase() == dest.toLowerCase()) {
        return;
      }
    }

    setState(() {
      _isSearching = true;
      _hasError = false;
      _errorMessage = null;
    });

    final source = _sourceController.text.trim();
    final destination = _destinationController.text.trim();

    try {
      final result = await _rideService.searchRidesDetailed(
        source: source,
        destination: destination,
        date: _selectedDate,
      );

      if (!mounted) return;

      setState(() {
        _isSearching = false;
        _hasSearched = true;
        _hasError = false;
        _searchResult = result;
      });

      // Cache search query and result for session retention
      FindRideScreen.lastSearchArgs = FindRideArgs(
        source: source,
        destination: destination,
        date: _selectedDate,
        passengers: _passengers,
      );
      FindRideScreen.lastSearchResult = result;
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _hasSearched = true;
        _hasError = true;
        _errorMessage = 'Unable to load available rides. Please try again.';
        _searchResult = null;
      });
    }
  }

  List<RideModel> _sortedRides(List<RideModel> rides) {
    final sorted = List<RideModel>.from(rides);
    switch (_sortOption) {
      case RideSortOption.earliest:
        sorted.sort((a, b) => a.departureTime.compareTo(b.departureTime));
      case RideSortOption.lowestPrice:
        sorted.sort((a, b) {
          final priceCmp = a.pricePerSeat.compareTo(b.pricePerSeat);
          return priceCmp != 0
              ? priceCmp
              : a.departureTime.compareTo(b.departureTime);
        });
      case RideSortOption.mostSeats:
        sorted.sort((a, b) {
          final seatCmp = b.availableSeats.compareTo(a.availableSeats);
          return seatCmp != 0
              ? seatCmp
              : a.departureTime.compareTo(b.departureTime);
        });
    }
    return sorted;
  }

  void _scrollToSearchForm() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isExpanded = ResponsiveLayout.isExpanded(context);
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Find a Ride')),
      body: SafeArea(
        child: isExpanded
            ? ResponsiveContentContainer(
                maxWidth: 1080,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPad,
                    vertical: AppConstants.defaultPadding,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 370,
                        child: SingleChildScrollView(child: _buildSearchCard()),
                      ),
                      const SizedBox(width: AppConstants.largePadding),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          child: _buildContentArea(),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ResponsiveContentContainer(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPad,
                    vertical: AppConstants.defaultPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSearchCard(),
                      const SizedBox(height: AppConstants.largePadding),
                      _buildContentArea(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSearchCard() {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: tokens.border),
        boxShadow: [
          BoxShadow(
            color: tokens.shadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.saved_search_rounded,
                  color: tokens.brandPrimary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search Available Rides',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),

            // Connected pickup & destination inputs with swap action
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        controller: _sourceController,
                        label: 'Leaving From',
                        hintText: 'e.g. Koramangala, Bengaluru',
                        prefixIcon: Icons.trip_origin_rounded,
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'Please enter departure location';
                          }
                          if (trimmed.length < 2) {
                            return 'Location must be at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            const SizedBox(width: 14),
                            Container(
                              width: 2,
                              height: 14,
                              color: tokens.brandPrimary.withValues(alpha: 0.45),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Divider(height: 1, color: tokens.divider),
                            ),
                          ],
                        ),
                      ),
                      CustomTextField(
                        controller: _destinationController,
                        label: 'Going To',
                        hintText: 'e.g. Whitefield Tech Park',
                        prefixIcon: Icons.location_on_rounded,
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'Please enter destination';
                          }
                          if (trimmed.length < 2) {
                            return 'Destination must be at least 2 characters';
                          }
                          if (trimmed.toLowerCase() ==
                              _sourceController.text.trim().toLowerCase()) {
                            return 'Source and destination cannot be identical';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: tokens.primarySoft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: tokens.brandPrimary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: IconButton(
                    onPressed: _swapLocations,
                    icon: const Icon(Icons.swap_vert_rounded),
                    color: tokens.brandPrimary,
                    tooltip: 'Swap locations',
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppConstants.defaultPadding),

            // Travel Date & Passenger Count selectors
            LayoutBuilder(
              builder: (context, constraints) {
                final dateSelector = _buildDateSelector(context);
                final passengerSelector = _buildPassengerSelector(context);

                if (constraints.maxWidth >= 340) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: dateSelector),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(flex: 2, child: passengerSelector),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    dateSelector,
                    const SizedBox(height: AppConstants.spaceMd),
                    passengerSelector,
                  ],
                );
              },
            ),

            const SizedBox(height: AppConstants.defaultPadding),

            CustomButton(
              text: 'Search Rides',
              icon: Icons.search_rounded,
              isLoading: _isSearching,
              onPressed: _isSearching ? null : _performSearch,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context) {
    final tokens = context.appColors;

    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(color: tokens.border),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 17,
              color: tokens.brandPrimary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Travel Date',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: tokens.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Formatters.formatDate(_selectedDate),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_drop_down_rounded, color: tokens.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildPassengerSelector(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Passengers',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: tokens.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                key: const ValueKey('passenger_decrement'),
                onTap: _passengers > 1 ? () => _updatePassengers(-1) : null,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.remove_circle_outline_rounded,
                    size: 20,
                    color: _passengers > 1
                        ? tokens.brandPrimary
                        : tokens.textMuted,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  '$_passengers',
                  key: const ValueKey('passenger_count_value'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              InkWell(
                key: const ValueKey('passenger_increment'),
                onTap: _passengers < 6 ? () => _updatePassengers(1) : null,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.add_circle_outline_rounded,
                    size: 20,
                    color: _passengers < 6
                        ? tokens.brandPrimary
                        : tokens.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContentArea() {
    final tokens = context.appColors;

    if (_isSearching) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppConstants.largePadding * 2),
        child: LoadingIndicator(message: 'Searching matching carpools...'),
      );
    }

    if (_hasError) {
      return _buildErrorStateView();
    }

    if (!_hasSearched) {
      return _buildInitialDiscoveryView();
    }

    final allMatchingRides = _searchResult?.rides ?? [];
    final seatFilteredRides = allMatchingRides
        .where((r) => r.availableSeats >= _passengers)
        .toList();

    if (allMatchingRides.isEmpty) {
      return _buildEmptyStateView();
    }

    if (seatFilteredRides.isEmpty) {
      return EmptyStateView(
        icon: Icons.event_seat_rounded,
        title: 'Not Enough Seats Available',
        description:
            'Found ${allMatchingRides.length} ride${allMatchingRides.length == 1 ? '' : 's'} on this route, but none currently have $_passengers seats available.',
        actionText: 'Search 1 Passenger',
        onActionPressed: () {
          setState(() {
            _passengers = 1;
          });
        },
      );
    }

    final rides = _sortedRides(seatFilteredRides);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Results Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${rides.length} ${rides.length == 1 ? 'Ride' : 'Rides'} Available',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.primarySoft,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
              ),
              child: Text(
                Formatters.formatSeats(_passengers),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: tokens.onPrimarySoft,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spaceSm),

        // Sort Options
        Wrap(
          spacing: AppConstants.spaceSm,
          runSpacing: AppConstants.spaceXs,
          children: [
            _buildSortChip(
              label: 'Earliest',
              option: RideSortOption.earliest,
              icon: Icons.schedule_rounded,
            ),
            _buildSortChip(
              label: 'Lowest Price',
              option: RideSortOption.lowestPrice,
              icon: Icons.payments_outlined,
            ),
            _buildSortChip(
              label: 'Most Seats',
              option: RideSortOption.mostSeats,
              icon: Icons.event_seat_rounded,
            ),
          ],
        ),

        const SizedBox(height: AppConstants.defaultPadding),

        ...rides.map(
          (ride) =>
              RideResultCard(ride: ride, initialRequestedSeats: _passengers),
        ),
      ],
    );
  }

  Widget _buildSortChip({
    required String label,
    required RideSortOption option,
    required IconData icon,
  }) {
    final tokens = context.appColors;
    final selected = _sortOption == option;

    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 14,
        color: selected ? tokens.onPrimarySoft : tokens.textSecondary,
      ),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: tokens.primarySoft,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? tokens.onPrimarySoft : tokens.textSecondary,
      ),
      onSelected: (_) {
        if (_sortOption == option) return;
        setState(() {
          _sortOption = option;
        });
      },
    );
  }

  Widget _buildInitialDiscoveryView() {
    final tokens = context.appColors;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    return Container(
      padding: const EdgeInsets.all(AppConstants.largePadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.explore_rounded,
              size: 38,
              color: tokens.brandPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'Find Your Next Commute',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your pickup, destination, travel date, and passenger count to discover matching rides.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            decoration: BoxDecoration(
              color: tokens.secondarySoft,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(color: secondaryColor.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(Icons.eco_rounded, color: secondaryColor, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Share rides with commuters heading the same way to reduce travel costs and traffic.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.onSecondarySoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorStateView() {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppConstants.largePadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: tokens.error.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: tokens.errorSoft,
            child: Icon(
              Icons.error_outline_rounded,
              size: 34,
              color: tokens.error,
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'Unable to Search Rides',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            _errorMessage ?? 'Something went wrong while searching for rides.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: AppConstants.largePadding),
          CustomButton(
            text: 'Retry Search',
            icon: Icons.refresh_rounded,
            width: 200,
            onPressed: _performSearch,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateView() {
    final reason =
        _searchResult?.emptyReason ?? RideSearchEmptyReason.noMatchingRoute;

    switch (reason) {
      case RideSearchEmptyReason.noMatchingRoute:
        return EmptyStateView(
          icon: Icons.location_off_rounded,
          title: 'No Matching Rides Found',
          description:
              'No carpools currently match "${_sourceController.text.trim()}" to "${_destinationController.text.trim()}". Try searching for major landmarks, metro hubs, or alternate areas.',
          actionText: 'Modify Search',
          onActionPressed: _scrollToSearchForm,
        );

      case RideSearchEmptyReason.noRidesOnSelectedDate:
        return EmptyStateView(
          icon: Icons.event_busy_rounded,
          title: 'No Rides on This Date',
          description:
              'No carpools are scheduled on ${Formatters.formatDate(_selectedDate)} for this route. Carpools may be available on adjacent dates.',
          actionText: 'Search Tomorrow',
          onActionPressed: () {
            setState(() {
              _selectedDate = DateTime.now().add(const Duration(days: 1));
            });
            _performSearch();
          },
        );

      case RideSearchEmptyReason.allRidesFullyBooked:
        return EmptyStateView(
          icon: Icons.event_seat_rounded,
          title: 'All Rides Fully Booked',
          description:
              'All scheduled rides between these locations on ${Formatters.formatDate(_selectedDate)} are at full capacity. Please check back later or choose another date.',
          actionText: 'Try Another Date',
          onActionPressed: _pickDate,
        );

      case RideSearchEmptyReason.allRidesDeparted:
        return EmptyStateView(
          icon: Icons.history_toggle_off_rounded,
          title: 'Rides Already Departed',
          description:
              'All carpools scheduled for today have already left. Please select a future date or search tomorrow.',
          actionText: 'Search Tomorrow',
          onActionPressed: () {
            setState(() {
              _selectedDate = DateTime.now().add(const Duration(days: 1));
            });
            _performSearch();
          },
        );

      case RideSearchEmptyReason.none:
        return const EmptyStateView(
          icon: Icons.search_off_rounded,
          title: 'No Rides Found',
          description: 'Try adjusting your search criteria or travel date.',
        );
    }
  }
}
