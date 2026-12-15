import 'package:flutter/material.dart';

import '../helpers/database_helper.dart';
import '../main.dart';
import '../helpers/session_helper.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _kodeController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();

  bool _isLoading = false;
  bool _isPinVisible = false;

  static const Color cokelat = Color(0xFF5D4037);
  static const Color cokelatTua = Color(0xFF3E2723);
  static const Color krem = Color(0xFFFFF8E1);

  @override
  void dispose() {
    _kodeController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final karyawan = await DatabaseHelper.instance.loginKaryawan(
        _kodeController.text.trim(),
        _pinController.text.trim(),
      );

      if (!mounted) return;

      if (karyawan == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Kode karyawan atau PIN salah, atau akun tidak aktif.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      await SessionHelper.simpanSesi(karyawan);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationPage()),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: cokelat),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFFFFDF8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 19),
      labelStyle: const TextStyle(color: Colors.brown),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFD7CCC8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFD7CCC8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: cokelat, width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: krem,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                elevation: 5,
                shadowColor: cokelat.withValues(alpha: 0.15),
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 36,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 160,
                          height: 160,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: krem,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Image.asset(
                            'assets/images/logo_air_sign_coffe.png',
                            fit: BoxFit.contain,
                          ),
                        ),

                        const SizedBox(height: 22),

                        const Text(
                          'AIR SIGN COFFEE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: cokelatTua,
                            letterSpacing: 1.3,
                          ),
                        ),

                        const SizedBox(height: 9),

                        const Text(
                          'Selamat Datang!',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: cokelat,
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          'Silakan login menggunakan akun karyawan',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Colors.brown),
                        ),

                        const SizedBox(height: 32),

                        TextFormField(
                          controller: _kodeController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: _inputDecoration(
                            label: 'Kode Karyawan',
                            icon: Icons.badge_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Kode karyawan wajib diisi';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        TextFormField(
                          controller: _pinController,
                          keyboardType: TextInputType.number,
                          obscureText: !_isPinVisible,
                          decoration: _inputDecoration(
                            label: 'PIN',
                            icon: Icons.lock_outline,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPinVisible
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: cokelat,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPinVisible = !_isPinVisible;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'PIN wajib diisi';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: cokelat,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 23,
                                    height: 23,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    'LOGIN',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        const Text(
                          'AIR SIGN COFFEE',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.brown,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
