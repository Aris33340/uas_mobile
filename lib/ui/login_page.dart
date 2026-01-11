import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_page.dart';
import 'dashboard_mhs_page.dart';
import 'dashboard_dosen_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // CONFIG IP
  final String baseUrl = "http://192.168.1.20:8080/api/auth";

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _rememberMe = false; // Variabel untuk Checkbox

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials(); // Cek apakah ada data tersimpan
  }

  // LOGIKA LOAD DATA (INGAT SAYA)
  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _rememberMe = prefs.getBool('remember_me') ?? false;
      if (_rememberMe) {
        _usernameController.text = prefs.getString('saved_username') ?? "";
        _passwordController.text = prefs.getString('saved_password') ?? "";
      }
    });
  }

  Future<void> _handleLogin() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Username dan Password wajib diisi")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await Dio().post(
        "$baseUrl/login",
        data: {
          "username": _usernameController.text,
          "password": _passwordController.text,
        },
        options: Options(headers: {"Content-Type": "application/json"}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        String role = data['role'];
        String username = data['username'];
        String token = data['token'];
        String nama = data['nama'] ?? username;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('role', role);
        await prefs.setString('username', username);
        await prefs.setString('nama', nama);

        // SIMPAN / HAPUS DATA INGAT SAYA
        if (_rememberMe) {
          await prefs.setBool('remember_me', true);
          await prefs.setString('saved_username', _usernameController.text);
          await prefs.setString('saved_password', _passwordController.text);
        } else {
          await prefs.remove('remember_me');
          await prefs.remove('saved_username');
          await prefs.remove('saved_password');
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Selamat Datang, $nama!"), backgroundColor: Colors.green),
          );

          if (role == "MAHASISWA") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardMhsPage()));
          } else if (role == "DOSEN") {
            // NAVIGASI KE DASHBOARD DOSEN DIAKTIFKAN
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardDosenPage()));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Role tidak dikenali!")));
          }
        }
      }
    } on DioException catch (e) {
      String err = "Login Gagal";
      if (e.response != null) {
        err = "Gagal: Periksa Username/Password Anda";
      } else {
        err = "Tidak ada koneksi ke server (Cek IP Laptop)";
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
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // HEADER (Kode sama seperti sebelumnya)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                  ),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 120, height: 120, padding: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))]),
                      child: Image.asset('assets/images/logo-login.png', fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 20),
                    const Text("IR-STIS", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                    const SizedBox(height: 5),
                    const Text("Pusat Layanan Inovasi dan Riset", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // FORM LOGIN
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("LOGIN", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                    const Text("Silakan masuk untuk melanjutkan", style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 30),

                    TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(labelText: "USERNAME", prefixIcon: const Icon(Icons.person_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 20),

                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(labelText: "PASSWORD", prefixIcon: const Icon(Icons.lock_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 10),

                    // BARIS INGAT SAYA & LUPA PASSWORD
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              activeColor: const Color(0xFF2979FF),
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value!;
                                });
                              },
                            ),
                            const Text("Ingat Saya", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                        TextButton(onPressed: () {}, child: const Text("Lupa Password?", style: TextStyle(color: Colors.grey))),
                      ],
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity, height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2979FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 3),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("LOGIN", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),

                    const SizedBox(height: 20),
                    Center(
                      child: GestureDetector(
                        onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterPage())); },
                        child: RichText(
                          text: const TextSpan(
                            text: "Belum punya akun? ",
                            style: TextStyle(color: Colors.black54),
                            children: [TextSpan(text: "Daftar Sekarang", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold))],
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}