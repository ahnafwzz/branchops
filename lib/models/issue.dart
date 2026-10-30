import 'issue_event.dart';

class Issue {
  final String id;
  final String judul;
  final String deskripsi;
  final String kategori;
  final String prioritas;
  final String namaPelapor;
  final DateTime dibuat;
  String status;
  final List<IssueEvent> riwayat;

  Issue({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.kategori,
    required this.prioritas,
    required this.namaPelapor,
    required this.dibuat,
    this.status = 'Baru',
    List<IssueEvent>? riwayat,
  }) : riwayat = riwayat ?? [];
}
