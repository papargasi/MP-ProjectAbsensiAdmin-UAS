// ignore_for_file: file_names, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../db/db_gmv.dart';
import '../pages/gmv/add_page.dart';
import '../pages/gmv/edit_page.dart';
import '../pages/dashboard_page.dart';
import '../loader/shimmer.dart';

class DataGMVPage extends StatefulWidget {
  const DataGMVPage({super.key});

  @override
  State<DataGMVPage> createState() => _DataGMVPageState();
}

class _DataGMVPageState extends State<DataGMVPage> {
  List<Map<String, dynamic>> _data = [];
  int selectedIndex = -1;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final apiService = ApiService();
    final List<dynamic> data = await apiService.fetchGmvs();

    final now = DateTime.now();

    final filtered = data.where((item) {
      try {
        final dateStr = item['tanggal'] ?? '';
        if (dateStr.isEmpty) return false;

        final date = DateTime.parse(dateStr);
        return date.month == now.month && date.year == now.year;
      } catch (e) {
        return false;
      }
    }).toList();

    filtered.sort((a, b) {
      final dateA = DateTime.tryParse(a['tanggal'] ?? '') ?? DateTime(2000);
      final dateB = DateTime.tryParse(b['tanggal'] ?? '') ?? DateTime(2000);
      return dateA.compareTo(dateB);
    });

    setState(() {
      _data = filtered.map<Map<String, dynamic>>((item) => Map<String, dynamic>.from(item)).toList();
      _isLoading = false;
    });
  }

  String _formatCurrency(int value) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp. ', decimalDigits: 0);
    return formatter.format(value);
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
          'Data GMV',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: _isLoading
          ? const CustomShimmer()
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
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
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const EditGMVPage()),
                            );
                            if (result == true) _loadData();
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
                                  'Edit data GMV',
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
                              MaterialPageRoute(builder: (context) => const AddGMVPage()),
                            );
                            _loadData();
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
                                  'Tambah data GMV',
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
                  const SizedBox(height: 24),
                  const Text('Rekap performa bulanan',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(
                    'GMV Live Periode: ${DateFormat('MMM yyyy').format(DateTime.now())}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 180,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _data.isEmpty
                        ? const Center(child: Text('Belum ada data', style: TextStyle(color: Colors.white54)))
                        : LineChart(
                            LineChartData(
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final index = value.toInt();
                                      if (index < 0 || index >= _data.length) return const SizedBox.shrink();
                                      final tanggal = _data[index]['tanggal'].toString();
                                      return Text(DateFormat('d').format(DateTime.parse(tanggal)),
                                          style: const TextStyle(color: Colors.white, fontSize: 10));
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              gridData: FlGridData(show: false),
                              borderData: FlBorderData(show: false),
                              lineBarsData: [
                                LineChartBarData(
                                  isCurved: true,
                                  color: Colors.blueAccent,
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: Colors.blue.withOpacity(0.3),
                                  ),
                                  spots: List.generate(_data.length, (index) {
                                    final gmv = int.tryParse(_data[index]['gmv'].toString()) ?? 0;
                                    return FlSpot(index.toDouble(), gmv.toDouble());
                                  }),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3C3C4D),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Row(
                            children: const [
                              Expanded(flex: 1, child: Text('No', style: TextStyle(color: Colors.white))),
                              Expanded(flex: 3, child: Text('Tanggal', style: TextStyle(color: Colors.white))),
                              Expanded(flex: 3, child: Text('GMV', style: TextStyle(color: Colors.white))),
                              Expanded(flex: 3, child: Text('Komisi (5%)', style: TextStyle(color: Colors.white))),
                            ],
                          ),
                          const Divider(color: Colors.white54),
                          Expanded(
                            child: _data.isEmpty
                                ? const Center(
                                    child: Text('Belum ada data',
                                        style: TextStyle(color: Colors.white70)),
                                  )
                                : ListView.builder(
                                    itemCount: _data.length,
                                    itemBuilder: (context, index) {
                                      final item = _data[index];
                                      final gmv = double.tryParse(item['gmv'].toString()) ?? 0.0;
                                      final komisi = (gmv * 0.05).toInt();

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        child: Row(
                                          children: [
                                            Expanded(
                                                flex: 1,
                                                child: Text('${index + 1}',
                                                    style: const TextStyle(color: Colors.white))),
                                            Expanded(
                                                flex: 3,
                                                child: Text(item['tanggal'],
                                                    style: const TextStyle(color: Colors.white))),
                                            Expanded(
                                              flex: 3,
                                              child: Text(_formatCurrency(gmv.toInt()), style: const TextStyle(color: Colors.white)),
                                            ),
                                            Expanded(
                                                flex: 3,
                                                child: Text(_formatCurrency(komisi),
                                                    style: const TextStyle(color: Colors.white))),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
