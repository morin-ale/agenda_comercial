import 'package:flutter/material.dart';
import '../services/database_service.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  List<Map<String, dynamic>> _contactos = [];

  @override
  void initState() {
    super.initState();
    _cargarContactos();
  }

  Future<void> _cargarContactos() async {
    final data = await DatabaseService.getContactos();
    setState(() => _contactos = data);
  }

  void _mostrarFormulario({Map<String, dynamic>? contacto}) {
    final nombreCtrl = TextEditingController(text: contacto?['nombre'] ?? '');
    final empresaCtrl = TextEditingController(text: contacto?['empresa'] ?? '');
    final telefonoCtrl = TextEditingController(text: contacto?['telefono'] ?? '');
    final emailCtrl = TextEditingController(text: contacto?['email'] ?? '');
    final notasCtrl = TextEditingController(text: contacto?['notas'] ?? '');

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
            Text(contacto == null ? 'Nuevo Contacto' : 'Editar Contacto',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre *', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: empresaCtrl, decoration: const InputDecoration(labelText: 'Empresa', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: telefonoCtrl, decoration: const InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
            const SizedBox(height: 10),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()), keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 10),
            TextField(controller: notasCtrl, decoration: const InputDecoration(labelText: 'Notas', border: OutlineInputBorder()), maxLines: 3),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (nombreCtrl.text.isEmpty) return;
                  final data = {
                    'nombre': nombreCtrl.text,
                    'empresa': empresaCtrl.text,
                    'telefono': telefonoCtrl.text,
                    'email': emailCtrl.text,
                    'notas': notasCtrl.text,
                  };
                  if (contacto == null) {
                    await DatabaseService.insertContacto(data);
                  } else {
                    await DatabaseService.updateContacto({...data, 'id': contacto['id']});
                  }
                  Navigator.pop(context);
                  _cargarContactos();
                },
                child: Text(contacto == null ? 'Guardar' : 'Actualizar'),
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
      body: _contactos.isEmpty
          ? const Center(
              child: Text('No hay contactos.\nToca + para agregar uno.',
                  textAlign: TextAlign.center))
          : ListView.builder(
              itemCount: _contactos.length,
              itemBuilder: (context, index) {
                final c = _contactos[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF1A237E),
                      child: Text(
                        (c['nombre'] as String).isNotEmpty
                            ? c['nombre'][0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(c['nombre'],
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${c['empresa'] ?? ''}\n${c['telefono'] ?? ''}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Color(0xFF1A237E)),
                          onPressed: () => _mostrarFormulario(contacto: c),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await DatabaseService.deleteContacto(c['id']);
                            _cargarContactos();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        onPressed: () => _mostrarFormulario(),
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
