class Karyawan {
  final int? id;
  final String kodeKaryawan;
  final String namaKaryawan;
  final String jabatan;
  final String pin;
  final String peran;
  final int statusAktif;
  final String? createdAt;

  Karyawan({
    this.id,
    required this.kodeKaryawan,
    required this.namaKaryawan,
    required this.jabatan,
    required this.pin,
    required this.peran,
    this.statusAktif = 1,
    this.createdAt,
  });

  // Mengubah objek Karyawan menjadi Map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode_karyawan': kodeKaryawan,
      'nama_karyawan': namaKaryawan,
      'jabatan': jabatan,
      'pin': pin,
      'peran': peran,
      'status_aktif': statusAktif,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  // Mengubah data SQLite menjadi objek Karyawan
  factory Karyawan.fromMap(Map<String, dynamic> map) {
    return Karyawan(
      id: map['id'] as int?,
      kodeKaryawan: map['kode_karyawan'] as String,
      namaKaryawan: map['nama_karyawan'] as String,
      jabatan: map['jabatan'] as String,
      pin: map['pin'] as String,
      peran: map['peran'] as String,
      statusAktif: map['status_aktif'] as int? ?? 1,
      createdAt: map['created_at'] as String?,
    );
  }

  // Membuat salinan data karyawan
  Karyawan copyWith({
    int? id,
    String? kodeKaryawan,
    String? namaKaryawan,
    String? jabatan,
    String? pin,
    String? peran,
    int? statusAktif,
    String? createdAt,
  }) {
    return Karyawan(
      id: id ?? this.id,
      kodeKaryawan: kodeKaryawan ?? this.kodeKaryawan,
      namaKaryawan: namaKaryawan ?? this.namaKaryawan,
      jabatan: jabatan ?? this.jabatan,
      pin: pin ?? this.pin,
      peran: peran ?? this.peran,
      statusAktif: statusAktif ?? this.statusAktif,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
