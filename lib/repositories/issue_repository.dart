import '../models/issue.dart';
import '../models/issue_event.dart';

abstract class IssueRepository {
  Future<List<Issue>> ambilSemua();
  Future<void> tambah(Issue issue);
  Future<void> ubahStatus(String id, String status, String catatan, String oleh);
}

class IssueRepositoryMemori implements IssueRepository {
  final List<Issue> _data = [
    Issue(
      id: 'dummy-1',
      judul: 'Mesin kasir 2 rusak',
      deskripsi: 'Layar mesin kasir 2 tidak menyala sejak pagi.',
      kategori: 'Peralatan',
      prioritas: 'Kritis',
      namaPelapor: 'Budi (shift pagi)',
      dibuat: DateTime.now().subtract(const Duration(hours: 1)),
      status: 'Baru',
      riwayat: [
        IssueEvent(
          status: 'Baru',
          catatan: 'Dilaporkan',
          oleh: 'Budi (shift pagi)',
          waktu: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ],
    ),
    Issue(
      id: 'dummy-2',
      judul: 'Pipa toilet bocor',
      deskripsi: 'Air menetes dari sambungan pipa di toilet belakang.',
      kategori: 'Fasilitas',
      prioritas: 'Tinggi',
      namaPelapor: 'Sari (shift siang)',
      dibuat: DateTime.now().subtract(const Duration(hours: 5)),
      status: 'Diproses',
      riwayat: [
        IssueEvent(
          status: 'Baru',
          catatan: 'Dilaporkan',
          oleh: 'Sari (shift siang)',
          waktu: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        IssueEvent(
          status: 'Diproses',
          catatan: 'Teknisi menuju lokasi',
          oleh: 'Teknisi pusat',
          waktu: DateTime.now().subtract(const Duration(hours: 3)),
        ),
      ],
    ),
    Issue(
      id: 'dummy-3',
      judul: 'Printer struk macet',
      deskripsi: 'Kertas struk tersangkut dan tidak bisa keluar.',
      kategori: 'IT',
      prioritas: 'Sedang',
      namaPelapor: 'Budi (shift pagi)',
      dibuat: DateTime.now().subtract(const Duration(days: 1)),
      status: 'Selesai',
      riwayat: [
        IssueEvent(
          status: 'Baru',
          catatan: 'Dilaporkan',
          oleh: 'Budi (shift pagi)',
          waktu: DateTime.now().subtract(const Duration(days: 1)),
        ),
        IssueEvent(
          status: 'Diproses',
          catatan: 'Sedang dicek',
          oleh: 'Teknisi pusat',
          waktu: DateTime.now().subtract(const Duration(hours: 22)),
        ),
        IssueEvent(
          status: 'Selesai',
          catatan: 'Roller diganti',
          oleh: 'Teknisi pusat',
          waktu: DateTime.now().subtract(const Duration(hours: 20)),
        ),
      ],
    ),
  ];

  @override
  Future<List<Issue>> ambilSemua() async {
    return List<Issue>.from(_data);
  }

  @override
  Future<void> tambah(Issue issue) async {
    _data.add(issue);
  }

  @override
  Future<void> ubahStatus(
      String id, String status, String catatan, String oleh) async {
    final issue = _data.firstWhere((i) => i.id == id);
    issue.status = status;
    issue.riwayat.add(IssueEvent(
      status: status,
      catatan: catatan.isEmpty ? '-' : catatan,
      oleh: oleh,
      waktu: DateTime.now(),
    ));
  }
}
