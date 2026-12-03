import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProdukToko extends StatefulWidget {
  final String token;
  final int tokoId;
  final String namaToko;

  const ProdukToko({
    super.key,
    required this.token,
    required this.tokoId,
    required this.namaToko,
  });

  @override
  State<ProdukToko> createState() => _ProdukTokoState();
}

class _ProdukTokoState extends State<ProdukToko> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _ambilProduk();
  }

  Future<List<dynamic>> _ambilProduk() async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:3000/api/toko/${widget.tokoId}/produk'),
      headers: {'Authorization': 'Bearer ${widget.token}'},
    );

    final body = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal memuat produk');
    }

    return body['data'] as List<dynamic>;
  }

  void _muat() {
    setState(() => _future = _ambilProduk());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.namaToko),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0B1B3A),
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    snapshot.error.toString().replaceFirst('Exception: ', ''),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _muat,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final produk = snapshot.data ?? [];

          if (produk.isEmpty) {
            return const Center(child: Text('Toko ini belum punya produk'));
          }

          return RefreshIndicator(
            onRefresh: () async => _muat(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: produk.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final p = produk[i];
                return Container(
                  padding: const EdgeInsets.all(12),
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
                          Icons.fastfood_outlined,
                          color: Color(0xFF4A6B3A),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p['nama_produk'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              p['deskripsi_produk'] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rp ${p['harga']}  •  Stok: ${p['stok']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF4CAF50),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}