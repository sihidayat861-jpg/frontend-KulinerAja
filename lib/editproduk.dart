import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Editproduk extends StatefulWidget {
  final String token;
  final Map<String, dynamic> produk;

  const Editproduk({super.key, required this.token, required this.produk});

  @override
  State<Editproduk> createState() => _EditprodukState();
}

class _EditprodukState extends State<Editproduk> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController namaC;
  late final TextEditingController deskripsiC;
  late final TextEditingController jenisC;
  late final TextEditingController hargaC;
  late final TextEditingController stokC;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    namaC = TextEditingController(text: p['nama_produk']?.toString() ?? '');
    deskripsiC = TextEditingController(text: p['deskripsi_produk']?.toString() ?? '',);
    jenisC = TextEditingController(text: p['jenis']?.toString() ?? '');
    hargaC = TextEditingController(text: p['harga']?.toString() ?? '');
    stokC = TextEditingController(text: p['stok']?.toString() ?? '');
  }

  @override
  void dispose() {
    namaC.dispose();
    deskripsiC.dispose();
    jenisC.dispose();
    hargaC.dispose();
    stokC.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final response = await http.put(
        Uri.parse('http://10.0.2.2:3000/api/produk/${widget.produk['id']}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({
          'nama_produk': namaC.text.trim(),
          'deskripsi_produk': deskripsiC.text.trim(),
          'harga': int.parse(hargaC.text.trim()),
          'jenis': jenisC.text.trim(),
          'stok': int.parse(stokC.text.trim()),
        }),
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Selesai')));

      if (response.statusCode == 200) {
        Navigator.pop(context, true);
      } else {
        setState(() => isSaving = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  InputDecoration _dekor(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Produk'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0B1B3A),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: namaC,
                  decoration: _dekor('Nama produk'),
                  maxLength: 100,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama produk wajib diisi'
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: deskripsiC,
                  decoration: _dekor('Deskripsi'),
                  maxLines: 3,
                  maxLength: 255,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: jenisC,
                  decoration: _dekor('Jenis'),
                  maxLength: 50,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: hargaC,
                  decoration: _dekor('Harga'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    if (n == null || n < 0) return 'Harga tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: stokC,
                  decoration: _dekor('Stok'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    if (n == null || n < 0) return 'Stok tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : simpan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Simpan Perubahan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
