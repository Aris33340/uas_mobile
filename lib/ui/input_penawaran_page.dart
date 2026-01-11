import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_dosen_page.dart'; // Untuk kembali setelah submit

class InputPenawaranPage extends StatefulWidget {
  const InputPenawaranPage({super.key});

  @override
  State<InputPenawaranPage> createState() => _InputPenawaranPageState();
}

class _InputPenawaranPageState extends State<InputPenawaranPage> {
  // CONFIG IP
  final String baseUrl = "http://192.168.1.20:8080/api/offers";

  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _batasWaktuController = TextEditingController();

  DateTime? _selectedDate;
  bool _isLoading = false;

  // FUNGSI MEMILIH TANGGAL
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1A237E), // Warna Header Kalender
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        // Format tanggal ke String (misal: 2026-05-12)
        _batasWaktuController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  // FUNGSI SUBMIT DATA
  Future<void> _submitPenawaran() async {
    if (_judulController.text.isEmpty || _deskripsiController.text.isEmpty || _batasWaktuController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Semua data wajib diisi!")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // Kirim Data ke Backend
      await Dio().post(
        baseUrl,
        data: {
          "judul": _judulController.text,
          "deskripsi": _deskripsiController.text,
          "batasWaktu": _batasWaktuController.text,
          // Backend otomatis tahu siapa dosennya dari Token
        },
        options: Options(headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json"
        }),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Penawaran Berhasil Dibuat!"), backgroundColor: Colors.green),
        );
        // Reset Form
        _judulController.clear();
        _deskripsiController.clear();
        _batasWaktuController.clear();

        // Opsional: Kembali ke Dashboard tab Home
        // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardDosenPage()));
      }
    } on DioException catch (e) {
      String err = "Gagal membuat penawaran";
      if (e.response != null) {
        err = "Error: ${e.response?.statusCode} - ${e.response?.data}";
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
        title: const Text("Buat Penawaran Baru", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Hilangkan back button karena ini tab menu
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "TAMBAH PENAWARAN",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
            ),
            const SizedBox(height: 8),
            const Text("Silakan isi detail penelitian yang Anda tawarkan.", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),

            // INPUT JUDUL
            TextField(
              controller: _judulController,
              decoration: InputDecoration(
                labelText: "Judul Penelitian",
                hintText: "Contoh: Analisis Spasial...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 20),

            // INPUT BATAS WAKTU (READONLY + DATE PICKER)
            TextField(
              controller: _batasWaktuController,
              readOnly: true, // Tidak bisa diketik manual
              onTap: () => _selectDate(context), // Muncul kalender saat diklik
              decoration: InputDecoration(
                labelText: "Batas Pengumpulan",
                hintText: "Pilih Tanggal",
                suffixIcon: const Icon(Icons.calendar_today, color: Color(0xFF1A237E)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 20),

            // INPUT DESKRIPSI (TEXT AREA)
            TextField(
              controller: _deskripsiController,
              maxLines: 5, // Area teks lebih besar
              decoration: InputDecoration(
                labelText: "Info Terkait Penelitian",
                hintText: "Deskripsikan kriteria mahasiswa atau detail tugas...",
                alignLabelWithHint: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 30),

            // TOMBOL SUBMIT
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitPenawaran,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2979FF), // Biru Terang
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("PUBLIKASIKAN PENAWARAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}