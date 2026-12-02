import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:weather_app/main.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/services/weather_service.dart';

void main() {
  testWidgets('WeatherApp renders search UI', (tester) async {
    await tester.pumpWidget(const WeatherApp());

    expect(find.text('Weather'), findsOneWidget);
    expect(find.text('Search for a city'), findsOneWidget);
    expect(find.text('Search a city'), findsOneWidget);
  });

  test('Weather model parses OpenWeather JSON', () {
    final weather = Weather.fromJson({
      'name': 'London',
      'timezone': 3600,
      'visibility': 10000,
      'weather': [
        {'main': 'Clouds', 'description': 'broken clouds', 'icon': '04d'},
      ],
      'main': {
        'temp': 18.5,
        'temp_min': 15.2,
        'temp_max': 21.1,
        'feels_like': 17.8,
        'humidity': 72,
        'pressure': 1012,
      },
      'wind': {'speed': 4.2},
      'clouds': {'all': 75},
      'sys': {'country': 'GB', 'sunrise': 1764660000, 'sunset': 1764690000},
    });

    expect(weather.cityName, 'London');
    expect(weather.countryCode, 'GB');
    expect(weather.temperature, 18.5);
    expect(weather.minimumTemperature, 15.2);
    expect(weather.maximumTemperature, 21.1);
    expect(weather.humidity, 72);
  });

  test('WeatherService reports invalid city', () async {
    final client = MockClient((request) async {
      return http.Response('{"cod":"404","message":"city not found"}', 404);
    });
    final service = WeatherService(client: client, apiKey: 'test-key');

    expect(
      service.getWeatherByCity('UnknownCity'),
      throwsA(isA<WeatherException>()),
    );
  });
}
