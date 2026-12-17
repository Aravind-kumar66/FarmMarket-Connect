import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'models.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 15);

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Future<Map<String, dynamic>> getMap(String path) async {
    final response = await http.get(_uri(path)).timeout(_timeout);
    _checkResponse(response);
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected response format from server.');
    }
    return decoded;
  }

  Future<List<dynamic>> getList(String path) async {
    final response = await http.get(_uri(path)).timeout(_timeout);
    _checkResponse(response);
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Unexpected list response from server.');
    }
    return decoded;
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode == 200) return;
    var detail = 'Server returned HTTP ${response.statusCode}.';
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['detail'] != null) {
        detail = body['detail'].toString();
      }
    } catch (_) {
      // Keep the HTTP status message if the response is not JSON.
    }
    throw Exception(detail);
  }

  Future<List<MarketPrice>> getPrices() async {
    // The API currently supports a maximum limit of 1000.
    // This project has 205 imported observations, so one request is enough.
    final rows = await getList('/prices?limit=1000');
    return rows
        .whereType<Map<String, dynamic>>()
        .map(MarketPrice.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> getStatus() => getMap('/sync/status');
  Future<List<dynamic>> getMarkets() => getList('/markets');
  Future<List<dynamic>> getCrops() => getList('/crops');
}
