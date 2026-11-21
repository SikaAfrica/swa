import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'swa_offline_service.dart';

/// Source de données locale pour SWA satellite
/// Utilise SwaOfflineService pour le stockage SQLite
class SwaLocalDatasource {
  final SwaOfflineService _offlineService = SwaOfflineService();

  Future<void> initialize() async {
    await _offlineService.init();
  }

  // ==================== PROPRIÉTÉS ====================

  Future<void> saveProperties(List<Map<String, dynamic>> properties) async {
    final db = await _offlineService.database;
    if (db == null) return;
    final batch = db.batch();

    for (final property in properties) {
      batch.insert(
        'cached_data',
        {
          'id': '${property['id']}_property',
          'entity_type': 'property',
          'entity_id': property['id']?.toString() ?? '',
          'data': jsonEncode(property),
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'expires_at': DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedProperties() async {
    final db = await _offlineService.database;
    if (db == null) return [];
    final result = await db.query(
      'cached_data',
      where: 'entity_type = ?',
      whereArgs: ['property'],
      orderBy: 'timestamp DESC',
    );
    return result.map((row) => jsonDecode(row['data'] as String) as Map<String, dynamic>).toList();
  }

  // ==================== PARTENAIRES ====================

  Future<void> savePartners(List<Map<String, dynamic>> partners) async {
    final db = await _offlineService.database;
    if (db == null) return;
    final batch = db.batch();

    for (final partner in partners) {
      batch.insert(
        'cached_data',
        {
          'id': '${partner['id']}_partner',
          'entity_type': 'partner',
          'entity_id': partner['id']?.toString() ?? '',
          'data': jsonEncode(partner),
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'expires_at': DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedPartners() async {
    final db = await _offlineService.database;
    if (db == null) return [];
    final result = await db.query(
      'cached_data',
      where: 'entity_type = ?',
      whereArgs: ['partner'],
      orderBy: 'timestamp DESC',
    );
    return result.map((row) => jsonDecode(row['data'] as String) as Map<String, dynamic>).toList();
  }

  // ==================== VISITES ====================

  Future<void> saveVisits(List<Map<String, dynamic>> visits) async {
    final db = await _offlineService.database;
    if (db == null) return;
    final batch = db.batch();

    for (final visit in visits) {
      batch.insert(
        'cached_data',
        {
          'id': '${visit['id']}_visit',
          'entity_type': 'visit',
          'entity_id': visit['id']?.toString() ?? '',
          'data': jsonEncode(visit),
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'expires_at': DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedVisits() async {
    final db = await _offlineService.database;
    if (db == null) return [];
    final result = await db.query(
      'cached_data',
      where: 'entity_type = ?',
      whereArgs: ['visit'],
      orderBy: 'timestamp DESC',
    );
    return result.map((row) => jsonDecode(row['data'] as String) as Map<String, dynamic>).toList();
  }

  // ==================== CONTRATS ====================

  Future<void> saveContracts(List<Map<String, dynamic>> contracts) async {
    final db = await _offlineService.database;
    if (db == null) return;
    final batch = db.batch();

    for (final contract in contracts) {
      batch.insert(
        'cached_data',
        {
          'id': '${contract['id']}_contract',
          'entity_type': 'contract',
          'entity_id': contract['id']?.toString() ?? '',
          'data': jsonEncode(contract),
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'expires_at': DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedContracts() async {
    final db = await _offlineService.database;
    if (db == null) return [];
    final result = await db.query(
      'cached_data',
      where: 'entity_type = ?',
      whereArgs: ['contract'],
      orderBy: 'timestamp DESC',
    );
    return result.map((row) => jsonDecode(row['data'] as String) as Map<String, dynamic>).toList();
  }

  Future<void> clearCache() async {
    final db = await _offlineService.database;
    if (db == null) return;
    await db.delete('cached_data');
  }
}
