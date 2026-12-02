import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/weather.dart';

class WeatherException implements Exception {
  const WeatherException(this.message);

  final String message;

  @override
  String toString() => message;
}

class WeatherService {
  WeatherService({http.Client? client, String? apiKey})
    : apiKey = apiKey ?? _resolveApiKey(),
      _client = client ?? http.Client();

  static String _resolveApiKey() {
    if (dotenv.isInitialized) {
      final envKey = dotenv.env['OPENWEATHER_API_KEY']?.trim() ?? '';
      if (envKey.isNotEmpty) return envKey;
    }
    return const String.fromEnvironment('OPENWEATHER_API_KEY');
  }

  final http.Client _client;
  final String apiKey;

  static const _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<Weather> getWeatherByCity(String city) async {
    final trimmedCity = city.trim();
    if (trimmedCity.isEmpty) {
      throw const WeatherException('Please enter a city name.');
    }
    if (apiKey.isEmpty) {
      throw const WeatherException(
        'API key is missing. Run the app with '
        '--dart-define=OPENWEATHER_API_KEY=YOUR_KEY',
      );
    }

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {'q': trimmedCity, 'appid': apiKey, 'units': 'metric'},
    );

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 12));

      switch (response.statusCode) {
        case 200:
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          return Weather.fromJson(json);
        case 404:
          throw const WeatherException(
            'City not found. Please check the spelling and try again.',
          );
        case 401:
          throw const WeatherException(
            'The API key is invalid or has not been activated yet.',
          );
        case 429:
          throw const WeatherException(
            'Too many requests. Please wait a moment and try again.',
          );
        default:
          throw WeatherException(
            'Weather service returned an error '
            '(code ${response.statusCode}).',
          );
      }
    } on SocketException {
      throw const WeatherException(
        'No internet connection. Check your network and try again.',
      );
    } on TimeoutException {
      throw const WeatherException('The request timed out. Please try again.');
    } on FormatException {
      throw const WeatherException(
        'Received an invalid response from the weather service.',
      );
    } on WeatherException {
      rethrow;
    } catch (_) {
      throw const WeatherException(
        'Could not load weather data. Please try again.',
      );
    }
  }
}
