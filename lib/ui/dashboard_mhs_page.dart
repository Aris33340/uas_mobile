import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'penawaran_page.dart';
import 'pengajuan_page.dart';
import 'profil_page.dart';
import 'form_pengajuan_mandiri_page.dart'; // Halaman Form Mandiri
import 'notification_page.dart'; // <--- PENTING: Import Halaman Notifikasi

class DashboardMhsPage extends StatefulWidget {
  const DashboardMhsPage({super.key});

  @override
  State<DashboardMhsPage> createState() => _DashboardMhsPageState();
}

class _DashboardMhsPageState extends State<DashboardMhsPage> {
  // GANTI IP DI SINI
  final String baseUrlOffers = "http://192.168.1.20:8080/api/offers";

  int _selectedIndex = 0;
  String _nama = "Mahasiswa";
  List<dynamic> _recentOffers = [];
  bool _isLoadingOffers = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchRecentOffers();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nama = prefs.getString('nama') ?? prefs.getString('username') ?? "Mahasiswa";
    });
  }

  Future<void> _fetchRecentOffers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await Dio().get(
        baseUrlOffers,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (mounted) {
        setState(() {
          _recentOffers = response.data;
          _isLoadingOffers = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingOffers = false);
    }
  }

  // Helper Parsing Nama Dosen (Agar tidak error null)
  String _getNamaDosen(dynamic item) {
    var dosen = item['dosen'];

    // Cek jika dosen ada isinya
    if (dosen != null) {
      if (dosen is Map) {
        return dosen['namaLengkap'] ?? dosen['nama'] ?? dosen['username'] ?? "Dosen";
      } else if (dosen is String) {
        return dosen;
      }
    }
    // Jika backend mengirim null, tampilkan strip saja agar rapi
    return "-";
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0: return _buildDashboardContent();
      case 1: return const PenawaranPage();
      case 2: return const FormPengajuanMandiriPage(); // Tab 3: Form Pengajuan Sendiri
      case 3: return const ProfilPage();
      default: return _buildDashboardContent();
    }
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Halo, $_nama!", style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("Dashboard Mahasiswa", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
          const SizedBox(height: 24),

          // PENAWARAN TERBARU
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("PENAWARAN TERBARU", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton(
                  onPressed: () => setState(() => _selectedIndex = 1),
                  child: const Text("Lihat Semua")
              )
            ],
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 160,
            child: _isLoadingOffers
                ? const Center(child: CircularProgressIndicator())
                : _recentOffers.isEmpty
                ? const Center(child: Text("Belum ada penawaran."))
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _recentOffers.length,
              itemBuilder: (context, index) {
                final item = _recentOffers[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: _buildOfferCard(
                      item,
                      [const Color(0xFFE3F2FD), const Color(0xFF90CAF9)]
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),
          const Text("PENELITIAN ANDA", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          // Placeholder jika belum ada penelitian yang diambil
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200)
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Status Penelitian", style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text("Cek riwayat pengajuan di menu notifikasi", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildOfferCard(dynamic item, List<Color> colors) {
    String namaDosen = _getNamaDosen(item);

    // PARSING ID AMAN (String ke Int)
    int idPenawaran = 0;
    if (item['id'] is int) {
      idPenawaran = item['id'];
    } else if (item['id'] is String) {
      idPenawaran = int.tryParse(item['id']) ?? 0;
    }

    return InkWell(
      onTap: () {
        // Klik Kartu -> Masuk ke Form Gabung Penawaran
        Navigator.push(context, MaterialPageRoute(builder: (context) => PengajuanPage(
          offerId: idPenawaran,
          judul: item['judul'] ?? "Tanpa Judul",
          dosen: namaDosen,
          batasWaktu: item['batasWaktu'] ?? "-",
          deskripsi: item['deskripsi'] ?? "",
        )));
      },
      child: Container(
        width: 200, padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(16)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item['judul'] ?? "Judul", style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
              const Spacer(),
              Text(item['batasWaktu'] ?? "-", style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 4),
              Text(namaDosen, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))
            ]
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _selectedIndex == 0 ? _buildAppBar() : null,
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: const Color(0xFF1A237E),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Penawaran'),
          BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: 'Pengajuan'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white, elevation: 0.5, automaticallyImplyLeading: false,
      title: Row(children: [Image.asset('assets/images/logo-top-bar.png', height: 28), const SizedBox(width: 8)]),
      actions: [
        // TOMBOL NOTIFIKASI (SUDAH DIPERBAIKI)
        IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black),
            onPressed: () {
              // Navigasi ke Halaman Notifikasi
              Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationPage()));
            }
        )
      ],
    );
  }
}