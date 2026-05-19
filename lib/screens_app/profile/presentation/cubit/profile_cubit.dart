import 'package:dio/dio.dart';
import 'package:ehnama3ak/core/storage/pref_manager.dart';
import 'package:ehnama3ak/core/storage/secure_token_storage.dart';
import 'package:ehnama3ak/repositories/api_profile_repository.dart';
import 'package:ehnama3ak/screens_app/profile/models/profile_model.dart';
import 'package:ehnama3ak/screens_app/profile/presentation/cubit/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final APIProfileRepository _apiProfileRepository;
  final SecureTokenStorage _tokenStorage;

  ProfileCubit({
    required APIProfileRepository apiProfileRepository,
    required SecureTokenStorage tokenStorage,
  })  : _apiProfileRepository = apiProfileRepository,
        _tokenStorage = tokenStorage,
        super(ProfileInitial());

  Future<void> loadProfile() async {
    emit(ProfileLoading());
    try {
      final apiProfile = await _apiProfileRepository.getMyProfile();
      if (apiProfile != null) {
        await _tokenStorage.saveUserProfileImageUrl(apiProfile.avatarUrl);
        
        final localDaysCount = await PrefManager.getActiveDaysCount();
        
        // Ensure to parse it into the screens_app ProfileModel if needed, or just use it.
        final profile = ProfileModel(
          fullName: apiProfile.fullName,
          email: apiProfile.email,
          avatarUrl: apiProfile.avatarUrl,
          sessionsCompleted: apiProfile.sessionsCompleted,
          exercisesCompleted: apiProfile.exercisesCompleted,
          activeDays: apiProfile.activeDays, // Use backend dynamic activeDays directly
        );

        emit(ProfileSuccess(profile));
      } else {
        emit(ProfileError(message: 'Failed to load profile.'));
      }
    } catch (e) {
      emit(ProfileError(message: 'An unexpected error occurred: $e'));
    }
  }

  Future<void> updateProfile({
    required String fullName,
    int age = 0,
    String gender = '',
  }) async {
    final currentState = state;
    emit(UpdateProfileLoading());
    try {
      await _profileApiService.updateProfile(
        fullName: fullName,
        age: age,
        gender: gender,
      );
      emit(UpdateProfileSuccess('Profile updated successfully'));
      await loadProfile();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        emit(ProfileError(
            message: 'Unauthorized. Please login again.',
            isUnauthorized: true));
      } else {
        final detail = e.response?.data?.toString() ?? e.message;
        emit(ProfileError(
            message: 'Failed (${e.response?.statusCode}): $detail'));
      }
      if (currentState is ProfileSuccess) {
        emit(ProfileSuccess(currentState.profile));
      } else {
        await loadProfile();
      }
    } catch (e) {
      emit(ProfileError(message: 'Unexpected error while updating profile.'));
      if (currentState is ProfileSuccess) {
        emit(ProfileSuccess(currentState.profile));
      } else {
        await loadProfile();
      }
    }
  }

  Future<void> updateProfileImage(String imagePath) async {
    final currentState = state;
    emit(UpdateProfileLoading());
    try {
      await _profileApiService.updateProfileImage(imagePath);
      emit(UpdateProfileSuccess('Profile image updated successfully'));
      await loadProfile();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        emit(ProfileError(message: 'Unauthorized. Please login again.', isUnauthorized: true));
      } else {
        final detail = e.response?.data?.toString() ?? e.message;
        emit(ProfileError(message: 'Failed (${e.response?.statusCode}): $detail'));
      }
      if (currentState is ProfileSuccess) {
        emit(ProfileSuccess(currentState.profile));
      } else {
        await loadProfile();
      }
    } catch (e) {
      emit(ProfileError(message: 'Unexpected error while updating profile image.'));
      if (currentState is ProfileSuccess) {
        emit(ProfileSuccess(currentState.profile));
      } else {
        await loadProfile();
      }
    }
  }

  Future<void> loadSavedResources() async {
    final currentState = state;
    emit(SavedResourcesLoading());
    try {
      final resources = await _apiProfileRepository.getSavedResources();
      emit(SavedResourcesSuccess(resources));
    } catch (e) {
      emit(ProfileError(message: 'An unexpected error occurred: $e'));
    }
  }

  void resetToProfile() {
    loadProfile();
  }

  void _handleErrors(DioException e) {
    if (e.response?.statusCode == 401) {
      emit(ProfileError(message: 'Unauthorized. Please login again.', isUnauthorized: true));
    } else if (e.type == DioExceptionType.connectionTimeout || 
               e.type == DioExceptionType.receiveTimeout) {
      emit(ProfileError(message: 'Connection timeout. Please try again.'));
    } else {
      final detail = e.response?.data?.toString() ?? e.message;
      emit(ProfileError(message: 'Server error: ${e.response?.statusCode}\nDetails: $detail'));
    }
  }
}
