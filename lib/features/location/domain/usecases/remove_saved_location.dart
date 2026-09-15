import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../../data/repositories/location_repository_impl.dart';

class RemoveSavedLocation {
  final LocationRepository repository;

  RemoveSavedLocation(this.repository);

  Future<Either<Failure, Unit>> call(String locationId, {String? userId}) {
    return repository.removeSavedLocation(locationId, userId: userId);
  }
}
