
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ItemStruk {
  final String nama;
  final int harga;
  final int jumlah;

  const ItemStruk({
    required this.nama,
    required this.harga,
    required this.jumlah,
  });

  int get subtotal => harga * jumlah;
}

class StrukPage extends StatefulWidget {
  final String nomorFaktur;
  final String tanggal;
  final String namaKasir;
  final String namaPelanggan;
  final List<ItemStruk> items;
  final String metodePembayaran;
  final int total;
  final int bayar;
  final int kembali;

  const StrukPage({
    super.key,
    required this.nomorFaktur,
    required this.tanggal,
    required this.namaKasir,
    required this.namaPelanggan,
    required this.items,
    required this.metodePembayaran,
    required this.total,
    required this.bayar,
    required this.kembali,
  });

  @override
  State<StrukPage> createState() => _StrukPageState();
}

class _StrukPageState extends State<StrukPage> {
  String namaToko = 'Air Sign Coffee';
  String alamatToko = 'Banjarmasin, Kalimantan Selatan';
  String noWa = '';
  String footerStruk = 'Terima kasih telah berkunjung!';

  @override
  void initState() {
    super.initState();
    _loadProfilToko();
  }

  Future<void> _loadProfilToko() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      namaToko = prefs.getString('nama_toko') ?? 'Air Sign Coffee';
      alamatToko = prefs.getString('alamat_toko') ??
          'Banjarmasin, Kalimantan Selatan';
      noWa = prefs.getString('no_wa') ?? '';
      footerStruk = prefs.getString('footer_struk') ??
          'Terima kasih telah berkunjung!';
    });
  }

  String _rupiah(int angka) {
    return 'Rp ${angka.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  String get _teksStruk {
    final buffer = StringBuffer();

    buffer.writeln(namaToko);
    buffer.writeln(alamatToko);
    if (noWa.isNotEmpty) buffer.writeln('WhatsApp: $noWa');

    buffer.writeln('================================');
    buffer.writeln('No: ${widget.nomorFaktur}');
    buffer.writeln('Tanggal: ${widget.tanggal}');
    buffer.writeln('Kasir: ${widget.namaKasir}');
    if (widget.namaPelanggan.isNotEmpty) {
      buffer.writeln('Pelanggan: ${widget.namaPelanggan}');
    }
    buffer.writeln('--------------------------------');

    for (final item in widget.items) {
      buffer.writeln(item.nama);
      buffer.writeln(
        '${item.jumlah} x ${_rupiah(item.harga)} = ${_rupiah(item.subtotal)}',
      );
    }

    buffer.writeln('--------------------------------');
    buffer.writeln('TOTAL       : ${_rupiah(widget.total)}');
    buffer.writeln('PEMBAYARAN  : ${widget.metodePembayaran}');
    buffer.writeln('BAYAR       : ${_rupiah(widget.bayar)}');
    buffer.writeln('KEMBALI     : ${_rupiah(widget.kembali)}');
    buffer.writeln('================================');
    buffer.writeln(footerStruk);

    return buffer.toString();
  }

  Future<Uint8List> _buatPdf() async {
    final pdf = pw.Document();

    final tinggi = (125 + widget.items.length * 18) * PdfPageFormat.mm;

    final format = PdfPageFormat(
      58 * PdfPageFormat.mm,
      tinggi,
      marginAll: 4 * PdfPageFormat.mm,
    );

    pw.MemoryImage? logo;

    try {
      final data = await rootBundle.load(
        'assets/images/logo_air_sign_coffe.png',
      );
      logo = pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      logo = null;
    }

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              if (logo != null)
                pw.Container(
                  height: 45,
                  width: 45,
                  child: pw.Image(logo, fit: pw.BoxFit.contain),
                ),
              pw.SizedBox(height: 5),
              pw.Text(
                namaToko,
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                alamatToko,
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 8),
              ),
              if (noWa.isNotEmpty)
                pw.Text(
                  'WhatsApp: $noWa',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              pw.SizedBox(height: 8),
              pw.Divider(),
              _pdfBaris('No. Faktur', widget.nomorFaktur),
              _pdfBaris('Tanggal', widget.tanggal),
              _pdfBaris('Kasir', widget.namaKasir),
              if (widget.namaPelanggan.isNotEmpty)
                _pdfBaris('Pelanggan', widget.namaPelanggan),
              pw.Divider(),
              ...widget.items.map(
                (item) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        item.nama,
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Row(
                        mainAxisAlignment:
                            pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            '${item.jumlah} x ${_rupiah(item.harga)}',
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                          pw.Text(
                            _rupiah(item.subtotal),
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              pw.Divider(),
              _pdfBaris('TOTAL', _rupiah(widget.total)),
              _pdfBaris('Pembayaran', widget.metodePembayaran),
              _pdfBaris('Bayar', _rupiah(widget.bayar)),
              _pdfBaris('Kembali', _rupiah(widget.kembali)),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Text(
                footerStruk,
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _pdfBaris(String label, String nilai) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Text(label, style: const pw.TextStyle(fontSize: 8)),
          ),
          pw.Text(nilai, style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
    );
  }

  Future<void> _cetakStruk() async {
    try {
      final data = await _buatPdf();

      await Printing.layoutPdf(
        onLayout: (format) async => data,
        name: 'Struk_${widget.nomorFaktur}',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka cetak struk: $e')),
      );
    }
  }

  Future<void> _salinStruk() async {
    await Clipboard.setData(ClipboardData(text: _teksStruk));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Struk berhasil disalin!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Pembayaran'),
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFFFF8E1),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Container(
              width: 310,
              padding: const EdgeInsets.all(18),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo_air_sign_coffe.png',
                    height: 65,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.coffee, size: 45),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    namaToko,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    alamatToko,
                    textAlign: TextAlign.center,
                  ),
                  if (noWa.isNotEmpty) Text('WhatsApp: $noWa'),
                  const Divider(height: 24),
                  _baris('No. Faktur', widget.nomorFaktur),
                  _baris('Tanggal', widget.tanggal),
                  _baris('Kasir', widget.namaKasir),
                  if (widget.namaPelanggan.isNotEmpty)
                    _baris('Pelanggan', widget.namaPelanggan),
                  const Divider(height: 24),
                  ...widget.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${item.jumlah} x ${_rupiah(item.harga)}',
                              ),
                              Text(_rupiah(item.subtotal)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 24),
                  _baris('TOTAL', _rupiah(widget.total), bold: true),
                  _baris('Pembayaran', widget.metodePembayaran),
                  _baris('Bayar', _rupiah(widget.bayar)),
                  _baris('Kembali', _rupiah(widget.kembali)),
                  const Divider(height: 24),
                  Text(
                    footerStruk,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _cetakStruk,
            icon: const Icon(Icons.print),
            label: const Text('Cetak Struk'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3E2723),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(14),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _salinStruk,
            icon: const Icon(Icons.copy),
            label: const Text('Salin Struk'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF3E2723),
              padding: const EdgeInsets.all(14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
