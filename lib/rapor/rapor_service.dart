import 'package:cloud_firestore/cloud_firestore.dart';

class RaporService {
  final _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> getRapor(String santriId) async {

// --- Tahfidz ---
final tahfidzQ = await _db
    .collection('penilaian_tahfidz')
    .where('santriId', isEqualTo: santriId)
    .get();

double tahfidzTotal = 0;
int tahfidzCount = tahfidzQ.docs.length;

for (var d in tahfidzQ.docs) {
  double setor = (d['ayat_setor'] as num).toDouble();
  double tajwid = (d['tajwid_0_100'] as num).toDouble();
  double target = (d['target_ayat'] as num).toDouble();

  double capaian = (setor / target) * 100;
  if (capaian > 100) capaian = 100;

  double nilaiTahfidz = (capaian + tajwid) / 2;

  tahfidzTotal += nilaiTahfidz;
}

double tahfidz = tahfidzCount == 0 ? 0 : tahfidzTotal / tahfidzCount;


    // --- MAPEL FIQH ---
    double fiqh = await _mapelNilai(santriId, "Fiqh");

    // --- BAHASA ARAB ---
    double bahasaArab = await _mapelNilai(santriId, "Bahasa Arab");

    // --- AKHLAK ---
    final akhlakQ = await _db
        .collection('penilaian_akhlak')
        .where('santriId', isEqualTo: santriId)
        .get();

    double akhlak = 0;
    if (akhlakQ.docs.isNotEmpty) {
      final d = akhlakQ.docs.first;

      double disiplin = (d['disiplin_1_4'] as num).toDouble();
      double adab = (d['adab_1_4'] as num).toDouble();
      double kebersihan = (d['kebersihan_1_4'] as num).toDouble();
      double kerjasama = (d['kerjasama_1_4'] as num).toDouble();

      double avg = (disiplin + adab + kebersihan + kerjasama) / 4;
      akhlak = (avg / 4) * 100;
    }

    // --- KEHADIRAN ---
    final kehadiranQ = await _db
        .collection('kehadiran')
        .where('santriId', isEqualTo: santriId)
        .get();

    int H = 0, S = 0, I = 0, A = 0;

    for (var d in kehadiranQ.docs) {
      switch (d['status']) {
        case "H":
          H++;
          break;
        case "S":
          S++;
          break;
        case "I":
          I++;
          break;
        case "A":
          A++;
          break;
      }
    }

    int total = H + S + I + A;
    double persenHadir = total == 0 ? 0 : (H / total) * 100;

    // --- NILAI AKHIR ---
    double NA = (0.30 * tahfidz) +
        (0.20 * fiqh) +
        (0.20 * bahasaArab) +
        (0.20 * akhlak) +
        (0.10 * persenHadir);

    String predikat = _predikat(NA);

    return {
      "tahfidz": tahfidz,
      "fiqh": fiqh,
      "bahasaArab": bahasaArab,
      "akhlak": akhlak,
      "kehadiran": persenHadir,
      "nilaiAkhir": NA,
      "predikat": predikat
    };
  }

  Future<double> _mapelNilai(String santriId, String mapel) async {
    final q = await _db
        .collection('penilaian_mapel')
        .where('santriId', isEqualTo: santriId)
        .where('mapel', isEqualTo: mapel)
        .get();

    if (q.docs.isEmpty) return 0;

    double total = 0;
    for (var d in q.docs) {
      double f = (d['formatif_0_100'] as num).toDouble();
      double s = (d['sumatif_0_100'] as num).toDouble();
      total += (0.4 * f) + (0.6 * s);
    }

    return total / q.docs.length;
  }

  String _predikat(double n) {
    if (n >= 85) return "A";
    if (n >= 75) return "B";
    if (n >= 65) return "C";
    return "D";
  }
}
