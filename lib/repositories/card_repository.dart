import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../models/card_entity.dart';

class CardRepository {
  Future<Database> get _db async => await AppDatabase.instance.db;

  Future<List<CardEntity>> getAllCards() async {
    final db = await _db;
    final rows = await db.query('cards', orderBy: 'name ASC');
    return rows.map((e) => CardEntity.fromMap(e)).toList();
  }

  Future<List<CardEntity>> getCardsByFolder(int folderId) async {
    final db = await _db;
    final rows = await db.query('cards',
        where: 'folderId = ?', whereArgs: [folderId], orderBy: 'id DESC');
    return rows.map((e) => CardEntity.fromMap(e)).toList();
  }

  Future<List<CardEntity>> getUnassignedCards() async {
    final db = await _db;
    final rows = await db.query('cards', where: 'folderId IS NULL');
    return rows.map((e) => CardEntity.fromMap(e)).toList();
  }

  Future<List<CardEntity>> getUnassignedBySuit(String suit) async {
    final db = await _db;
    final rows = await db.query('cards',
        where: 'folderId IS NULL AND suit = ?', whereArgs: [suit]);
    return rows.map((e) => CardEntity.fromMap(e)).toList();
  }

  Future<int> insertCard(CardEntity card) async {
    final db = await _db;
    return db.insert('cards', card.toMap());
  }

  Future<int> updateCard(CardEntity card) async {
    final db = await _db;
    return db
        .update('cards', card.toMap(), where: 'id = ?', whereArgs: [card.id]);
  }

  Future<int> deleteCard(int id) async {
    final db = await _db;
    return db.delete('cards', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countByFolder(int folderId) async {
    final db = await _db;
    final res = await db.rawQuery(
        'SELECT COUNT(*) as c FROM cards WHERE folderId = ?', [folderId]);
    return Sqflite.firstIntValue(res) ?? 0;
  }
}
