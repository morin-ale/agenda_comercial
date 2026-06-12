import 'dart:convert';
import 'package:http/http.dart' as http;

class ClimaService {
  // Registrate gratis en openweathermap.org y pon tu API key aqui
  static const String _apiKey = 'TU_API_KEY_AQUI';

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
