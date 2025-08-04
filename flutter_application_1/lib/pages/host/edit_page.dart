// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../db/db_host.dart'; // <-- GANTI INI
import '../data_host_page.dart';
import '../host/update_page.dart';

class EditHostPage extends StatefulWidget {
  const EditHostPage({super.key});

  @override
  State<EditHostPage> createState() => _EditHostPageState();
}

class _EditHostPageState extends State<EditHostPage> {
  final ApiService apiService = ApiService(); // <-- GANTI INI
  List<Map<String, dynamic>> _hosts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHosts();
  }

void loadHosts() async {
  try {
    final data = await apiService.fetchHosts(); // hasilnya List<dynamic>
    setState(() {
      _hosts = List<Map<String, dynamic>>.from(data); // konversi eksplisit
      _isLoading = false;
    });
  } catch (e) {
    print('Gagal memuat host: $e');
    setState(() {
      _isLoading = false;
    });
  }
}


  void _confirmDelete(int id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D3A),
        title: const Text('Konfirmasi Hapus', style: TextStyle(color: Colors.white)),
        content: Text(
          'Apakah kamu yakin ingin menghapus host "$name"?',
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
              await apiService.deleteHost(id); // <-- GANTI INI
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const DataHostPage()),
              );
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
        title: const Text('Edit Data Host', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1F1F2E),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: _isLoading
          ? ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 5,
              itemBuilder: (context, index) => Shimmer.fromColors(
                baseColor: const Color(0xFF3A3A4A),
                highlightColor: const Color(0xFF4A4A5A),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A3A4A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(width: 24, height: 24, color: Colors.white),
                      const SizedBox(width: 10),
                      Container(width: 24, height: 24, color: Colors.white),
                    ],
                  ),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _hosts.length,
              itemBuilder: (context, index) {
                final host = _hosts[index];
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
                          host['panggilan'],
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UpdateHostPage(host: host),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(host['id_host'], host['nm_host']),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
