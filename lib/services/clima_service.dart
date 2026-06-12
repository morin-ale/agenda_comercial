import 'dart:convert';
import 'package:http/http.dart' as http;

class ClimaService {
  static const String _apiKey = '507ad39e640594d906915b172afda4a5';

  static Future<Map<String, dynamic>?> obtenerClimaPorCiudad(String ciudad) async {
    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
        '?q=$ciudad&appid=$_apiKey&units=metric&lang=es',
      );
      final response = await http.get(url);
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (_) {}
    return null;
  }
}
