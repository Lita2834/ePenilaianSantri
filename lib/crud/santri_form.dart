import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SantriForm extends StatefulWidget {
  final String? santriId;
  final DocumentSnapshot? data;

  const SantriForm({super.key, this.santriId, this.data});

  @override
  State<SantriForm> createState() => _SantriFormState();
}

class _SantriFormState extends State<SantriForm> {
  final nis = TextEditingController();
  final nama = TextEditingController();
  final kamar = TextEditingController();
  final angkatan = TextEditingController();

  List<QueryDocumentSnapshot> waliList = [];
  String? selectedWaliId;
  bool isLoading = true;
  bool isSaving = false;

  void loadWali() async {
    final q = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'wali_santri')
        .get();

    setState(() {
      waliList = q.docs;
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadWali();

    if (widget.data != null) {
      nis.text = widget.data!['nis'];
      nama.text = widget.data!['nama'];
      kamar.text = widget.data!['kamar'];
      angkatan.text = widget.data!['angkatan'].toString();
      selectedWaliId = widget.data!['waliId'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(widget.santriId == null ? "Tambah Santri" : "Edit Santri"),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.person_add,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.santriId == null
                                      ? "Data Santri Baru"
                                      : "Edit Data Santri",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B5E20),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Lengkapi formulir di bawah ini",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Form Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Informasi Santri",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _input(
                            nis,
                            "NIS",
                            icon: Icons.badge,
                          ),
                          _input(
                            nama,
                            "Nama Lengkap",
                            icon: Icons.person,
                          ),
                          _input(
                            kamar,
                            "Kamar/Asrama",
                            icon: Icons.home,
                          ),
                          _input(
                            angkatan,
                            "Angkatan",
                            icon: Icons.calendar_today,
                            number: true,
                          ),

                          const SizedBox(height: 8),

                          // Dropdown Wali Santri
                          DropdownButtonFormField<String>(
                            value: selectedWaliId,
                            decoration: InputDecoration(
                              labelText: "Pilih Wali Santri",
                              prefixIcon: const Icon(
                                Icons.family_restroom,
                                color: Color(0xFF00897B),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF00897B),
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            items: waliList.map((d) {
                              return DropdownMenuItem(
                                value: d.id,
                                child: Text(
                                  "${d['name']} (${d['email']})",
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => selectedWaliId = value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Save Button
                  ElevatedButton(
                    onPressed: isSaving ? null : save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00897B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.save),
                              const SizedBox(width: 8),
                              Text(
                                widget.santriId == null
                                    ? "Simpan Data"
                                    : "Update Data",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _input(
    TextEditingController c,
    String label, {
    IconData? icon,
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null
              ? Icon(icon, color: const Color(0xFF00897B))
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00897B), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  void save() async {
    if (nama.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Nama santri tidak boleh kosong!"),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final data = {
        "nis": nis.text,
        "nama": nama.text,
        "kamar": kamar.text,
        "angkatan": int.tryParse(angkatan.text) ?? 0,
        "waliId": selectedWaliId,
        "createdAt": FieldValue.serverTimestamp(),
      };

      if (widget.santriId == null) {
        await FirebaseFirestore.instance.collection('santri').add(data);
      } else {
        await FirebaseFirestore.instance
            .collection('santri')
            .doc(widget.santriId)
            .update(data);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.santriId == null
                  ? "Data santri berhasil ditambahkan"
                  : "Data santri berhasil diupdate",
            ),
            backgroundColor: Colors.green.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Terjadi kesalahan: $e"),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }
}