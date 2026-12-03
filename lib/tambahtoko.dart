import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class Tambahtoko extends StatefulWidget {
  final String token;

  const Tambahtoko({super.key, required this.token});

  @override
  State<Tambahtoko> createState() => _TambahtokoState();
}

class _TambahtokoState extends State<Tambahtoko> {
  final _formKey = GlobalKey<FormState>();
  final namaC = TextEditingController();
  final deskripsiC = TextEditingController();
  final alamatC = TextEditingController();
  final picker = ImagePicker();

  File? foto;
  bool isSaving = false;

  @override
  void dispose() {
    namaC.dispose();
    deskripsiC.dispose();
    alamatC.dispose();
    super.dispose();
  }

  Future<void> pilihFoto(ImageSource source) async {
    final x = await picker.pickImage(
      source: source,
      maxWidth: 1080,
      imageQuality: 80,
    );
    if (x != null) setState(() => foto = File(x.path));
  }

  void tampilPilihanFoto() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(ctx);
                pilihFoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil foto'),
              onTap: () {
                Navigator.pop(ctx);
                pilihFoto(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.0.2.2:3000/api/tambahtoko'),
      );
      request.headers['Authorization'] = 'Bearer ${widget.token}';
      request.fields['nama_toko'] = namaC.text.trim();
      request.fields['deskripsi_toko'] = deskripsiC.text.trim();
      request.fields['alamat_toko'] = alamatC.text.trim();

      if (foto != null) {
        final ext = foto!.path.split('.').last.toLowerCase();
        request.files.add(
          await http.MultipartFile.fromPath(
            'foto',
            foto!.path,
            contentType: MediaType('image', ext == 'png' ? 'png' : 'jpeg'),
          ),
        );
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');

      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        throw Exception(
          'Server membalas non-JSON (status ${response.statusCode})',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? 'Selesai')),
      );

      if (response.statusCode == 201) {
        Navigator.pop(context, true);
      } else {
        setState(() => isSaving = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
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
        title: const Text('Buat Toko'),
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
                GestureDetector(
                  onTap: tampilPilihanFoto,
                  child: Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3EEDC),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: foto == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_outlined,
                                size: 36,
                                color: Color(0xFF4A6B3A),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tambah foto toko',
                                style: TextStyle(color: Color(0xFF4A6B3A)),
                              ),
                            ],
                          )
                        : Image.file(foto!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: namaC,
                  decoration: _dekor('Nama toko'),
                  maxLength: 50,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama toko wajib diisi'
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: deskripsiC,
                  decoration: _dekor('Deskripsi toko'),
                  maxLines: 3,
                  maxLength: 100,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Deskripsi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: alamatC,
                  decoration: _dekor('Alamat toko'),
                  maxLength: 30,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Alamat wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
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
                        : const Text('Simpan Toko'),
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