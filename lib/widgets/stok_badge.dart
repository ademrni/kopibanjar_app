import 'package:flutter/material.dart';
import '../models/menu_kopi.dart';

class StokBadge extends StatelessWidget {
  final StatusStok status;

  const StokBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color warnaLatar;
    late final Color warnaTeks;
    late final String label;

    switch (status) {
      case StatusStok.aman:
        warnaLatar = const Color(0xFFE8F5E9);
        warnaTeks = const Color(0xFF1B5E20);
        label = 'Aman';
        break;
      case StatusStok.menipis:
        warnaLatar = const Color(0xFFFFF8E1);
        warnaTeks = const Color(0xFFE65100);
        label = 'Menipis';
        break;
      case StatusStok.habis:
        warnaLatar = const Color(0xFFFFEBEE);
        warnaTeks = const Color(0xFFB71C1C);
        label = 'Habis';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warnaTeks.withValues(alpha: 0.35)),
      ),
      child: Text(
        'Stok: $label',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: warnaTeks,
        ),
      ),
    );
  }
}