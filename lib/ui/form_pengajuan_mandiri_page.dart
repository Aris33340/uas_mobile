import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FormPengajuanMandiriPage extends StatefulWidget {
  const FormPengajuanMandiriPage({super.key});

  @override
  State<FormPengajuanMandiriPage> createState() => _FormPengajuanMandiriPageState();
}

class _FormPengajuanMandiriPageState extends State<FormPengajuanMandiriPage> {
  // Pastikan IP Address Benar
  final String baseUrl = "http://192.168.1.20:8080/api/proposals";

  final _judulController = TextEditingController();
  final _latarBelakangController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitMandiri() async {
    // Validasi
    if (_judulController.text.isEmpty || _latarBelakangController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Isi semua data!")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // KIRIM DATA SIMPEL (Tanpa Offer ID, Tanpa Dosen ID)
      final dataKirim = {
        "judul": _judulController.text,
        "latarBelakang": _latarBelakangController.text,
        "abstrak": "-",
        "offerId": null,
        "dosenId": null
      };

      await Dio().post(
        baseUrl,
        data: dataKirim,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil! Menunggu Dosen menerima."), backgroundColor: Colors.green));
        _judulController.clear();
        _latarBelakangController.clear();
      }
    } catch (e) {
      String err = "Gagal mengirim pengajuan";
      if (e is DioException && e.response != null) {
        err = "Gagal: ${e.response?.data['message'] ?? e.response?.data}";
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          title: const Text("Ajukan Judul Mandiri", style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          elevation: 0.5,
          iconTheme: const IconThemeData(color: Colors.black)
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue),
                  SizedBox(width: 10),
                  Expanded(child: Text("Judul Anda akan masuk ke kolam pengajuan. Semua dosen dapat melihat dan memilih judul ini.", style: TextStyle(fontSize: 12, color: Colors.blue))),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text("Judul Penelitian", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: _judulController, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "Masukkan judul...")),

            const SizedBox(height: 20),

            // DROPDOWN DOSEN DIHAPUS

            const Text("Latar Belakang", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: _latarBelakangController, maxLines: 5, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "Jelaskan latar belakang...")),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitMandiri,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2979FF)),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("AJUKAN SEKARANG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}