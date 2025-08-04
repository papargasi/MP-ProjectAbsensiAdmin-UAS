// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'data_absen_page.dart';
import 'data_host_page.dart';
import 'dataGmvPage.dart';
import '../db/dashboard_service.dart';
import 'data_gaji_page.dart'; // pastikan path-nya benar
import '../loader/shimmer.dart';



String formatShortNumber(num number) {
  if (number >= 1_000_000_000) {
    return '${(number / 1_000_000_000).toStringAsFixed(1)}B';
  } else if (number >= 1_000_000) {
    return '${(number / 1_000_000).toStringAsFixed(1)}M';
  } else if (number >= 1_000) {
    return '${(number / 1_000).toStringAsFixed(1)}K';
  } else {
    return number.toStringAsFixed(0);
  }
}


class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});


  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  int _jumlahHost = 0;
  int _totalGMVBulanIni = 0;
  List<Map<String, dynamic>> _hostList = [];
  List<Map<String, dynamic>> _data = [];
  List<Map<String, dynamic>> _gmv7HariTerakhir = [];
  List<int> _gmvPerMinggu = [0, 0, 0, 0]; // index 0 → Minggu ke-1, dst
  List<Map<String, dynamic>> _absenSummary = [];
  String _selectedFilter = 'Bulan ini';
  final List<String> _filters = ['Semua', 'Minggu ini', 'Bulan ini','Hari ini']; 




  @override
  void initState() {
    super.initState();
    _loadDashboardData();

  }

  void _loadDashboardData() async {
  try {
    final data = await DashboardService().fetchDashboardData();

    setState(() {
      _jumlahHost = data['jumlah_host'] ?? 0;
      _hostList = List<Map<String, dynamic>>.from(data['hosts'] ?? []);
      _absenSummary = List<Map<String, dynamic>>.from(data['absen_summary'] ?? []);
      _totalGMVBulanIni = data['total_gmv_bulan_ini'] ?? 0;
      _gmv7HariTerakhir = List<Map<String, dynamic>>.from(data['gmv_7_hari'] ?? []);
      _gmvPerMinggu = List<int>.from(
        (data['gmv_mingguan'] ?? []).map((e) => (e['gmv'] ?? 0) as int),
      );
      _data = List<Map<String, dynamic>>.from(data['all_gmv'] ?? []);
      _selectedFilter = 'Bulan ini';
      _isLoading = false; // <<< PENTING DI SINI
    });
  } catch (e) {
    print('Error loading dashboard: $e');
    setState(() {
      _isLoading = false; // <<< PENTING JUGA DI SINI AGAR TIDAK INFINITE
    });
  }
}


 

  

List<Map<String, dynamic>> _getFilteredData() {
  final now = DateTime.now();
  List<Map<String, dynamic>> filtered = [];

  try {
    if (_selectedFilter == 'Hari ini') {
      filtered = _data.where((item) {
        if (item['tanggal'] == null) return false;
        final tgl = DateTime.tryParse(item['tanggal'].toString());
        if (tgl == null) return false;
        return tgl.year == now.year && tgl.month == now.month && tgl.day == now.day;
      }).toList();
    } else if (_selectedFilter == 'Minggu ini') {
      final startDate = now.subtract(const Duration(days: 6));
      filtered = _data.where((item) {
        if (item['tanggal'] == null) return false;
        final tgl = DateTime.tryParse(item['tanggal'].toString());
        if (tgl == null) return false;
        return tgl.isAfter(startDate.subtract(const Duration(days: 1))) &&
               tgl.isBefore(now.add(const Duration(days: 1)));
      }).toList();
    } else if (_selectedFilter == 'Bulan ini') {
      filtered = _data.where((item) {
        if (item['tanggal'] == null) return false;
        final tgl = DateTime.tryParse(item['tanggal'].toString());
        if (tgl == null) return false;
        return tgl.year == now.year && tgl.month == now.month;
      }).toList();
    } else {
      filtered = _data;
    }

    // Urutkan berdasarkan tanggal ASCENDING
    filtered.sort((a, b) {
      final tglA = DateTime.tryParse(a['tanggal'].toString()) ?? DateTime.now();
      final tglB = DateTime.tryParse(b['tanggal'].toString()) ?? DateTime.now();
      return tglA.compareTo(tglB);
    });
  } catch (e) {
    print('Error saat filter data: $e');
  }

  return filtered;
}


String _getSubtitleText() {
  final now = DateTime.now();
  if (_selectedFilter == 'Hari ini') {
    return 'GMV Live: Hari ini (${DateFormat('dd MMM yyyy').format(now)})';
  } else if (_selectedFilter == 'Minggu ini') {
    final start = now.subtract(const Duration(days: 6));
    return 'GMV Live: Minggu ini (${DateFormat('dd MMM').format(start)} - ${DateFormat('dd MMM yyyy').format(now)})';
  } else if (_selectedFilter == 'Bulan ini') {
    return 'GMV Live: Bulan ini (${DateFormat('MMMM yyyy').format(now)})';
  } else {
    return 'GMV Live: Semua Data';
  }
}







 

void _navigateToHalamanPenggajihan() {
  Navigator.push(
    context,
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => const HalamanPenggajihan(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.ease;
        final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        final offsetAnimation = animation.drive(tween);
        return SlideTransition(position: offsetAnimation, child: child);
      },
    ),
  );
}

  void _navigateToDataAbsenPage() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const DataAbsenPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.ease;
          final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          final offsetAnimation = animation.drive(tween);
          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  void _navigateToDataHostPage() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const DataHostPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.ease;
          final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          final offsetAnimation = animation.drive(tween);
          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  void _navigateToDataGmvPage() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const DataGMVPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.ease;
          final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          final offsetAnimation = animation.drive(tween);
          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredData = _getFilteredData();
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        child: Container(
          color: const Color(0xFF2D2D3A),
          child: Column(
            children: [
              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36),
                color: const Color(0xFF1F1F2E),
                child: const Center(
                  child: Text(
                    'Msub0702Official\nAdministration',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // MENU TAMBAHAN
              
              ExpansionTile(
                initiallyExpanded: true,
                leading: const Icon(Icons.table_chart, color: Colors.white),
                title: const Text(
                  'Tabel data',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 24.0), // Menjorok ke dalam
                    child: ListTile(
                      leading: const Icon(Icons.person, color: Colors.white70),
                      title: const Text('Data host', style: TextStyle(color: Colors.white70)),
                      onTap: _navigateToDataHostPage,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 24.0),
                    child: ListTile(
                      leading: const Icon(Icons.assignment, color: Colors.white70),
                      title: const Text('Data absen', style: TextStyle(color: Colors.white70)),
                      onTap: _navigateToDataAbsenPage,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 24.0),
                    child: ListTile(
                      leading: const Icon(Icons.shopping_cart, color: Colors.white70),
                      title: const Text('Data GMV', style: TextStyle(color: Colors.white70)),
                      onTap: _navigateToDataGmvPage,
                    ),
                  ),
                ],
              ),
              ListTile(
                leading: const Icon(Icons.attach_money, color: Colors.white),
                title: const Text(
                  'Halaman penggajihan',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                  onTap: _navigateToHalamanPenggajihan, // Buat fungsi ini juga
              ),
            ],
          ),
        ),
      ),

      appBar: AppBar(
        backgroundColor: const Color(0xFF1F1F2E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          color: Colors.white,
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Beranda',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: _isLoading
        ? const CustomShimmer()
        : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            DashboardCard(
              icon: Icons.shopping_cart,
              title: 'GMV total bulan ${DateFormat('MMMM').format(DateTime.now())}',
              value: NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp. ',
                  decimalDigits: 0,
                ).format(_totalGMVBulanIni),
              color: Colors.green,
              
              onTap: _navigateToDataGmvPage,
            ),
            DashboardCard(
              icon: Icons.people,
              title: 'Host aktif',
              value: '$_jumlahHost host',
              color: Colors.orange,
              onTap: _navigateToDataHostPage,
            ),
            DashboardCard(
              icon: Icons.assignment,
              title: 'Data Absensi',
              value: 'Ketuk untuk Melihat >',
              color: Colors.blue,
              onTap: _navigateToDataAbsenPage,
            ),
            const SizedBox(height: 24),
            const Text('Capaian target durasi live',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _absenSummary.isEmpty
              ? const Text('Belum ada data absen',
                  style: TextStyle(color: Colors.white70))
              : Column(
                  children: _absenSummary.map((host) {
                    final int durasi = int.tryParse(host['total_durasi'].toString()) ?? 0;
                    final double progress = durasi / 90;
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(host['panggilan'],
                                style: const TextStyle(color: Colors.white70)),
                            Text('$durasi/90 Jam',
                                style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: progress > 1 ? 1 : progress,
                          backgroundColor: Colors.grey[800],
                          color: Colors.blueAccent,
                          minHeight: 8,
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  }).toList(),
                ),
            const SizedBox(height: 12),
            const SizedBox(height: 24),
            const Text('Rekap performa bulanan',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            Text(
              _getSubtitleText(),
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: _filters.map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected ? Colors.blueGrey : Colors.grey[800],
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                        child: Text(
                          filter,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Tampilan GMV atau Grafik
            if (_selectedFilter == 'Hari ini')
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: filteredData.isEmpty
                    ? const Text(
                        'Belum ada data GMV masuk hari ini',
                        style: TextStyle(color: Colors.white54),
                      )
                    : Text(
                        'GMV Hari ini: Rp ${NumberFormat("#,###").format(filteredData[0]['gmv'])}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
              )
            else
              Container(
                height: 180,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: filteredData.isEmpty
                    ? const Center(
                        child: Text('Belum ada data', style: TextStyle(color: Colors.white54)),
                      )
                    : LineChart(
                        LineChartData(
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index < 0 || index >= filteredData.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final tanggal = filteredData[index]['tanggal'];
                                  return Text(
                                    DateFormat('d').format(DateTime.parse(tanggal)),
                                    style: const TextStyle(color: Colors.white, fontSize: 10),
                                  );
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
                              spots: List.generate(filteredData.length, (index) {
                                final gmv = filteredData[index]['gmv'] as int;
                                return FlSpot(index.toDouble(), gmv.toDouble());
                              }),
                            ),
                          ],
                        ),
                      ),
              ),
            const SizedBox(height: 12),
            if (_selectedFilter != 'Hari ini' && _selectedFilter != 'Semua')
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(4, (i) {
                  final total = _gmvPerMinggu[i];
                  final percent = _totalGMVBulanIni > 0
                      ? ((total / _totalGMVBulanIni) * 100).toStringAsFixed(1)
                      : '0';

                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$percent%', style: const TextStyle(color: Colors.greenAccent)),
                          const SizedBox(height: 4),
                          Text(
                            'Rp ${formatShortNumber(total)}',
                            style: const TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'MINGGU KE-${i + 1}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF3C3C4D),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data GMV 7 hari terakhir',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text('Tanggal', style: TextStyle(color: Colors.white)),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text('GMV', style: TextStyle(color: Colors.white)),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text('Komisi 5%', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _gmv7HariTerakhir.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'Tidak ada data GMV minggu ini.',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        )
                      : Column(
                          children: _gmv7HariTerakhir.map((item) {
                            final tanggal = item['tanggal'];
                            final gmv = item['gmv'] ?? 0;
                            final komisi = (gmv * 0.05).toInt();

                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: BoxDecoration(
                                color: Colors.black12,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(tanggal, style: const TextStyle(color: Colors.white)),
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: Text(
                                      NumberFormat.currency(
                                        locale: 'id_ID',
                                        symbol: 'Rp. ',
                                        decimalDigits: 0,
                                      ).format(gmv),
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: Text(
                                      NumberFormat.currency(
                                        locale: 'id_ID',
                                        symbol: 'Rp. ',
                                        decimalDigits: 0,
                                      ).format(komisi),
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _navigateToDataGmvPage,
                      child: const Text('Lihat semua GMV'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF3C3C4D),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Host aktif',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$_jumlahHost Host aktif',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: (_hostList ?? []).where((e) => e != Null).map((host) {
                        final panggilan = host['panggilan'] ?? '';
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey.shade600,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            panggilan,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const DashboardCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF3C3C4D),
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: Text(value, style: const TextStyle(color: Colors.white)),
        onTap: onTap,
      ),
    );
  }
}