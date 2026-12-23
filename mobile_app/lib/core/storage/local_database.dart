import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../data/models/panorama_project.dart';
import 'local_storage_service.dart';

/// Local SQLite database for gallery projects and stitching history.
class LocalDatabase {
  static LocalDatabase? _instance;
  Database? _db;

  LocalDatabase._();

  factory LocalDatabase() => _instance ??= LocalDatabase._();

  bool get isOpen => _db != null;

  Future<void> init() async {
    if (_db != null) return;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'panorama.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            resolution_label TEXT NOT NULL,
            dimensions TEXT NOT NULL,
            frame_count INTEGER NOT NULL,
            keypoints INTEGER NOT NULL,
            processing_seconds REAL NOT NULL,
            created_at TEXT NOT NULL,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            mode TEXT NOT NULL,
            image_url TEXT,
            local_path TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            record TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    await _importLegacyData();
  }

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('LocalDatabase.init() was not called');
    }
    return db;
  }

  /// Moves old SharedPreferences projects/history into SQLite once.
  Future<void> _importLegacyData() async {
    final storage = LocalStorageService();
    if (!storage.isReady) return;
    final legacyProjects = storage.prefs.getString('gallery_projects');
    final legacyHistory = storage.prefs.getString('stitching_history');
    var imported = false;
    try {
      if (legacyProjects != null) {
        final list = jsonDecode(legacyProjects) as List;
        for (final raw in list) {
          final map = Map<String, dynamic>.from(raw as Map);
          final project = PanoramaProject.fromJson(map);
          // Only migrate real stitched projects; drop old demo samples.
          if (project.imageUrl == null || project.imageUrl!.isEmpty) continue;
          final localPath = map['localPath'] as String?;
          await insertProject(project.copyWith(localPath: localPath));
        }
        imported = true;
      }
      if (legacyHistory != null) {
        final list = jsonDecode(legacyHistory) as List;
        for (final raw in list.reversed) {
          final map = Map<String, dynamic>.from(raw as Map);
          await insertHistory(map);
        }
        imported = true;
      }
    } catch (_) {
      // Corrupt legacy data is ignored; the new database starts clean.
    }
    if (imported) {
      await storage.prefs.remove('gallery_projects');
      await storage.prefs.remove('stitching_history');
      await storage.prefs.remove('last_panorama');
    }
  }

  Future<List<PanoramaProject>> getProjects() async {
    final rows = await _database.query('projects', orderBy: 'created_at DESC');
    return rows.map(_projectFromRow).toList();
  }

  Future<void> insertProject(PanoramaProject project) async {
    await _database.insert(
      'projects',
      _projectToRow(project),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteProject(String id) async {
    await _database.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleFavorite(String id) async {
    final rows = await _database.query(
      'projects',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;
    final project = _projectFromRow(rows.first);
    await insertProject(project.copyWith(isFavorite: !project.isFavorite));
  }

  Map<String, dynamic> _projectToRow(PanoramaProject project) => {
        'id': project.id,
        'title': project.title,
        'resolution_label': project.resolutionLabel,
        'dimensions': project.dimensions,
        'frame_count': project.frameCount,
        'keypoints': project.keypoints,
        'processing_seconds': project.processingSeconds,
        'created_at': project.createdAt.toIso8601String(),
        'is_favorite': project.isFavorite ? 1 : 0,
        'mode': project.mode.name,
        'image_url': project.imageUrl,
        'local_path': project.localPath,
      };

  PanoramaProject _projectFromRow(Map<String, Object?> row) {
    return PanoramaProject.fromJson({
      'id': row['id'] as String,
      'title': row['title'] as String? ?? 'Untitled Panorama',
      'resolutionLabel': row['resolution_label'] as String? ?? 'HD',
      'dimensions': row['dimensions'] as String? ?? '—',
      'frameCount': (row['frame_count'] as num?)?.toInt() ?? 0,
      'keypoints': (row['keypoints'] as num?)?.toInt() ?? 0,
      'processingSeconds': (row['processing_seconds'] as num?)?.toDouble() ?? 0,
      'createdAt': row['created_at'] as String?,
      'isFavorite': (row['is_favorite'] as num?)?.toInt() == 1,
      'mode': row['mode'] as String?,
      'imageUrl': row['image_url'] as String?,
      'localPath': row['local_path'] as String?,
    });
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final rows = await _database.query('history', orderBy: 'id DESC');
    final result = <Map<String, dynamic>>[];
    for (final row in rows) {
      try {
        final record = Map<String, dynamic>.from(
          jsonDecode(row['record'] as String) as Map,
        );
        record['_row_id'] = row['id'];
        result.add(record);
      } catch (_) {
        // Skip corrupt rows.
      }
    }
    return result;
  }

  Future<void> insertHistory(Map<String, dynamic> record) async {
    final clean = Map<String, dynamic>.from(record)..remove('_row_id');
    await _database.insert('history', {
      'record': jsonEncode(clean),
      'created_at':
          record['timestamp']?.toString() ?? DateTime.now().toIso8601String(),
    });
  }

  Future<void> clearHistory() async {
    await _database.delete('history');
  }

  Future<void> deleteHistory(int id) async {
    await _database.delete('history', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getProjectCount() async {
    final result = await _database.rawQuery('SELECT COUNT(*) AS c FROM projects');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getHistoryCount() async {
    final result = await _database.rawQuery('SELECT COUNT(*) AS c FROM history');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Size in bytes of the on-device SQLite database files.
  Future<int> getDatabaseSizeBytes() async {
    try {
      final dir = await getDatabasesPath();
      final base = p.join(dir, 'panorama.db');
      var total = 0;
      for (final suffix in ['', '-wal', '-shm', '-journal']) {
        final file = File('$base$suffix');
        if (await file.exists()) total += await file.length();
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  /// Deletes everything stored in the local database.
  Future<void> clearAll() async {
    await _database.delete('projects');
    await _database.delete('history');
  }
}
