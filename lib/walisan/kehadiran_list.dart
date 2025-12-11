import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class KehadiranListPage extends StatelessWidget {
  final String santriId;

  const KehadiranListPage({super.key, required this.santriId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Kehadiran")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("kehadiran")
            .where("santriId", isEqualTo: santriId)
            .orderBy("tanggal", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("Belum ada data kehadiran."));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i];

              DateTime date = (d['tanggal'] as Timestamp).toDate();

              return Card(
                child: ListTile(
                  title: Text(
                    "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
                  ),
                  trailing: Text(
                    d['status'],
                    style: TextStyle(
                      color: d['status'] == 'H'
                          ? Colors.green
                          : (d['status'] == 'A'
                              ? Colors.red
                              : Colors.orange),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
