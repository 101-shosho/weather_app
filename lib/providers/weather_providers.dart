
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../rebo/weather_repo.dart';
import '../models/weather.dart';
import '../models/city.dart';


class CityNotifier extends Notifier<City> {

  @override
  City build() {
    return cities.first;
  }

  void selectCity(City city) {
    state = city;
  }
}

final selectedCityProvider =
NotifierProvider<CityNotifier, City>(
  CityNotifier.new,
);


// 1. Dio Provider
final dioProvider = Provider<Dio>((ref) {
  return Dio();
});

// 2. Repository Provider
final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  final dio = ref.watch(dioProvider);

  return WeatherRepo(dio);
});

// 3. Weather Provider

final weatherProvider = FutureProvider<Weather>((ref) async {

  final selectedCity = ref.watch(selectedCityProvider);

  final repo = ref.watch(weatherRepoProvider);

  return repo.getWeather(
    selectedCity.latitude,
    selectedCity.longitude,
  );
});


