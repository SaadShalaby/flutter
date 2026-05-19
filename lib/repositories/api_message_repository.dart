import 'package:dio/dio.dart';
import 'package:ehnama3ak/core/storage/pref_manager.dart';
import 'package:flutter/foundation.dart';

class APIMessageRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://e7nama3ak.runasp.net',
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  Future<Options> _getOptions() async {
    final token = await PrefManager.getToken();
    return Options(
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
  }

  Future<void> markAsRead(String chatId) async {
    try {
      await _dio.put('/api/Messages/mark-as-read/$chatId', options: await _getOptions());
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _dio.get('/api/Messages/unread-count', options: await _getOptions());
      return response.data['unread'] ?? 0;
    } catch (e) {
      debugPrint('Error fetching unread count: $e');
      return 0;
    }
  }
}
