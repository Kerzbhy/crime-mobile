import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Ganti IP sesuai IP Laptop Anda
  final String baseUrl = "http://192.168.1.x:8000/api"; 

  Future<List<dynamic>> fetchMapData() async {
    final response = await http.get(Uri.parse('$baseUrl/map-data'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['data']; // Mengembalikan List Data
    } else {
      throw Exception('Gagal load data');
    }
  }
}