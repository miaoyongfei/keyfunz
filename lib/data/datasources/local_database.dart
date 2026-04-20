import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class LocalDatabase {
  static const String _databaseName = 'keyfunz.db';
  static const int _databaseVersion = 1;

  Database? _database;
  bool _codesSeeded = false;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<void> init() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await database;
    await _seedInvitationCodesIfNeeded();
  }

  Future<void> _seedInvitationCodesIfNeeded() async {
    if (_codesSeeded) return;

    final db = await database;

    // Check if codes are already seeded
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM invitation_codes');
    final count = result.first['count'] as int;

    if (count == 0) {
      // Seed the codes from asset file
      try {
        final String content = await rootBundle.loadString('assets/data/invitation_codes.txt');
        final lines = content.split('\n');

        final batch = db.batch();
        for (final line in lines) {
          final code = line.trim();
          if (code.isNotEmpty) {
            batch.insert('invitation_codes', {
              'code': code,
              'used': 0,
            });
          }
        }
        await batch.commit(noResult: true);
        _codesSeeded = true;
      } catch (e) {
        // If asset loading fails, codes won't be seeded
        debugPrint('Failed to seed invitation codes: $e');
      }
    } else {
      _codesSeeded = true;
    }
  }

  Future<Database> _initDatabase() async {
    final Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final String path = join(documentsDirectory.path, _databaseName);

    return await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE invitation_codes (
        code TEXT PRIMARY KEY,
        used INTEGER DEFAULT 0,
        used_by_user_id INTEGER,
        used_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phone TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE characters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        bio TEXT,
        avatar_id INTEGER NOT NULL,
        theme_id TEXT NOT NULL DEFAULT 'default',
        title TEXT,
        avatar_frame TEXT,
        has_seen_guide INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character_id INTEGER NOT NULL,
        module_type TEXT NOT NULL,
        level INTEGER NOT NULL,
        unlocked INTEGER DEFAULT 0,
        completed INTEGER DEFAULT 0,
        best_score INTEGER DEFAULT 0,
        best_wpm INTEGER DEFAULT 0,
        best_accuracy REAL DEFAULT 0,
        total_key_count INTEGER DEFAULT 0,
        total_char_count INTEGER DEFAULT 0,
        total_time_ms INTEGER DEFAULT 0,
        attempt_count INTEGER DEFAULT 0,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE,
        UNIQUE(character_id, module_type, level)
      )
    ''');

    await db.execute('''
      CREATE TABLE character_points (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character_id INTEGER NOT NULL UNIQUE,
        total_points INTEGER DEFAULT 0,
        current_points INTEGER DEFAULT 0,
        total_badges INTEGER DEFAULT 0,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE character_badges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character_id INTEGER NOT NULL,
        badge_id TEXT NOT NULL,
        badge_name TEXT NOT NULL,
        theme TEXT NOT NULL,
        rarity TEXT NOT NULL,
        unlocked INTEGER DEFAULT 0,
        unlocked_at TEXT,
        FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE,
        UNIQUE(character_id, badge_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE points_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character_id INTEGER NOT NULL,
        points INTEGER NOT NULL,
        reason TEXT NOT NULL,
        source_type TEXT,
        source_id TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE level_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character_id INTEGER NOT NULL,
        module_type TEXT NOT NULL,
        level INTEGER NOT NULL,
        score INTEGER NOT NULL,
        wpm INTEGER NOT NULL,
        accuracy REAL NOT NULL,
        key_count INTEGER NOT NULL,
        char_count INTEGER NOT NULL,
        time_ms INTEGER NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE character_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character_id INTEGER NOT NULL UNIQUE,
        last_module_type TEXT,
        last_level INTEGER,
        last_visited_at TEXT,
        sound_enabled INTEGER DEFAULT 1,
        sound_volume INTEGER DEFAULT 8,
        FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character_id INTEGER NOT NULL,
        task_id TEXT NOT NULL,
        dynamic_target INTEGER,
        progress INTEGER DEFAULT 0,
        completed INTEGER DEFAULT 0,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE,
        UNIQUE(character_id, task_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE sign_in_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character_id INTEGER NOT NULL,
        sign_in_date TEXT NOT NULL,
        week_streak_days INTEGER DEFAULT 0,
        week_cumulative INTEGER DEFAULT 0,
        reward INTEGER DEFAULT 0,
        FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE,
        UNIQUE(character_id, sign_in_date)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle future migrations here
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
