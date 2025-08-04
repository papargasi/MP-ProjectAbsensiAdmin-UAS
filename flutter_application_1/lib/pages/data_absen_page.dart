// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../pages/dashboard_page.dart';
import '../db/db_absen.dart';
import 'absen/add_page.dart';
import 'absen/edit_page.dart';


String _getNamaBulanSekarang() {
  final bulan = DateTime.now().month;
  const namaBulan = [
    '', // Index 0 biar bisa pakai bulan langsung (1–12)
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  return namaBulan[bulan];
}


class DataAbsenPage extends StatefulWidget {
  const DataAbsenPage({super.key});

  @override
  State<DataAbsenPage> createState() => _DataAbsenPageState();
}

  class _DataAbsenPageState extends State<DataAbsenPage> {
  Map<String, List<Map<String, dynamic>>> _groupedAbsen = {};
  Map<String, Map<String, dynamic>> _summaryAbsen = {};

  @override
  void initState() {
    super.initState();
    _loadAbsenData();
  }

 void _showHostPickerDialog() async {
  try {
    final hosts = await ApiService().fetchHosts();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2D2D3A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView.separated(
            itemCount: hosts.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: 12), // jarak antar card
            itemBuilder: (context, index) {
              final host = hosts[index];
              return InkWell(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          EditAbsenPage(idHost: host['id_host']),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                splashColor: Colors.blue.withOpacity(0.3),
                child: Ink(
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade800,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  padding: const EdgeInsets.symmetric(
                      vertical: 16, horizontal: 20),
                  child: Row(
                    children: [
                      const Icon(Icons.person, color: Colors.white70),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          host['panggilan'] ?? '-',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios,
                          color: Colors.white54, size: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal memuat host: $e')),
    );
  }
}





  Future<void> _loadAbsenData() async {
  try {
    final apiService = ApiService();
    final List<dynamic> data = await apiService.fetchAbsens();

    final Map<String, List<Map<String, dynamic>>> grouped = {};
    final Map<String, Map<String, dynamic>> summary = {};

    for (var entry in data) {
      final String hostName = entry['panggilan'] ?? 'Tanpa Nama';
      final int durasi = int.tryParse(entry['durasi'].toString()) ?? 0;
      final int status = int.tryParse(entry['status'].toString()) ?? 0;

      if (!grouped.containsKey(hostName)) {
        grouped[hostName] = [];
        summary[hostName] = {
          'totalDurasi': 0,
          'hariKerja': 0,
          'hariLibur': 0,
        };
      }

      if (entry['tanggal'] != null) {
        grouped[hostName]!.add(entry);
        summary[hostName]!['totalDurasi'] += durasi;
        if (status == 1) summary[hostName]!['hariKerja'] += 1;
        if (status == 2) summary[hostName]!['hariLibur'] += 1;
      }
    }

    setState(() {
      _groupedAbsen = grouped;
      _summaryAbsen = summary;
    });

  } catch (e) {
    print('Gagal load data: $e');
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
        title: const Text(
          'Data Absensi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _showHostPickerDialog,
                    borderRadius: BorderRadius.circular(10),
                    child: Ink(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade700,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Edit data absen',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          Text('Ketuk untuk mengedit',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AddAbsenPage()),
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Ink(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade700,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tambah data absen',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          Text('Ketuk untuk menambah',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
           const SizedBox(height: 16),
Text(
  'Tabel data absensi periode ${_getNamaBulanSekarang()} ${DateTime.now().year}',
  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
),
const SizedBox(height: 8),
Container(
  decoration: BoxDecoration(
    color: Colors.black26,
    borderRadius: BorderRadius.circular(10),
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Bagian kiri: Kolom nama host
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 110,
            height: 36,
            margin: const EdgeInsets.only(left: 8),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
            ),
            child: const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Text(
                'Nama',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          for (var entry in _groupedAbsen.entries)
            Container(
              width: 110,
              height: 40,
              margin: const EdgeInsets.only(left: 8),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  entry.key,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
        ],
      ),

      // Bagian kanan: Scrollable tabel kehadiran
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicWidth(
            child: Builder(
              builder: (context) {
                final today = DateTime.now();
                final lastDayOfMonth = DateTime(today.year, today.month + 1, 0).day;
                final currentMonthDates = List.generate(lastDayOfMonth, (i) => i + 1);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header tanggal
                    Row(
                      children: currentMonthDates.map((day) {
                        return Container(
                          width: 32,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Text(
                            '$day',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }).toList(),
                    ),

                    // Baris data per host
                    for (var entry in _groupedAbsen.entries)
                      Row(
                        children: currentMonthDates.map((day) {
                          final tanggalDbFormat = DateTime(today.year, today.month, day);
                          final absensi = entry.value.firstWhere(
                            (item) {
                              final tanggalItem = DateTime.tryParse(item['tanggal'] ?? '');
                              return tanggalItem?.day == tanggalDbFormat.day &&
                                  tanggalItem?.month == tanggalDbFormat.month &&
                                  tanggalItem?.year == tanggalDbFormat.year;
                            },
                            orElse: () => {},
                          );

                          Color warnaSel = Colors.transparent;
                          if (absensi.containsKey('status')) {
                            final status = int.tryParse(absensi['status'].toString());
                            if (status == 1) {
                              warnaSel = Colors.green;
                            } else if (status == 2) {
                              warnaSel = Colors.red;
                            }
                          }

                          return Container(
                            width: 32,
                            height: 36,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            decoration: BoxDecoration(
                              color: warnaSel,
                              border: Border.all(color: Colors.white24),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ],
  ),
),



            const SizedBox(height: 24),
            const Text('Data Absensi Host',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._groupedAbsen.entries.map((entry) {
              final hostName = entry.key;
              final summary = _summaryAbsen[hostName]!;
              final totalDurasi = summary['totalDurasi'];
              final hariKerja = summary['hariKerja'];
              final hariLibur = summary['hariLibur'];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hostName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    'Total durasi: $totalDurasi jam | $hariKerja hari kerja | $hariLibur hari libur',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const Divider(color: Colors.white24),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
