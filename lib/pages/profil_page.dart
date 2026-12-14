import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/session_helper.dart';
import 'login_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  late Future<Map<String, dynamic>> _dataSesi;

  final Color cokelat = const Color(0xFF3E2723);

  static const String _namaTokoKey = 'nama_toko';
  static const String _alamatTokoKey = 'alamat_toko';
  static const String _noWaKey = 'no_wa';
  static const String _footerStrukKey = 'footer_struk';
  static const String _kasirAktifNamaKey = 'active_cashier_name';

  String _namaToko = 'Air Sign Coffe';
  String _alamatToko = 'Banjarmasin, Kalimantan Selatan';
  String _noWa = '';
  String _footerStruk = 'Terima kasih telah berkunjung!';
  String? _kasirAktifNama;

  bool _memuatToko = true;

  @override
  void initState() {
    super.initState();
    _dataSesi = _muatSesi();
    _muatProfilToko();
  }

  Future<Map<String, dynamic>> _muatSesi() async {
    final id = await SessionHelper.getId();
    final kode = await SessionHelper.getKode();
    final nama = await SessionHelper.getNama();
    final peran = await SessionHelper.getPeran();

    return {
      'id': id,
      'kode': kode ?? '-',
      'nama': nama ?? 'Belum ada karyawan login',
      'peran': peran ?? '-',
    };
  }

  Future<void> _muatProfilToko() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        _namaToko = prefs.getString(_namaTokoKey) ?? 'Air Sign Coffe';
        _alamatToko =
            prefs.getString(_alamatTokoKey) ??
            'Banjarmasin, Kalimantan Selatan';
        _noWa = prefs.getString(_noWaKey) ?? '';
        _footerStruk =
            prefs.getString(_footerStrukKey) ??
            'Terima kasih telah berkunjung!';
        _kasirAktifNama = prefs.getString(_kasirAktifNamaKey);
        _memuatToko = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _memuatToko = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat profil toko: $e')));
    }
  }

  Future<void> _editProfilToko() async {
    final formKey = GlobalKey<FormState>();

    final namaController = TextEditingController(text: _namaToko);
    final alamatController = TextEditingController(text: _alamatToko);
    final waController = TextEditingController(text: _noWa);
    final footerController = TextEditingController(text: _footerStruk);

    final messenger = ScaffoldMessenger.of(context);

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profil Toko'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Toko',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.store),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama toko wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: alamatController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Toko',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Alamat toko wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: waController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor WhatsApp',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                      hintText: 'Contoh: 081234567890',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: footerController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Footer Struk',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.receipt_long),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Footer struk wajib diisi';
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
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF5D4037),
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              try {
                final prefs = await SharedPreferences.getInstance();

                await prefs.setString(_namaTokoKey, namaController.text.trim());
                await prefs.setString(
                  _alamatTokoKey,
                  alamatController.text.trim(),
                );
                await prefs.setString(_noWaKey, waController.text.trim());
                await prefs.setString(
                  _footerStrukKey,
                  footerController.text.trim(),
                );

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);

                if (!mounted) return;

                setState(() {
                  _namaToko = namaController.text.trim();
                  _alamatToko = alamatController.text.trim();
                  _noWa = waController.text.trim();
                  _footerStruk = footerController.text.trim();
                });

                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Profil toko berhasil disimpan'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                if (!dialogContext.mounted) return;

                messenger.showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan profil toko: $e')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun karyawan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5D4037),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    await SessionHelper.hapusSesi();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _kartuInformasi({
    required IconData icon,
    required String judul,
    required String isi,
  }) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF4E342E)),
        title: Text(judul),
        subtitle: Text(isi.isEmpty ? '-' : isi),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Air Sign Coffe'),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: const Color(0xFFFFF8E1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF4E342E),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/logo_air_sign_coffe.png',
                  width: 150,
                  height: 150,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.coffee,
                    size: 100,
                    color: Color(0xFFFFF8E1),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _namaToko,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFF8E1),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Good Coffee, Good Mood',
                  style: TextStyle(fontSize: 15, color: Color(0xFFD7CCC8)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Akun Karyawan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E2723),
            ),
          ),
          const SizedBox(height: 8),

          FutureBuilder<Map<String, dynamic>>(
            future: _dataSesi,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return const Card(
                  child: ListTile(
                    title: Text('Gagal memuat data akun karyawan'),
                  ),
                );
              }

              final data = snapshot.data!;

              return Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.person,
                          color: Color(0xFF4E342E),
                        ),
                        title: const Text('Nama Karyawan'),
                        subtitle: Text(data['nama'].toString()),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(
                          Icons.badge,
                          color: Color(0xFF4E342E),
                        ),
                        title: const Text('Kode Karyawan'),
                        subtitle: Text(data['kode'].toString()),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(
                          Icons.admin_panel_settings,
                          color: Color(0xFF4E342E),
                        ),
                        title: const Text('Peran'),
                        subtitle: Text(data['peran'].toString()),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          if (_kasirAktifNama != null)
            Card(
              color: Colors.blue.shade50,
              child: ListTile(
                leading: const Icon(Icons.star, color: Colors.blue),
                title: const Text(
                  'Kasir Aktif',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(_kasirAktifNama!),
              ),
            ),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5D4037),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Informasi Usaha',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3E2723),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _memuatToko ? null : _editProfilToko,
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profil'),
              ),
            ],
          ),

          if (_memuatToko)
            const Center(child: CircularProgressIndicator())
          else ...[
            _kartuInformasi(
              icon: Icons.coffee,
              judul: 'Nama Usaha',
              isi: _namaToko,
            ),
            _kartuInformasi(
              icon: Icons.location_on,
              judul: 'Alamat Usaha',
              isi: _alamatToko,
            ),
            _kartuInformasi(
              icon: Icons.phone,
              judul: 'Nomor WhatsApp',
              isi: _noWa,
            ),
            _kartuInformasi(
              icon: Icons.receipt_long,
              judul: 'Footer Struk',
              isi: _footerStruk,
            ),
            _kartuInformasi(
              icon: Icons.schedule,
              judul: 'Jam Operasional',
              isi: 'Setiap Hari • 08.00 – 22.00 WITA',
            ),
            _kartuInformasi(
              icon: Icons.category,
              judul: 'Fokus Produk',
              isi: 'Kopi signature, seduhan klasik, minuman non-kopi, dan camilan',
            ),
          ],
        ],
      ),
    );
  }
}
