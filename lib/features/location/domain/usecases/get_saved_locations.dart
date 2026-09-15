import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../entities/saved_location.dart';

class GetSavedLocations {
  final LocationRepository repository;

  GetSavedLocations(this.repository);

  Future<Either<Failure, List<SavedLocation>>> call() {
    return repository.getSavedLocations();
  }
}
