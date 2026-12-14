enum StatusStok { aman, menipis, habis }

class MenuKopi {
  final String id;
  final String nama;
  final String kategori;
  final int harga;
  final String gambarAsset;
  final StatusStok statusStok;
  final String deskripsi;

  const MenuKopi({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.gambarAsset,
    required this.statusStok,
    required this.deskripsi,
  });

  String get labelStok {
    switch (statusStok) {
      case StatusStok.aman:
        return 'Aman';
      case StatusStok.menipis:
        return 'Menipis';
      case StatusStok.habis:
        return 'Habis';
    }
  }
}