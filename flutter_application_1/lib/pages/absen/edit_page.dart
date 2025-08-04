// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../db/db_absen.dart'; // ApiService
import '../absen/update_page.dart';

class EditAbsenPage extends StatefulWidget {
  final int idHost;

  const EditAbsenPage({super.key, required this.idHost});

  @override
  State<EditAbsenPage> createState() => _EditAbsenPageState();
}

class _EditAbsenPageState extends State<EditAbsenPage> {
  List<Map<String, dynamic>> _absenData = [];
  String namaHost = '...';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final hosts = await ApiService().fetchHosts();
      final selectedHost =
          hosts.firstWhere((host) => host['id_host'] == widget.idHost);
      final allAbsens = await ApiService().fetchAbsens();
      final filtered = allAbsens
          .where((absen) => absen['id_host'].toString() == widget.idHost.toString())
          .toList();

      setState(() {
        namaHost = selectedHost['panggilan'] ?? 'Tanpa Nama';
        _absenData = List<Map<String, dynamic>>.from(filtered);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data: $e')),
      );
    }
  }

  Future<void> _hapusAbsen(BuildContext context, int idAbsen) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D3A),
        title: const Text('Konfirmasi', style: TextStyle(color: Colors.white)),
        content: const Text('Yakin ingin menghapus data ini?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService().deleteAbsen(idAbsen);
        await _loadData(); // Refresh data setelah hapus
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data berhasil dihapus')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal hapus data: $e')),
        );
      }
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
            Navigator.pushReplacementNamed(context, '/data_absen_page');
          },
        ),
        title: Text(
          'Edit Data Absen $namaHost',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: _absenData.isEmpty
          ? const Center(
              child: Text('Tidak ada data',
                  style: TextStyle(color: Colors.white70)),
            )
          : ListView.builder(
              itemCount: _absenData.length,
              itemBuilder: (context, index) {
                final item = _absenData[index];
                return Container(
                  margin:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade800,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['tanggal'],
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Durasi: ${item['durasi']} jam | Status: ${item['status']}',
                              style:
                                  const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blueAccent),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UpdateAbsenPage(
                                  idAbsen: item['id_absen']),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () =>
                            _hapusAbsen(context, item['id_absen']),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
