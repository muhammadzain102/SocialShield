import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/comment_model.dart';
import '../models/history_model.dart';
import '../utils/app_constants.dart';

class ApiService {
  static const String baseUrl = AppConstants.baseUrl;
  static const Duration requestTimeout = Duration(seconds: 10);

 Future<dynamic> _getRequest(
  String endpoint, {
  Duration timeout = requestTimeout,
}) async {
  try {
    final response = await http
        .get(Uri.parse('$baseUrl$endpoint'))
        .timeout(timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Server error: ${response.statusCode}');
  } on TimeoutException {
    throw Exception('Backend request timed out. Please wait and try again.');
  } catch (_) {
    throw Exception('Backend is offline or not reachable.');
  }
}

  Future<dynamic> _postRequest(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(requestTimeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      throw Exception('Server error: ${response.statusCode}');
    } on TimeoutException {
      throw Exception('Backend request timed out. Please check server.');
    } catch (_) {
      throw Exception('Backend is offline or not reachable.');
    }
  }

  Future<Map<String, dynamic>> checkHealth() async {
    final data = await _getRequest('/health');

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Invalid health response.');
  }

  Future<List<CommentModel>> fetchComments() async {
    final data = await _getRequest('/fetch-comments');

    if (data is Map<String, dynamic> && data['success'] == false) {
      throw Exception(data['message'] ?? 'Failed to fetch comments.');
    }

    if (data is List) {
      return data
          .map((item) => CommentModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Invalid comments response.');
  }

  Future<List<CommentModel>> moderateComments() async {
  final data = await _getRequest(
    '/moderate-comments',
    timeout: const Duration(seconds: 30),
  );

  if (data is Map<String, dynamic> && data['success'] == false) {
    throw Exception(data['message'] ?? 'Moderation failed.');
  }

  if (data is List) {
    return data
        .map((item) => CommentModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  throw Exception('Invalid moderation response.');
}

  Future<List<HistoryModel>> getModerationHistory() async {
    final data = await _getRequest('/moderation-history');

    if (data is Map<String, dynamic> &&
        data['success'] == true &&
        data['history'] is List) {
      return (data['history'] as List)
          .map((item) => HistoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (data is Map<String, dynamic> && data['success'] == false) {
      throw Exception(data['message'] ?? 'Failed to load history.');
    }

    throw Exception('Invalid history response.');
  }

  Future<Map<String, dynamic>> getHistorySummary() async {
    final data = await _getRequest('/history-summary');

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Invalid summary response.');
  }

  Future<Map<String, dynamic>> hideComment(String commentId) async {
    final data = await _postRequest('/hide-comment', {
      'comment_id': commentId,
    });

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Invalid hide response.');
  }
}