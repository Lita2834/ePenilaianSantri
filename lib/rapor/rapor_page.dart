

import 'package:flutter/material.dart';
import 'rapor_service.dart';
import 'rapor_pdf.dart';

class RaporPage extends StatefulWidget {
  final String santriId;
  final dynamic santriData;

  const RaporPage({super.key, required this.santriId, required this.santriData});

  @override
  State<RaporPage> createState() => _RaporPageState();
}

class _RaporPageState extends State<RaporPage> {
  bool loading = true;
  Map<String, dynamic> rapor = {};

  @override
  void initState() {
    super.initState();
    loadRapor();
  }

  void loadRapor() async {
    rapor = await RaporService().getRapor(widget.santriId);
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final santri = widget.santriData;

    return Scaffold(
      appBar: AppBar(
        title: Text("Rapor - ${santri['nama']}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () {
              RaporPDF.generate(
                context,
                santri,
                rapor,
              );
            },
          )
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _nilaiTile("Tahfidz", rapor["tahfidz"]),
                _nilaiTile("Fiqh", rapor["fiqh"]),
                _nilaiTile("Bahasa Arab", rapor["bahasaArab"]),
                _nilaiTile("Akhlak", rapor["akhlak"]),
                _nilaiTile("Kehadiran", rapor["kehadiran"]),
                const Divider(),
                _nilaiTile("Nilai Akhir", rapor["nilaiAkhir"],
                    big: true, bold: true),
                _nilaiTile("Predikat", rapor["predikat"],
                    big: true, bold: true),
              ],
            ),
    );
  }
Widget _nilaiTile(String title, dynamic value,
    {bool big = false, bool bold = false}) {

  String display;

  if (value is double) {
    display = value.toStringAsFixed(2);           // angka dengan 2 decimal
  } else if (value is int) {
    display = value.toString();                    // angka bulat normal
  } else {
    display = value.toString();                    // string/predikat
  }

  return Card(
    child: ListTile(
      title: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
      trailing: Text(
        display,
        style: TextStyle(
          fontSize: big ? 22 : 18,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
  );
}
}