import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();

  static Database? _db;
  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final databasePath = await getDatabasesPath();
    // Change filename to reseed: e.g., 'card_organizer_assets_v2.db'
    final path = join(databasePath, 'card_organizer_assets.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        previewImage TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        suit TEXT NOT NULL,
        imageUrl TEXT,
        imageBytes TEXT,
        folderId INTEGER,
        createdAt TEXT NOT NULL,
        FOREIGN KEY(folderId) REFERENCES folders(id) ON DELETE CASCADE
      )
    ''');

    final now = DateTime.now().toIso8601String();
    final suits = ['Hearts', 'Spades', 'Diamonds', 'Clubs'];

    // Seed folders
    for (final s in suits) {
      await db.insert('folders', {
        'name': s,
        'previewImage': null,
        'createdAt': now,
      });
    }

    // Seed 24 cards (A..6 per suit) from assets:
    // First 3 (1..3) assigned to each suit folder; 4..6 unassigned for Add flow.
    final ranks = ['A', '2', '3', '4', '5', '6'];
    for (final s in suits) {
      final folderRows = await db.query('folders',
          where: 'name = ?', whereArgs: [s], limit: 1);
      final folderId = folderRows.first['id'] as int;

      for (var i = 0; i < ranks.length; i++) {
        final rank = ranks[i];
        final filename = (i + 1).toString(); // 1..6
        final isAssigned = i < 3; // 1..3 assigned
        await db.insert('cards', {
          'name': '$rank of $s',
          'suit': s,
          'imageUrl': 'assets/images/${s.toLowerCase()}/$filename.png',
          'imageBytes': null,
          'folderId': isAssigned ? folderId : null,
          'createdAt': now,
        });
      }

      // folder preview = first assigned card
      await db.update(
        'folders',
        {'previewImage': 'assets/images/${s.toLowerCase()}/1.png'},
        where: 'id = ?',
        whereArgs: [folderId],
      );
    }
  }
}
