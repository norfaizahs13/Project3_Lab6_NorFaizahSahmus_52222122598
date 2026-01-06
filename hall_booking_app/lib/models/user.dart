class AppUser {
  final int userId;      // Matches 'user_id' in your DB
  final String fullName; // Matches 'full_name' in your DB
  final String username; // Matches 'username' in your DB

  AppUser({
    required this.userId,
    required this.fullName,
    required this.username,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      userId: int.parse(json['user_id'].toString()),
      fullName: json['full_name'] ?? '',
      username: json['username'] ?? '',
    );
  }
}