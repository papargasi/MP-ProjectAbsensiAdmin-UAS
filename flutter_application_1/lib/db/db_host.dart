import 'dart:convert';
import 'package:http/http.dart' as http;
import '../db/url_base.dart';

class ApiService {
  final String baseUrl = UrlBase.baseUrl;

  Future<List<dynamic>> fetchHosts() async {
    final response = await http.get(Uri.parse('$baseUrl/hosts'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load hosts');
    }
  }

  Future<bool> addHost({
    required String nama,
    required String panggilan,
    required String nohp,
    required String bank,
    required String norek,
  }) async {

    final url = Uri.parse('$baseUrl/hosts');
    final response = await http.post(
      url,
    headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': nama,
        'panggilan': panggilan,
        'nohp': nohp,
        'bank': bank,
        'norek': norek,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      throw Exception('Gagal menambahkan host. Status: ${response.statusCode}');
    }
  }

  Future<bool> updateHost({
  required int id,
  required String nama,
  required String panggilan,
  required String nohp,
  required String bank,
  required String norek,
}) async {
  final url = Uri.parse('$baseUrl/hosts/$id');
  final response = await http.put(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'nama': nama,
      'panggilan': panggilan,
      'nohp': nohp,
      'bank': bank,
      'norek': norek,
    }),
  );

  if (response.statusCode == 200) {
    return true;
  } else {
    throw Exception('Gagal memperbarui host. Status: ${response.statusCode}');
  }
}

Future<bool> deleteHost(int id) async {
  final url = Uri.parse('$baseUrl/hosts/$id');
  final response = await http.delete(url);

  if (response.statusCode == 200) {
    return true;
  } else {
    throw Exception('Gagal menghapus host. Status: ${response.statusCode}');
  }
}

}
