sealed class Failure {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Terjadi kesalahan pada server']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Tidak ada koneksi internet']);
}

class LocationPermissionFailure extends Failure {
  const LocationPermissionFailure([super.message = 'Izin lokasi ditolak']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Gagal membaca data lokal']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Gagal masuk/menghubungkan akun']);
}

class SyncFailure extends Failure {
  const SyncFailure([super.message = 'Gagal sinkronisasi data ke cloud']);
}
