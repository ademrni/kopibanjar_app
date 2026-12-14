import 'package:flutter/material.dart';

import '../helpers/database_helper.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  late Future<List<Map<String, dynamic>>> _riwayat;

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
  }

  void _muatRiwayat() {
    _riwayat = DatabaseHelper.instance.getAllTransaksi();
  }

  String _rupiah(dynamic angka) {
    final nilai = (angka as num).round().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < nilai.length; i++) {
      if (i > 0 && (nilai.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(nilai[i]);
    }

    return 'Rp ${buffer.toString()}';
  }

  String _tanggal(String tanggal) {
    try {
      final date = DateTime.parse(tanggal);
      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year} ${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return tanggal;
    }
  }

  Future<void> _lihatDetail(Map<String, dynamic> transaksi) async {
    final id = transaksi['id'] as int;
    final detail = await DatabaseHelper.instance.getDetailTransaksi(id);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Transaksi'),
        content: SizedBox(
          width: 400,
          child: detail.isEmpty
              ? const Text('Detail transaksi tidak ditemukan.')
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Faktur: ${transaksi['nomor_faktur']}'),
                    const Divider(),
                    ...detail.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['nama_produk'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${item['jumlah']} x '
                              '${_rupiah(item['harga_satuan'])}',
                            ),
                            Text('Subtotal: ${_rupiah(item['subtotal'])}'),
                          ],
                        ),
                      );
                    }),
                    const Divider(),
                    Text(
                      'Total: ${_rupiah(transaksi['total'])}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    setState(_muatRiwayat);
    await _riwayat;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: const Color(0xFFFFF8E1),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => setState(_muatRiwayat),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _riwayat,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat riwayat: ${snapshot.error}'),
            );
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: Color(0xFF6D4C41),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum Ada Riwayat Transaksi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text('Transaksi yang berhasil akan muncul di sini.'),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: data.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final transaksi = data[index];

                return Card(
                  color: Colors.white,
                  elevation: 2,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFE0B2),
                      child: Icon(Icons.receipt, color: Color(0xFF3E2723)),
                    ),
                    title: Text(
                      transaksi['nomor_faktur'].toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2723),
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _tanggal(transaksi['tanggal_transaksi'].toString()),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _rupiah(transaksi['total']),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8D3F2B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Lihat detail',
                      icon: const Icon(
                        Icons.visibility_outlined,
                        color: Color(0xFF6D4C41),
                      ),
                      onPressed: () => _lihatDetail(transaksi),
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
