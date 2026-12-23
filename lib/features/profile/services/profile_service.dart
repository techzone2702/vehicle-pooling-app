import '../../../models/user_model.dart';

/// Profile service contract for reading and updating user profile data.
abstract class ProfileService {
  Future<UserModel> getUserProfile(String userId);
  Future<UserModel> updateProfile(UserModel user);
}

/// Placeholder implementation of [ProfileService].
class PlaceholderProfileService implements ProfileService {
  /// Shared singleton instance for app-wide in-memory persistence.
  static final PlaceholderProfileService instance = PlaceholderProfileService();

  final Map<String, UserModel> _profiles = {
    'u_1': UserModel(
      id: 'u_1',
      name: 'Rahul Sharma',
      email: 'rahul.sharma@example.com',
      phoneNumber: '+91 98765 43210',
      rating: 4.85,
      totalRidesAsDriver: 14,
      totalRidesAsPassenger: 8,
      createdAt: DateTime(2026, 8, 15),
    ),
  };

  @override
  Future<UserModel> getUserProfile(String userId) async {
    return _profiles.putIfAbsent(
      userId,
      () => UserModel(
        id: userId,
        name: 'Rahul Sharma',
        email: 'rahul.sharma@example.com',
        phoneNumber: '+91 98765 43210',
        rating: 4.85,
        totalRidesAsDriver: 14,
        totalRidesAsPassenger: 8,
        createdAt: DateTime(2026, 8, 15),
      ),
    );
  }

  @override
  Future<UserModel> updateProfile(UserModel user) async {
    _profiles[user.id] = user;
    return user;
  }
}
