import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final String baseUrl = "http://192.168.1.20:8080/api/proposals";
  List<dynamic> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      // Kita ambil semua proposal, lalu kita filter di UI
      final response = await Dio().get(baseUrl, options: Options(headers: {"Authorization": "Bearer $token"}));

      setState(() {
        // Logika Sederhana: Anggap semua perubahan status sebagai notifikasi
        // Filter yang statusnya SUDAH SELESAI (Approved/Rejected) untuk Mhs
        // Atau yang PENDING untuk Dosen (Tergantung login siapa, backend menghandle filternya)
        _notifications = response.data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifikasi", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 1,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final item = _notifications[index];
          String status = item['status'] ?? "PENDING";
          String judul = item['judul'] ?? "Penelitian";

          // Tentukan pesan berdasarkan status
          String message = "Proposal '$judul' sedang direview.";
          IconData icon = Icons.access_time;
          Color color = Colors.orange;

          if (status == 'APPROVED') {
            message = "Selamat! Proposal '$judul' DITERIMA.";
            icon = Icons.check_circle;
            color = Colors.green;
          } else if (status == 'REJECTED') {
            message = "Mohon maaf, Proposal '$judul' DITOLAK.";
            icon = Icons.cancel;
            color = Colors.red;
          }

          return ListTile(
            leading: Icon(icon, color: color),
            title: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            subtitle: Text(message),
            isThreeLine: true,
          );
        },
      ),
    );
  }
}