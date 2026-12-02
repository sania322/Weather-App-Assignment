class Weather {
  Weather({
    required this.cityName,
    required this.countryCode,
    required this.temperature,
    required this.minimumTemperature,
    required this.maximumTemperature,
    required this.feelsLike,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.visibility,
    required this.cloudiness,
    required this.sunrise,
    required this.sunset,
  });

  final String cityName;
  final String countryCode;
  final double temperature;
  final double minimumTemperature;
  final double maximumTemperature;
  final double feelsLike;
  final String condition;
  final String description;
  final String iconCode;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final int visibility;
  final int cloudiness;
  final DateTime sunrise;
  final DateTime sunset;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final weather =
        (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final clouds = json['clouds'] as Map<String, dynamic>? ?? {};
    final sys = json['sys'] as Map<String, dynamic>? ?? {};
    final timezoneOffset = (json['timezone'] as num?)?.toInt() ?? 0;

    DateTime localTime(int timestamp) {
      return DateTime.fromMillisecondsSinceEpoch(
        timestamp * 1000,
        isUtc: true,
      ).add(Duration(seconds: timezoneOffset));
    }

    return Weather(
      cityName: json['name'] as String? ?? '',
      countryCode: sys['country'] as String? ?? '',
      temperature: (main['temp'] as num).toDouble(),
      minimumTemperature:
          (main['temp_min'] as num?)?.toDouble() ??
          (main['temp'] as num).toDouble(),
      maximumTemperature:
          (main['temp_max'] as num?)?.toDouble() ??
          (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      condition: weather['main'] as String? ?? 'Unknown',
      description: weather['description'] as String? ?? 'No description',
      iconCode: weather['icon'] as String? ?? '01d',
      humidity: (main['humidity'] as num).toInt(),
      pressure: (main['pressure'] as num).toInt(),
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0,
      visibility: (json['visibility'] as num?)?.toInt() ?? 0,
      cloudiness: (clouds['all'] as num?)?.toInt() ?? 0,
      sunrise: localTime((sys['sunrise'] as num).toInt()),
      sunset: localTime((sys['sunset'] as num).toInt()),
    );
  }
}
