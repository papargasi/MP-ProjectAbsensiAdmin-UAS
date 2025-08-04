// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_gmv.dart'; // Pastikan ApiService ada di sini
import '../dataGmvPage.dart';

class AddGMVPage extends StatefulWidget {
  const AddGMVPage({super.key});

  @override
  State<AddGMVPage> createState() => _AddGMVPageState();
}

class _AddGMVPageState extends State<AddGMVPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _gmvController = TextEditingController();

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2022),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Colors.blue,
            surface: Color(0xFF2D2D3A),
          ),
        ),
        child: child!,
      ),
    );

    if (pickedDate != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        _tanggalController.text = formattedDate;
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final tanggal = _tanggalController.text;
      final gmvText = _gmvController.text;
      final gmv = double.tryParse(gmvText.replaceAll(',', '')) ?? 0.0;

      // Panggil API
      final apiService = ApiService();
      final success = await apiService.addGmv(tanggal: tanggal, gmv: gmv);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data GMV berhasil ditambahkan')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DataGMVPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menambahkan data')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F1F2E),
        title: const Text('Tambah Data GMV', style: TextStyle(color: Colors.white)),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: _selectDate,
                child: AbsorbPointer(
                  child: _buildTextField(_tanggalController, 'Tanggal (YYYY-MM-DD)'),
                ),
              ),
              const SizedBox(height: 12),
              _buildTextField(_gmvController, 'Jumlah GMV', isNumber: true),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                child: const Text('Simpan', style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: isNumber ? TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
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
