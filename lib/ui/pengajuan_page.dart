import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PengajuanPage extends StatefulWidget {
  final int? offerId; // ID Penawaran
  final String judul;
  final String dosen;
  final String batasWaktu;
  final String deskripsi;

  const PengajuanPage({
    super.key,
    required this.offerId,
    required this.judul,
    required this.dosen,
    required this.batasWaktu,
    required this.deskripsi,
  });

  @override
  State<PengajuanPage> createState() => _PengajuanPageState();
}

class _PengajuanPageState extends State<PengajuanPage> {
  // GANTI IP JIKA PERLU
  final String baseUrl = "http://192.168.1.20:8080/api/proposals";
  final _latarBelakangController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitProposal() async {
    // 1. Validasi Input
    if (_latarBelakangController.text.isEmpty) {
      _showDialog("Peringatan", "Latar belakang wajib diisi!", false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // DEBUG: Cek di console data yang dikirim
      print("Sending Data -> OfferID: ${widget.offerId}, Judul: ${widget.judul}");

      await Dio().post(
        baseUrl,
        data: {
          "offerId": widget.offerId, // Pastikan Backend menerima key "offerId"
          "judul": widget.judul,
          "latarBelakang": _latarBelakangController.text,
        },
        options: Options(headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json"
        }),
      );

      // JIKA BERHASIL -> TAMPILKAN POPUP SUKSES
      if (mounted) {
        _showDialog("Berhasil", "Lamaran penelitian berhasil dikirim ke Dosen!", true);
      }

    } on DioException catch (e) {
      String pesan = "Terjadi kesalahan koneksi.";
      if (e.response != null) {
        pesan = "Gagal: ${e.response?.data['message'] ?? e.response?.data}";
      }
      if (mounted) {
        _showDialog("Gagal", pesan, false);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Helper untuk menampilkan Dialog
  void _showDialog(String title, String content, bool isSuccess) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: TextStyle(color: isSuccess ? Colors.green : Colors.red)),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Tutup dialog
              if (isSuccess) {
                Navigator.pop(context); // Jika sukses, kembali ke halaman sebelumnya
              }
            },
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // REVISI JUDUL SESUAI REQUEST
        title: const Text("PENAWARAN PENELITIAN", style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(), const SizedBox(height: 20),

            _buildLabelValue("Judul", widget.judul), const SizedBox(height: 12),
            _buildLabelValue("Pembuat", widget.dosen), const SizedBox(height: 12),
            _buildLabelValue("Batas Waktu", widget.batasWaktu), const SizedBox(height: 20),

            const Text("Info terkait penelitian anda :", style: TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity, padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFE0E0E0), borderRadius: BorderRadius.circular(16)),
              child: Text(widget.deskripsi.isEmpty ? "-" : widget.deskripsi, style: const TextStyle(color: Colors.black87)),
            ),

            const SizedBox(height: 24),

            const Text("Tuliskan latar belakang rancangan anda:", style: TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: const Color(0xFFE0E0E0), borderRadius: BorderRadius.circular(16)),
              child: TextField(
                controller: _latarBelakangController, maxLines: 6,
                decoration: const InputDecoration(hintText: "Ketikan di sini...", border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitProposal,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2979FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Submit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLabelValue(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.black87))),
        const Text(":  ", style: TextStyle(fontWeight: FontWeight.bold)),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black))),
      ],
    );
  }
}