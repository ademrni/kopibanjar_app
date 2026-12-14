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

          return RefreshIndicator(
            onRefresh: _refreshProduk,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: daftarProduk.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final produk = daftarProduk[index];
                final item = _ubahKeMenuKopi(produk);

                final stokHabis = item.statusStok == StatusStok.habis;

                return Card(
                  elevation: 2,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            item.gambarAsset,
                            width: 76,
                            height: 76,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) {
                              return Container(
                                width: 76,
                                height: 76,
                                color: const Color(0xFFEFEBE9),
                                child: const Icon(
                                  Icons.fastfood,
                                  size: 36,
                                  color: Color(0xFF4E342E),
                                ),
                              );
                            },
                          ),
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
                              const SizedBox(height: 2),
                              Text(
                                '${item.kategori} • ${_formatRupiah(item.harga)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6D4C41),
                                ),
                              ),
                              const SizedBox(height: 4),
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
                                  label: Text(
                                    stokHabis ? 'Stok Habis' : 'Tambah',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
