import 'package:flutter/foundation.dart';
import 'package:covoiturage_app/lib/models/trip.dart';
import 'package:covoiturage_app/lib/services/trip_repository.dart';

/// The three states from the course (chap. 5, §7.3).
enum LoadStatus { loading, success, error }

class TripsProvider extends ChangeNotifier {
  TripsProvider(this._repository);

  final TripRepository _repository;

  LoadStatus status = LoadStatus.loading;
  List<Trip> trips = [];
  String? errorMessage;

  /// Also used as the "Réessayer" action.
  Future<void> load({
    String? depart,
    String? arrivee,
    DateTime? date,
    int places = 1,
  }) async {
    status = LoadStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      trips = await _repository.searchTrips(
        depart: depart,
        arrivee: arrivee,
        date: date,
        places: places,
      );
      status = LoadStatus.success;
    } catch (e) {
      errorMessage = e.toString();
      status = LoadStatus.error;
    }
    notifyListeners();
  }
}
