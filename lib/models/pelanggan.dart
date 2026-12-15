class Pelanggan {
  final int? id;
  final String nama;
  final String nomorHp;
  final String alamat;

  Pelanggan({
    this.id,
    required this.nama,
    required this.nomorHp,
    required this.alamat,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'nama': nama, 'nomor_hp': nomorHp, 'alamat': alamat};
  }

  factory Pelanggan.fromMap(Map<String, dynamic> map) {
    return Pelanggan(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      nomorHp: map['nomor_hp'] as String,
      alamat: map['alamat'] as String,
    );
  }
}
