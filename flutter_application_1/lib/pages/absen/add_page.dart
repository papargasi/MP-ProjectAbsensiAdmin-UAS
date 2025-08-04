import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_absen.dart';
import '../data_absen_page.dart';
import '../dashboard_page.dart';

class AddAbsenPage extends StatefulWidget {
  const AddAbsenPage({super.key});

  @override
  State<AddAbsenPage> createState() => _AddAbsenPageState();
}

class _AddAbsenPageState extends State<AddAbsenPage> {
  List<Map<String, dynamic>> _hosts = [];
  int? _selectedHostId;
  DateTime? _selectedDate;
  TextEditingController _durasiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadHosts();
  }

  Future<void> _loadHosts() async {
    final data = await ApiService().fetchHosts();
    setState(() {
      _hosts = List<Map<String, dynamic>>.from(data);
    });
  }

  Future<void> _submitAbsen(int status) async {
    if (_selectedHostId == null || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua input')),
      );
      return;
    }

    final tanggal = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final durasi = status == 2 ? 0 : int.tryParse(_durasiController.text) ?? 0;

    await ApiService().insertAbsen({
      'id_host': _selectedHostId,
      'tanggal': tanggal,
      'durasi': durasi,
      'status': status,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Absensi berhasil ditambahkan')),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const DataAbsenPage()),
    );
  }

  void _showDatePicker() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month - 1),
      lastDate: DateTime(now.year, now.month + 1),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F1F2E),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DashboardPage()),
            );
          },
        ),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                labelText: 'Pilih Host',
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor: Colors.white10,
              ),
              dropdownColor: Colors.grey[900],
              value: _selectedHostId,
              items: _hosts.map((host) {
                return DropdownMenuItem<int>(
                  value: host['id_host'],
                  child: Text(host['panggilan'], style: const TextStyle(color: Colors.white)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedHostId = value;
                });
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _showDatePicker,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Pilih Tanggal',
                  labelStyle: TextStyle(color: Colors.white),
                  filled: true,
                  fillColor: Colors.white10,
                ),
                child: Text(
                  _selectedDate != null
                      ? DateFormat('dd MMMM yyyy').format(_selectedDate!)
                      : 'Belum dipilih',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _durasiController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Durasi (jam)',
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor: Colors.white10,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () => _submitAbsen(1),
                    child: const Text('Hadir'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () => _submitAbsen(2),
                    child: const Text('Tidak Hadir'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
