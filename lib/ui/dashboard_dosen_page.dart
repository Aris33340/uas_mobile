import 'package:flutter/material.dart';
import 'package:dio/dio.dart'; // Import Dio
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'profil_page.dart';
import 'input_penawaran_page.dart';
import 'review_proposal_page.dart';

class DashboardDosenPage extends StatefulWidget {
  const DashboardDosenPage({super.key});

  @override
  State<DashboardDosenPage> createState() => _DashboardDosenPageState();
}

class _DashboardDosenPageState extends State<DashboardDosenPage> {
  // CONFIG IP
  final String baseUrl = "http://192.168.1.20:8080/api/offers"; // Sesuaikan endpoint

  int _selectedIndex = 0;
  String _nama = "Dosen";
  List<dynamic> _myOffers = []; // List untuk menyimpan data dari API
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchMyOffers(); // Panggil fungsi ambil data
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nama = prefs.getString('nama') ?? "Dosen";
    });
  }

  // FUNGSI AMBIL DATA DARI API
  Future<void> _fetchMyOffers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // Asumsi: Backend punya endpoint filter by dosen, atau ambil semua lalu filter di sini
      // Jika backend canggih: GET /api/offers/my
      // Jika backend sederhana: GET /api/offers lalu filter manual (opsi sederhana di bawah)
      final response = await Dio().get(
        baseUrl,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (mounted) {
        setState(() {
          // Jika response.data adalah List
          _myOffers = response.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching offers: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // NAVIGASI
  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0: return _buildDashboardContent();
      case 1: return const InputPenawaranPage();
      case 2: return const ReviewProposalPage();
      case 3: return const ProfilPage();
      default: return _buildDashboardContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _selectedIndex == 0 ? _buildAppBar() : null,
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          if (index == 0) _fetchMyOffers(); // Refresh data saat kembali ke Home
        },
        selectedItemColor: const Color(0xFF1A237E),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Buat Baru'),
          BottomNavigationBarItem(icon: Icon(Icons.rate_review_outlined), label: 'Review'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white, elevation: 0.5, automaticallyImplyLeading: false,
      title: Row(children: [Image.asset('assets/images/logo-top-bar.png', height: 28), const SizedBox(width: 8)]),
      actions: [IconButton(icon: const Icon(Icons.notifications_none, color: Colors.black), onPressed: () {})],
    );
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Halo, $_nama!", style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("Dashboard Dosen", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
          const SizedBox(height: 24),

          // --- BAGIAN PENAWARAN (DINAMIS DARI API) ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("PENAWARAN AKTIF", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton(onPressed: _fetchMyOffers, child: const Text("Refresh")) // Tombol refresh manual
            ],
          ),
          const SizedBox(height: 8),

          SizedBox(
            height: 160, // Tinggi area scroll
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _myOffers.isEmpty
                ? const Center(child: Text("Belum ada penawaran. Buat baru!"))
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _myOffers.length,
              itemBuilder: (context, index) {
                final item = _myOffers[index];
                // Pastikan key JSON sesuai API Anda (misal: 'judul', 'applicantsCount')
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: _buildPelamarCard(
                    title: item['judul'] ?? "Tanpa Judul",
                    // Jika API belum return jumlah pelamar, default 0
                    pelamarCount: item['jumlahPelamar'] ?? 0,
                    color1: const Color(0xFFE3F2FD),
                    color2: const Color(0xFF90CAF9),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 32),
          const Text("BIMBINGAN BERJALAN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildBimbinganCard("Implementasi Sistem", "Mario Hoki", "PROGRES 70%"),
        ],
      ),
    );
  }

  Widget _buildPelamarCard({required String title, required int pelamarCount, required Color color1, required Color color2}) {
    return Container(
      width: 160, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [color1, color2], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          const Text("PELAMAR", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          Text("$pelamarCount", style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
        ],
      ),
    );
  }

  Widget _buildBimbinganCard(String title, String mhs, String status) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), Text("Mhs: $mhs"), Text(status, style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))])),
        const Icon(Icons.chevron_right)
      ]),
    );
  }
}