import 'dart:convert';

import 'package:flutter/material.dart';

import '../helpers/database_helper.dart';
import '../models/produk.dart';
import 'form_produk_page.dart';

class KelolaProdukPage extends StatefulWidget {
  const KelolaProdukPage({super.key, this.refreshKey = 0});

  final int refreshKey;

  @override
  State<KelolaProdukPage> createState() => _KelolaProdukPageState();
}

class _KelolaProdukPageState extends State<KelolaProdukPage> {
  final TextEditingController _searchController = TextEditingController();

  List<Produk> _daftarProduk = [];
  bool _sedangMemuat = true;
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    _muatProduk();
  }

  @override
  void didUpdateWidget(covariant KelolaProdukPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshKey != widget.refreshKey) {
      _muatProduk();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _muatProduk() async {
    setState(() {
      _sedangMemuat = true;
    });

    try {
      final hasil = _kataKunci.isEmpty
          ? await DatabaseHelper.instance.getAllProduk()
          : await DatabaseHelper.instance.searchProduk(_kataKunci);

      if (!mounted) return;

      setState(() {
        _daftarProduk = hasil;
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _sedangMemuat = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat produk: $e')));
    }
  }

  String _rupiah(double angka) {
    final nilai = angka.toInt().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < nilai.length; i++) {
      if (i > 0 && (nilai.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(nilai[i]);
    }

    return 'Rp ${buffer.toString()}';
  }

  Widget _gambarKosong() {
    return Container(
      width: 75,
      height: 75,
      color: Colors.brown.shade50,
      child: const Icon(Icons.local_cafe, size: 35),
    );
  }

  Widget _tampilkanGambar(String gambar) {
    if (gambar.startsWith('base64:')) {
      try {
        return Image.memory(
          base64Decode(gambar.substring(7)),
          width: 75,
          height: 75,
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
        width: 75,
        height: 75,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _gambarKosong(),
      );
    }

    return _gambarKosong();
  }

  Future<void> _bukaForm({Produk? produk}) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormProdukPage(produk: produk)),
    );

    if (hasil == true && mounted) {
      await _muatProduk();
    }
  }

  Future<void> _hapusProduk(Produk produk) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Apakah kamu yakin ingin menghapus ${produk.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await DatabaseHelper.instance.deleteProduk(produk.id!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${produk.nama} berhasil dihapus')),
      );

      await _muatProduk();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus produk: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: const Color(0xFFFFF8E1),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        backgroundColor: const Color(0xFF795548),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                _kataKunci = value.trim();
                _muatProduk();
              },
              decoration: InputDecoration(
                hintText: 'Cari nama produk...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _kataKunci = '';
                    _muatProduk();
                  },
                  icon: const Icon(Icons.close),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: _sedangMemuat
                ? const Center(child: CircularProgressIndicator())
                : _daftarProduk.isEmpty
                ? const Center(child: Text('Belum ada produk tersedia.'))
                : RefreshIndicator(
                    onRefresh: _muatProduk,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                      itemCount: _daftarProduk.length,
                      itemBuilder: (context, index) {
                        final produk = _daftarProduk[index];

                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: _tampilkanGambar(produk.gambarUrl),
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
                                          fontSize: 16,
                                          color: Color(0xFF3E2723),
                                        ),
                                      ),
                                      Text(produk.kodeProduk),
                                      Text(produk.kategori),
                                      const SizedBox(height: 5),
                                      Text(
                                        'Modal: ${_rupiah(produk.hargaBeli)}',
                                      ),
                                      Text(
                                        'Jual: ${_rupiah(produk.hargaJual)}',
                                      ),
                                      Text('Stok: ${produk.stok}'),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit produk',
                                      onPressed: () =>
                                          _bukaForm(produk: produk),
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Hapus produk',
                                      onPressed: () => _hapusProduk(produk),
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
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
          ),
        ],
      ),
    );
  }
}
