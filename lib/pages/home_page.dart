import 'package:flutter/material.dart';

import '../helpers/database_helper.dart';
import '../models/produk.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Produk>> _futureProduk;

  static const Color cokelat = Color(0xFF3E2723);
  static const Color cokelatMuda = Color(0xFF6D4C41);
  static const Color krem = Color(0xFFFFF8E1);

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
                'Gagal memuat data produk: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final daftarProduk = snapshot.data ?? [];

          final totalProduk = daftarProduk.length;
          final stokAman = daftarProduk.where((item) => item.stok > 5).length;
          final stokMenipis = daftarProduk
              .where((item) => item.stok >= 1 && item.stok <= 5)
              .length;
          final stokHabis = daftarProduk.where((item) => item.stok <= 0).length;

          return RefreshIndicator(
            onRefresh: _refreshProduk,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final lebar = constraints.maxWidth;
                final jumlahKolom = lebar >= 800 ? 4 : 2;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // HEADER TOKO
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3E2723), Color(0xFF795548)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: cokelat.withValues(alpha: 0.20),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.asset(
                              'assets/images/logo_air_sign_coffe.png',
                              width: 95,
                              height: 95,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 95,
                                  height: 95,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.coffee_rounded,
                                    size: 60,
                                    color: krem,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 18),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AIR SIGN COFFEE',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: krem,
                                    letterSpacing: 1,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Good Coffee, Good Mood',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFFD7CCC8),
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Selamat datang di aplikasi kasir kami!',
                                  style: TextStyle(fontSize: 12, color: krem),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // JUDUL RINGKASAN
                    const Row(
                      children: [
                        Icon(Icons.dashboard_rounded, color: cokelat, size: 24),
                        SizedBox(width: 9),
                        Text(
                          'Ringkasan Menu & Stok',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: cokelat,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Pantau kondisi persediaan produk toko.',
                      style: TextStyle(fontSize: 13, color: cokelatMuda),
                    ),

                    const SizedBox(height: 16),

                    // KARTU RINGKASAN
                    GridView.count(
                      crossAxisCount: jumlahKolom,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: lebar >= 800 ? 1.8 : 1.45,
                      children: [
                        _StatBox(
                          label: 'Total Menu',
                          value: '$totalProduk',
                          icon: Icons.coffee,
                          warna: const Color(0xFF795548),
                        ),
                        _StatBox(
                          label: 'Stok Aman',
                          value: '$stokAman',
                          icon: Icons.check_circle,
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
                          icon: Icons.cancel,
                          warna: const Color(0xFFD32F2F),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // INFORMASI
                    Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE0B2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: cokelat, size: 28),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Pastikan stok produk selalu diperiksa agar kegiatan penjualan berjalan lancar.',
                              style: TextStyle(fontSize: 13, color: cokelat),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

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
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: warna.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withValues(alpha: 0.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 29, color: warna),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6D4C41),
            ),
          ),
        ],
      ),
    );
  }
}
