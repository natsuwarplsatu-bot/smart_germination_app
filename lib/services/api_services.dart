import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'http://192.168.100.54:1880/api/sensor_log';

  static Future<List<dynamic>> getSensorLog() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return jsonData['data'] ?? [];
    } else {
      throw Exception('Gagal mengambil data');
    }
  }
}
