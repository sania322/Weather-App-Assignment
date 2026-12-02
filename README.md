# Weather App

A modern, responsive Flutter application that displays current weather information using the OpenWeatherMap API.

## University Assignment Features

- City-name search
- Current temperature in Celsius
- Weather condition and description
- Weather icons
- Humidity
- Wind speed
- Atmospheric pressure
- Visibility
- Cloudiness
- Feels-like temperature
- Minimum and maximum temperature
- Refresh weather data
- Sunrise and sunset times
- Loading indicator
- Invalid-city, missing-key, timeout, API-error, and no-internet error handling
- Responsive layout for mobile and desktop
- Organized model, service, UI widget, and test structure

## Project Structure

```text
lib/
  main.dart                    # App entry point and weather UI
  models/
    weather.dart               # OpenWeatherMap response model
  services/
    weather_service.dart       # API requests and error handling
  widgets/
    weather_detail_card.dart   # Reusable weather detail card
test/
  widget_test.dart             # Widget, model, and service tests
screenshots/
  01-home.png
  02-mobile-search.png
  03-responsive-landscape.png
```

## Requirements

- Flutter SDK 3.47 or later
- Dart SDK 3.13 or later
- Android Studio or a compatible IDE
- An OpenWeatherMap API key

## Setup

1. Clone the repository.
2. Open the project folder in VS Code or Android Studio.
3. Get dependencies:

   ```powershell
   flutter pub get
   ```

4. Create a free API key at <https://openweathermap.org/api>.
5. Copy `.env.example` to `.env`, then add the key:

   ```text
   OPENWEATHER_API_KEY=YOUR_OPENWEATHER_API_KEY
   ```

6. Run the app:

   ```powershell
   flutter run
   ```

The API key is loaded from `.env` and is not stored in Dart source code.
Do not commit `.env`, keystore, or key-property files.
You can also use `--dart-define=OPENWEATHER_API_KEY=YOUR_API_KEY` for CI or
one-off runs.

## Run on Android

Connect an Android phone with USB debugging enabled, or start an emulator:

```powershell
flutter devices
flutter run -d DEVICE_ID --dart-define=OPENWEATHER_API_KEY=YOUR_API_KEY
```

To build an installable debug APK:

```powershell
flutter build apk --debug --dart-define=OPENWEATHER_API_KEY=YOUR_API_KEY
```

The Android APK is created at `build/app/outputs/flutter-apk/app-debug.apk`.

## Validation

Run all project checks before submission:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --dart-define=OPENWEATHER_API_KEY=YOUR_API_KEY
```

## Screenshots

### Mobile home screen

![Mobile home screen](screenshots/01-home.png)

### Mobile search screen

![Mobile search screen](screenshots/02-mobile-search.png)

### Responsive landscape layout

![Responsive landscape layout](screenshots/03-responsive-landscape.png)

## GitHub Submission

Before pushing, verify no secrets or local build files are tracked:

```powershell
git status
git check-ignore .env key.properties build/app/outputs/flutter-apk/app-debug.apk
```
