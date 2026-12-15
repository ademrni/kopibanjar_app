import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/data_kopi_banjar.dart';
import '../helpers/database_helper.dart';
import '../models/menu_kopi.dart';
import '../models/produk.dart';
import '../widgets/stok_badge.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key, required this.onTambahPesanan});

  final ValueChanged<MenuKopi> onTambahPesanan;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  late Future<List<Produk>> _futureProduk;

  @override
  void initState() {
    super.initState();
    _muatProduk();
  }

  void _muatProduk() {
    _futureProduk = DatabaseHelper.instance.getAllProduk();
  }

  Future<void> _refreshProduk() async {
    setState(() {
      _muatProduk();
    });

    await _futureProduk;
  }

  StatusStok _statusStok(int stok) {
    if (stok <= 0) {
      return StatusStok.habis;
    } else if (stok <= 5) {
      return StatusStok.menipis;
    } else {
      return StatusStok.aman;
    }
  }

  MenuKopi _ubahKeMenuKopi(Produk produk) {
    final menuLama = daftarMenuKopi.where(
      (menu) => menu.id == produk.kodeProduk,
    );

    final deskripsi = menuLama.isNotEmpty
        ? menuLama.first.deskripsi
        : 'Menu pilihan Air Sign Coffee.';

    return MenuKopi(
      id: produk.kodeProduk,
      nama: produk.nama,
      kategori: produk.kategori,
      harga: produk.hargaJual.round(),
      gambarAsset: produk.gambarUrl,
      statusStok: _statusStok(produk.stok),
      deskripsi: deskripsi,
    );
  }

  String _formatRupiah(int angka) {
    final str = angka.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }

    return 'Rp ${buffer.toString()}';
  }

  bool _adalahMinuman(String kategori) {
    final nama = kategori.toLowerCase();

    return nama.contains('coffee') ||
        nama.contains('kopi') ||
        nama.contains('non-coffee') ||
        nama.contains('minuman') ||
        nama.contains('milk') ||
        nama.contains('fruit') ||
        nama.contains('signature');
  }

  Widget _gambarKosong() {
    return Container(
      width: 90,
      height: 90,
      color: const Color(0xFFEFEBE9),
      child: const Icon(Icons.fastfood, size: 36, color: Color(0xFF4E342E)),
    );
  }

  Widget _tampilkanGambar(String gambar) {
    if (gambar.startsWith('base64:')) {
      try {
        return Image.memory(
          base64Decode(gambar.substring(7)),
          width: 90,
          height: 90,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _gambarKosong(),
        );
      } catch (_) {
        return _gambarKosong();
      }
    }

    if (gambar.isNotEmpty) {
      return Image.asset(
        gambar,
        width: 90,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _gambarKosong(),
      );
    }

    return _gambarKosong();
  }

  Widget _judulBagian(String judul, IconData ikon) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        children: [
          Icon(ikon, color: const Color(0xFF795548), size: 24),
          const SizedBox(width: 8),
          Text(
            judul,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E2723),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuProduk(Produk produk) {
    final item = _ubahKeMenuKopi(produk);
    final stokHabis = item.statusStok == StatusStok.habis;

    return Card(
      elevation: 2,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: _tampilkanGambar(item.gambarAsset),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nama,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${item.kategori} • ${_formatRupiah(item.harga)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6D4C41),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.deskripsi,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StokBadge(status: item.statusStok),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: stokHabis
                          ? null
                          : () => widget.onTambahPesanan(item),
                      icon: const Icon(Icons.add_shopping_cart),
                      label: Text(stokHabis ? 'Stok Habis' : 'Tambah'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Air Sign Coffee'),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: const Color(0xFFFFF8E1),
        actions: [
          IconButton(
            tooltip: 'Muat ulang menu',
            onPressed: _refreshProduk,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Produk>>(
        future: _futureProduk,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat menu: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final daftarProduk = snapshot.data ?? [];

          if (daftarProduk.isEmpty) {
            return const Center(child: Text('Belum ada menu tersedia.'));
          }

          final daftarMinuman = daftarProduk
              .where((produk) => _adalahMinuman(produk.kategori))
              .toList();

          final daftarMakanan = daftarProduk
              .where((produk) => !_adalahMinuman(produk.kategori))
              .toList();

          return RefreshIndicator(
            onRefresh: _refreshProduk,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (daftarMinuman.isNotEmpty) ...[
                  _judulBagian('MINUMAN', Icons.local_cafe),
                  ...daftarMinuman.map(_kartuProduk),
                ],
                if (daftarMakanan.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _judulBagian('MAKANAN', Icons.fastfood),
                  ...daftarMakanan.map(_kartuProduk),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
