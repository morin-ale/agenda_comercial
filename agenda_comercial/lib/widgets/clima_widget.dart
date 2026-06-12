import 'package:flutter/material.dart';
import '../services/clima_service.dart';

class ClimaWidget extends StatefulWidget {
  const ClimaWidget({super.key});

  @override
  State<ClimaWidget> createState() => _ClimaWidgetState();
}

class _ClimaWidgetState extends State<ClimaWidget> {
  String _temp = '--';
  String _icono = '🌤️';
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarClima();
  }

  Future<void> _cargarClima() async {
    final data = await ClimaService.obtenerClimaPorCiudad('Guadalajara');
    if (data != null && mounted) {
      final temp = data['main']['temp'].round();
      final clima = data['weather'][0]['main'];
      setState(() {
        _temp = '$temp°C';
        _icono = _getIcono(clima);
        _cargando = false;
      });
    } else {
      setState(() => _cargando = false);
    }
  }

  String _getIcono(String clima) {
    switch (clima.toLowerCase()) {
      case 'clear': return '☀️';
      case 'clouds': return '☁️';
      case 'rain': return '🌧️';
      case 'thunderstorm': return '⛈️';
      case 'snow': return '❄️';
      default: return '🌤️';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const SizedBox(
        width: 20, height: 20,
        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
      );
    }
    return Row(
      children: [
        Text(_icono, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 4),
        Text(_temp, style: const TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
