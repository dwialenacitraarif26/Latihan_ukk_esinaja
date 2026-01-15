import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/constants/app_colors.dart';

class TransactionReportScreen extends StatelessWidget {
  const TransactionReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))
                ],
              ),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logo_esin.png',
                    height: 60,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.icecream_outlined,
                        color: AppColors.primaryPink,
                        size: 40),
                  ),
                  const SizedBox(height: 10),
                  const Text("ESIN AAJAA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const Text("Jl. Sudirman 45 Arjowilangun", style: TextStyle(fontSize: 11)),
                  const Text("089776435476", style: TextStyle(fontSize: 11)),
                  const Divider(height: 30, thickness: 1, color: Colors.grey),

                  _buildRow("Tanggal", "11-11-2024"),
                  _buildRow("Pukul", "13.00 WIB"),
                  _buildRow("Pelanggan", "Monik"),
                  _buildRow("Kasir", "Husnul"),
                  const Divider(height: 30, thickness: 1, color: Colors.grey),

                  _buildItemRow("Ice Cream Mix", "1 X 25.000", "Rp. 25.000"),
                  _buildItemRow("Ice Cream Mix", "2 X 25.000", "Rp. 50.000"),
                  _buildItemRow("Ice Cream Mix", "1 X 25.000", "Rp. 25.000"),
                  const Divider(height: 30, thickness: 1, color: Colors.grey),

                  _buildRow("Subtotal", "Rp. 100.000"),
                  _buildRow("Pajak", "Rp. 4.000"),
                  _buildRow("Diskon", "Rp. 10.000"),
                  const Divider(height: 30, thickness: 1, color: Colors.grey),

                  _buildRow("Total", "Rp. 94.000", isBold: true),
                  _buildRow("Tunai", "Rp. 100.000"),
                  _buildRow("Kembali", "Rp. 6.000"),

                  const SizedBox(height: 30),
                  const Text("Terima Kasih", style: TextStyle(fontWeight: FontWeight.bold)),
                  const Text("Selamat Datang Kembali", style: TextStyle(fontSize: 12)),
                  const Text("Kritik dan Saran", style: TextStyle(fontSize: 12)),
                  const Text("089776435476", style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPink.withOpacity(0.9),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () => _exportPdf(context),
              child: const Text("Unduh", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(BuildContext context) async {
    try {
      final pdf = pw.Document();
      final ByteData data = await rootBundle.load('assets/images/logo_esin.png');
      final Uint8List byteList = data.buffer.asUint8List();
      final pw.MemoryImage logoImage = pw.MemoryImage(byteList);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80,
          margin: const pw.EdgeInsets.all(10),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Center(child: pw.Image(logoImage, width: 40, height: 40)),
                pw.SizedBox(height: 5),
                pw.Text("ESIN AAJAA", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                pw.Text("Jl. Sudirman 45 Arjowilangun", style: const pw.TextStyle(fontSize: 7)),
                pw.Text("089776435476", style: const pw.TextStyle(fontSize: 7)),
                pw.Divider(thickness: 0.5, borderStyle: pw.BorderStyle.dashed),

                _buildPdfRow("Tanggal", "11-11-2024"),
                _buildPdfRow("Pukul", "13.00 WIB"),
                _buildPdfRow("Pelanggan", "Monik"),
                _buildPdfRow("Kasir", "Husnul"),
                pw.Divider(thickness: 0.5, borderStyle: pw.BorderStyle.dashed),

                _buildPdfItemRow("Ice Cream Mix", "1 X 25.000", "Rp. 25.000"),
                _buildPdfItemRow("Ice Cream Mix", "2 X 25.000", "Rp. 50.000"),
                _buildPdfItemRow("Ice Cream Mix", "1 X 25.000", "Rp. 25.000"),
                pw.Divider(thickness: 0.5, borderStyle: pw.BorderStyle.dashed),

                _buildPdfRow("Subtotal", "Rp. 100.000"),
                _buildPdfRow("Pajak", "Rp. 4.000"),
                _buildPdfRow("Diskon", "Rp. 10.000"),
                pw.Divider(thickness: 0.5, borderStyle: pw.BorderStyle.dashed),

                _buildPdfRow("Total", "Rp. 94.000", isBold: true),
                _buildPdfRow("Tunai", "Rp. 100.000"),
                _buildPdfRow("Kembali", "Rp. 6.000"),

                pw.SizedBox(height: 15),
                pw.Text("Terima Kasih", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                pw.Text("Selamat Datang Kembali", style: const pw.TextStyle(fontSize: 7)),
                pw.Text("Kritik dan Saran", style: const pw.TextStyle(fontSize: 7)),
                pw.Text("089776435476", style: const pw.TextStyle(fontSize: 7)),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'Struk_Esin_Aajaa.pdf',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memproses PDF: $e")),
        );
      }
    }
  }

  // Widget pembantu untuk PDF
  pw.Widget _buildPdfRow(String label, String value, {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 7, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
          pw.Text(value, style: pw.TextStyle(fontSize: 7, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        ],
      ),
    );
  }

  pw.Widget _buildPdfItemRow(String name, String qty, String price) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(name, style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
              pw.Text(qty, style: const pw.TextStyle(fontSize: 6)),
            ],
          ),
          pw.Text(price, style: const pw.TextStyle(fontSize: 7)),
        ],
      ),
    );
  }

  // Widget pembantu untuk Layar Flutter
  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildItemRow(String name, String qty, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              Text(qty, style: const TextStyle(fontSize: 11)),
            ],
          ),
          Text(price, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}