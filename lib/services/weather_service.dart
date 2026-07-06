import 'package:http/http.dart' as http;
import 'dart:convert';

class WeatherService {
  // یہاں اپنی OpenWeatherMap API key ڈالیں
  static const String _apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  static Future<Map<String, dynamic>> getWeather(double lat, double lng) async {
    try {
      final response = await http.get(
          Uri.parse('$_baseUrl?lat=$lat&lon=$lng&appid=$_apiKey&units=metric'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final temp = data['main']['temp'];
        final condition = data['weather'][0]['main'];
        final icon = _getWeatherIcon(data['weather'][0]['icon']);

        return {
          'temperature': '${temp.round()}°C',
          'condition': condition,
          'icon': icon,
          'humidity': data['main']['humidity'],
          'windSpeed': data['wind']['speed'],
        };
      } else {
        return _getMockWeather();
      }
    } catch (e) {
      print('Error fetching weather: $e');
      return _getMockWeather();
    }
  }

  static String _getWeatherIcon(String iconCode) {
    switch (iconCode) {
      case '01d':
        return '☀️';
      case '01n':
        return '🌙';
      case '02d':
      case '02n':
        return '⛅';
      case '03d':
      case '03n':
        return '☁️';
      case '04d':
      case '04n':
        return '☁️';
      case '09d':
      case '09n':
        return '🌧️';
      case '10d':
      case '10n':
        return '🌦️';
      case '11d':
      case '11n':
        return '⛈️';
      case '13d':
      case '13n':
        return '❄️';
      case '50d':
      case '50n':
        return '🌫️';
      default:
        return '☀️';
    }
  }

  static Map<String, dynamic> _getMockWeather() {
    return {
      'temperature': '25°C',
      'condition': 'Sunny',
      'icon': '☀️',
      'humidity': 65,
      'windSpeed': 12,
    };
  }
}
