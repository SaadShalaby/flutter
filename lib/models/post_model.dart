class PostModel {
  final int postId; // Backend Id is int
  final String postText; // Backend Content
  final String? postImage; // Backend ImageUrl
  final String userName; // Backend UserName
  final String userAvatar; // Backend UserAvatar
  final DateTime createdAt; // Backend CreatedAt
  final DateTime? updatedAt; // Backend UpdatedAt
  
  final bool isEdited; // Backend IsEdited
  final bool isOwner; // Backend IsOwner
  final bool isSaved; // Backend IsSaved
  final bool isLiked; // Backend IsLiked
  
  final int likesCount; // Backend LikesCount
  final int commentsCount; // Backend CommentsCount

  PostModel({
    required this.postId,
    required this.postText,
    this.postImage,
    required this.userName,
    required this.userAvatar,
    required this.createdAt,
    this.updatedAt,
    required this.isEdited,
    required this.isOwner,
    required this.isSaved,
    required this.isLiked,
    required this.likesCount,
    required this.commentsCount,
  });

  PostModel copyWith({
    int? postId,
    String? postText,
    String? postImage,
    String? userName,
    String? userAvatar,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isEdited,
    bool? isOwner,
    bool? isSaved,
    bool? isLiked,
    int? likesCount,
    int? commentsCount,
  }) {
    return PostModel(
      postId: postId ?? this.postId,
      postText: postText ?? this.postText,
      postImage: postImage ?? this.postImage,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEdited: isEdited ?? this.isEdited,
      isOwner: isOwner ?? this.isOwner,
      isSaved: isSaved ?? this.isSaved,
      isLiked: isLiked ?? this.isLiked,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
    );
  }

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      postId: json['id'] as int? ?? 0,
      postText: json['content'] as String? ?? '',
      postImage: json['imageUrl'] as String?,
      userName: json['userName'] as String? ?? 'Unknown User',
      userAvatar: json['userAvatar'] as String? ?? '',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      isEdited: json['isEdited'] as bool? ?? false,
      isOwner: json['isOwner'] as bool? ?? false,
      isSaved: json['isSaved'] as bool? ?? false,
      isLiked: json['isLiked'] as bool? ?? false,
      likesCount: json['likesCount'] as int? ?? 0,
      commentsCount: json['commentsCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': postId,
      'content': postText,
      'imageUrl': postImage,
      'userName': userName,
      'userAvatar': userAvatar,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isEdited': isEdited,
      'isOwner': isOwner,
      'isSaved': isSaved,
      'isLiked': isLiked,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
    };
  }
}

