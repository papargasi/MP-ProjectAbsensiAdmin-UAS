import 'package:flutter/material.dart';
import '../db/db_host.dart';
import 'host/add_page.dart';
import 'dashboard_page.dart';
import '../loader/shimmer.dart';

class DataHostPage extends StatefulWidget {
  const DataHostPage({super.key});

  @override
  State<DataHostPage> createState() => _DataHostPageState();
}

class _DataHostPageState extends State<DataHostPage> {
  final ApiService apiService = ApiService();
  late Future<List<dynamic>> _fetchHosts;
  int selectedIndex = -1;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    setState(() {
      _fetchHosts = apiService.fetchHosts();
      _isLoading = true;
    });

    await _fetchHosts;
    setState(() {
      _isLoading = false;
    });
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
        title: const Text(
          'Data Host',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: _isLoading
          ? const CustomShimmer()
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            setState(() {
                              selectedIndex = 0;
                            });
                            final result = await Navigator.pushNamed(context, '/edit-host');
                            if (result == true) {
                              loadData();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selectedIndex == 0
                                  ? Colors.blue.shade600
                                  : Colors.blueGrey.shade700,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit data host',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Ketuk untuk mengedit',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            setState(() {
                              selectedIndex = 1;
                            });
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AddHostPage()),
                            );
                            loadData();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selectedIndex == 1
                                  ? Colors.blue.shade600
                                  : Colors.blueGrey.shade700,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tambah data host',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Ketuk untuk menambah',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: FutureBuilder<List<dynamic>>(
                      future: _fetchHosts,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Terjadi kesalahan: ${snapshot.error}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(
                            child: Text(
                              'Ups, tampaknya belum ada data host.',
                              style: TextStyle(color: Colors.white70, fontSize: 16),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        final data = snapshot.data!;
                        return ListView.separated(
                          itemCount: data.length,
                          separatorBuilder: (context, index) =>
                              const Divider(color: Colors.white24),
                          itemBuilder: (context, index) {
                            final host = data[index];
                            return ListTile(
                              title: Text(
                                '${host['nm_host'] ?? ''}',
                                style: const TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Panggilan: ${host['panggilan'] ?? '-'}\n'
                                'No HP: ${host['nohp'] ?? '-'}\n'
                                'Bank: ${host['bank'] ?? '-'}\n'
                                'Nomor rekening : ${host['norek'] ?? '-'}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              tileColor: const Color(0xFF3A3A4A),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
