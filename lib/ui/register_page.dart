import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // CONFIG IP
  final String baseUrl = "http://192.168.1.20:8080/api/auth";

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _detectedRole = "-";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // LOGIKA ROLE OTOMATIS
    _usernameController.addListener(() {
      String text = _usernameController.text;
      setState(() {
        if (text.length == 9) _detectedRole = "MAHASISWA";
        else if (text.length == 18) _detectedRole = "DOSEN";
        else _detectedRole = "-";
      });
    });
  }

  Future<void> _register() async {
    // 1. Cek Input Kosong
    if (_usernameController.text.isEmpty ||
        _nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Isi semua data!")));
      return;
    }

    // 2. VALIDASI EMAIL STIS
    if (!_emailController.text.endsWith("@stis.ac.id")) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Wajib menggunakan email @stis.ac.id!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // 3. Cek Password Kependekan
    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password minimal 6 karakter!"), backgroundColor: Colors.orange),
      );
      return;
    }

    // 4. Cek Format NIM/NIP
    if (_detectedRole == "-") {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Username wajib 9 digit (NIM) atau 18 digit (NIP)")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Dio().post(
        "$baseUrl/register",
        data: {
          "username": _usernameController.text,
          "password": _passwordController.text,
          "email": _emailController.text,
          "namaLengkap": _nameController.text.toUpperCase(), // Pastikan dikirim KAPITAL ke database juga
        },
        options: Options(headers: {"Content-Type": "application/json"}),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registrasi Berhasil! Silakan Login."), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Kembali ke Login
      }
    } on DioException catch (e) {
      String err = "Gagal Registrasi";
      if (e.response != null) {
        err = "Gagal: ${e.response?.data.toString()}";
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
        title: const Text("Daftar Akun", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("REGISTER", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
              const Text("Lengkapi data diri mahasiswa/dosen", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),

              TextField(
                  controller: _usernameController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                      labelText: "USERNAME (NIP/NIM)",
                      prefixIcon: const Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
                  )
              ),
              const SizedBox(height: 16),

              TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.characters, // <--- OTOMATIS KAPITAL DI KEYBOARD
                  decoration: InputDecoration(
                      labelText: "NAMA LENGKAP",
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
                  )
              ),
              const SizedBox(height: 16),

              TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                      labelText: "EMAIL STIS",
                      hintText: "contoh@stis.ac.id",
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
                  )
              ),
              const SizedBox(height: 16),

              TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                      labelText: "PASSWORD",
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
                  )
              ),
              const SizedBox(height: 16),

              // Indikator Role
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _detectedRole == "-" ? Colors.grey[100] : Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _detectedRole == "-" ? Colors.grey : Colors.blue),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Role Terdeteksi:"),
                    Text(
                        _detectedRole,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _detectedRole == "-" ? Colors.grey : Colors.blue[800]
                        )
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                height: 55,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2979FF),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("DAFTAR SEKARANG", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}