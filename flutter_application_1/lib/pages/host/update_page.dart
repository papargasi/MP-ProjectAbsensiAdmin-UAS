// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../db/db_host.dart'; // <-- GANTI DI SINI
import '../data_host_page.dart';

class UpdateHostPage extends StatefulWidget {
  final Map<String, dynamic> host;

  const UpdateHostPage({super.key, required this.host});

  @override
  State<UpdateHostPage> createState() => _UpdateHostPageState();
}

class _UpdateHostPageState extends State<UpdateHostPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _panggilanController;
  late TextEditingController _nohpController;
  late TextEditingController _bankController;
  late TextEditingController _norekController;

  final ApiService apiService = ApiService(); // <-- TAMBAH DI SINI

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.host['nm_host']);
    _panggilanController = TextEditingController(text: widget.host['panggilan']);
    _nohpController = TextEditingController(text: widget.host['nohp']);
    _bankController = TextEditingController(text: widget.host['bank']);
    _norekController = TextEditingController(text: widget.host['norek']);
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        await apiService.updateHost(
          id: widget.host['id_host'],
          nama: _namaController.text,
          panggilan: _panggilanController.text,
          nohp: _nohpController.text,
          bank: _bankController.text,
          norek: _norekController.text,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data host berhasil diperbarui')),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DataHostPage()),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui host: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F1F2E),
        title: const Text('Edit Data Host', style: TextStyle(color: Colors.white)),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(_namaController, 'Nama lengkap'),
              const SizedBox(height: 12),
              _buildTextField(_panggilanController, 'Panggilan'),
              const SizedBox(height: 12),
              _buildTextField(_nohpController, 'No HP'),
              const SizedBox(height: 12),
              _buildTextField(_bankController, 'Bank'),
              const SizedBox(height: 12),
              _buildTextField(_norekController, 'No Rekening'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                child: const Text('Perbarui', style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: const Color(0xFF3A3A4A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      validator: (value) => value == null || value.isEmpty ? 'Harap isi $label' : null,
    );
  }
}
