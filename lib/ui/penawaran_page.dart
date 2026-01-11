import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pengajuan_page.dart';

class PenawaranPage extends StatefulWidget {
  const PenawaranPage({super.key});

  @override
  State<PenawaranPage> createState() => _PenawaranPageState();
}

class _PenawaranPageState extends State<PenawaranPage> {
  final String baseUrl = "http://192.168.1.20:8080/api/offers";
  List<dynamic> _offers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOffers();
  }

  Future<void> _fetchOffers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final response = await Dio().get(baseUrl, options: Options(headers: {"Authorization": "Bearer $token"}));
      if (mounted) {
        setState(() { _offers = response.data; _isLoading = false; });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          title: const Text("PENAWARAN PENELITIAN", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
          centerTitle: true,
          backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.black)
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _offers.length,
        itemBuilder: (context, index) {
          final item = _offers[index];

          // Helper Nama Dosen (Inline)
          String namaDosen = "Tim Dosen";
          if (item['dosen'] != null) {
            if (item['dosen'] is Map) namaDosen = item['dosen']['namaLengkap'] ?? "Dosen";
            else namaDosen = item['dosen'].toString();
          }

          return Card(
            elevation: 3, margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)]), borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['judul'] ?? "Tanpa Judul", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 8),
                  Text("Dosen: $namaDosen", style: const TextStyle(color: Colors.black87)),
                  Text("Batas: ${item['batasWaktu'] ?? '-'}", style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 15),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(

                      onPressed: () {
                        // 1. AMBIL ID DENGAN AMAN (Konversi String ke Int jika perlu)
                        int idPenawaran = 0;
                        if (item['id'] is int) {
                          idPenawaran = item['id'];
                        } else if (item['id'] is String) {
                          idPenawaran = int.tryParse(item['id']) ?? 0;
                        }

                        // 2. AMBIL NAMA DOSEN DENGAN AMAN
                        String namaDosen = "Tim Dosen";
                        if (item['dosen'] != null) {
                          if (item['dosen'] is Map) {
                            namaDosen = item['dosen']['namaLengkap'] ?? item['dosen']['nama'] ?? "Dosen";
                          } else {
                            namaDosen = item['dosen'].toString();
                          }
                        }

                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => PengajuanPage(
                                  offerId: idPenawaran, // <--- SUDAH PASTI INTEGER SEKARANG
                                  judul: item['judul'] ?? "Tanpa Judul",
                                  dosen: namaDosen,
                                  batasWaktu: item['batasWaktu'] ?? "-",
                                  deskripsi: item['deskripsi'] ?? "",
                                )
                            )
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2979FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                      child: const Text("Gabung", style: TextStyle(color: Colors.white)),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}