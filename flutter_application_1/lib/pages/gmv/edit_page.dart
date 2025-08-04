// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../db/db_gmv.dart'; // <-- diganti dari db_helper
import '../dataGmvPage.dart';
import '../gmv/update_page.dart';

class EditGMVPage extends StatefulWidget {
  const EditGMVPage({super.key});

  @override
  State<EditGMVPage> createState() => _EditGMVPageState();
}

class _EditGMVPageState extends State<EditGMVPage> {
  final ApiService apiGMVService = ApiService(); // <-- tambahkan ini
  List<Map<String, dynamic>> _gmvs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadGMVs();
  }

  void loadGMVs() async {
    try {
      final rawData = await apiGMVService.fetchGmvs();
      final data = List<Map<String, dynamic>>.from(rawData);

      // Urutkan berdasarkan tanggal (ascending)
      data.sort((a, b) => a['tanggal'].compareTo(b['tanggal']));

      setState(() {
        _gmvs = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data GMV: $e')),
      );
    }
  }

  void _confirmDelete(int id, String tanggal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D3A),
        title: const Text('Konfirmasi Hapus', style: TextStyle(color: Colors.white)),
        content: Text(
          'Apakah kamu yakin ingin menghapus data GMV untuk tanggal "$tanggal"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await apiGMVService.deleteGmv(id);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const DataGMVPage()),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal menghapus GMV: $e')),
                );
              }
            },
            child: const Text('Ya'),
          ),
        ],
      ),
    );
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _gmvs.length,
              itemBuilder: (context, index) {
                final gmv = _gmvs[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A3A4A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          gmv['tanggal'] ?? '',
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orangeAccent),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UpdateGMVPage(gmv: gmv),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          _confirmDelete(gmv['id_gmv'], gmv['tanggal'] ?? '');
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
