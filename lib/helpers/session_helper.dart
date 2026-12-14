import 'package:shared_preferences/shared_preferences.dart';

class SessionHelper {
  static const String _idKey = 'karyawan_id';
  static const String _kodeKey = 'karyawan_kode';
  static const String _namaKey = 'karyawan_nama';
  static const String _peranKey = 'karyawan_peran';

  // Simpan sesi karyawan
  static Future<void> simpanSesi(Map<String, dynamic> karyawan) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_idKey, karyawan['id'] as int);
    await prefs.setString(_kodeKey, karyawan['kode_karyawan'] as String);
    await prefs.setString(_namaKey, karyawan['nama_karyawan'] as String);
    await prefs.setString(_peranKey, karyawan['peran'] as String);
  }

  // Ambil ID karyawan
  static Future<int?> getId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_idKey);
  }

  // Ambil kode karyawan
  static Future<String?> getKode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kodeKey);
  }

  // Ambil nama karyawan
  static Future<String?> getNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_namaKey);
  }

  // Ambil peran karyawan
  static Future<String?> getPeran() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_peranKey);
  }

  // Periksa apakah ada sesi login
  static Future<bool> isLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_idKey);
  }

  // Hapus sesi ketika logout
  static Future<void> hapusSesi() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_idKey);
    await prefs.remove(_kodeKey);
    await prefs.remove(_namaKey);
    await prefs.remove(_peranKey);
  }
}
