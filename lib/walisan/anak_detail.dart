import 'package:flutter/material.dart';
import '../rapor/rapor_page.dart';
import 'tahfidz_chart.dart';
import 'kehadiran_list.dart';

class AnakDetailPage extends StatelessWidget {
  final String santriId;
  final dynamic santriData;

  const AnakDetailPage({
    super.key,
    required this.santriId,
    required this.santriData,
  });

  @override
  Widget build(BuildContext context) {
    final s = santriData;

    return Scaffold(
      appBar: AppBar(
        title: Text("Detail - ${s['nama']}"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(s['nama'], style: const TextStyle(fontSize: 22)),
              subtitle: Text("NIS: ${s['nis']}\nKamar: ${s['kamar']}\nAngkatan: ${s['angkatan']}"),
            ),
          ),

          const SizedBox(height: 20),

          _menu(context, "Rapor", Icons.assignment,
              RaporPage(santriId: santriId, santriData: s)),

          _menu(context, "Grafik Tahfidz", Icons.show_chart,
              TahfidzChartPage(santriId: santriId)),

          _menu(context, "Kehadiran", Icons.calendar_today,
              KehadiranListPage(santriId: santriId)),
        ],
      ),
    );
  }

  Widget _menu(context, title, icon, page) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 30),
        title: Text(title, style: const TextStyle(fontSize: 18)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}
