class UserProfile {
  const UserProfile({required this.name, required this.email});

  final String name;
  final String email;

  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'email': email,
  };

  factory UserProfile.fromJson(Map<String, Object?> json) {
    final name = json['name'];
    final email = json['email'];
    if (name is! String || email is! String) {
      throw const FormatException('Invalid user profile.');
    }
    return UserProfile(name: name, email: email);
  }
}
