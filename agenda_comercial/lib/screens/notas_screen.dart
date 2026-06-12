import 'package:flutter/material.dart';
import '../services/database_service.dart';

class NotasScreen extends StatefulWidget {
  const NotasScreen({super.key});

  @override
  State<NotasScreen> createState() => _NotasScreenState();
}

class _NotasScreenState extends State<NotasScreen> {
  List<Map<String, dynamic>> _notas = [];

  final List<Color> _colores = [
    const Color(0xFFFFF9C4),
    const Color(0xFFB3E5FC),
    const Color(0xFFC8E6C9),
    const Color(0xFFFFCCBC),
    const Color(0xFFE1BEE7),
  ];

  @override
  void initState() {
    super.initState();
    _cargarNotas();
  }

  Future<void> _cargarNotas() async {
    final data = await DatabaseService.getNotas();
    setState(() => _notas = data);
  }

  void _mostrarFormulario() {
    final tituloCtrl = TextEditingController();
    final contenidoCtrl = TextEditingController();
    int colorSeleccionado = 0xFFFFF9C4;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Nueva Nota',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(controller: tituloCtrl,
                  decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: contenidoCtrl,
                  decoration: const InputDecoration(labelText: 'Contenido *', border: OutlineInputBorder()),
                  maxLines: 4),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Color: '),
                  ..._colores.map((c) => GestureDetector(
                    onTap: () => setModalState(() => colorSeleccionado = c.value),
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorSeleccionado == c.value
                              ? Colors.black
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (contenidoCtrl.text.isEmpty) return;
                    await DatabaseService.insertNota({
                      'titulo': tituloCtrl.text,
                      'contenido': contenidoCtrl.text,
                      'fecha': DateTime.now().toIso8601String().split('T')[0],
                      'color': colorSeleccionado,
                    });
                    Navigator.pop(context);
                    _cargarNotas();
                  },
                  child: const Text('Guardar Nota'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _notas.isEmpty
          ? const Center(
              child: Text('No hay notas.\nToca + para agregar una.',
                  textAlign: TextAlign.center))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
              ),
              itemCount: _notas.length,
              itemBuilder: (context, index) {
                final n = _notas[index];
                return Card(
                  color: Color(n['color'] ?? 0xFFFFF9C4),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                n['titulo'] ?? '',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                await DatabaseService.deleteNota(n['id']);
                                _cargarNotas();
                              },
                              child: const Icon(Icons.close, size: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Text(n['contenido'] ?? '',
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.fade),
                        ),
                        Text(n['fecha'] ?? '',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.black54)),
                      ],
                    ),
                  ),
                );
              },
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
