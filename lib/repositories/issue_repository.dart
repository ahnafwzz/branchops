import '../models/issue.dart';
import '../models/issue_event.dart';

abstract class IssueRepository {
  Future<List<Issue>> ambilSemua();
  Future<List<Issue>> ambilPending();
  Future<void> tambah(Issue issue);
  Future<void> tandaiTerkirim(String id);
  Future<void> hapus(String id);
  Future<void> simpanDariServer(List<Issue> dariServer);
  Future<void> hapusSemua();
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
      branchId: 'cabang-demo',
      reporterId: 'user-demo',
      status: 'Baru',
      syncStatus: 'pending',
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
      branchId: 'cabang-demo',
      reporterId: 'user-demo',
      status: 'Diproses',
      syncStatus: 'synced',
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
      branchId: 'cabang-demo',
      reporterId: 'user-demo',
      status: 'Selesai',
      syncStatus: 'synced',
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
  Future<List<Issue>> ambilPending() async {
    return _data.where((i) => i.syncStatus == 'pending').toList();
  }

  @override
  Future<void> tambah(Issue issue) async {
    _data.add(issue);
  }

  @override
  Future<void> tandaiTerkirim(String id) async {
    final issue = _data.firstWhere((i) => i.id == id);
    issue.syncStatus = 'synced';
  }

  @override
  Future<void> hapus(String id) async {
    _data.removeWhere((i) => i.id == id);
  }

  @override
  Future<void> simpanDariServer(List<Issue> dariServer) async {
    final idServer = dariServer.map((i) => i.id).toSet();
    _data.removeWhere(
        (i) => i.syncStatus != 'pending' && !idServer.contains(i.id));

    for (final issueServer in dariServer) {
      final posisi = _data.indexWhere((i) => i.id == issueServer.id);
      if (posisi == -1) {
        _data.add(issueServer);
      } else if (_data[posisi].syncStatus != 'pending') {
        _data[posisi] = issueServer;
      }
    }
  }

  @override
  Future<void> hapusSemua() async {
    _data.clear();
  }
}
