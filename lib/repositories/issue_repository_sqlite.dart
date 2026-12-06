import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/issue.dart';
import '../models/issue_event.dart';
import '../utils/database_helper.dart';
import 'issue_repository.dart';

class IssueRepositorySqlite implements IssueRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  @override
  Future<List<Issue>> ambilSemua() async {
    final db = await _dbHelper.database;
    final issueMaps = await db.query('issues', orderBy: 'created_at DESC');
    final eventMaps = await db.query('issue_events', orderBy: 'created_at ASC');

    final riwayatPerIssue = <String, List<IssueEvent>>{};
    for (final e in eventMaps) {
      final issueId = e['issue_id'].toString();
      riwayatPerIssue.putIfAbsent(issueId, () => []).add(_keEvent(e));
    }

    return issueMaps.map((map) {
      final riwayat = riwayatPerIssue[map['id'].toString()] ?? [];
      return Issue.fromMap(map, riwayat: riwayat);
    }).toList();
  }

  @override
  Future<List<Issue>> ambilPending() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'issues',
      where: 'sync_status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );
    return maps.map((m) => Issue.fromMap(m)).toList();
  }

  @override
  Future<void> tambah(Issue issue) async {
    final db = await _dbHelper.database;
    await db.insert('issues', issue.toMap());
    for (final event in issue.riwayat) {
      await _simpanEvent(db, issue, event, 'lokal');
    }
  }

  @override
  Future<void> tandaiTerkirim(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      'issues',
      {'sync_status': 'synced'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> hapus(String id) async {
    final db = await _dbHelper.database;
    await db.delete('issue_events', where: 'issue_id = ?', whereArgs: [id]);
    await db.delete('issues', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> simpanDariServer(List<Issue> dariServer) async {
    final db = await _dbHelper.database;
    final idServer = dariServer.map((i) => i.id).toSet();

    await db.transaction((txn) async {
      final lokal = await txn.query('issues', columns: ['id', 'sync_status']);
      for (final baris in lokal) {
        final id = baris['id'].toString();
        final pending = baris['sync_status'] == 'pending';
        if (!pending && !idServer.contains(id)) {
          await txn.delete('issue_events', where: 'issue_id = ?', whereArgs: [id]);
          await txn.delete('issues', where: 'id = ?', whereArgs: [id]);
        }
      }

      for (final issue in dariServer) {
        final ada = await txn.query(
          'issues',
          columns: ['sync_status'],
          where: 'id = ?',
          whereArgs: [issue.id],
        );
        if (ada.isNotEmpty && ada.first['sync_status'] == 'pending') continue;

        await txn.insert(
          'issues',
          issue.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await txn.delete('issue_events',
            where: 'issue_id = ?', whereArgs: [issue.id]);
        for (final event in issue.riwayat) {
          await _simpanEvent(txn, issue, event, 'synced');
        }
      }
    });
  }

  @override
  Future<void> hapusSemua() async {
    await _dbHelper.hapusSemua();
  }

  Future<void> _simpanEvent(
    DatabaseExecutor db,
    Issue issue,
    IssueEvent event,
    String statusSinkron,
  ) async {
    await db.insert('issue_events', {
      'id': _uuid.v4(),
      'issue_id': issue.id,
      'actor_id': issue.reporterId,
      'actor_name': event.oleh,
      'status': event.status,
      'note': event.catatan,
      'created_at': event.waktu.toUtc().toIso8601String(),
      'sync_status': statusSinkron,
    });
  }

  IssueEvent _keEvent(Map<String, Object?> e) {
    return IssueEvent(
      status: e['status'].toString(),
      catatan: e['note']?.toString() ?? '-',
      oleh: e['actor_name'].toString(),
      waktu: DateTime.parse(e['created_at'].toString()).toLocal(),
    );
  }
}
