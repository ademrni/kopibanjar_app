import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/database_helper.dart';
import '../models/karyawan.dart';

class MasterKaryawanPage extends StatefulWidget {
  const MasterKaryawanPage({super.key});

  @override
  State<MasterKaryawanPage> createState() => _MasterKaryawanPageState();
}

class _MasterKaryawanPageState extends State<MasterKaryawanPage> {
  List<Karyawan> _daftarKaryawan = [];
  bool _isLoading = true;

  int? _kasirAktifId;
  String? _kasirAktifNama;

  final Color cokelat = const Color(0xFF3E2723);

  static const String _activeCashierIdKey = 'active_cashier_id';
  static const String _activeCashierNameKey = 'active_cashier_name';

  @override
  void initState() {
    super.initState();
    _muatKaryawan();
  }

  Future<void> _muatKaryawan() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final data = await DatabaseHelper.instance.getAllKaryawan();

      if (!mounted) return;

      setState(() {
        _kasirAktifId = prefs.getInt(_activeCashierIdKey);
        _kasirAktifNama = prefs.getString(_activeCashierNameKey);
        _daftarKaryawan = data.map((item) => Karyawan.fromMap(item)).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat karyawan: $e')));
    }
  }

  Future<void> _pilihKasirAktif(Karyawan karyawan) async {
    if (karyawan.statusAktif != 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Karyawan nonaktif tidak bisa dipilih sebagai kasir aktif.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt(_activeCashierIdKey, karyawan.id!);
      await prefs.setString(_activeCashierNameKey, karyawan.namaKaryawan);

      if (!mounted) return;

      setState(() {
        _kasirAktifId = karyawan.id;
        _kasirAktifNama = karyawan.namaKaryawan;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${karyawan.namaKaryawan} berhasil dipilih sebagai kasir aktif.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memilih kasir aktif: $e')));
    }
  }

  Future<void> _formKaryawan({Karyawan? karyawan}) async {
    final formKey = GlobalKey<FormState>();

    final kodeController = TextEditingController(
      text: karyawan?.kodeKaryawan ?? '',
    );
    final namaController = TextEditingController(
      text: karyawan?.namaKaryawan ?? '',
    );
    final pinController = TextEditingController(text: karyawan?.pin ?? '');

    String jabatan = karyawan?.jabatan ?? 'Kasir';
    String peran = karyawan?.peran ?? 'Kasir';

    final messenger = ScaffoldMessenger.of(context);

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                karyawan == null ? 'Tambah Karyawan' : 'Edit Karyawan',
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: kodeController,
                          decoration: const InputDecoration(
                            labelText: 'Kode Karyawan',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Kode karyawan wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: namaController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Karyawan',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama karyawan wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: jabatan,
                          decoration: const InputDecoration(
                            labelText: 'Jabatan',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Kasir',
                              child: Text('Kasir'),
                            ),
                            DropdownMenuItem(
                              value: 'Barista',
                              child: Text('Barista'),
                            ),
                            DropdownMenuItem(
                              value: 'Supervisor',
                              child: Text('Supervisor'),
                            ),
                            DropdownMenuItem(
                              value: 'Manajer',
                              child: Text('Manajer'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => jabatan = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: peran,
                          decoration: const InputDecoration(
                            labelText: 'Peran',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Admin',
                              child: Text('Admin'),
                            ),
                            DropdownMenuItem(
                              value: 'Kasir',
                              child: Text('Kasir'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => peran = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: pinController,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            labelText: 'PIN (4–6 angka)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null ||
                                !RegExp(r'^\d{4,6}$').hasMatch(value)) {
                              return 'PIN harus 4–6 angka';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final data = Karyawan(
                      id: karyawan?.id,
                      kodeKaryawan: kodeController.text.trim(),
                      namaKaryawan: namaController.text.trim(),
                      jabatan: jabatan,
                      pin: pinController.text.trim(),
                      peran: peran,
                      statusAktif: karyawan?.statusAktif ?? 1,
                      createdAt: karyawan?.createdAt,
                    );

                    try {
                      final map = data.toMap()..remove('id');

                      if (karyawan == null) {
                        await DatabaseHelper.instance.insertKaryawan(map);
                      } else {
                        await DatabaseHelper.instance.updateKaryawan(
                          karyawan.id!,
                          map,
                        );
                      }

                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);

                      await _muatKaryawan();

                      if (!mounted) return;

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            karyawan == null
                                ? 'Karyawan berhasil ditambahkan'
                                : 'Data karyawan berhasil diperbarui',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      messenger.showSnackBar(
                        SnackBar(content: Text('Gagal menyimpan data: $e')),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    kodeController.dispose();
    namaController.dispose();
    pinController.dispose();
  }

  Future<void> _ubahStatus(Karyawan karyawan) async {
    if (karyawan.id == _kasirAktifId && karyawan.statusAktif == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih kasir aktif yang lain sebelum menonaktifkan karyawan ini.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      await DatabaseHelper.instance.updateKaryawan(karyawan.id!, {
        'status_aktif': karyawan.statusAktif == 1 ? 0 : 1,
      });

      if (!mounted) return;
      await _muatKaryawan();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e')));
    }
  }

  Future<void> _hapusKaryawan(Karyawan karyawan) async {
    if (karyawan.id == _kasirAktifId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kasir aktif tidak dapat dihapus. Pilih kasir lain terlebih dahulu.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Karyawan'),
        content: Text('Yakin ingin menghapus ${karyawan.namaKaryawan}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await DatabaseHelper.instance.deleteKaryawan(karyawan.id!);

      if (!mounted) return;
      await _muatKaryawan();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus karyawan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Karyawan'),
        backgroundColor: cokelat,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _muatKaryawan,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_kasirAktifId != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: Colors.blue),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Kasir Aktif: ${_kasirAktifNama ?? "-"}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: _daftarKaryawan.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 70,
                                color: Colors.brown,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Belum ada data karyawan',
                                style: TextStyle(fontSize: 16),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Tekan tombol + untuk menambahkan karyawan.',
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _muatKaryawan,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _daftarKaryawan.length,
                            itemBuilder: (context, index) {
                              final karyawan = _daftarKaryawan[index];
                              final aktif = karyawan.statusAktif == 1;
                              final kasirTerpilih =
                                  karyawan.id == _kasirAktifId;

                              return Card(
                                color: Colors.white,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: kasirTerpilih
                                        ? Colors.blue
                                        : Colors.transparent,
                                    width: kasirTerpilih ? 3 : 0,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(12),
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFFD7CCC8),
                                    child: Icon(Icons.person, color: cokelat),
                                  ),
                                  title: Text(
                                    karyawan.namaKaryawan,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Kode: ${karyawan.kodeKaryawan}'),
                                        Text('Jabatan: ${karyawan.jabatan}'),
                                        Text('Peran: ${karyawan.peran}'),
                                        const SizedBox(height: 5),
                                        Text(
                                          aktif ? 'Aktif' : 'Nonaktif',
                                          style: TextStyle(
                                            color: aktif
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (kasirTerpilih)
                                          const Padding(
                                            padding: EdgeInsets.only(top: 5),
                                            child: Text(
                                              'KASIR AKTIF',
                                              style: TextStyle(
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: kasirTerpilih
                                            ? 'Kasir aktif'
                                            : 'Pilih sebagai kasir aktif',
                                        onPressed: kasirTerpilih
                                            ? null
                                            : () => _pilihKasirAktif(karyawan),
                                        icon: Icon(
                                          kasirTerpilih
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: kasirTerpilih
                                              ? Colors.blue
                                              : Colors.grey,
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            _formKaryawan(karyawan: karyawan);
                                          } else if (value == 'status') {
                                            _ubahStatus(karyawan);
                                          } else if (value == 'hapus') {
                                            _hapusKaryawan(karyawan);
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Edit'),
                                          ),
                                          PopupMenuItem(
                                            value: 'status',
                                            child: Text(
                                              aktif
                                                  ? 'Nonaktifkan'
                                                  : 'Aktifkan',
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'hapus',
                                            child: Text('Hapus'),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _formKaryawan(),
        backgroundColor: cokelat,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
