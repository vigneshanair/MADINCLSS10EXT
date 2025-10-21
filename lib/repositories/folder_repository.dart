import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../models/folder.dart';

class FolderRepository {
  Future<Database> get _db async => await AppDatabase.instance.db;

  Future<List<FolderEntity>> getAllFolders() async {
    final db = await _db;
    final rows = await db.query('folders', orderBy: 'name ASC');
    return rows.map((e) => FolderEntity.fromMap(e)).toList();
  }

  Future<FolderEntity?> getFolder(int id) async {
    final db = await _db;
    final rows =
        await db.query('folders', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return FolderEntity.fromMap(rows.first);
  }

  Future<int> insertFolder(FolderEntity folder) async {
    final db = await _db;
    return db.insert('folders', folder.toMap());
  }

  Future<int> updateFolder(FolderEntity folder) async {
    final db = await _db;
    return db.update('folders', folder.toMap(),
        where: 'id = ?', whereArgs: [folder.id]);
  }

  Future<int> deleteFolder(int id) async {
    final db = await _db;
    return db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updatePreviewImage(int folderId, String? imageUrl) async {
    final db = await _db;
    await db.update('folders', {'previewImage': imageUrl},
        where: 'id = ?', whereArgs: [folderId]);
  }

  Future<int> countCards(int folderId) async {
    final db = await _db;
    final res = await db.rawQuery(
        'SELECT COUNT(*) as c FROM cards WHERE folderId = ?', [folderId]);
    return Sqflite.firstIntValue(res) ?? 0;
  }
}
