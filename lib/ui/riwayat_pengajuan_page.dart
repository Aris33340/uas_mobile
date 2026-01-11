import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RiwayatPengajuanPage extends StatefulWidget {
  const RiwayatPengajuanPage({super.key});

  @override
  State<RiwayatPengajuanPage> createState() => _RiwayatPengajuanPageState();
}

class _RiwayatPengajuanPageState extends State<RiwayatPengajuanPage> {
  final String baseUrl = "http://192.168.1.20:8080/api/proposals";
  List<dynamic> _proposals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyProposals();
  }

  Future<void> _fetchMyProposals() async {
    setState(() => _isLoading = true); // Set loading saat refresh
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final response = await Dio().get(baseUrl, options: Options(headers: {"Authorization": "Bearer $token"}));

      if (mounted) {
        setState(() {
          _proposals = response.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Helper Warna Status
  Color _getStatusColor(String status) {
    if (status == 'APPROVED') return Colors.green;
    if (status == 'REJECTED') return Colors.red;
    return Colors.orange; // PENDING
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Riwayat Pengajuan", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        automaticallyImplyLeading: false,
        actions: [
          // Tombol Refresh Manual (Opsional)
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _fetchMyProposals,
          )
        ],
      ),
      // FITUR TARIK UNTUK REFRESH
      body: RefreshIndicator(
        onRefresh: _fetchMyProposals,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _proposals.isEmpty
            ? ListView(children: const [SizedBox(height: 300, child: Center(child: Text("Belum ada pengajuan.")))]) // ListView agar bisa ditarik meski kosong
            : ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: _proposals.length,
          itemBuilder: (context, index) {
            final item = _proposals[index];
            String status = item['status'] ?? "PENDING";

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 2,
              child: ListTile(
                title: Text(item['judul'] ?? "Judul", style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text("Latar Belakang: ${item['latarBelakang'] ?? "-"}"),
                    if (item['researchOffer'] != null) // Jika gabung offer, tampilkan judul offernya
                      Text("Penawaran: ${item['researchOffer']['judul']}", style: const TextStyle(fontSize: 12, color: Colors.blue)),
                  ],
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _getStatusColor(status))
                  ),
                  child: Text(status, style: TextStyle(color: _getStatusColor(status), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}