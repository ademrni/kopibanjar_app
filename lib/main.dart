import 'package:flutter/material.dart';

import 'models/menu_kopi.dart';
import 'helpers/session_helper.dart';
import 'pages/home_page.dart';
import 'pages/menu_page.dart';
import 'pages/pesanan_page.dart';
import 'pages/profil_page.dart';
import 'pages/kelola_produk_page.dart';
import 'pages/kelola_pelanggan_page.dart';
import 'pages/riwayat_page.dart';
import 'pages/master_karyawan_page.dart';
import 'pages/splash_screen_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Air Sign Coffee',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5D4037)),
        scaffoldBackgroundColor: const Color(0xFFFFF8E1),
      ),
      home: const SplashScreenPage(),
    );
  }
}

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;
  int _refreshProdukKey = 0;
  int _refreshMenuKey = 0;
  int _refreshRiwayatKey = 0;

  bool _isAdmin = false;
  bool _loadingRole = true;

  final List<MenuKopi> _pesanan = [];

  @override
  void initState() {
    super.initState();
    _muatPeran();
  }

  Future<void> _muatPeran() async {
    final peran = await SessionHelper.getPeran();

    if (!mounted) return;

    setState(() {
      _isAdmin = peran?.trim().toLowerCase() == 'admin';
      _loadingRole = false;
    });
  }

  void _tambahPesanan(MenuKopi menu) {
    if (menu.statusStok == StatusStok.habis) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Menu sedang habis')));
      return;
    }

    setState(() {
      _pesanan.add(menu);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${menu.nama} ditambahkan ke pesanan')),
    );
  }

  void _kurangPesanan(MenuKopi menu) {
    final index = _pesanan.lastIndexWhere((item) => item.id == menu.id);

    if (index == -1) return;

    setState(() {
      _pesanan.removeAt(index);
    });
  }

  void _hapusPesanan(MenuKopi menu) {
    setState(() {
      _pesanan.removeWhere((item) => item.id == menu.id);
    });
  }

  void _bersihkanPesanan() {
    setState(() {
      _pesanan.clear();
      _refreshMenuKey++;
      _refreshProdukKey++;
    });
  }

  void _pindahHalaman(int index) {
    setState(() {
      _selectedIndex = index;

      if (index == 1) {
        _refreshMenuKey++;
      }

      // Muat ulang Riwayat setiap kali tab dibuka.
      if (index == 3) {
        _refreshRiwayatKey++;
      }

      // Produk berada di indeks 6 untuk Admin.
      if (_isAdmin && index == 6) {
        _refreshProdukKey++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingRole) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = [
      const HomePage(),

      MenuPage(key: ValueKey(_refreshMenuKey), onTambahPesanan: _tambahPesanan),

      PesananPage(
        pesanan: _pesanan,
        onTambah: _tambahPesanan,
        onKurang: _kurangPesanan,
        onHapus: _hapusPesanan,
        onCheckout: _bersihkanPesanan,
      ),

      RiwayatPage(key: ValueKey(_refreshRiwayatKey)),

      const ProfilPage(),

      if (_isAdmin) ...[
        const KelolaPelangganPage(),
        KelolaProdukPage(refreshKey: _refreshProdukKey),
        const MasterKaryawanPage(),
      ],
    ];

    final destinations = [
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Beranda',
      ),
      const NavigationDestination(
        icon: Icon(Icons.coffee_outlined),
        selectedIcon: Icon(Icons.coffee),
        label: 'Menu',
      ),
      const NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'Pesanan',
      ),
      const NavigationDestination(
        icon: Icon(Icons.history),
        selectedIcon: Icon(Icons.history),
        label: 'Riwayat',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Profil',
      ),

      if (_isAdmin) ...[
        const NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: 'Pelanggan',
        ),
        const NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'Produk',
        ),
        const NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups),
          label: 'Karyawan',
        ),
      ],
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _pindahHalaman,
        destinations: destinations,
      ),
    );
  }
}
