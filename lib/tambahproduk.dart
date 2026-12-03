import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_kuliner/page/penjualpage.dart';
import 'package:http/http.dart' as http;

class Tambahproduk extends StatefulWidget {
  final String token;

  const Tambahproduk({super.key, required this.token});

  @override
  State<Tambahproduk> createState() => _TambahprodukState();
}

class _TambahprodukState extends State<Tambahproduk> {
  TextEditingController namaprodukController = TextEditingController();
  TextEditingController deskripsiprodukController = TextEditingController();
  TextEditingController hargaController = TextEditingController();
  TextEditingController jenisController = TextEditingController();
  TextEditingController stokController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    namaprodukController.dispose();
    deskripsiprodukController.dispose();
    hargaController.dispose();
    jenisController.dispose();
    stokController.dispose();
    super.dispose();
  }

  Future<void> tambahProduk() async {
    if (namaprodukController.text.trim().isEmpty ||
        hargaController.text.trim().isEmpty ||
        stokController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama, harga, dan stok wajib diisi')),
      );
      return;
    }

    final harga = int.tryParse(hargaController.text.trim());
    final stok = int.tryParse(stokController.text.trim());

    if (harga == null || stok == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga dan stok harus berupa angka')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:3000/api/produk'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({
          'nama_produk': namaprodukController.text.trim(),
          'deskripsi_produk': deskripsiprodukController.text.trim(),
          'harga': harga,
          'jenis': jenisController.text.trim(),
          'stok': stok,
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk berhasil ditambahkan')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => Penjualpage(token: widget.token),
          ),
        );
        return;
      } else {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Gagal menambah produk')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  InputDecoration _dekorasi(String label, {bool alignHint = false}) {
    return InputDecoration(
      labelText: label,
      alignLabelWithHint: alignHint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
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
                  Icon(Icons.add_business_outlined,
                      size: 22, color: Color(0xFF0B1B3A)),
                  SizedBox(width: 8),
                  Text(
                    "Tambah Produk",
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
                "Lengkapi data produkmu",
                style: TextStyle(fontSize: 14, color: Color(0xFF0B1B3A)),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: namaprodukController,
                decoration: _dekorasi("Nama produk"),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: deskripsiprodukController,
                maxLines: 3,
                decoration: _dekorasi("Deskripsi produk", alignHint: true),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: hargaController,
                keyboardType: TextInputType.number,
                decoration: _dekorasi("Harga"),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: jenisController,
                decoration: _dekorasi("Jenis"),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: stokController,
                keyboardType: TextInputType.number,
                decoration: _dekorasi("Stok"),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: isLoading ? null : tambahProduk,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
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
                        "Simpan",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              const SizedBox(height: 34),
            ],
          ),
        ),
      ),
    );
  }
}