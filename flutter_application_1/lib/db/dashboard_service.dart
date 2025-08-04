import 'dart:convert';
import 'package:http/http.dart' as http;
import '../db/url_base.dart';

class DashboardService {
  final String baseUrl = UrlBase.baseUrl;

  Future<Map<String, dynamic>> fetchDashboardData() async {
    final response = await http.get(Uri.parse('$baseUrl/dashboard'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load dashboard data');
    }
  }

}
