import 'package:dio/dio.dart';
import 'package:ehnama3ak/models/profile_model.dart';
import 'package:ehnama3ak/models/saved_item_model.dart';
import 'package:ehnama3ak/core/storage/pref_manager.dart';
import 'package:flutter/foundation.dart';

class APIProfileRepository {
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

  Future<ProfileModel?> getMyProfile() async {
    try {
      final response = await _dio.get('/api/Profile/me', options: await _getOptions());
      return ProfileModel.fromJson(response.data);
    } catch (e) {
      debugPrint('Error fetching profile: $e');
      return null;
    }
  }

  Future<List<SavedItemModel>> getSavedResources() async {
    try {
      final response = await _dio.get('/api/Profile/saved-resources', options: await _getOptions());
      if (response.data is List) {
        return (response.data as List)
            .map((json) => SavedItemModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching saved resources: $e');
      return [];
    }
  }
}
