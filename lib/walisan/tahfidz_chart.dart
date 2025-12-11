import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class TahfidzChartPage extends StatelessWidget {
  final String santriId;

  const TahfidzChartPage({super.key, required this.santriId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Grafik Tahfidz Mingguan")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("penilaian_tahfidz")
            .where("santriId", isEqualTo: santriId)
            .orderBy("minggu")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("Belum ada data tahfidz."));
          }

          List<FlSpot> points = [];

          for (int i = 0; i < docs.length; i++) {
            final d = docs[i];

            double setor = (d['ayat_setor'] as num).toDouble();
            double target = (d['target_ayat'] as num).toDouble();
            double tajwid = (d['tajwid_0_100'] as num).toDouble();

            double capaian = (setor / target) * 100;
            if (capaian > 100) capaian = 100;

            double nilaiTahfidz = (capaian + tajwid) / 2;

            points.add(FlSpot(i.toDouble(), nilaiTahfidz));
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 300, // AGAR GRAFIK TIDAK MEMANJANG
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 100,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1, // HILANGKAN ANGKA 0.5 / 1.5
                        getTitlesWidget: (value, meta) {
                          int index = value.toInt();
                          if (index < 0 || index >= docs.length) {
                            return const SizedBox();
                          }

                          String minggu = docs[index]['minggu'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              minggu,
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      spots: points,
                      barWidth: 3,
                      color: Colors.green,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withOpacity(0.2),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
