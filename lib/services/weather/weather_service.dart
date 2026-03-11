import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/weather/domain/weather_model.dart';

final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService();
});

class WeatherService {
  Future<WeatherModel> getWeather(double lat, double long) async {
    // Mock API call
    await Future.delayed(const Duration(milliseconds: 500));
    return WeatherModel(
      temp: 28.5,
      condition: 'Sunny',
      rainfallChance: 10,
      riskLevel: 'Low',
      date: DateTime.now(),
    );
  }
}
