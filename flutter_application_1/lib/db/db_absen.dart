import 'dart:convert';
import 'package:http/http.dart' as http;
import '../db/url_base.dart';

class ApiService {
  final String baseUrl = UrlBase.baseUrl; // Misal: https://xxx.ngrok-free.app/api

  // ✅ Ambil semua hosts (buat dropdown)
  Future<List<dynamic>> fetchHosts() async {
    final response = await http.get(Uri.parse('$baseUrl/hosts'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal load data hosts');
    }
  }

  // ✅ Ambil semua absens (kalau butuh list absen)
  Future<List<dynamic>> fetchAbsens() async {
    final response = await http.get(Uri.parse('$baseUrl/absens'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal load data absens');
    }
  }

  // ✅ Simpan absen baru
  Future<void> insertAbsen(Map<String, dynamic> absenData) async {
    final url = Uri.parse('$baseUrl/absens');
    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
      },
      body: {
        'id_host': absenData['id_host'].toString(),
        'tanggal': absenData['tanggal'],
        'durasi': absenData['durasi'].toString(),
        'status': absenData['status'].toString(),
      },
    );

    if (response.statusCode != 201) {
      throw Exception('Gagal simpan absen: ${response.body}');
    }
  }

    // Tambahkan di ApiService:
  Future<void> deleteAbsen(int idAbsen) async {
    final url = Uri.parse('$baseUrl/absens/$idAbsen');
    final response = await http.delete(url);
    if (response.statusCode != 200) {
      throw Exception('Gagal hapus absen');
    }
  }

  // ✅ Update absen
Future<void> updateAbsen(int idAbsen, Map<String, dynamic> data) async {
  final url = Uri.parse('$baseUrl/absens/$idAbsen');
  final response = await http.put(
    url,
    headers: {
      'Accept': 'application/json',
    },
    body: {
      'tanggal': data['tanggal'],
      'durasi': data['durasi'].toString(),
      'status': data['status'].toString(),
    },
  );

  if (response.statusCode != 200) {
    throw Exception('Gagal update absen: ${response.body}');
  }
}


}
