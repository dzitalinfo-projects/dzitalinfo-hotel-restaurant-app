import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl =
      'https://dzitalinfo-products.com/dzitalinfo-hotel-restaurant-system/dzitalinfo-hotel-restaurant-system-api/api.php';
  static const String apiKey = 'dzital_key';
  static const String apiPswd = 'Hibujji@123';
  static const String defaultClientCode = 'mpdggnaz_mvinnhotel';

  static Future<Uri> _buildUri(Map<String, String> params) async {
    final prefs = await SharedPreferences.getInstance();
    final module = prefs.getString('app_module') ?? 'rest';
    final clientCode = prefs.getString('client_code') ?? defaultClientCode;

    final allParams = <String, String>{
      'module': module,
      'key': apiKey,
      'pswd': apiPswd,
      'client_code': clientCode,
      ...params,
    };
    return Uri.parse(baseUrl).replace(queryParameters: allParams);
  }

  static Future<dynamic> get(Map<String, String> params) async {
    final uri = await _buildUri(params);
    final res = await http.get(uri);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('GET failed: ${res.statusCode}');
  }

  static Future<dynamic> post(Map<String, String> params, dynamic body) async {
    final uri = await _buildUri(params);
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'text/plain'},
      body: jsonEncode(body),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('POST failed: ${res.statusCode}');
  }
}
