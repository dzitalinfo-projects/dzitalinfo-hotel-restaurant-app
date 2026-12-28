import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Server error (${res.statusCode})');
    } on SocketException {
      throw Exception('No internet connection or cannot reach server.');
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    }
  }

  static Future<dynamic> post(Map<String, String> params, dynamic body) async {
    final uri = await _buildUri(params);
    try {
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Server error (${res.statusCode})');
    } on SocketException {
      throw Exception('No internet connection or cannot reach server.');
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    }
  }

  /// Calls navy_api.php directly from the device to send the OTP SMS
  static Future<void> sendOtpDirect(String mobile, String otp) async {
    final uri = Uri.parse(
      'https://dzitalinfo.com/dzital_restaurant/navy_api.php',
    ).replace(queryParameters: {
      'key': apiKey,
      'pswd': apiPswd,
      'transac': 'check_otp',
      'mobile': mobile,
      'otp': otp,
    });

    try {
      await http.get(uri).timeout(const Duration(seconds: 15));
    } catch (_) {
      // On Flutter Web, CORS may hide the response body even after the SMS is triggered.
      // On Android APK, the HTTP GET completes normally.
    }
  }
}
