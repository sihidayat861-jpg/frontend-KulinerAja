import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_kuliner/loginpage.dart';
import 'package:flutter_kuliner/page/pembelipage.dart';
import 'package:flutter_kuliner/tambahtoko.dart';
import 'package:http/http.dart' as http;

class Registerpage extends StatefulWidget {
  const Registerpage({super.key});

  @override
  State<Registerpage> createState() => _RegisterpageState();
}

class _RegisterpageState extends State<Registerpage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isObscure = true;
  bool isLoading = false;
  String role = 'pembeli';

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> registerUser() async {
    final nama = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (nama.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnack('Semua field wajib diisi');
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:3000/api/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama': nama,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      if (!mounted) return;

      final dynamic decoded = jsonDecode(response.body);
      final Map<String, dynamic> data =
          decoded is Map<String, dynamic> ? decoded : {};

      if (response.statusCode == 201 || response.statusCode == 200) {
    
        final String? token = data['token']?.toString();

        if (token == null || token.isEmpty) {
          _showSnack('Register berhasil, silakan login');
          return;
        }

        _showSnack('Register berhasil');

        if (role == 'penjual') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Tambahtoko(token: token)),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Pembelipage(token: token)),
          );
        }
      } else {
        _showSnack(
          '${response.statusCode}: ${data['message'] ?? 'Register gagal'}',
        );
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 60),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.food_bank, size: 22, color: Color(0xFF0B1B3A)),
                  SizedBox(width: 8),
                  Text(
                    "KulinerAja",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0B1B3A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                "Buat Akunmu Sekarang",
                style: TextStyle(fontSize: 14, color: Color(0xFF0B1B3A)),
              ),
              const SizedBox(height: 70),
              TextField(
                controller: usernameController,
                decoration: InputDecoration(
                  labelText: "Username",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Your email address",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: passwordController,
                obscureText: isObscure,
                decoration: InputDecoration(
                  labelText: "Choose a password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isObscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setState(() => isObscure = !isObscure),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              DropdownButtonFormField<String>(
                value: role,
                decoration: InputDecoration(
                  labelText: "Role",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'pembeli', child: Text('Pembeli')),
                  DropdownMenuItem(value: 'penjual', child: Text('Penjual')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => role = value);
                },
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: isLoading ? null : registerUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        "Continue",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Have an account? ",
                    style: TextStyle(color: Colors.black54, fontSize: 17),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Loginpage(),
                        ),
                      );
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 34),
            ],
          ),
        ),
      ),
    );
  }
}