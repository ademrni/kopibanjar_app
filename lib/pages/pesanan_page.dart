import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/menu_kopi.dart';
import '../models/pelanggan.dart';
import '../helpers/database_helper.dart';
import '../helpers/session_helper.dart';
import 'struk_page.dart';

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
  bool _tampilPembayaran = false;
  bool _memuatPelanggan = false;

  String _metodePembayaran = 'Tunai';
  int? _idPelanggan;

  List<Pelanggan> _daftarPelanggan = [];

  final TextEditingController _nominalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nominalController.text = '0';
  }

  @override
  void dispose() {
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _muatPelanggan() async {
    setState(() {
      _memuatPelanggan = true;
    });

    try {
      final hasil = await DatabaseHelper.instance.getAllPelanggan();

      if (!mounted) return;

      setState(() {
        _daftarPelanggan = hasil;
        _memuatPelanggan = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _memuatPelanggan = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat pelanggan: $e')));
    }
  }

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

  int get _nominalBayar {
    final angka = _nominalController.text.replaceAll(RegExp(r'[^0-9]'), '');

    return int.tryParse(angka) ?? 0;
  }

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

  int _hitungTotal() {
    return _kelompokkanPesanan().fold<int>(
      0,
      (sum, item) => sum + item.subtotal,
    );
  }

  void _bukaPembayaran() {
    if (widget.pesanan.isEmpty) return;

    setState(() {
      _tampilPembayaran = true;
      _metodePembayaran = 'Tunai';
      _nominalController.text = '0';
    });

    _muatPelanggan();
  }

  void _kembaliKePesanan() {
    if (_sedangCheckout) return;

    setState(() {
      _tampilPembayaran = false;
    });
  }

  void _ubahMetodePembayaran(String metode, int total) {
    setState(() {
      _metodePembayaran = metode;

      if (metode == 'Tunai') {
        _nominalController.text = '0';
      } else {
        _nominalController.text = total.toString();
      }
    });
  }

  // ==========================================
  // PROSES CHECKOUT DAN STRUK
  // ==========================================

  Future<void> _prosesCheckout() async {
    if (_sedangCheckout || widget.pesanan.isEmpty) return;

    final total = _hitungTotal();
    final nominalBayar = _nominalBayar;

    if (nominalBayar < total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nominal pembayaran belum mencukupi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_metodePembayaran != 'Tunai' && nominalBayar != total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembayaran Transfer dan QRIS harus sesuai total belanja.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Salin rincian pesanan sebelum keranjang dikosongkan.
    final itemsStruk = _kelompokkanPesanan()
        .map(
          (item) => ItemStruk(
            nama: item.menu.nama,
            harga: item.menu.harga,
            jumlah: item.jumlah,
          ),
        )
        .toList();

    final metodeSelesai = _metodePembayaran;

    String namaPelanggan = '';

    for (final pelanggan in _daftarPelanggan) {
      if (pelanggan.id == _idPelanggan) {
        namaPelanggan = pelanggan.nama;
        break;
      }
    }

    setState(() {
      _sedangCheckout = true;
    });

    try {
      final idKaryawan = await SessionHelper.getId();
      final namaKasir = await SessionHelper.getNama() ?? 'Kasir';

      final nomorFaktur = await DatabaseHelper.instance.simpanTransaksiPOS(
        pesanan: List<MenuKopi>.from(widget.pesanan),
        idKaryawan: idKaryawan,
        idPelanggan: _idPelanggan,
        metodePembayaran: metodeSelesai,
        nominalBayar: nominalBayar.toDouble(),
      );

      if (!mounted) return;

      final kembalian = nominalBayar - total;
      final sekarang = DateTime.now();

      final tanggal =
          '${sekarang.day.toString().padLeft(2, '0')}/'
          '${sekarang.month.toString().padLeft(2, '0')}/'
          '${sekarang.year} '
          '${sekarang.hour.toString().padLeft(2, '0')}:'
          '${sekarang.minute.toString().padLeft(2, '0')}';

      // Kosongkan keranjang setelah transaksi berhasil disimpan.
      widget.onCheckout();

      setState(() {
        _tampilPembayaran = false;
        _idPelanggan = null;
        _nominalController.text = '0';
      });

      // Buka halaman struk.
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (context) => StrukPage(
            nomorFaktur: nomorFaktur,
            tanggal: tanggal,
            namaKasir: namaKasir,
            namaPelanggan: namaPelanggan,
            items: itemsStruk,
            metodePembayaran: metodeSelesai,
            total: total,
            bayar: nominalBayar,
            kembali: kembalian,
          ),
        ),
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
    final total = _hitungTotal();

    return Scaffold(
      appBar: AppBar(
        leading: _tampilPembayaran
            ? IconButton(
                onPressed: _sedangCheckout ? null : _kembaliKePesanan,
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Kembali ke pesanan',
              )
            : null,
        title: Text(
          _tampilPembayaran ? 'Pembayaran' : 'Pesanan Air Sign Coffee',
        ),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: const Color(0xFFFFF8E1),
      ),
      body: _tampilPembayaran
          ? _buildHalamanPembayaran(total)
          : _buildDaftarPesanan(daftarItem, total),
    );
  }

  // ==========================================
  // HALAMAN DAFTAR PESANAN
  // ==========================================

  Widget _buildDaftarPesanan(List<ItemPesanan> daftarItem, int total) {
    if (daftarItem.isEmpty) {
      return const Center(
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
      );
    }

    return Column(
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
                            onPressed: () => widget.onHapus(menu),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Color(0xFF8D3F2B),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Harga satuan: ${_formatRupiah(menu.harga)}',
                        style: const TextStyle(color: Color(0xFF6D4C41)),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Text(
                            'Jumlah:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            onPressed: () => widget.onKurang(menu),
                            icon: const Icon(Icons.remove_circle_outline),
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
                            onPressed: () => widget.onTambah(menu),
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
                  'Total Belanja: ${_formatRupiah(total)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3E2723),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _bukaPembayaran,
                  icon: const Icon(Icons.shopping_cart_checkout),
                  label: const Text('Checkout'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // HALAMAN PEMBAYARAN
  // ==========================================

  Widget _buildHalamanPembayaran(int total) {
    final kembalian = _nominalBayar >= total ? _nominalBayar - total : 0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Total: ${_formatRupiah(total)}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E2723),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Pilih Pelanggan (Opsional)',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E2723),
              ),
            ),
            const SizedBox(height: 8),

            if (_memuatPelanggan)
              const LinearProgressIndicator()
            else
              DropdownButtonFormField<int?>(
                initialValue: _idPelanggan,
                isExpanded: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                  hintText: 'Pilih pelanggan',
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Pelanggan Umum'),
                  ),
                  ..._daftarPelanggan
                      .where((p) => p.id != null)
                      .map(
                        (p) => DropdownMenuItem<int?>(
                          value: p.id,
                          child: Text(p.nama),
                        ),
                      ),
                ],
                onChanged: _sedangCheckout
                    ? null
                    : (value) {
                        setState(() {
                          _idPelanggan = value;
                        });
                      },
              ),

            const SizedBox(height: 20),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E2723),
              ),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _tombolMetode('Tunai', Icons.payments_outlined, total),
                _tombolMetode(
                  'Transfer',
                  Icons.account_balance_outlined,
                  total,
                ),
                _tombolMetode('QRIS', Icons.qr_code_2, total),
              ],
            ),

            const SizedBox(height: 20),
            Text(
              _metodePembayaran == 'Tunai'
                  ? 'Nominal Uang Diterima'
                  : 'Nominal Pembayaran',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E2723),
              ),
            ),
            const SizedBox(height: 8),

            TextField(
              controller: _nominalController,
              enabled: !_sedangCheckout && _metodePembayaran == 'Tunai',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixText: 'Rp ',
                hintText: 'Masukkan nominal pembayaran',
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),

            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Belanja'),
                      Text(_formatRupiah(total)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Kembalian'),
                      Text(
                        _formatRupiah(kembalian),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _sedangCheckout ? null : _prosesCheckout,
              icon: _sedangCheckout
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _sedangCheckout ? 'Memproses...' : 'Simpan Transaksi',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _sedangCheckout ? null : _kembaliKePesanan,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali ke Pesanan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tombolMetode(String metode, IconData ikon, int total) {
    final dipilih = _metodePembayaran == metode;

    return ChoiceChip(
      selected: dipilih,
      avatar: Icon(ikon, size: 18),
      label: Text(metode),
      selectedColor: const Color(0xFFD7CCC8),
      onSelected: _sedangCheckout
          ? null
          : (_) => _ubahMetodePembayaran(metode, total),
    );
  }
}
