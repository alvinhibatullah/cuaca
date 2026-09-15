import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cuaca/core/network/network_info.dart';
import 'package:cuaca/features/weather/data/datasources/weather_local_datasource.dart';
import 'package:cuaca/features/weather/data/datasources/weather_remote_datasource.dart';
import 'package:cuaca/features/weather/data/repositories/weather_repository_impl.dart';

class MockRemoteDataSource extends Mock implements WeatherRemoteDataSource {}
class MockLocalDataSource extends Mock implements WeatherLocalDataSource {}
class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late WeatherRepositoryImpl repository;
  late MockRemoteDataSource mockRemoteDataSource;
  late MockLocalDataSource mockLocalDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockRemoteDataSource = MockRemoteDataSource();
    mockLocalDataSource = MockLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = WeatherRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  group('getCurrentWeather', () {
    test('should check network connectivity first', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(() => mockLocalDataSource.getCachedCurrentWeather(any())).thenAnswer((_) async => null);

      final result = await repository.getCurrentWeather(
        lat: -6.2,
        lon: 106.8,
        locationId: 'test_id',
        locationName: 'Jakarta',
      );

      verify(() => mockNetworkInfo.isConnected).called(1);
      expect(result.isLeft(), true);
    });
  });
}
