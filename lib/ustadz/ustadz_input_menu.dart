import 'package:flutter/material.dart';
import '../input/input_tahfidz.dart';
import '../input/input_mapel.dart';
import '../input/input_akhlak.dart';
import '../input/input_kehadiran.dart';

class UstadzInputMenu extends StatelessWidget {
  final String santriId;
  final dynamic santriData;

  const UstadzInputMenu({
    super.key,
    required this.santriId,
    required this.santriData,
  });

  @override
  Widget build(BuildContext context) {
    final nama = santriData['nama'];

    return Scaffold(
      appBar: AppBar(title: Text("Input Nilai: $nama")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _menu(context, "Nilai Tahfidz", Icons.menu_book, InputTahfidzPage(santriId: santriId)),
          _menu(context, "Nilai Fiqh", Icons.book, InputMapelPage(santriId: santriId, mapel: "Fiqh")),
          _menu(context, "Nilai Bahasa Arab", Icons.language, InputMapelPage(santriId: santriId, mapel: "Bahasa Arab")),
          _menu(context, "Nilai Akhlak", Icons.favorite, InputAkhlakPage(santriId: santriId)),
          _menu(context, "Kehadiran", Icons.check_circle, InputKehadiranPage(santriId: santriId)),
        ],
      ),
    );
  }

  Widget _menu(context, title, icon, page) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}
