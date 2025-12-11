import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class RaporPDF {
  static Future<void> generate(
    BuildContext context,
    dynamic santri,
    Map<String, dynamic> data,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("RAPOR SANTRI",
                  style: pw.TextStyle(
                      fontSize: 22, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text("Nama : ${santri['nama']}"),
              pw.Text("NIS  : ${santri['nis']}"),
              pw.Text("Kamar: ${santri['kamar']}"),
              pw.SizedBox(height: 20),

              _row("Tahfidz", data["tahfidz"]),
              _row("Fiqh", data["fiqh"]),
              _row("Bahasa Arab", data["bahasaArab"]),
              _row("Akhlak", data["akhlak"]),
              _row("Kehadiran", data["kehadiran"]),
              pw.Divider(),
              _row("Nilai Akhir", data["nilaiAkhir"]),
              _row("Predikat", data["predikat"]),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) => pdf.save(),
    );
  }

  static pw.Widget _row(String label, dynamic value) {
    String display;

    if (value is double) {
      display = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
    } else if (value is int) {
      display = value.toString();
    } else {
      display = value.toString();
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 16)),
          pw.Text(
            display,
            style:
                pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
