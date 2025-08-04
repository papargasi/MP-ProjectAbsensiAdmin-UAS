// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../dataGmvPage.dart';

class UpdateGMVPage extends StatefulWidget {
  final Map<String, dynamic> gmv;

  const UpdateGMVPage({super.key, required this.gmv});

  @override
  State<UpdateGMVPage> createState() => _UpdateGMVPageState();
}

class _UpdateGMVPageState extends State<UpdateGMVPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tanggalController;
  late TextEditingController _gmvController;

  @override
  void initState() {
    super.initState();
    _tanggalController = TextEditingController(text: widget.gmv['tanggal']);
    _gmvController = TextEditingController(text: widget.gmv['gmv'].toString());
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final tanggal = _tanggalController.text;
      final gmv = int.tryParse(_gmvController.text) ?? 0;

      await DBHelper.updateGMV(
        id: widget.gmv['id_gmv'],
        tanggal: tanggal,
        gmv: gmv,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data GMV berhasil diperbarui')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DataGMVPage()),
      );
    }
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_tanggalController.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: ThemeData.dark(),
        child: child!,
      ),
    );
    if (picked != null) {
      _tanggalController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Data GMV', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1F1F2E),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _tanggalController,
                readOnly: true,
                style: const TextStyle(color: Colors.white),
                onTap: _pickDate,
                decoration: InputDecoration(
                  labelText: 'Tanggal',
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF3A3A4A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Harap isi tanggal' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _gmvController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Jumlah GMV',
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF3A3A4A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Harap isi GMV' : null,
              ),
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
}
