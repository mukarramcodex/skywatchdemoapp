# SkyWatch 🌤️ — Flutter Weather App

A production-ready Flutter weather app using **real data from OpenWeatherMap API**. Features GPS-based auto-detection, city search, 5-day forecast, and dynamic themes based on weather conditions.

---

## ✨ Features

- 📍 **Auto-detect location** via GPS
- 🔍 **Search any city** worldwide
- 🌡️ **Real-time weather** — temperature, humidity, wind, pressure, visibility
- 📅 **5-day forecast** cards
- 🎨 **Dynamic gradient themes** — changes based on weather & time of day
- ✨ **Smooth animations** on data load
- 🌙 Dark-first beautiful UI

---

## 🚀 Setup (Step by Step)

### 1. Get a Free API Key

1. Sign up at [https://openweathermap.org/api](https://openweathermap.org/api)
2. Go to **My API Keys** in your dashboard
3. Copy your key (it activates within ~2 hours of signup)

### 2. Add Your API Key

Open `lib/services/weather_service.dart` and replace:

```dart
static const String _apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
```

with your actual key:

```dart
static const String _apiKey = 'abc123yourrealkeyhere';
```

### 3. Install Flutter

If you haven't already, install Flutter: [https://docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install)

### 4. Run the App

```bash
# Install dependencies
flutter pub get

# Run on connected device or emulator
flutter run

# Build APK for Android
flutter build apk --release
```

---

## 📁 Project Structure

```
weather_app/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   └── weather_model.dart       # Weather & Forecast data models
│   ├── services/
│   │   ├── weather_service.dart     # OpenWeatherMap API calls
│   │   └── location_service.dart    # GPS location (geolocator)
│   ├── screens/
│   │   └── weather_screen.dart      # Main UI screen
│   └── widgets/
│       ├── weather_detail_card.dart # Humidity/wind/etc. cards
│       └── forecast_card.dart       # 5-day forecast cards
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml      # Internet + location permissions
└── pubspec.yaml                     # Dependencies
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `http` | API calls to OpenWeatherMap |
| `geolocator` | GPS position |
| `intl` | Date/time formatting |
| `flutter_spinkit` | Loading indicators |
| `shared_preferences` | Optional: cache last city |

---

## 🌈 Weather Themes

The background gradient changes based on weather condition:

| Condition | Theme |
|---|---|
| ☀️ Clear (day) | Bright blue sky |
| 🌙 Clear (night) | Deep navy starfield |
| ☁️ Clouds | Grey slate |
| 🌧️ Rain/Drizzle | Dark charcoal |
| ⛈️ Thunderstorm | Purple storm |
| ❄️ Snow | Ice white/blue |

---

## ⚠️ Common Issues

**API key not working?**
> New keys take up to 2 hours to activate on OpenWeatherMap's free plan.

**Location not working on Android?**
> Make sure you accept location permission when the app asks. If denied permanently, use city search instead.

**iOS location not working?**
> Add to `ios/Runner/Info.plist`:
> ```xml
> <key>NSLocationWhenInUseUsageDescription</key>
> <string>SkyWatch needs your location to show local weather.</string>
> ```

---

## 📱 Screenshots

The app shows:
1. **Search Prompt** — on first launch with GPS/search options
2. **Loading State** — while fetching
3. **Weather View** — city, temperature, condition, 6 detail cards, 5-day forecast
4. **Error State** — with retry options

---

Built with ❤️ using Flutter + OpenWeatherMap API
