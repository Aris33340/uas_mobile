import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewProposalPage extends StatefulWidget {
  const ReviewProposalPage({super.key});

  @override
  State<ReviewProposalPage> createState() => _ReviewProposalPageState();
}

class _ReviewProposalPageState extends State<ReviewProposalPage> {
  // IP BACKEND
  final String baseUrl = "http://192.168.1.20:8080/api/proposals";
  List<dynamic> _proposals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchIncomingProposals();
  }

  Future<void> _fetchIncomingProposals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // GET proposal akan otomatis difilter oleh Backend (findByDosenAndStatus)
      final response = await Dio().get(
        baseUrl,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (mounted) {
        setState(() {
          _proposals = response.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      print("Error ambil review: $e");
    }
  }

  Future<void> _updateStatus(int id, String keputusan) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // Endpoint Review: POST /api/proposals/{id}/review
      await Dio().post(
        "$baseUrl/$id/review",
        data: {
          "statusKeputusan": keputusan, // APPROVED / REJECTED
          "komentar": "Direview via Mobile App"
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(keputusan == "APPROVED" ? "Proposal Diterima!" : "Proposal Ditolak"),
        backgroundColor: keputusan == "APPROVED" ? Colors.green : Colors.red,
      ));

      _fetchIncomingProposals(); // Refresh list
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal update status")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Daftar Masuk", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, elevation: 0.5, automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _proposals.isEmpty
          ? const Center(child: Text("Belum ada mahasiswa yang melamar."))
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _proposals.length,
        itemBuilder: (context, index) {
          final item = _proposals[index];

          // Ambil Nama Mahasiswa
          String namaMhs = "Mahasiswa";
          if (item['pengaju'] != null) {
            namaMhs = item['pengaju']['namaLengkap'] ?? item['pengaju']['username'];
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(namaMhs, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("Judul: ${item['judul'] ?? '-'}", style: const TextStyle(fontSize: 14)),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => _updateStatus(item['id'], "REJECTED"),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text("Tolak"),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => _updateStatus(item['id'], "APPROVED"),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        child: const Text("Terima", style: TextStyle(color: Colors.white)),
                      ),
                    ],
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