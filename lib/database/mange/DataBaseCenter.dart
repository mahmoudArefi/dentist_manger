
import 'package:path/path.dart';
import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DataBaseCenter {
  static final DataBaseCenter _instance = DataBaseCenter._internal();
  static Database? _database;

  // Private constructor
  DataBaseCenter._internal();

  // Singleton instance getter
  factory DataBaseCenter() {
     // _instance.deleteDatabaseFile();
    return _instance;
  }

  Future<void> deleteDatabaseFile() async {
    String path = await getDatabasesPath();
    String dbPath = join(path, 'my_database.db');
    print('Database path: $dbPath');
    await deleteDatabase(dbPath);
    _database = null;
    print('hiiiiiiiiiiiiiii');
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    print('Initializing database');

    // Ensure FFI factory is set

      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;


    String path = await getDatabasesPath();
    String dbPath = join(path, 'my_database.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    print('Creating tables');
    await db.execute('''
      CREATE TABLE patient (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        age INTEGER,
        gender TEXT,
        contact TEXT,
        total_cost REAL,
        note TEXT,
        user_image_path TEXT,
        next_appointment TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE appointment (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        patient_id INTEGER NOT NULL,
        note TEXT,
        FOREIGN KEY (patient_id) REFERENCES patient (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE payment (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        amount REAL NOT NULL,
        patient_id INTEGER NOT NULL,
        FOREIGN KEY (patient_id) REFERENCES patient (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
    CREATE TABLE colors (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      color_code TEXT NOT NULL,
      description TEXT
    )
  ''');

    await db.execute('''
  CREATE TABLE static_states (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    description TEXT,
    active BOOLEAN DEFAULT 1,
    color_code TEXT NOT NULL -- String instead of foreign key
  )
''');




    await db.execute('''
      CREATE TABLE medical_condition (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        state_id INTEGER NOT NULL,
        patient_id INTEGER NOT NULL,
        description TEXT,
        tooth_rank INTEGER,
        FOREIGN KEY (state_id) REFERENCES static_states (id) ON DELETE CASCADE,
        FOREIGN KEY (patient_id) REFERENCES patient (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE medical_image (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER NOT NULL,
        image_path TEXT NOT NULL,
        FOREIGN KEY (patient_id) REFERENCES patient (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
    CREATE TABLE tooth_color (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      color_id INTEGER NOT NULL,
      patient_id INTEGER NOT NULL,
      tooth_rank INTEGER,
      FOREIGN KEY (color_id) REFERENCES colors(id) ON DELETE CASCADE,
      FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE
    )
  ''');



  }


  /// Backs up the database file to the specified [backupPath].
  Future<void> backupDatabase(String backupPath) async {
    try {
      // Get the default databases directory.
      final databasesPath = await getDatabasesPath();
      final dbPath = join(databasesPath, 'my_database.db');
      final dbFile = File(dbPath);

      // Ensure the backup directory exists.
      final backupFile = File(backupPath);
      final backupDirectory = backupFile.parent;
      if (!await backupDirectory.exists()) {
        await backupDirectory.create(recursive: true);
      }

      // Check if the original database file exists.
      if (await dbFile.exists()) {
        // Copy the database file to the backup path.
        await dbFile.copy(backupPath);
        print('Database backed up to: $backupPath');
      } else {
        print('No database found to back up at: $dbPath');
      }
    } catch (e) {
      print('Backup failed: $e');
    }
  }

  /// Restores the database file from the specified [backupPath].
  Future<void> restoreDatabase(String backupPath) async {
    try {
      // Get the default databases directory.
      final databasesPath = await getDatabasesPath();
      final dbPath = join(databasesPath, 'my_database.db');
      final backupFile = File(backupPath);

      // Check if the backup file exists.
      if (await backupFile.exists()) {
        // Optionally, close any open database connections here before deletion.

        // Delete the existing database.
        await deleteDatabase(dbPath);

        // Copy the backup file to the database path.
        await backupFile.copy(dbPath);
        print('Database restored from: $backupPath');
      } else {
        print('No backup file found at: $backupPath');
      }
    } catch (e) {
      print('Restore failed: $e');
    }
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
    }
  }
}
