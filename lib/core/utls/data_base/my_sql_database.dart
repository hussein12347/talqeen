import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqlDatabase;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../const/constant.dart';
import 'crud.dart';

class MySqlDataBase extends CRUD {
  sqlDatabase.Database? _db;

  Future<sqlDatabase.Database?> getDatabase() async {
    if (_db == null || !_db!.isOpen) {
      await _initDatabase();
    }

    return _db;
  }

  Future<void> _initDatabase() async {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      sqlDatabase.databaseFactory = databaseFactoryFfi;
    }

    final databasePath = await sqlDatabase.getDatabasesPath();
    final databaseName = 'quran.db';
    final realDatabasePath = join(databasePath, databaseName);

    const version = 4;

    _db = await sqlDatabase.openDatabase(
      realDatabasePath,
      version: version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
        await _ensureSchema(db);
      },
    );
  }

  Future<void> _onCreate(
    sqlDatabase.Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $kBookmarksTableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        $kSurahNumberColumn INTEGER NOT NULL,
        $kVerseNumberColumn INTEGER NOT NULL,
        $kNoteColumn TEXT,
        $kColorColumn INTEGER NOT NULL,
        $kRecordeColumn TEXT,
        $kCreatedAtColumn TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $kErrorsTableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        $kSurahNumberColumn INTEGER NOT NULL,
        $kVerseNumberColumn INTEGER NOT NULL,
        $kWordIndexColumn INTEGER NOT NULL,
        $kWordTextColumn TEXT NOT NULL,
        $kErrorsDataColumn TEXT NOT NULL,
        $kColorColumn INTEGER NOT NULL DEFAULT 4294922834,
        $kRecordeColumn TEXT,
        $kCreatedAtColumn TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(
    sqlDatabase.Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $kErrorsTableName (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          $kSurahNumberColumn INTEGER NOT NULL,
          $kVerseNumberColumn INTEGER NOT NULL,
          $kWordIndexColumn INTEGER NOT NULL,
          $kWordTextColumn TEXT NOT NULL,
          $kErrorsDataColumn TEXT NOT NULL,
          $kCreatedAtColumn TEXT NOT NULL
        )
      ''');
    }

    await _ensureSchema(db);
  }

  Future<void> _ensureSchema(sqlDatabase.Database db) async {
    await _addColumnIfMissing(
      db: db,
      tableName: kBookmarksTableName,
      columnName: kRecordeColumn,
      columnDefinition: 'TEXT',
    );

    await _addColumnIfMissing(
      db: db,
      tableName: kErrorsTableName,
      columnName: kColorColumn,
      columnDefinition:
          'INTEGER NOT NULL DEFAULT 4294922834',
    );

    await _addColumnIfMissing(
      db: db,
      tableName: kErrorsTableName,
      columnName: kRecordeColumn,
      columnDefinition: 'TEXT',
    );
  }

  Future<void> _addColumnIfMissing({
    required sqlDatabase.Database db,
    required String tableName,
    required String columnName,
    required String columnDefinition,
  }) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info($tableName)',
    );

    final exists = columns.any(
      (column) => column['name'] == columnName,
    );

    if (!exists) {
      await db.execute('''
        ALTER TABLE $tableName
        ADD COLUMN $columnName $columnDefinition
      ''');
    }
  }

  @override
  Future<bool> delete({
    required String tableName,
    required int id,
    required String ColumnIDName,
  }) async {
    final db = await getDatabase();

    final deleted = await db!.delete(
      tableName,
      where: '$ColumnIDName = ?',
      whereArgs: [id],
    );

    return deleted > 0;
  }

  @override
  Future<bool> insert({
    required String tableName,
    required Map<String, dynamic> values,
  }) async {
    final db = await getDatabase();

    try {
      final inserted = await db!.insert(
        tableName,
        values,
      );

      print('DATABASE INSERT ID: $inserted');
      print('DATABASE INSERT TABLE: $tableName');
      print('DATABASE INSERT VALUES: $values');

      return inserted > 0;
    } catch (e, stackTrace) {
      print('DATABASE INSERT ERROR: $e');
      print(stackTrace);

      rethrow;
    }
  }

  Future<int> insertReturnedId({
    required String tableName,
    required Map<String, dynamic> values,
  }) async {
    final db = await getDatabase();

    try {
      final id = await db!.insert(
        tableName,
        values,
      );

      print('DATABASE INSERT ID: $id');
      return id;
    } catch (e, stackTrace) {
      print('DATABASE INSERT ERROR: $e');
      print(stackTrace);

      rethrow;
    }
  }

  @override
  Future<List<Map<String, Object?>>> select({
    required String tableName,
    required String? where,
  }) async {
    final db = await getDatabase();

    if (where == null) {
      return await db!.query(tableName);
    }

    return await db!.query(
      tableName,
      where: where,
    );
  }

  @override
  Future<bool> update({
    required String tableName,
    required String ColumnIDName,
    required int id,
    required Map<String, dynamic> values,
  }) async {
    final db = await getDatabase();

    final updated = await db!.update(
      tableName,
      values,
      where: '$ColumnIDName = ?',
      whereArgs: [id],
    );

    return updated > 0;
  }

  @override
  Future<List<Map<String, Object?>>> selectUsingQuery({
    required String query,
    List<Object?>? arguments,
  }) async {
    final db = await getDatabase();

    return await db!.rawQuery(
      query,
      arguments,
    );
  }
}