import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/produk.dart';
import '../helpers/database_helper.dart';

class FormProdukPage extends StatefulWidget {
  final Produk? produk;

  const FormProdukPage({super.key, this.produk});

  @override
  State<FormProdukPage> createState() => _FormProdukPageState();
}

class _FormProdukPageState extends State<FormProdukPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _hargaBeliController = TextEditingController();
  final _hargaJualController = TextEditingController();
  final _stokController = TextEditingController();
  final _diskonController = TextEditingController(text: '0');
  final _gambarController = TextEditingController();

  String _kategoriTerpilih = 'Coffee';
  Uint8List? _fotoBaru;

  final List<String> _kategoriList = [
    'Coffee',
    'Signature Coffee',
    'Fruit Coffee',
    'Milk Coffee',
    'Non-Coffee',
    'Cemilan',
    'Makanan Berat',
  ];

  bool _sedangMenyimpan = false;

  bool get _isEditMode => widget.produk != null;

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      final p = widget.produk!;

      _kodeController.text = p.kodeProduk;
      _namaController.text = p.nama;
      _kategoriTerpilih = _kategoriList.contains(p.kategori)
          ? p.kategori
          : 'Coffee';
      _hargaBeliController.text = p.hargaBeli.toInt().toString();
      _hargaJualController.text = p.hargaJual.toInt().toString();
      _stokController.text = p.stok.toString();
      _diskonController.text = p.diskonPersen.toString();
      _gambarController.text = p.gambarUrl;

      if (p.gambarUrl.startsWith('base64:')) {
        try {
          _fotoBaru = base64Decode(p.gambarUrl.substring(7));
        } catch (_) {
          _fotoBaru = null;
        }
      }
    } else {
      _kodeController.text = 'ASC-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _hargaBeliController.dispose();
    _hargaJualController.dispose();
    _stokController.dispose();
    _diskonController.dispose();
    _gambarController.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1000,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        _fotoBaru = bytes;
        _gambarController.text = 'base64:${base64Encode(bytes)}';
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memilih foto: $e')));
    }
  }

  Widget _buildPreviewFoto() {
    Widget gambar;

    if (_fotoBaru != null) {
      gambar = Image.memory(
        _fotoBaru!,
        width: double.infinity,
        height: 190,
        fit: BoxFit.cover,
      );
    } else if (_gambarController.text.isNotEmpty &&
        !_gambarController.text.startsWith('base64:')) {
      gambar = Image.asset(
        _gambarController.text,
        width: double.infinity,
        height: 190,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholderFoto(),
      );
    } else {
      gambar = _placeholderFoto();
    }

    return ClipRRect(borderRadius: BorderRadius.circular(12), child: gambar);
  }

  Widget _placeholderFoto() {
    return Container(
      width: double.infinity,
      height: 190,
      color: Colors.brown.shade50,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo, size: 45, color: Colors.brown),
          SizedBox(height: 8),
          Text('Belum ada foto produk'),
        ],
      ),
    );
  }

  Future<void> _simpanKeDatabase() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _sedangMenyimpan = true);

    try {
      final beli = double.parse(_hargaBeliController.text.trim());
      final jual = double.parse(_hargaJualController.text.trim());
      final stok = int.parse(_stokController.text.trim());
      final diskon = int.tryParse(_diskonController.text.trim()) ?? 0;

      final produkData = Produk(
        id: _isEditMode ? widget.produk!.id : null,
        kodeProduk: _kodeController.text.trim(),
        nama: _namaController.text.trim(),
        kategori: _kategoriTerpilih,
        hargaBeli: beli,
        hargaJual: jual,
        stok: stok,
        gambarUrl: _gambarController.text.trim(),
        diskonPersen: diskon,
      );

      if (_isEditMode) {
        await DatabaseHelper.instance.updateProduk(produkData);
      } else {
        await DatabaseHelper.instance.insertProduk(produkData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Produk berhasil diperbarui!'
                : 'Produk berhasil ditambahkan!',
          ),
          backgroundColor: const Color(0xFF795548),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan produk: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sedangMenyimpan = false);
      }
    }
  }

  Widget _buildInput({
    required String label,
    required TextEditingController controller,
    bool angka = false,
    bool wajib = true,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: angka ? TextInputType.number : TextInputType.text,
      inputFormatters: angka ? [FilteringTextInputFormatter.digitsOnly] : null,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
      ),
      validator: (value) {
        if (wajib && (value == null || value.trim().isEmpty)) {
          return '$label wajib diisi';
        }

        if (angka && wajib) {
          final number = num.tryParse(value ?? '');

          if (number == null || number < 0) {
            return 'Masukkan angka yang valid';
          }
        }

        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Produk' : 'Tambah Produk'),
        backgroundColor: const Color(0xFF795548),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Form Data Produk Air Sign Coffee',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
              const SizedBox(height: 20),

              _buildInput(
                label: 'Kode Produk',
                controller: _kodeController,
                readOnly: _isEditMode,
              ),
              const SizedBox(height: 16),

              _buildInput(label: 'Nama Produk', controller: _namaController),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _kategoriTerpilih,
                decoration: const InputDecoration(
                  labelText: 'Kategori Produk',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _kategoriList.map((kategori) {
                  return DropdownMenuItem(
                    value: kategori,
                    child: Text(kategori),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _kategoriTerpilih = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              _buildInput(
                label: 'Harga Modal (Rp)',
                controller: _hargaBeliController,
                angka: true,
              ),
              const SizedBox(height: 16),

              _buildInput(
                label: 'Harga Jual (Rp)',
                controller: _hargaJualController,
                angka: true,
              ),
              const SizedBox(height: 16),

              _buildInput(
                label: 'Stok Produk',
                controller: _stokController,
                angka: true,
              ),
              const SizedBox(height: 16),

              _buildInput(
                label: 'Diskon (%)',
                controller: _diskonController,
                angka: true,
              ),
              const SizedBox(height: 22),

              const Text(
                'Foto Produk',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
              const SizedBox(height: 10),

              _buildPreviewFoto(),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _sedangMenyimpan ? null : _pilihFoto,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('PILIH FOTO DARI PERANGKAT'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF795548),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _sedangMenyimpan ? null : _simpanKeDatabase,
                  icon: _sedangMenyimpan
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isEditMode ? 'PERBARUI PRODUK' : 'SIMPAN PRODUK',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF795548),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
