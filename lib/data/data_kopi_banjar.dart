import '../models/menu_kopi.dart';

const List<MenuKopi> daftarMenuKopi = [
  MenuKopi(
    id: 'KB01',
    nama: 'Americano',
    kategori: 'Coffee',
    harga: 15000,
    gambarAsset: 'assets/images/americano.jpg',
    statusStok: StatusStok.aman,
    deskripsi: 'Kopi espresso dengan perpaduan air yang menghasilkan rasa kopi hitam khas.',
  ),
  MenuKopi(
    id: 'KB02',
    nama: 'MontBlanc',
    kategori: 'Signature Coffee',
    harga: 22000,
    gambarAsset: 'assets/images/montblanc.jpg',
    statusStok: StatusStok.aman,
    deskripsi: 'Minuman kopi spesial dengan cita rasa creamy dan lembut.',
  ),
  MenuKopi(
    id: 'KB03',
    nama: 'Americano Peach',
    kategori: 'Fruit Coffee',
    harga: 20000,
    gambarAsset: 'assets/images/americano_peach.jpg',
    statusStok: StatusStok.aman,
    deskripsi:
        'Perpaduan kopi americano dengan sensasi rasa buah peach yang segar.',
  ),
  MenuKopi(
    id: 'KB04',
    nama: 'Kopi Susu Gula Aren',
    kategori: 'Milk Coffee',
    harga: 18000,
    gambarAsset: 'assets/images/kopi_susu_gula_aren.jpg',
    statusStok: StatusStok.aman,
    deskripsi: 'Perpaduan espresso, susu segar, dan manis alami gula aren.',
  ),
  MenuKopi(
    id: 'KB05',
    nama: 'Matcha Latte',
    kategori: 'Non-Coffee',
    harga: 20000,
    gambarAsset: 'assets/images/matcha_latte.jpg',
    statusStok: StatusStok.aman,
    deskripsi: 'Minuman matcha dengan campuran susu yang lembut dan creamy.',
  ),
  MenuKopi(
    id: 'KB06',
    nama: 'Chocomaltine',
    kategori: 'Non-Coffee',
    harga: 20000,
    gambarAsset: 'assets/images/chocomaltine.jpg',
    statusStok: StatusStok.aman,
    deskripsi: 'Minuman cokelat malt dengan cita rasa manis dan creamy.',
  ),
];
