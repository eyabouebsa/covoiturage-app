import '../../../core/errors/app_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/network/database_client.dart';
import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';
import 'utilisateur_profile_mapper.dart';

final class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._database);

  final DatabaseClient _database;

  @override
  Future<UserProfile?> findByAuthUserId(String authUserId) async {
    try {
      final Object? result = await _database
          .from('utilisateurs')
          .select('id, nom, email, telephone')
          .eq('id', authUserId)
          .maybeSingle();
      if (result == null) return null;
      if (result is! Map<String, dynamic>) {
        throw const DatabaseAppException(
          'Supabase returned an invalid utilisateurs row.',
          code: 'PROFILE_ROW_INVALID',
        );
      }
      return UtilisateurProfileMapper.fromRow(result);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }
}
