
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../providers/weather_providers.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  IconData getWeatherIcon(double temperature) {
    if (temperature >= 30) {
      return Icons.wb_sunny;
    } else if (temperature >= 15) {
      return Icons.cloud;
    } else {
      return Icons.ac_unit;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCity = ref.watch(selectedCityProvider);
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              ref.invalidate(weatherProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Text(
                'Choose a city',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              DropdownButton<City>(
                value: selectedCity,

                items: cities.map((city) {
                  return DropdownMenuItem<City>(
                    value: city,
                    child: Text(city.name),
                  );
                }).toList(),

                onChanged: (city) {
                  if (city != null) {
                    ref
                        .read(selectedCityProvider.notifier)
                        .selectCity(city);
                  }
                },
              ),

              const SizedBox(height: 30),

              Text(
                selectedCity.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              weatherAsync.when(

                loading: () {
                  return const CircularProgressIndicator();
                },

                data: (weather) {
                  return Column(
                    children: [

                      Icon(
                        getWeatherIcon(weather.temperature),
                        size: 80,
                        color: Colors.orange,
                      ),

                      const SizedBox(height: 20),

                      Text(
                        '${weather.temperature} °C',
                        style: const TextStyle(
                          fontSize: 35,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Wind speed: ${weather.windSpeed} km/h',
                        style: const TextStyle(
                          fontSize: 20,
                        ),
                      ),
                    ],
                  );
                },

                error: (error, stackTrace) {
                  return Column(
                    children: [

                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 60,
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Something went wrong!\n'
                            'Please check your internet connection.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(weatherProvider);
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
