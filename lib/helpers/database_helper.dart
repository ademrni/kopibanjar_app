import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/produk.dart';
import '../models/menu_kopi.dart';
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
        version: 4,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // MEMBUAT DATABASE BARU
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

    await _seedProdukAwal(db);
  }

  // MIGRASI DATABASE TANPA MENGHAPUS DATA LAMA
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
  }

  // TABEL KARYAWAN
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

  // TABEL TRANSAKSI
  Future<void> _createTabelTransaksi(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_faktur TEXT UNIQUE NOT NULL,
        tanggal_transaksi TEXT NOT NULL,
        total REAL NOT NULL,
        created_at TEXT
      )
    ''');
  }

  // TABEL DETAIL TRANSAKSI
  Future<void> _createTabelDetailTransaksi(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS detail_transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaksi_id INTEGER NOT NULL,
        kode_produk TEXT NOT NULL,
        nama_produk TEXT NOT NULL,
        harga_satuan REAL NOT NULL,
        jumlah INTEGER NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (transaksi_id)
          REFERENCES transaksi(id)
          ON DELETE CASCADE
      )
    ''');
  }

  // DATA AWAL PRODUK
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

  // ==============================
  // CRUD PRODUK
  // ==============================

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

  // ==============================
  // CRUD KARYAWAN
  // ==============================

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

  // ==============================
  // TRANSAKSI
  // ==============================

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
}
