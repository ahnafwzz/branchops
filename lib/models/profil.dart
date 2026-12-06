class Profil {
  final String id;
  final String namaLengkap;
  final String peran;
  final String? branchId;
  final String? namaCabang;

  Profil({
    required this.id,
    required this.namaLengkap,
    required this.peran,
    this.branchId,
    this.namaCabang,
  });

  factory Profil.dariJson(Map<String, dynamic> json, String id) {
    final cabang = json['branches'];
    return Profil(
      id: id,
      namaLengkap: json['full_name'] ?? '',
      peran: json['role'] ?? '',
      branchId: json['branch_id'],
      namaCabang: cabang is Map ? cabang['name'] : null,
    );
  }
}
