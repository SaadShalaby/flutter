import 'package:ehnama3ak/models/post_model.dart';

class SavedItemModel {
  final int saveId;
  final String contentType;
  final DateTime savedAt;
  final dynamic data;

  SavedItemModel({
    required this.saveId,
    required this.contentType,
    required this.savedAt,
    required this.data,
  });

  factory SavedItemModel.fromJson(Map<String, dynamic> json) {
    final contentType = json['contentType'] as String? ?? '';
    final rawData = json['data'] as Map<String, dynamic>?;

    dynamic parsedData;
    if (rawData != null) {
      if (contentType.toLowerCase() == 'post') {
        parsedData = PostModel.fromJson(rawData);
      } else {
        // Fallback or other resources
        parsedData = ResourceModel.fromJson(rawData);
      }
    }

    return SavedItemModel(
      saveId: json['saveId'] as int? ?? 0,
      contentType: contentType,
      savedAt: json['savedAt'] != null ? DateTime.parse(json['savedAt']) : DateTime.now(),
      data: parsedData,
    );
  }
}

class ResourceModel {
  final int id;
  final String title;
  final String description;
  final String? coverImageUrl;
  final String type;
  final String url;
  final int duration;
  final int fileSize;
  final bool isSaved;
  final DateTime createdDate;

  ResourceModel({
    required this.id,
    required this.title,
    required this.description,
    this.coverImageUrl,
    required this.type,
    required this.url,
    required this.duration,
    required this.fileSize,
    required this.isSaved,
    required this.createdDate,
  });

  factory ResourceModel.fromJson(Map<String, dynamic> json) {
    return ResourceModel(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      coverImageUrl: json['coverImageUrl'] as String?,
      type: json['type'] as String? ?? 'Article',
      url: json['url'] as String? ?? '',
      duration: json['duration'] as int? ?? 0,
      fileSize: json['fileSize'] as int? ?? 0,
      isSaved: json['isSaved'] as bool? ?? false,
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate']) : DateTime.now(),
    );
  }
}
