import 'issue_event.dart';

class Issue {
  final String id;
  final String judul;
  final String deskripsi;
  final String kategori;
  final String prioritas;
  final String namaPelapor;
  final DateTime dibuat;
  final String branchId;
  final String reporterId;
  String status;
  String syncStatus;
  final List<IssueEvent> riwayat;

  Issue({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.kategori,
    required this.prioritas,
    required this.namaPelapor,
    required this.dibuat,
    required this.branchId,
    required this.reporterId,
    this.status = 'Baru',
    this.syncStatus = 'pending',
    List<IssueEvent>? riwayat,
  }) : riwayat = riwayat ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': judul,
      'description': deskripsi,
      'category': kategori,
      'priority': prioritas,
      'reporter_name': namaPelapor,
      'created_at': dibuat.toUtc().toIso8601String(),
      'status': status,
      'branch_id': branchId,
      'reporter_id': reporterId,
      'sync_status': syncStatus,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> keServer() {
    return {
      'id': id,
      'branch_id': branchId,
      'reporter_id': reporterId,
      'reporter_name': namaPelapor,
      'title': judul,
      'description': deskripsi,
      'category': kategori,
      'priority': prioritas,
      'status': status,
      'created_at': dibuat.toUtc().toIso8601String(),
    };
  }

  factory Issue.fromMap(Map<String, dynamic> map, {List<IssueEvent>? riwayat}) {
    return Issue(
      id: map['id'],
      judul: map['title'],
      deskripsi: map['description'] ?? '',
      kategori: map['category'],
      prioritas: map['priority'],
      namaPelapor: map['reporter_name'],
      dibuat: DateTime.parse(map['created_at']).toLocal(),
      status: map['status'],
      branchId: map['branch_id'] ?? '',
      reporterId: map['reporter_id'] ?? '',
      syncStatus: map['sync_status'] ?? 'pending',
      riwayat: riwayat,
    );
  }

  factory Issue.dariServer(Map<String, dynamic> json) {
    final daftarEvent = (json['issue_events'] as List? ?? []).map((e) {
      return IssueEvent(
        status: e['status'] ?? '',
        catatan: e['note'] ?? '-',
        oleh: e['actor_name'] ?? '',
        waktu: DateTime.parse(e['created_at']).toLocal(),
      );
    }).toList();
    daftarEvent.sort((a, b) => a.waktu.compareTo(b.waktu));

    return Issue(
      id: json['id'],
      judul: json['title'],
      deskripsi: json['description'] ?? '',
      kategori: json['category'],
      prioritas: json['priority'],
      namaPelapor: json['reporter_name'],
      dibuat: DateTime.parse(json['created_at']).toLocal(),
      status: json['status'],
      branchId: json['branch_id'] ?? '',
      reporterId: json['reporter_id'] ?? '',
      syncStatus: 'synced',
      riwayat: daftarEvent,
    );
  }
}
