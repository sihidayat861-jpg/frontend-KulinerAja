import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_kuliner/page/penjualpage.dart';
import 'package:flutter_kuliner/tambahtoko.dart';
import 'package:flutter_kuliner/tambahproduk.dart';
import 'package:http/http.dart' as http;

class Profilepenjual extends StatefulWidget {
  final String token;

  const Profilepenjual({super.key, required this.token});

  @override
  State<Profilepenjual> createState() => _ProfilepenjualState();
}

class _ProfilepenjualState extends State<Profilepenjual> {
  Map<String, dynamic>? toko;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    getTokoSaya();
  }

  Future<void> getTokoSaya() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:3000/api/toko/saya'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          toko = Map<String, dynamic>.from(data['data']);
          isLoading = false;
        });
      } else if (response.statusCode == 404) {
        // belum punya toko
        setState(() {
          toko = null;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = data['message'] ?? 'Gagal mengambil toko';
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  Future<void> bukaTambahToko() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => Tambahtoko(token: widget.token)),
    );
    if (!mounted) return;
    if (berhasil == true) getTokoSaya();
  }

  Widget fotoToko() {
    final url = toko?['foto_toko'];

    Widget placeholder() => Container(
          height: 200,
          width: double.infinity,
          color: const Color(0xFFE3EEDC),
          child: const Icon(
            Icons.storefront,
            size: 80,
            color: Color(0xFF4A6B3A),
          ),
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: (url != null && url.toString().isNotEmpty)
          ? Image.network(
              url,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  height: 200,
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (_, __, ___) => placeholder(),
            )
          : placeholder(),
    );
  }

  Widget isiProfil() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: getTokoSaya,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (toko == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storefront, size: 64, color: Color(0xFF4A6B3A)),
            const SizedBox(height: 12),
            const Text('Kamu belum punya toko'),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: bukaTambahToko,
              icon: const Icon(Icons.add),
              label: const Text('Buat Toko'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: getTokoSaya,
      child: ListView(
        children: [
          fotoToko(),
          const SizedBox(height: 16),
          Text(
            toko!['nama_toko'] ?? '-',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0B1B3A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            toko!['deskripsi_toko'] ?? '-',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: Color(0xFF4A6B3A),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  toko!['alamat_toko'] ?? '-',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF4A6B3A),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profil Toko',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0B1B3A),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(child: isiProfil()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => Penjualpage(token: widget.token),
              ),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Tambahproduk(token: widget.token),
              ),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF7C5CFC),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_business_outlined),
            label: 'Tambah Produk',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}