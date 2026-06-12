import 'package:flutter/material.dart';
import '../services/database_service.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  List<Map<String, dynamic>> _contactos = [];
  List<Map<String, dynamic>> _contactosFiltrados = [];
  final TextEditingController _busquedaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarContactos();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarContactos() async {
    final data = await DatabaseService.getContactos();
    setState(() {
      _contactos = data;
      _contactosFiltrados = data;
    });
  }

  void _filtrar(String query) {
    setState(() {
      if (query.isEmpty) {
        _contactosFiltrados = _contactos;
      } else {
        final q = query.toLowerCase();
        _contactosFiltrados = _contactos.where((c) {
          return (c['nombre'] ?? '').toLowerCase().contains(q) ||
              (c['empresa'] ?? '').toLowerCase().contains(q) ||
              (c['telefono'] ?? '').toLowerCase().contains(q) ||
              (c['email'] ?? '').toLowerCase().contains(q);
        }).toList();
      }
    });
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

  void _verDetalle(Map<String, dynamic> c) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(c['nombre']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if ((c['empresa'] ?? '').isNotEmpty)
              _detalleRow(Icons.business, c['empresa']),
            if ((c['telefono'] ?? '').isNotEmpty)
              _detalleRow(Icons.phone, c['telefono']),
            if ((c['email'] ?? '').isNotEmpty)
              _detalleRow(Icons.email, c['email']),
            if ((c['notas'] ?? '').isNotEmpty)
              _detalleRow(Icons.note, c['notas']),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _mostrarFormulario(contacto: c);
            },
            child: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  Widget _detalleRow(IconData icon, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF1A237E)),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _busquedaCtrl,
              onChanged: _filtrar,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, empresa, teléfono...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF1A237E)),
                suffixIcon: _busquedaCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          _filtrar('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),
          // Contador de resultados
          if (_busquedaCtrl.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${_contactosFiltrados.length} resultado(s)',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ),
            ),
          // Lista de contactos
          Expanded(
            child: _contactosFiltrados.isEmpty
                ? Center(
                    child: Text(
                      _contactos.isEmpty
                          ? 'No hay contactos.\nToca + para agregar uno.'
                          : 'No se encontraron resultados.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.builder(
                    itemCount: _contactosFiltrados.length,
                    itemBuilder: (context, index) {
                      final c = _contactosFiltrados[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        child: ListTile(
                          onTap: () => _verDetalle(c),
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
          ),
        ],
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