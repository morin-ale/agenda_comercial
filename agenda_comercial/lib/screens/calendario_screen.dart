import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/database_service.dart';

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key});

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Map<String, dynamic>> _eventos = [];
  List<Map<String, dynamic>> _eventosDia = [];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _cargarEventos();
  }

  Future<void> _cargarEventos() async {
    final data = await DatabaseService.getEventos();
    setState(() {
      _eventos = data;
      _filtrarEventosDia(_selectedDay!);
    });
  }

  void _filtrarEventosDia(DateTime dia) {
    final fechaStr = dia.toIso8601String().split('T')[0];
    setState(() {
      _eventosDia = _eventos.where((e) => e['fecha'] == fechaStr).toList();
    });
  }

  List<dynamic> _getEventosParaDia(DateTime dia) {
    final fechaStr = dia.toIso8601String().split('T')[0];
    return _eventos.where((e) => e['fecha'] == fechaStr).toList();
  }

  void _mostrarFormulario() {
    final tituloCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final horaCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Nuevo Evento',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: tituloCtrl,
                decoration: const InputDecoration(labelText: 'Título *', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
                maxLines: 2),
            const SizedBox(height: 10),
            TextField(controller: horaCtrl,
                decoration: const InputDecoration(labelText: 'Hora (ej. 10:00)', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (tituloCtrl.text.isEmpty) return;
                  await DatabaseService.insertEvento({
                    'titulo': tituloCtrl.text,
                    'descripcion': descCtrl.text,
                    'fecha': _selectedDay!.toIso8601String().split('T')[0],
                    'hora': horaCtrl.text,
                  });
                  Navigator.pop(context);
                  _cargarEventos();
                },
                child: const Text('Guardar Evento'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getEventosParaDia,
            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(
                  color: Color(0xFF1A237E), shape: BoxShape.circle),
              todayDecoration: BoxDecoration(
                  color: Color(0xFF7986CB), shape: BoxShape.circle),
              markerDecoration: BoxDecoration(
                  color: Colors.orange, shape: BoxShape.circle),
            ),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
              _filtrarEventosDia(selected);
            },
          ),
          const Divider(),
          Expanded(
            child: _eventosDia.isEmpty
                ? const Center(child: Text('No hay eventos este día'))
                : ListView.builder(
                    itemCount: _eventosDia.length,
                    itemBuilder: (context, index) {
                      final e = _eventosDia[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        child: ListTile(
                          leading: const Icon(Icons.event,
                              color: Color(0xFF1A237E)),
                          title: Text(e['titulo'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              '${e['hora'] ?? ''}\n${e['descripcion'] ?? ''}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await DatabaseService.deleteEvento(e['id']);
                              _cargarEventos();
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        onPressed: _mostrarFormulario,
        child: const Icon(Icons.add),
      ),
    );
  }
}
