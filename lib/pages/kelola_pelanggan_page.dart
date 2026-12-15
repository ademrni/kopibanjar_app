import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/database_helper.dart';
import '../models/pelanggan.dart';

class KelolaPelangganPage extends StatefulWidget {
  const KelolaPelangganPage({super.key});

  @override
  State<KelolaPelangganPage> createState() => _KelolaPelangganPageState();
}

class _KelolaPelangganPageState extends State<KelolaPelangganPage> {
  List<Pelanggan> daftarPelanggan = [];
  final TextEditingController pencarianController = TextEditingController();

  bool sedangMemuat = true;

  @override
  void initState() {
    super.initState();
    muatPelanggan();
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  Future<void> muatPelanggan() async {
    setState(() => sedangMemuat = true);

    final data = await DatabaseHelper.instance.getAllPelanggan();

    if (!mounted) return;

    setState(() {
      daftarPelanggan = data;
      sedangMemuat = false;
    });
  }

  Future<void> cariPelanggan(String keyword) async {
    final data = keyword.isEmpty
        ? await DatabaseHelper.instance.getAllPelanggan()
        : await DatabaseHelper.instance.searchPelanggan(keyword);

    if (!mounted) return;

    setState(() {
      daftarPelanggan = data;
    });
  }

  // Membuka WhatsApp pelanggan
  Future<void> bukaWhatsApp(Pelanggan pelanggan) async {
    String nomor = pelanggan.nomorHp.replaceAll(RegExp(r'[^0-9]'), '');

    // Mengubah nomor Indonesia menjadi format internasional
    if (nomor.startsWith('0')) {
      nomor = '62${nomor.substring(1)}';
    } else if (nomor.startsWith('8')) {
      nomor = '62$nomor';
    }

    if (nomor.isEmpty) {
      tampilkanPesan('Nomor WhatsApp tidak valid.');
      return;
    }

    final Uri url = Uri.https('wa.me', '/$nomor');

    try {
      final berhasil = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && mounted) {
        tampilkanPesan('Tidak dapat membuka WhatsApp.');
      }
    } catch (e) {
      if (mounted) {
        tampilkanPesan('Gagal membuka WhatsApp.');
      }
    }
  }

  // Membuka alamat pelanggan di Google Maps
  Future<void> bukaGoogleMaps(Pelanggan pelanggan) async {
    final Uri url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': pelanggan.alamat,
    });

    try {
      final berhasil = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && mounted) {
        tampilkanPesan('Tidak dapat membuka Google Maps.');
      }
    } catch (e) {
      if (mounted) {
        tampilkanPesan('Gagal membuka Google Maps.');
      }
    }
  }

  void tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> tampilkanForm({Pelanggan? pelanggan}) async {
    final namaController = TextEditingController(text: pelanggan?.nama ?? '');
    final hpController = TextEditingController(text: pelanggan?.nomorHp ?? '');
    final alamatController = TextEditingController(
      text: pelanggan?.alamat ?? '',
    );

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            pelanggan == null ? 'Tambah Pelanggan' : 'Edit Pelanggan',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pelanggan',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hpController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP / WhatsApp',
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: alamatController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alamat',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (namaController.text.trim().isEmpty ||
                    hpController.text.trim().isEmpty ||
                    alamatController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Semua data harus diisi.')),
                  );
                  return;
                }

                final data = Pelanggan(
                  id: pelanggan?.id,
                  nama: namaController.text.trim(),
                  nomorHp: hpController.text.trim(),
                  alamat: alamatController.text.trim(),
                );

                if (pelanggan == null) {
                  await DatabaseHelper.instance.insertPelanggan(data);
                } else {
                  await DatabaseHelper.instance.updatePelanggan(data);
                }

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    namaController.dispose();
    hpController.dispose();
    alamatController.dispose();

    if (hasil == true && mounted) {
      await muatPelanggan();

      if (!mounted) return;

      tampilkanPesan(
        pelanggan == null
            ? 'Pelanggan berhasil ditambahkan.'
            : 'Data pelanggan berhasil diperbarui.',
      );
    }
  }

  Future<void> hapusPelanggan(Pelanggan pelanggan) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Pelanggan'),
        content: Text('Apakah kamu yakin ingin menghapus ${pelanggan.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await DatabaseHelper.instance.deletePelanggan(pelanggan.id!);

      if (!mounted) return;

      await muatPelanggan();

      if (!mounted) return;

      tampilkanPesan('Pelanggan berhasil dihapus.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: const Text('Data Pelanggan'),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: pencarianController,
              onChanged: cariPelanggan,
              decoration: InputDecoration(
                hintText: 'Cari nama atau nomor HP...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: sedangMemuat
                ? const Center(child: CircularProgressIndicator())
                : daftarPelanggan.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 65,
                          color: Colors.brown,
                        ),
                        SizedBox(height: 12),
                        Text('Belum ada data pelanggan.'),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: muatPelanggan,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: daftarPelanggan.length,
                      itemBuilder: (context, index) {
                        final pelanggan = daftarPelanggan[index];

                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            children: [
                              ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFD7CCC8),
                                  child: Icon(
                                    Icons.person,
                                    color: Color(0xFF3E2723),
                                  ),
                                ),
                                title: Text(
                                  pelanggan.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${pelanggan.nomorHp}\n${pelanggan.alamat}',
                                ),
                                isThreeLine: true,
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      tampilkanForm(pelanggan: pelanggan);
                                    } else if (value == 'hapus') {
                                      hapusPelanggan(pelanggan);
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'hapus',
                                      child: Text('Hapus'),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  0,
                                  12,
                                  10,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            bukaWhatsApp(pelanggan),
                                        icon: const Icon(
                                          Icons.chat,
                                          color: Colors.green,
                                        ),
                                        label: const Text('WhatsApp'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            bukaGoogleMaps(pelanggan),
                                        icon: const Icon(
                                          Icons.map,
                                          color: Colors.blue,
                                        ),
                                        label: const Text('Maps'),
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
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => tampilkanForm(),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah Pelanggan'),
      ),
    );
  }
}
