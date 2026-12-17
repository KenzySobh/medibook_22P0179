import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';

class SqfliteAppointmentStore implements AppointmentStore {
  SqfliteAppointmentStore({DatabaseFactory? factory, String? path})
    : _factory = factory,
      _path = path;

  static const String table = 'appointments';
  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _db;

  Future<Database> get _database => _db ??= _open(); // open once, reuse

  Future<Database> _open() async {
    final f = _factory ?? databaseFactory;
    final dbPath = _path ?? p.join(await f.getDatabasesPath(), 'medibook.db');
    return f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $table (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              doctorId INTEGER,
              doctorName TEXT,
              patientName TEXT,
              phone TEXT,
              date TEXT,
              time TEXT,
              userEmail TEXT
            )
          ''');
        },
      ),
    );
  }

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await _database;
    final values = appointment.toMap()
      ..remove('id'); // let the database assign the id
    return db.insert(table, values);
  }

  @override
  Future<List<Appointment>> getAll() async {
    final db = await _database;
    final order = sortNewestFirst
        ? 'date DESC, time DESC'
        : 'date ASC, time ASC';
    final rows = await db.query(table, orderBy: order);
    return rows.map(Appointment.fromMap).toList();
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> close() async {
    final opening = _db;
    _db = null;
    if (opening != null) await (await opening).close();
  }
}
