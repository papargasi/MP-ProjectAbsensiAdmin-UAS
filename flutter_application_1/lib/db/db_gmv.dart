import 'dart:convert';
import 'package:http/http.dart' as http;
import '../db/url_base.dart';

class ApiService {
  final String baseUrl = UrlBase.baseUrl;

  // Ambil semua data GMV
  Future<List<dynamic>> fetchGmvs() async {
    final response = await http.get(Uri.parse('$baseUrl/gmvs'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load GMVs');
    }
  }

  // Tambah GMV
  Future<bool> addGmv({
    required String tanggal,
    required double gmv,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/gmvs'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'tanggal': tanggal,
        'gmv': gmv,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print('Error: ${response.body}');
      return false;
    }
  }

  // ✅ Update GMV berdasarkan ID
  Future<bool> updateGmv({
    required int idGmv,
    required String tanggal,
    required double gmv,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/gmvs/$idGmv'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'tanggal': tanggal,
        'gmv': gmv,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Update failed: ${response.body}');
      return false;
    }
  }

  // ✅ Hapus GMV berdasarkan ID
  Future<bool> deleteGmv(int idGmv) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/gmvs/$idGmv'),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Delete failed: ${response.body}');
      return false;
    }
  }
}
 