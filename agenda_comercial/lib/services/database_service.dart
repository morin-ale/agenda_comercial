import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    databaseFactory = databaseFactoryFfiWeb;
    final path = join(await getDatabasesPath(), 'agenda.db');
    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE contactos(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre TEXT, empresa TEXT, telefono TEXT,
          email TEXT, notas TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE eventos(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          titulo TEXT, descripcion TEXT,
          fecha TEXT, hora TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE notas(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          titulo TEXT, contenido TEXT,
          fecha TEXT, color INTEGER
        )
      ''');
    });
  }

  static Future<int> insertContacto(Map<String, dynamic> c) async =>
      (await database).insert('contactos', c);
  static Future<List<Map<String, dynamic>>> getContactos() async =>
      (await database).query('contactos', orderBy: 'nombre ASC');
  static Future<int> updateContacto(Map<String, dynamic> c) async =>
      (await database).update('contactos', c, where: 'id = ?', whereArgs: [c['id']]);
  static Future<int> deleteContacto(int id) async =>
      (await database).delete('contactos', where: 'id = ?', whereArgs: [id]);

  static Future<int> insertEvento(Map<String, dynamic> e) async =>
      (await database).insert('eventos', e);
  static Future<List<Map<String, dynamic>>> getEventos() async =>
      (await database).query('eventos', orderBy: 'fecha ASC');
  static Future<int> deleteEvento(int id) async =>
      (await database).delete('eventos', where: 'id = ?', whereArgs: [id]);

  static Future<int> insertNota(Map<String, dynamic> n) async =>
      (await database).insert('notas', n);
  static Future<List<Map<String, dynamic>>> getNotas() async =>
      (await database).query('notas', orderBy: 'fecha DESC');
  static Future<int> deleteNota(int id) async =>
      (await database).delete('notas', where: 'id = ?', whereArgs: [id]);
}
