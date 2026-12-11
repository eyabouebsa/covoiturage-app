import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../data/reservation_repository.dart';
import '../domain/reservation_repository.dart';

final reservationRepositoryProvider = Provider<ReservationRepository>((ref) {
  final database = ref.watch(databaseClientProvider);
  if (database == null) throw const BackendConfigurationException();
  return SupabaseReservationRepository(database);
});
