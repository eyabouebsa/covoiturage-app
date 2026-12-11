import 'package:mobile_app/features/profile/domain/profile_repository.dart';
import 'package:mobile_app/features/profile/domain/user_profile.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({
    this.profile = const UserProfile(
      id: 'user-1',
      name: 'Rider',
      email: 'person@example.com',
    ),
    this.findError,
  });

  UserProfile? profile;
  Object? findError;

  @override
  Future<UserProfile?> findByAuthUserId(String authUserId) async {
    if (findError case final error?) throw error;
    final current = profile;
    return current?.id == authUserId ? current : null;
  }
}
