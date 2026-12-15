import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../helpers/database_helper.dart';
import '../models/produk.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Map<String, dynamic>> _futureDashboard;
  Timer? _timerDashboard;

  static const Color cokelat = Color(0xFF3E2723);
  static const Color cokelatMuda = Color(0xFF795548);
  static const Color krem = Color(0xFFFFF8E1);
  static const Color peach = Color(0xFFFFE0B2);

  @override
  void initState() {
    super.initState();
    _muatDashboard();

    _timerDashboard = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        setState(() {
          _muatDashboard();
        });
      }
    });
  }

  @override
  void dispose() {
    _timerDashboard?.cancel();
    super.dispose();
  }

  void _muatDashboard() {
    _futureDashboard = _ambilDataDashboard();
  }

  Future<Map<String, dynamic>> _ambilDataDashboard() async {
    final hasil = await Future.wait([
      DatabaseHelper.instance.getAllProduk(),
      DatabaseHelper.instance.getRingkasanPenjualan(),
      DatabaseHelper.instance.getGrafikPenjualan(jumlahHari: 7),
      DatabaseHelper.instance.getProdukTerlaris(limit: 5),
    ]);

    return {
      'produk': hasil[0] as List<Produk>,
      'ringkasan': hasil[1] as Map<String, dynamic>,
      'grafik': hasil[2] as List<Map<String, dynamic>>,
      'terlaris': hasil[3] as List<Map<String, dynamic>>,
    };
  }

  Future<void> _refreshDashboard() async {
    setState(() {
      _muatDashboard();
    });
    await _futureDashboard;
  }

  String _formatHarga(num harga) {
    return 'Rp ${harga.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }

  Widget _gambarProduk(String gambar) {
    if (gambar.startsWith('base64:')) {
      try {
        final bytes = base64Decode(gambar.substring(7));
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholderGambar(),
        );
      } catch (_) {
        return _placeholderGambar();
      }
    }

    if (gambar.isNotEmpty) {
      return Image.asset(
        gambar,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholderGambar(),
      );
    }

    return _placeholderGambar();
  }

  Widget _placeholderGambar() {
    return Container(
      color: const Color(0xFFEFEBE9),
      child: const Icon(Icons.coffee_rounded, size: 45, color: cokelatMuda),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: krem,
      appBar: AppBar(
        title: const Text(
          'Air Sign Coffee',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: cokelat,
        foregroundColor: krem,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Muat ulang dashboard',
            onPressed: _refreshDashboard,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futureDashboard,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: cokelat),
            );
          }

          if (snapshot.hasError && !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat dashboard:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _refreshDashboard,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: cokelat),
            );
          }

          final data = snapshot.data!;

          final daftarProduk = data['produk'] as List<Produk>;
          final ringkasan = data['ringkasan'] as Map<String, dynamic>;
          final grafik = data['grafik'] as List<Map<String, dynamic>>;
          final terlaris = data['terlaris'] as List<Map<String, dynamic>>;

          final totalProduk = daftarProduk.length;
          final stokAman = daftarProduk.where((item) => item.stok > 5).length;
          final stokMenipis = daftarProduk
              .where((item) => item.stok >= 1 && item.stok <= 5)
              .length;
          final stokHabis = daftarProduk.where((item) => item.stok <= 0).length;

          final produkPerluRestok = daftarProduk
              .where((item) => item.stok <= 5)
              .toList();

          final omzet = (ringkasan['total_omzet'] as num).toDouble();
          final jumlahTransaksi = (ringkasan['jumlah_transaksi'] as num)
              .toInt();
          final totalItem = (ringkasan['total_item'] as num).toInt();

          final menuFavorit = daftarProduk.take(4).toList();

          return RefreshIndicator(
            onRefresh: _refreshDashboard,
            color: cokelat,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final lebar = constraints.maxWidth;
                final kolomStat = lebar >= 1000 ? 4 : 2;
                final kolomMenu = lebar >= 1100
                    ? 4
                    : lebar >= 650
                    ? 3
                    : 2;

                return ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: lebar >= 900 ? 30 : 18,
                    vertical: 22,
                  ),
                  children: [
                    // BANNER
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF3E2723),
                            Color(0xFF795548),
                            Color(0xFF8D6E63),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: cokelat.withValues(alpha: 0.20),
                            blurRadius: 15,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'WELCOME TO',
                                    style: TextStyle(
                                      color: peach,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
                                const Text(
                                  'AIR SIGN\nCOFFEE',
                                  style: TextStyle(
                                    color: krem,
                                    fontSize: 30,
                                    height: 1.15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Good Coffee, Good Mood',
                                  style: TextStyle(
                                    color: peach,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 13),
                                const Text(
                                  'Nikmati hari dengan secangkir kopi terbaik.',
                                  style: TextStyle(color: krem, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: Container(
                              height: 155,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: Image.asset(
                                'assets/images/logo_air_sign_coffe.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) {
                                  return const Icon(
                                    Icons.coffee_rounded,
                                    color: peach,
                                    size: 100,
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    _judulBagian(
                      'Laporan Penjualan Hari Ini',
                      'Ringkasan aktivitas penjualan Air Sign Coffee.',
                      Icons.analytics_rounded,
                    ),

                    const SizedBox(height: 16),

                    GridView.count(
                      crossAxisCount: kolomStat,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      childAspectRatio: lebar >= 800 ? 2.0 : 1.55,
                      children: [
                        _StatBox(
                          label: 'Omzet Hari Ini',
                          value: _formatHarga(omzet),
                          icon: Icons.payments_rounded,
                          warna: const Color(0xFF2E7D32),
                        ),
                        _StatBox(
                          label: 'Transaksi Hari Ini',
                          value: '$jumlahTransaksi',
                          icon: Icons.receipt_long_rounded,
                          warna: cokelatMuda,
                        ),
                        _StatBox(
                          label: 'Produk Terjual',
                          value: '$totalItem',
                          icon: Icons.shopping_bag_rounded,
                          warna: const Color(0xFF1565C0),
                        ),
                        _StatBox(
                          label: 'Total Menu',
                          value: '$totalProduk',
                          icon: Icons.coffee_rounded,
                          warna: const Color(0xFF8D4B28),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    _judulBagian(
                      'Grafik Penjualan',
                      'Perkembangan omzet selama 7 hari terakhir.',
                      Icons.bar_chart_rounded,
                    ),

                    const SizedBox(height: 15),

                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: cokelat.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Omzet per Hari',
                            style: TextStyle(
                              color: cokelat,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Total 7 hari: ${_formatHarga(grafik.fold<double>(0, (total, item) => total + (item['omzet'] as num).toDouble()))}',
                            style: const TextStyle(
                              color: cokelatMuda,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 190,
                            child: _GrafikBatang(
                              data: grafik,
                              formatHarga: _formatHarga,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    _judulBagian(
                      '5 Produk Terlaris',
                      'Produk dengan jumlah penjualan terbanyak.',
                      Icons.emoji_events_rounded,
                    ),

                    const SizedBox(height: 15),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: cokelat.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: terlaris.isEmpty
                          ? const _Kosong(
                              pesan: 'Belum ada data penjualan produk.',
                              ikon: Icons.shopping_bag_outlined,
                            )
                          : Column(
                              children: List.generate(terlaris.length, (index) {
                                final item = terlaris[index];
                                final nama = item['nama_produk'].toString();
                                final jumlah = (item['total_terjual'] as num)
                                    .toInt();
                                final pendapatan =
                                    (item['total_pendapatan'] as num)
                                        .toDouble();

                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: index == terlaris.length - 1
                                        ? 0
                                        : 14,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: index == 0
                                              ? peach
                                              : const Color(0xFFEFEBE9),
                                          borderRadius: BorderRadius.circular(
                                            11,
                                          ),
                                        ),
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: cokelat,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              nama,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: cokelat,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '$jumlah terjual',
                                              style: const TextStyle(
                                                color: cokelatMuda,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _formatHarga(pendapatan),
                                        style: const TextStyle(
                                          color: Color(0xFF2E7D32),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                    ),

                    const SizedBox(height: 28),

                    _judulBagian(
                      'Ringkasan Stok',
                      'Pantau persediaan produk Air Sign Coffee.',
                      Icons.inventory_2_rounded,
                    ),

                    const SizedBox(height: 16),

                    GridView.count(
                      crossAxisCount: kolomStat,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      childAspectRatio: lebar >= 800 ? 2.0 : 1.55,
                      children: [
                        _StatBox(
                          label: 'Stok Aman',
                          value: '$stokAman',
                          icon: Icons.check_circle_rounded,
                          warna: const Color(0xFF388E3C),
                        ),
                        _StatBox(
                          label: 'Stok Menipis',
                          value: '$stokMenipis',
                          icon: Icons.warning_amber_rounded,
                          warna: const Color(0xFFF9A825),
                        ),
                        _StatBox(
                          label: 'Stok Habis',
                          value: '$stokHabis',
                          icon: Icons.cancel_rounded,
                          warna: const Color(0xFFD32F2F),
                        ),
                        _StatBox(
                          label: 'Total Menu',
                          value: '$totalProduk',
                          icon: Icons.coffee_rounded,
                          warna: cokelatMuda,
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // PERINGATAN STOK
                    _judulBagian(
                      'Peringatan Stok Produk',
                      'Produk yang perlu segera ditambah persediaannya.',
                      Icons.notifications_active_rounded,
                    ),

                    const SizedBox(height: 15),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFFFCC80)),
                      ),
                      child: produkPerluRestok.isEmpty
                          ? const Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.green,
                                  size: 30,
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Semua stok produk dalam kondisi aman.',
                                    style: TextStyle(
                                      color: Color(0xFF2E7D32),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: produkPerluRestok.map((produk) {
                                final habis = produk.stok <= 0;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: habis
                                        ? const Color(0xFFFFEBEE)
                                        : const Color(0xFFFFF8E1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        habis
                                            ? Icons.error_rounded
                                            : Icons.warning_amber_rounded,
                                        color: habis
                                            ? Colors.red
                                            : Colors.orange.shade800,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              produk.nama,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF3E2723),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              habis
                                                  ? 'Stok habis! Segera lakukan restok.'
                                                  : 'Stok tersisa ${produk.stok}. Segera lakukan restok.',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: habis
                                                    ? Colors.red
                                                    : Colors.orange.shade900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        habis ? 'HABIS' : '${produk.stok}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: habis
                                              ? Colors.red
                                              : Colors.orange.shade900,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                    ),

                    const SizedBox(height: 28),

                    _judulBagian(
                      'Menu Air Sign Coffee',
                      'Pilihan produk yang tersedia di toko.',
                      Icons.local_cafe_rounded,
                    ),

                    const SizedBox(height: 16),

                    if (menuFavorit.isEmpty)
                      const _Kosong(
                        pesan: 'Belum ada produk tersedia.',
                        ikon: Icons.coffee_outlined,
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: menuFavorit.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: kolomMenu,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: lebar >= 800 ? 0.95 : 0.82,
                        ),
                        itemBuilder: (context, index) {
                          final produk = menuFavorit[index];

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: cokelat.withValues(alpha: 0.07),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: _gambarProduk(produk.gambarUrl),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(11),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        produk.nama,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: cokelat,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        produk.kategori,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: cokelatMuda,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        _formatHarga(produk.hargaJual),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF8D4B28),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 28),

                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEAD1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFFD6A5)),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_rounded,
                            color: cokelatMuda,
                            size: 30,
                          ),
                          SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tips Pengelolaan Toko',
                                  style: TextStyle(
                                    color: cokelat,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(height: 7),
                                Text(
                                  'Periksa stok produk secara rutin dan pastikan setiap transaksi tercatat dengan baik.',
                                  style: TextStyle(
                                    color: cokelatMuda,
                                    fontSize: 12,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Center(
                      child: Text(
                        'AIR SIGN COFFEE • GOOD COFFEE, GOOD MOOD',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: cokelatMuda,
                          fontSize: 10,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _judulBagian(String judul, String subjudul, IconData ikon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: peach,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(ikon, color: cokelat, size: 23),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: cokelat,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subjudul,
                style: const TextStyle(fontSize: 12, color: cokelatMuda),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// KARTU STATISTIK
class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color warna;

  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: warna.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 27, color: warna),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: warna,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6D4C41),
            ),
          ),
        ],
      ),
    );
  }
}

// GRAFIK BATANG
class _GrafikBatang extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final String Function(num) formatHarga;

  const _GrafikBatang({required this.data, required this.formatHarga});

  @override
  Widget build(BuildContext context) {
    final nilai = data
        .map((item) => (item['omzet'] as num).toDouble())
        .toList();

    final maksimum = nilai.isEmpty
        ? 0.0
        : nilai.reduce((a, b) => a > b ? a : b);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(data.length, (index) {
        final item = data[index];
        final omzet = (item['omzet'] as num).toDouble();

        final tinggi = maksimum <= 0
            ? 5.0
            : (omzet / maksimum * 105).clamp(5.0, 105.0);

        final tanggal = DateTime.parse(item['tanggal'].toString());

        final label = [
          'Min',
          'Sen',
          'Sel',
          'Rab',
          'Kam',
          'Jum',
          'Sab',
        ][tanggal.weekday % 7];

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  omzet == 0 ? '-' : formatHarga(omzet),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 8, color: Color(0xFF795548)),
                ),
                const SizedBox(height: 7),
                Container(
                  height: tinggi,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8D6E63), Color(0xFF3E2723)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF795548),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

// DATA KOSONG
class _Kosong extends StatelessWidget {
  final String pesan;
  final IconData ikon;

  const _Kosong({required this.pesan, required this.ikon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(ikon, size: 45, color: const Color(0xFF795548)),
          const SizedBox(height: 10),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF795548), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
