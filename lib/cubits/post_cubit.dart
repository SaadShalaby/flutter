import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ehnama3ak/models/post_model.dart';
import 'package:ehnama3ak/repositories/api_post_repository.dart';
import 'package:ehnama3ak/cubits/post_state.dart';
import 'package:ehnama3ak/core/network/signalr_service.dart';

class PostCubit extends Cubit<PostState> {
  final APIPostRepository _postRepository;
  StreamSubscription? _likeCountSubscription;
  StreamSubscription? _postLikedSubscription;

  PostCubit(this._postRepository) : super(const PostState()) {
    _initSignalRListeners();
  }

  void _initSignalRListeners() {
    final signalRService = SignalRService();
    
    _likeCountSubscription = signalRService.likeCountStream.listen((data) {
      final int postId = data['postId'] as int? ?? 0;
      final int likesCount = data['likesCount'] as int? ?? 0;
      
      final updatedPosts = state.posts.map((post) {
        if (post.postId == postId) {
          return post.copyWith(likesCount: likesCount);
        }
        return post;
      }).toList();
      emit(state.copyWith(posts: updatedPosts));
    });

    _postLikedSubscription = signalRService.postLikedStream.listen((data) {
      final int postId = data['postId'] as int? ?? 0;
      final bool isLiked = data['isLiked'] as bool? ?? false;
      final int likesCount = data['likesCount'] as int? ?? 0;
      
      final updatedPosts = state.posts.map((post) {
        if (post.postId == postId) {
          return post.copyWith(isLiked: isLiked, likesCount: likesCount);
        }
        return post;
      }).toList();
      emit(state.copyWith(posts: updatedPosts));
    });
  }

  @override
  Future<void> close() {
    _likeCountSubscription?.cancel();
    _postLikedSubscription?.cancel();
    return super.close();
  }

  Future<void> loadPosts() async {
    if (state.posts.isEmpty) {
      emit(state.copyWith(status: PostStatus.loading));
    }
    
    try {
      final posts = await _postRepository.getPosts();
      emit(state.copyWith(status: PostStatus.success, posts: posts, clearError: true));
    } catch (e) {
      emit(
        state.copyWith(status: PostStatus.failure, errorMessage: e.toString()),
      );
    }
  }

  Future<void> likePost(int postId) async {
    final updatedPosts = state.posts.map((post) {
      if (post.postId == postId) {
        final isLiked = post.isLiked;
        return post.copyWith(
          isLiked: !isLiked,
          likesCount: isLiked ? post.likesCount - 1 : post.likesCount + 1,
        );
      }
      return post;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));

    try {
      final post = updatedPosts.firstWhere((p) => p.postId == postId);
      if (post.isLiked) {
        await _postRepository.likePost(postId);
      } else {
        await _postRepository.unlikePost(postId);
      }
    } catch (e) {
      // Real apps should revert on error
    }
  }

  Future<void> toggleSavePost(int postId) async {
    final updatedPosts = state.posts.map((post) {
      if (post.postId == postId) {
        return post.copyWith(isSaved: !post.isSaved);
      }
      return post;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));

    try {
      final post = updatedPosts.firstWhere((p) => p.postId == postId);
      if (post.isSaved) {
        await _postRepository.savePost(postId);
      } else {
        await _postRepository.unsavePost(postId);
      }
    } catch (e) {
      // Optimistic failure handling
    }
  }

  Future<void> addComment(int postId, String text) async {
    final updatedPosts = state.posts.map((post) {
      if (post.postId == postId) {
        return post.copyWith(commentsCount: post.commentsCount + 1);
      }
      return post;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));

    try {
      await _postRepository.addComment(postId, text);
    } catch (e) {
      final revertedPosts = state.posts.map((post) {
        if (post.postId == postId) {
          return post.copyWith(commentsCount: post.commentsCount - 1);
        }
        return post;
      }).toList();
      emit(state.copyWith(posts: revertedPosts, errorMessage: "Failed to add comment"));
    }
  }

  Future<void> createPost(String text, {String? imagePath}) async {
    if (text.trim().isEmpty && imagePath == null) return;
    
    final newPost = PostModel(
      postId: 0, // Temporary ID
      userName: 'Me',
      userAvatar: 'assets/images/image_patient.png',
      postText: text,
      postImage: imagePath,
      createdAt: DateTime.now(),
      isEdited: false,
      isOwner: true,
      isSaved: false,
      isLiked: false,
      likesCount: 0,
      commentsCount: 0,
    );

    final updatedPosts = List<PostModel>.from(state.posts)..insert(0, newPost);
    emit(state.copyWith(posts: updatedPosts));

    try {
      await _postRepository.createPost(newPost);
      // Optional: reload posts to get the real ID from backend
      await loadPosts();
    } catch (e) {
      emit(state.copyWith(
        errorMessage: "Failed to create post", 
        clearError: false
      ));
    }
  }

  Future<void> editPost(int postId, String newText, {String? imagePath}) async {
    try {
      await _postRepository.editPost(postId, newText, imagePath: imagePath);
      await loadPosts(); // Reload to get updated data
    } catch (e) {
      emit(state.copyWith(errorMessage: "Failed to edit post", clearError: false));
    }
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
