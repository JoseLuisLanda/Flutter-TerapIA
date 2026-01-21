class UserProfile {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;
  final String role;
  final bool? subscriptionActive;

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    this.role = 'user',
    this.subscriptionActive,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'],
      photoURL: json['photoURL'],
      role: json['role'] ?? 'user',
      subscriptionActive: json['subscriptionStatus'] == 'premium',
    );
  }
}
