import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import 'dashboard_page.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class HalamanPenggajihan extends StatefulWidget {
  const HalamanPenggajihan({super.key});

  @override
  State<HalamanPenggajihan> createState() => _HalamanPenggajihanState();
}

class _HalamanPenggajihanState extends State<HalamanPenggajihan> {
  Future<List<Map<String, dynamic>>>? _dataHost;
  String selectedBulan = DateTime.now().month.toString().padLeft(2, '0');
  String selectedTahun = DateTime.now().year.toString();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _dataHost = DBHelper.getDurasiGajiPerHost(selectedBulan, selectedTahun).then((hosts) {
        return hosts.map((host) {
          final totalDurasi = host['total_durasi'] ?? 0;
          final double gajiPerJam = (2500000 / 26) / 6;
          final gaji = (gajiPerJam * totalDurasi).floor();

          return {
            ...host,
            'gaji': gaji,
            'total_durasi': totalDurasi,
          };
        }).toList();
      });
    });
  }

  Future<void> _cetakInvoiceGaji(Map<String, dynamic> host, num gaji, int totalDurasi) async {
    final pdf = pw.Document();

    final nama = host['nama'] ?? '-';
    final panggilan = host['panggilan'] ?? '-';
    final bank = host['bank'] ?? '-';
    final norek = host['norek'] ?? '-';

    final gajiPokok = 2500000;
    final gajiPerHari = gajiPokok / 26;
    final gajiPerJam = gajiPerHari / 6;
    final subtotal = gajiPerJam * totalDurasi;
    final bonus = 0;

    String formatRupiah(num number) {
      return "Rp ${number.toStringAsFixed(2).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.').replaceAll('.', ',').replaceFirst(',', '.')}";
    }

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Padding(
          padding: const pw.EdgeInsets.all(24),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text("LAPORAN GAJI HOST", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              _buildInfoRow("Nama lengkap", nama),
              _buildInfoRow("Panggilan", panggilan),
              _buildInfoRow("Bank tujuan", bank),
              _buildInfoRow("Nomor rekening", norek),
              pw.Divider(thickness: 1.2),
              pw.SizedBox(height: 10),
              pw.Text("Gaji pokok     = ${formatRupiah(gajiPokok)}"),
              pw.Text("Gaji per jam   = ((Gaji pokok / 26)/6)"),
              pw.Text("                = (${formatRupiah(gajiPokok)} / 26) / 6"),
              pw.Text("                = ${gajiPerHari.toStringAsFixed(2)} / 6"),
              pw.Text("                = ${formatRupiah(gajiPerJam)}"),
              pw.SizedBox(height: 16),
              pw.Text("Rincian penggajihan:"),
              pw.SizedBox(height: 8),
              pw.Table(
                border: pw.TableBorder.all(),
                columnWidths: {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(2), 2: pw.FlexColumnWidth(2.5)},
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      _buildTableCell("Total durasi", bold: true),
                      _buildTableCell("Valuitas / jam", bold: true),
                      _buildTableCell("Subtotal", bold: true),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _buildTableCell("$totalDurasi"),
                      _buildTableCell(formatRupiah(gajiPerJam)),
                      _buildTableCell(formatRupiah(subtotal)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text("Bonus : ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(formatRupiah(bonus)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text("Total gaji : ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(formatRupiah(subtotal + bonus)),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    final fileName = 'Invoice Gaji - $nama.pdf';
    await Printing.sharePdf(bytes: await pdf.save(), filename: fileName);
  }

  pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 110, child: pw.Text("$label :")),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  pw.Widget _buildTableCell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: bold ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null),
    );
  }

  String _formatNumber(num value) {
  return value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F1F2E),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardPage()));
          },
        ),
        title: const Text(
          'Halaman Penggajihan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      backgroundColor: const Color(0xFF2D2D3A),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Rekap Gaji per Host',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Row(
              children: [
                DropdownButton<String>(
                  value: selectedBulan,
                  dropdownColor: Colors.black,
                  style: const TextStyle(color: Colors.white),
                  items: List.generate(12, (index) {
                    final month = (index + 1).toString().padLeft(2, '0');
                    return DropdownMenuItem(
                      value: month,
                      child: Text("Bulan $month"),
                    );
                  }),
                  onChanged: (value) {
                    setState(() {
                      selectedBulan = value!;
                      _loadData();
                    });
                  },
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: selectedTahun,
                  dropdownColor: Colors.black,
                  style: const TextStyle(color: Colors.white),
                  items: List.generate(5, (i) {
                    final year = (DateTime.now().year - 2 + i).toString();
                    return DropdownMenuItem(
                      value: year,
                      child: Text("Tahun $year"),
                    );
                  }),
                  onChanged: (value) {
                    setState(() {
                      selectedTahun = value!;
                      _loadData();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _dataHost,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text('Terjadi kesalahan: \${snapshot.error}', style: const TextStyle(color: Colors.red)),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text('Data host belum tersedia.', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    );
                  }

                  final data = snapshot.data!;
                  return ListView.separated(
                    itemCount: data.length,
                    separatorBuilder: (context, index) => const Divider(color: Colors.white24),
                    itemBuilder: (context, index) {
                      final host = data[index];
                      final nama = host['nama'] ?? '-';
                      final panggilan = host['panggilan'] ?? '-';
                      final gaji = host['gaji'] ?? 0;
                      final totalDurasi = host['total_durasi'] ?? 0;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3C3C4D),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$nama ($panggilan)', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                              'Perkiraan Gaji Bulan Ini: Rp ${_formatNumber(gaji)}',
                              style: const TextStyle(color: Colors.greenAccent),
                            ),
                            const SizedBox(height: 8),
                            if (gaji > 0)
                              ElevatedButton.icon(
                                onPressed: () {
                                  _cetakInvoiceGaji(host, gaji, totalDurasi);
                                },
                                icon: const Icon(Icons.picture_as_pdf),
                                label: const Text("Cetak Invoice Gaji"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                          ],
                        ),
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