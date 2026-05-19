class ProfileModel {
  final String fullName;
  final String email;
  final String avatarUrl;
  final int sessionsCompleted;
  final int exercisesCompleted;
  final int activeDays;

  ProfileModel({
    required this.fullName,
    required this.email,
    required this.avatarUrl,
    required this.sessionsCompleted,
    required this.exercisesCompleted,
    required this.activeDays,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      fullName: json['fullName'] as String? ?? 'User Name',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '/images/default-user.png',
      sessionsCompleted: json['sessionsCompleted'] as int? ?? 0,
      exercisesCompleted: json['exercisesCompleted'] as int? ?? 0,
      activeDays: json['activeDays'] as int? ?? 1,
    );
  }
}
