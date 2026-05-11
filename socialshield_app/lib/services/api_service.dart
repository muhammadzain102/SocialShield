import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/comment_model.dart';
import '../models/history_model.dart';
import '../utils/app_constants.dart';
import 'selected_page_service.dart';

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
    Map<String, dynamic> body, {
    Duration timeout = requestTimeout,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(timeout);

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
    if (!SelectedPageService.hasSelectedPage) {
      throw Exception('Please connect a Facebook Page first.');
    }

    final data = await _postRequest(
      '/fetch-comments-dynamic',
      {
        'page_id': SelectedPageService.pageId,
        'page_access_token': SelectedPageService.pageAccessToken,
      },
      timeout: const Duration(seconds: 30),
    );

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
    if (!SelectedPageService.hasSelectedPage) {
      throw Exception('Please connect a Facebook Page first.');
    }

    final data = await _postRequest(
      '/moderate-comments-dynamic',
      {
        'page_id': SelectedPageService.pageId,
        'page_access_token': SelectedPageService.pageAccessToken,
      },
      timeout: const Duration(seconds: 45),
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
    if (!SelectedPageService.hasSelectedPage) {
      throw Exception('Please connect a Facebook Page first.');
    }

    final data = await _postRequest(
      '/hide-comment-dynamic',
      {
        'comment_id': commentId,
        'page_access_token': SelectedPageService.pageAccessToken,
      },
      timeout: const Duration(seconds: 25),
    );

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Invalid hide response.');
  }

  Future<Map<String, dynamic>> deleteComment(CommentModel comment) async {
    if (!SelectedPageService.hasSelectedPage) {
      throw Exception('Please connect a Facebook Page first.');
    }

    final data = await _postRequest(
      '/delete-comment-dynamic',
      {
        'comment_id': comment.commentId,
        'page_access_token': SelectedPageService.pageAccessToken,
        'post_id': comment.postId,
        'post_title': comment.postTitle,
        'comment_message': comment.message,
        'from_name': comment.from,
        'sentiment': comment.sentiment,
        'confidence': comment.confidence,
        'risk_level': comment.riskLevel,
        'can_hide': comment.canHide,
        'is_hidden': comment.isHidden,
        'created_time': comment.createdTime,
      },
      timeout: const Duration(seconds: 25),
    );

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Invalid delete response.');
  }

  Future<List<dynamic>> getFacebookPages(String userAccessToken) async {
    final data = await _postRequest(
      '/facebook/pages',
      {
        'user_access_token': userAccessToken,
      },
      timeout: const Duration(seconds: 25),
    );

    if (data is Map<String, dynamic> &&
        data['success'] == true &&
        data['pages'] is List) {
      return data['pages'] as List<dynamic>;
    }

    if (data is Map<String, dynamic> && data['success'] == false) {
      throw Exception(data['message'] ?? 'Failed to fetch Facebook pages.');
    }

    throw Exception('Invalid Facebook pages response.');
  }
}