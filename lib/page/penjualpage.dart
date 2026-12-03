import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_kuliner/editproduk.dart';
import 'package:flutter_kuliner/page/profilepenjual.dart';
import 'package:flutter_kuliner/tambahproduk.dart';
import 'package:http/http.dart' as http;

class Penjualpage extends StatefulWidget {
  final String token;

  const Penjualpage({super.key, required this.token});

  @override
  State<Penjualpage> createState() => _PenjualpageState();
}

class _PenjualpageState extends State<Penjualpage> {
  int currentIndex = 0;
  List<dynamic> produk = [];
  bool isLoading = true;
  String? errorMessage;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${widget.token}',
      };

  @override
  void initState() {
    super.initState();
    getProduk();
  }

  Future<void> getProduk() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:3000/api/produk/saya'),
        headers: _headers,
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          produk = data['data'];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = data['message'] ?? 'Gagal mengambil produk';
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

  Future<void> bukaTambahProduk() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Tambahproduk(token: widget.token),
      ),
    );
    if (!mounted) return;
    getProduk();
  }

  Future<void> bukaEditProduk(Map<String, dynamic> p) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => Editproduk(token: widget.token, produk: p),
      ),
    );
    if (!mounted) return;
    if (berhasil == true) getProduk();
  }

  Future<void> hapusProduk(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://10.0.2.2:3000/api/produk/$id'),
        headers: _headers,
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? 'Selesai')),
      );

      if (response.statusCode == 200) {
        getProduk();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> konfirmasiHapus(int id, String nama) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('"$nama" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (ya == true) {
      hapusProduk(id);
    }
  }

  Widget daftarProduk() {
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
              onPressed: getProduk,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (produk.isEmpty) {
      return const Center(child: Text('Belum ada produk'));
    }

    return RefreshIndicator(
      onRefresh: getProduk,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: produk.length,
        itemBuilder: (context, i) {
          final p = produk[i] as Map<String, dynamic>;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3EEDC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.fastfood,
                    color: Color(0xFF4A6B3A),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p['nama_produk'] ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0B1B3A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p['jenis'] ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            'Rp ${p['harga']}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3EEDC),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Stok: ${p['stok']}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF4A6B3A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                  onPressed: () => bukaEditProduk(p),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => konfirmasiHapus(
                    p['id'] as int,
                    p['nama_produk'] ?? '',
                  ),
                ),
              ],
            ),
          );
        },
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
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFE3EEDC),
                child: Text(
                  'PJ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4A6B3A),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Produk Saya',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0B1B3A),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(child: daftarProduk()),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        onPressed: bukaTambahProduk,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          if (index == 1) {
            bukaTambahProduk();
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => Profilepenjual(token: widget.token),
              ),
            );
          } else {
            setState(() {
              currentIndex = index;
            });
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