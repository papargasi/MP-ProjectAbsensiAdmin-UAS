import 'package:flutter/material.dart';
import '../../db/db_host.dart';  // Pastikan ApiService ada di sini
import '../data_host_page.dart';

class AddHostPage extends StatefulWidget {
  const AddHostPage({super.key});

  @override
  State<AddHostPage> createState() => _AddHostPageState();
}

class _AddHostPageState extends State<AddHostPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _panggilanController = TextEditingController();
  final TextEditingController _nohpController = TextEditingController();
  final TextEditingController _bankController = TextEditingController();
  final TextEditingController _norekController = TextEditingController();

  final ApiService apiService = ApiService(); // ✅ Instance ApiService

  bool _isLoading = false;

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        bool success = await apiService.addHost(  // ✅ Panggil dari instance
          nama: _namaController.text,
          panggilan: _panggilanController.text,
          nohp: _nohpController.text,
          bank: _bankController.text,
          norek: _norekController.text,
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data host berhasil ditambahkan')),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DataHostPage()),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menambahkan host: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F1F2E),
        title: const Text('Tambah Data Host', style: TextStyle(color: Colors.white)),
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
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Simpan', style: TextStyle(color: Colors.white)),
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
