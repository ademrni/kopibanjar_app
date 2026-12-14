import 'package:flutter/material.dart';

import '../models/menu_kopi.dart';
import '../helpers/database_helper.dart';

// Data produk dan jumlah pesanan
class ItemPesanan {
  final MenuKopi menu;
  final int jumlah;

  ItemPesanan({required this.menu, required this.jumlah});

  int get subtotal => menu.harga * jumlah;
}

class PesananPage extends StatefulWidget {
  const PesananPage({
    super.key,
    required this.pesanan,
    required this.onTambah,
    required this.onKurang,
    required this.onHapus,
    required this.onCheckout,
  });

  final List<MenuKopi> pesanan;
  final ValueChanged<MenuKopi> onTambah;
  final ValueChanged<MenuKopi> onKurang;
  final ValueChanged<MenuKopi> onHapus;
  final VoidCallback onCheckout;

  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage> {
  bool _sedangCheckout = false;

  String _formatRupiah(int angka) {
    final str = angka.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }

    return 'Rp ${buffer.toString()}';
  }

  // Menggabungkan produk dengan ID yang sama
  List<ItemPesanan> _kelompokkanPesanan() {
    final Map<String, ItemPesanan> hasil = {};

    for (final item in widget.pesanan) {
      final id = item.id;

      if (hasil.containsKey(id)) {
        final lama = hasil[id]!;

        hasil[id] = ItemPesanan(menu: lama.menu, jumlah: lama.jumlah + 1);
      } else {
        hasil[id] = ItemPesanan(menu: item, jumlah: 1);
      }
    }

    return hasil.values.toList();
  }

  // Proses checkout ke SQLite
  Future<void> _prosesCheckout() async {
    if (_sedangCheckout || widget.pesanan.isEmpty) return;

    setState(() {
      _sedangCheckout = true;
    });

    try {
      final nomorFaktur = await DatabaseHelper.instance.simpanTransaksi(
        List<MenuKopi>.from(widget.pesanan),
      );

      if (!mounted) return;

      // Kosongkan keranjang hanya jika transaksi berhasil
      widget.onCheckout();

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(Icons.check_circle, color: Colors.green, size: 55),
            title: const Text(
              'Transaksi Berhasil!',
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Pesanan berhasil disimpan ke database.'),
                const SizedBox(height: 12),
                const Text(
                  'Nomor Faktur:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                SelectableText(
                  nomorFaktur,
                  style: const TextStyle(
                    color: Color(0xFF6D4C41),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Selesai'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Checkout gagal: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sedangCheckout = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftarItem = _kelompokkanPesanan();

    final total = daftarItem.fold<int>(0, (sum, item) => sum + item.subtotal);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Air Sign Coffee'),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: const Color(0xFFFFF8E1),
      ),
      body: daftarItem.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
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
                      'Belum Ada Pesanan Aktif',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2723),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Pilih menu favoritmu pada tab Menu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: daftarItem.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = daftarItem[index];
                      final menu = item.menu;

                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      menu.nama,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF3E2723),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus produk',
                                    onPressed: _sedangCheckout
                                        ? null
                                        : () => widget.onHapus(menu),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Color(0xFF8D3F2B),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'Harga satuan: ${_formatRupiah(menu.harga)}',
                                style: const TextStyle(
                                  color: Color(0xFF6D4C41),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Text(
                                    'Jumlah:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton(
                                    onPressed: _sedangCheckout
                                        ? null
                                        : () => widget.onKurang(menu),
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                    color: const Color(0xFF8D3F2B),
                                  ),
                                  Text(
                                    '${item.jumlah}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _sedangCheckout
                                        ? null
                                        : () => widget.onTambah(menu),
                                    icon: const Icon(Icons.add_circle_outline),
                                    color: const Color(0xFF8D3F2B),
                                  ),
                                  const Spacer(),
                                  Flexible(
                                    child: Text(
                                      _formatRupiah(item.subtotal),
                                      textAlign: TextAlign.end,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Color(0xFF3E2723),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Total: ${_formatRupiah(total)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3E2723),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _sedangCheckout ? null : _prosesCheckout,
                          icon: _sedangCheckout
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.shopping_cart_checkout),
                          label: Text(
                            _sedangCheckout ? 'Memproses...' : 'Checkout',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
