// ignore_for_file: prefer_final_fields

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_absen.dart';
import 'package:flutter/services.dart';



class UpdateAbsenPage extends StatefulWidget {
  final int idAbsen;

  const UpdateAbsenPage({super.key, required this.idAbsen});

  @override
  State<UpdateAbsenPage> createState() => _UpdateAbsenPageState();
}

class _UpdateAbsenPageState extends State<UpdateAbsenPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController _tanggalController = TextEditingController();
  TextEditingController _durasiController = TextEditingController();
  int _status = 1; // default Hadir

  @override
  void initState() {
    super.initState();
    _loadAbsenData();
  }
Future<void> _loadAbsenData() async {
  final allAbsens = await ApiService().fetchAbsens();
  final data = allAbsens.firstWhere(
    (absen) => absen['id_absen'].toString() == widget.idAbsen.toString(),
    orElse: () => null,
  );

  if (data != null) {
    setState(() {
      _tanggalController.text = data['tanggal'];
      _durasiController.text = data['durasi'].toString();
      _status = int.tryParse(data['status'].toString()) ?? 1;
    });
  }
}


  Future<void> _updateData() async {
  if (_formKey.currentState!.validate()) {
    int durasi = int.tryParse(_durasiController.text) ?? 0;
    if (_status == 2) durasi = 0;

    final updated = {
      'tanggal': _tanggalController.text,
      'durasi': durasi,
      'status': _status,
    };

    await ApiService().updateAbsen(widget.idAbsen, updated);

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, '/data_absen_page');
  }
}



  Future<void> _selectDate() async {
    DateTime initialDate = DateTime.tryParse(_tanggalController.text) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _tanggalController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2D2D3A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F1F2E),
        title: const Text('Update Data Absen', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text('Tanggal',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextFormField(
                controller: _tanggalController,
                readOnly: true,
                onTap: _selectDate,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white10,
                  hintText: 'Pilih tanggal',
                  hintStyle: const TextStyle(color: Colors.white54),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                style: const TextStyle(color: Colors.white),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Tanggal wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              const Text('Durasi (jam)',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextFormField(
                controller: _durasiController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white10,
                  hintText: 'Masukkan durasi',
                  hintStyle: const TextStyle(color: Colors.white54),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                style: const TextStyle(color: Colors.white),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Durasi wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              const Text('Status',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Radio(
                    value: 1,
                    groupValue: _status,
                    onChanged: (value) {
                      setState(() {
                        _status = value!;
                        if (_status == 2) {
                          _durasiController.text = '0';
                        }
                      });
                    },
                  ),
                  const Text('Hadir', style: TextStyle(color: Colors.white)),
                  Radio(
                    value: 2,
                    groupValue: _status,
                    onChanged: (value) {
                      setState(() => _status = value!);
                    },
                  ),
                  const Text('Tidak Hadir', style: TextStyle(color: Colors.white)),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _updateData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
