import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../entities/saved_location.dart';

class AddSavedLocation {
  final LocationRepository repository;

  AddSavedLocation(this.repository);

  Future<Either<Failure, Unit>> call(SavedLocation location, {String? userId}) {
    return repository.addSavedLocation(location, userId: userId);
  }
}
