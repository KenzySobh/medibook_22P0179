import 'dart:convert';

import 'package:http/http.dart' as http;

import '../contract/services.dart';
import '../models/doctor.dart';

class HttpDoctorApi implements DoctorApi {
  HttpDoctorApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static final Uri usersUrl = Uri.parse(
    'https://api.npoint.io/d5efefdc4ac87721263d',
  );

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final response = await _client.get(usersUrl);
    if (response.statusCode != 200) {
      throw Exception('Failed to load doctors (HTTP ${response.statusCode})');
    }
    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Doctor.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
