import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/produk.dart';
import '../models/menu_kopi.dart';
import '../models/pelanggan.dart';
import '../data/data_kopi_banjar.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('air_sign_coffee.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;

      return await openDatabase(
        filePath,
        version: 6,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // ==========================================
  // MEMBUAT DATABASE BARU
  // ==========================================

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE produk (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode_produk TEXT UNIQUE,
        nama_produk TEXT NOT NULL,
        kategori TEXT NOT NULL,
        harga_beli REAL NOT NULL,
        harga_jual REAL NOT NULL,
        stok INTEGER NOT NULL,
        gambar_path TEXT,
        diskon_persen INTEGER DEFAULT 0,
        created_at TEXT
      )
    ''');

    await _createTabelTransaksi(db);
    await _createTabelDetailTransaksi(db);
    await _createTabelKaryawan(db);
    await _createTabelPelanggan(db);

    await _seedProdukAwal(db);
  }

  // ==========================================
  // MIGRASI DATABASE
  // ==========================================

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _seedProdukAwal(db);
    }

    if (oldVersion < 3) {
      await _createTabelTransaksi(db);
      await _createTabelDetailTransaksi(db);
    }

    if (oldVersion < 4) {
      await _createTabelKaryawan(db);
    }

    if (oldVersion < 5) {
      await _createTabelPelanggan(db);
    }

    if (oldVersion < 6) {
      await db.execute('ALTER TABLE transaksi ADD COLUMN id_karyawan INTEGER');

      await db.execute('ALTER TABLE transaksi ADD COLUMN id_pelanggan INTEGER');

      await db.execute(
        'ALTER TABLE transaksi ADD COLUMN total_item INTEGER NOT NULL DEFAULT 0',
      );

      await db.execute(
        'ALTER TABLE transaksi ADD COLUMN total_belanja REAL NOT NULL DEFAULT 0',
      );

      await db.execute(
        'ALTER TABLE transaksi ADD COLUMN nominal_bayar REAL NOT NULL DEFAULT 0',
      );

      await db.execute(
        'ALTER TABLE transaksi ADD COLUMN nominal_kembali REAL NOT NULL DEFAULT 0',
      );

      await db.execute(
        "ALTER TABLE transaksi ADD COLUMN metode_pembayaran TEXT NOT NULL DEFAULT 'Tunai'",
      );

      await db.execute(
        "ALTER TABLE transaksi ADD COLUMN status_transaksi TEXT NOT NULL DEFAULT 'SELESAI'",
      );

      await db.execute(
        'ALTER TABLE detail_transaksi ADD COLUMN id_produk INTEGER',
      );

      await db.execute(
        'ALTER TABLE detail_transaksi ADD COLUMN jumlah_qty INTEGER NOT NULL DEFAULT 0',
      );

      await db.execute('''
        UPDATE transaksi
        SET total_belanja = total
      ''');

      await db.execute('''
        UPDATE detail_transaksi
        SET jumlah_qty = jumlah
      ''');

      await db.execute('''
        UPDATE detail_transaksi
        SET id_produk = (
          SELECT produk.id
          FROM produk
          WHERE produk.kode_produk = detail_transaksi.kode_produk
        )
      ''');
    }
  }

  // ==========================================
  // TABEL KARYAWAN
  // ==========================================

  Future<void> _createTabelKaryawan(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS karyawan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode_karyawan TEXT UNIQUE NOT NULL,
        nama_karyawan TEXT NOT NULL,
        jabatan TEXT NOT NULL,
        pin TEXT NOT NULL,
        peran TEXT NOT NULL,
        status_aktif INTEGER DEFAULT 1,
        created_at TEXT
      )
    ''');
  }

  // ==========================================
  // TABEL PELANGGAN
  // ==========================================

  Future<void> _createTabelPelanggan(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pelanggan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        nomor_hp TEXT NOT NULL,
        alamat TEXT NOT NULL
      )
    ''');
  }

  // ==========================================
  // TABEL TRANSAKSI
  // ==========================================

  Future<void> _createTabelTransaksi(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_faktur TEXT UNIQUE NOT NULL,
        tanggal_transaksi TEXT NOT NULL,
        total REAL NOT NULL,
        total_belanja REAL NOT NULL DEFAULT 0,
        total_item INTEGER NOT NULL DEFAULT 0,
        nominal_bayar REAL NOT NULL DEFAULT 0,
        nominal_kembali REAL NOT NULL DEFAULT 0,
        id_karyawan INTEGER,
        id_pelanggan INTEGER,
        metode_pembayaran TEXT NOT NULL DEFAULT 'Tunai',
        status_transaksi TEXT NOT NULL DEFAULT 'SELESAI',
        created_at TEXT
      )
    ''');
  }

  // ==========================================
  // TABEL DETAIL TRANSAKSI
  // ==========================================

  Future<void> _createTabelDetailTransaksi(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS detail_transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaksi_id INTEGER NOT NULL,
        kode_produk TEXT NOT NULL,
        id_produk INTEGER,
        nama_produk TEXT NOT NULL,
        harga_satuan REAL NOT NULL,
        jumlah INTEGER NOT NULL,
        jumlah_qty INTEGER NOT NULL DEFAULT 0,
        subtotal REAL NOT NULL,
        FOREIGN KEY (transaksi_id)
          REFERENCES transaksi(id)
          ON DELETE CASCADE
      )
    ''');
  }

  // ==========================================
  // DATA AWAL PRODUK
  // ==========================================

  Future<void> _seedProdukAwal(Database db) async {
    for (final menu in daftarMenuKopi) {
      double hargaBeli;

      switch (menu.nama) {
        case 'Americano':
          hargaBeli = 10000;
          break;
        case 'Kopi Susu Gula Aren':
          hargaBeli = 12000;
          break;
        case 'MontBlanc':
          hargaBeli = 20000;
          break;
        case 'Americano Peach':
        case 'Matcha Latte':
        case 'Chocomaltine':
          hargaBeli = 15000;
          break;
        default:
          hargaBeli = 0;
      }

      final produk = Produk(
        kodeProduk: menu.id,
        nama: menu.nama,
        kategori: menu.kategori,
        hargaBeli: hargaBeli,
        hargaJual: menu.harga.toDouble(),
        stok: 10,
        gambarUrl: menu.gambarAsset,
        diskonPersen: 0,
      );

      await db.insert(
        'produk',
        produk.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // ==========================================
  // CRUD PRODUK
  // ==========================================

  Future<int> insertProduk(Produk produk) async {
    final db = await instance.database;

    return await db.insert(
      'produk',
      produk.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Produk>> getAllProduk() async {
    final db = await instance.database;

    final result = await db.query('produk', orderBy: 'id DESC');

    return result.map((json) => Produk.fromMap(json)).toList();
  }

  Future<List<Produk>> getProdukByKategori(String kategori) async {
    if (kategori == 'Semua') {
      return await getAllProduk();
    }

    final db = await instance.database;

    final result = await db.query(
      'produk',
      where: 'kategori = ?',
      whereArgs: [kategori],
      orderBy: 'id DESC',
    );

    return result.map((json) => Produk.fromMap(json)).toList();
  }

  Future<List<Produk>> searchProduk(String keyword) async {
    final db = await instance.database;

    final result = await db.query(
      'produk',
      where: 'nama_produk LIKE ?',
      whereArgs: ['%$keyword%'],
      orderBy: 'id DESC',
    );

    return result.map((json) => Produk.fromMap(json)).toList();
  }

  Future<int> updateProduk(Produk produk) async {
    final db = await instance.database;

    return await db.update(
      'produk',
      produk.toMap(),
      where: 'id = ?',
      whereArgs: [produk.id],
    );
  }

  Future<int> deleteProduk(int id) async {
    final db = await instance.database;

    return await db.delete('produk', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // CRUD KARYAWAN
  // ==========================================

  Future<int> insertKaryawan(Map<String, dynamic> karyawan) async {
    final db = await instance.database;

    return await db.insert(
      'karyawan',
      karyawan,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Map<String, dynamic>>> getAllKaryawan() async {
    final db = await instance.database;

    return await db.query('karyawan', orderBy: 'id DESC');
  }

  Future<Map<String, dynamic>?> getKaryawanById(int id) async {
    final db = await instance.database;

    final result = await db.query(
      'karyawan',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  Future<int> updateKaryawan(int id, Map<String, dynamic> karyawan) async {
    final db = await instance.database;

    return await db.update(
      'karyawan',
      karyawan,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteKaryawan(int id) async {
    final db = await instance.database;

    return await db.delete('karyawan', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> loginKaryawan(
    String kodeKaryawan,
    String pin,
  ) async {
    final db = await instance.database;

    final result = await db.query(
      'karyawan',
      where: '''
        kode_karyawan = ?
        AND pin = ?
        AND status_aktif = 1
      ''',
      whereArgs: [kodeKaryawan, pin],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  // ==========================================
  // CRUD PELANGGAN
  // ==========================================

  Future<int> insertPelanggan(Pelanggan pelanggan) async {
    final db = await instance.database;

    return await db.insert('pelanggan', pelanggan.toMap());
  }

  Future<List<Pelanggan>> getAllPelanggan() async {
    final db = await instance.database;

    final result = await db.query('pelanggan', orderBy: 'id DESC');

    return result.map((json) => Pelanggan.fromMap(json)).toList();
  }

  Future<List<Pelanggan>> searchPelanggan(String keyword) async {
    final db = await instance.database;

    final result = await db.query(
      'pelanggan',
      where: 'nama LIKE ? OR nomor_hp LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%'],
      orderBy: 'id DESC',
    );

    return result.map((json) => Pelanggan.fromMap(json)).toList();
  }

  Future<int> updatePelanggan(Pelanggan pelanggan) async {
    final db = await instance.database;

    return await db.update(
      'pelanggan',
      pelanggan.toMap(),
      where: 'id = ?',
      whereArgs: [pelanggan.id],
    );
  }

  Future<int> deletePelanggan(int id) async {
    final db = await instance.database;

    return await db.delete('pelanggan', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // MENYIMPAN TRANSAKSI POS
  // ==========================================

  Future<String> simpanTransaksiPOS({
    required List<MenuKopi> pesanan,
    required int? idKaryawan,
    int? idPelanggan,
    required String metodePembayaran,
    required double nominalBayar,
  }) async {
    if (pesanan.isEmpty) {
      throw Exception('Keranjang pesanan masih kosong.');
    }

    const metodeValid = ['Tunai', 'Transfer', 'QRIS'];

    if (!metodeValid.contains(metodePembayaran)) {
      throw Exception('Metode pembayaran tidak valid.');
    }

    final db = await instance.database;

    return await db.transaction((txn) async {
      final Map<String, Map<String, dynamic>> kelompok = {};

      for (final item in pesanan) {
        if (kelompok.containsKey(item.id)) {
          kelompok[item.id]!['jumlah'] =
              (kelompok[item.id]!['jumlah'] as int) + 1;
        } else {
          kelompok[item.id] = {'menu': item, 'jumlah': 1};
        }
      }

      double totalBelanja = 0;
      int totalItem = 0;

      final List<Map<String, dynamic>> detail = [];

      for (final entry in kelompok.entries) {
        final menu = entry.value['menu'] as MenuKopi;
        final jumlah = entry.value['jumlah'] as int;

        final hasil = await txn.query(
          'produk',
          where: 'kode_produk = ?',
          whereArgs: [menu.id],
          limit: 1,
        );

        if (hasil.isEmpty) {
          throw Exception('Produk ${menu.nama} tidak ditemukan.');
        }

        final produk = hasil.first;
        final stok = produk['stok'] as int;
        final harga = (produk['harga_jual'] as num).toDouble();
        final idProduk = produk['id'] as int;

        if (stok < jumlah) {
          throw Exception(
            'Stok ${menu.nama} tidak mencukupi. Stok tersedia: $stok.',
          );
        }

        final subtotal = harga * jumlah;

        totalBelanja += subtotal;
        totalItem += jumlah;

        detail.add({
          'kode_produk': menu.id,
          'id_produk': idProduk,
          'nama_produk': produk['nama_produk'],
          'harga_satuan': harga,
          'jumlah': jumlah,
          'jumlah_qty': jumlah,
          'subtotal': subtotal,
        });
      }

      if (nominalBayar < totalBelanja) {
        throw Exception('Nominal pembayaran belum mencukupi.');
      }

      if (metodePembayaran != 'Tunai' && nominalBayar != totalBelanja) {
        throw Exception(
          'Pembayaran Transfer dan QRIS harus sesuai total belanja.',
        );
      }

      final nominalKembali = nominalBayar - totalBelanja;

      final sekarang = DateTime.now();
      final nomorFaktur = 'INV-${sekarang.millisecondsSinceEpoch}';

      final transaksiId = await txn.insert('transaksi', {
        'nomor_faktur': nomorFaktur,
        'tanggal_transaksi': sekarang.toIso8601String(),
        'total': totalBelanja,
        'total_belanja': totalBelanja,
        'total_item': totalItem,
        'nominal_bayar': nominalBayar,
        'nominal_kembali': nominalKembali,
        'id_karyawan': idKaryawan,
        'id_pelanggan': idPelanggan,
        'metode_pembayaran': metodePembayaran,
        'status_transaksi': 'SELESAI',
        'created_at': sekarang.toIso8601String(),
      });

      for (final item in detail) {
        await txn.insert('detail_transaksi', {
          'transaksi_id': transaksiId,
          ...item,
        });

        final jumlah = item['jumlah'] as int;

        final perubahan = await txn.rawUpdate(
          '''
          UPDATE produk
          SET stok = stok - ?
          WHERE kode_produk = ?
          AND stok >= ?
          ''',
          [jumlah, item['kode_produk'], jumlah],
        );

        if (perubahan != 1) {
          throw Exception('Gagal memperbarui stok ${item['nama_produk']}.');
        }
      }

      return nomorFaktur;
    });
  }

  // ==========================================
  // MENYIMPAN TRANSAKSI LAMA
  // ==========================================

  Future<String> simpanTransaksi(List<MenuKopi> pesanan) async {
    if (pesanan.isEmpty) {
      throw Exception('Keranjang pesanan masih kosong.');
    }

    final db = await instance.database;

    return await db.transaction((txn) async {
      final Map<String, Map<String, dynamic>> kelompok = {};

      for (final item in pesanan) {
        if (kelompok.containsKey(item.id)) {
          kelompok[item.id]!['jumlah'] =
              (kelompok[item.id]!['jumlah'] as int) + 1;
        } else {
          kelompok[item.id] = {'menu': item, 'jumlah': 1};
        }
      }

      int total = 0;

      final List<Map<String, dynamic>> detail = [];

      for (final entry in kelompok.entries) {
        final menu = entry.value['menu'] as MenuKopi;
        final jumlah = entry.value['jumlah'] as int;

        final hasil = await txn.query(
          'produk',
          where: 'kode_produk = ?',
          whereArgs: [menu.id],
          limit: 1,
        );

        if (hasil.isEmpty) {
          throw Exception('Produk ${menu.nama} tidak ditemukan di database.');
        }

        final produk = hasil.first;
        final stok = produk['stok'] as int;
        final harga = (produk['harga_jual'] as num).toDouble();

        if (stok < jumlah) {
          throw Exception(
            'Stok ${menu.nama} tidak mencukupi. Stok tersedia: $stok.',
          );
        }

        final subtotal = harga * jumlah;
        total += subtotal.round();

        detail.add({
          'kode_produk': menu.id,
          'nama_produk': produk['nama_produk'],
          'harga_satuan': harga,
          'jumlah': jumlah,
          'subtotal': subtotal,
        });
      }

      final sekarang = DateTime.now();
      final nomorFaktur = 'INV-${sekarang.millisecondsSinceEpoch}';

      final transaksiId = await txn.insert('transaksi', {
        'nomor_faktur': nomorFaktur,
        'tanggal_transaksi': sekarang.toIso8601String(),
        'total': total.toDouble(),
        'total_belanja': total.toDouble(),
        'created_at': sekarang.toIso8601String(),
      });

      for (final item in detail) {
        await txn.insert('detail_transaksi', {
          'transaksi_id': transaksiId,
          ...item,
          'jumlah_qty': item['jumlah'],
        });

        final jumlah = item['jumlah'] as int;

        final perubahan = await txn.rawUpdate(
          '''
          UPDATE produk
          SET stok = stok - ?
          WHERE kode_produk = ?
          AND stok >= ?
          ''',
          [jumlah, item['kode_produk'], jumlah],
        );

        if (perubahan != 1) {
          throw Exception('Gagal memperbarui stok ${item['nama_produk']}.');
        }
      }

      return nomorFaktur;
    });
  }

  // ==========================================
  // RIWAYAT TRANSAKSI
  // ==========================================

  Future<List<Map<String, dynamic>>> getAllTransaksi() async {
    final db = await instance.database;

    return await db.query('transaksi', orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getDetailTransaksi(int transaksiId) async {
    final db = await instance.database;

    return await db.query(
      'detail_transaksi',
      where: 'transaksi_id = ?',
      whereArgs: [transaksiId],
      orderBy: 'id ASC',
    );
  }

  // ==========================================
  // LAPORAN PENJUALAN HARIAN
  // ==========================================

  Future<Map<String, dynamic>> getRingkasanPenjualan({
    DateTime? tanggal,
  }) async {
    final db = await instance.database;

    final hari = tanggal ?? DateTime.now();

    final awalHari = DateTime(hari.year, hari.month, hari.day);

    final akhirHari = awalHari.add(const Duration(days: 1));

    final hasil = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS jumlah_transaksi,
        COALESCE(SUM(total_belanja), 0) AS total_omzet,
        COALESCE(SUM(total_item), 0) AS total_item
      FROM transaksi
      WHERE tanggal_transaksi >= ?
        AND tanggal_transaksi < ?
        AND status_transaksi = 'SELESAI'
      ''',
      [awalHari.toIso8601String(), akhirHari.toIso8601String()],
    );

    return hasil.first;
  }

  // ==========================================
  // GRAFIK PENJUALAN 7 HARI TERAKHIR
  // ==========================================

  Future<List<Map<String, dynamic>>> getGrafikPenjualan({
    int jumlahHari = 7,
  }) async {
    final db = await instance.database;

    final sekarang = DateTime.now();

    final awalHari = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    ).subtract(Duration(days: jumlahHari - 1));

    final hasil = await db.rawQuery(
      '''
      SELECT
        DATE(tanggal_transaksi) AS tanggal,
        COALESCE(SUM(total_belanja), 0) AS omzet
      FROM transaksi
      WHERE tanggal_transaksi >= ?
        AND status_transaksi = 'SELESAI'
      GROUP BY DATE(tanggal_transaksi)
      ORDER BY tanggal ASC
      ''',
      [awalHari.toIso8601String()],
    );

    final Map<String, double> dataHarian = {};

    for (final item in hasil) {
      dataHarian[item['tanggal'].toString()] = (item['omzet'] as num)
          .toDouble();
    }

    final List<Map<String, dynamic>> grafik = [];

    for (int i = 0; i < jumlahHari; i++) {
      final tanggal = awalHari.add(Duration(days: i));

      final key =
          '${tanggal.year.toString().padLeft(4, '0')}-'
          '${tanggal.month.toString().padLeft(2, '0')}-'
          '${tanggal.day.toString().padLeft(2, '0')}';

      grafik.add({'tanggal': key, 'omzet': dataHarian[key] ?? 0.0});
    }

    return grafik;
  }

  // ==========================================
  // 5 PRODUK TERLARIS
  // ==========================================

  Future<List<Map<String, dynamic>>> getProdukTerlaris({int limit = 5}) async {
    final db = await instance.database;

    return await db.rawQuery(
      '''
      SELECT
        detail_transaksi.nama_produk,
        SUM(
          CASE
            WHEN detail_transaksi.jumlah_qty > 0
            THEN detail_transaksi.jumlah_qty
            ELSE detail_transaksi.jumlah
          END
        ) AS total_terjual,
        COALESCE(
          SUM(detail_transaksi.subtotal),
          0
        ) AS total_pendapatan
      FROM detail_transaksi
      INNER JOIN transaksi
        ON transaksi.id = detail_transaksi.transaksi_id
      WHERE transaksi.status_transaksi = 'SELESAI'
      GROUP BY detail_transaksi.nama_produk
      ORDER BY total_terjual DESC
      LIMIT ?
      ''',
      [limit],
    );
  }
}
