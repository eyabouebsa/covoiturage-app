import 'user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> findByAuthUserId(String authUserId);
}
