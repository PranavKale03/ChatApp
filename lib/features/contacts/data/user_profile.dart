/// A person on Kinline, stored at `users/{id}`.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.about = defaultAbout,
    this.imageUrl = '',
    this.createdAt,
    this.lastActive,
    this.isOnline = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final email = _text(json['email']);
    final name = _text(json['name']);
    return UserProfile(
      id: _text(json['id']),
      name: name.isEmpty ? nameFromEmail(email) : name,
      email: email,
      about: _text(json['about']),
      imageUrl: _text(json['image']),
      createdAt: dateFromMillis(json['created_at']),
      lastActive: dateFromMillis(json['last_active']),
      isOnline: json['is_online'] == true,
    );
  }

  static const defaultAbout = "Hey, I'm on Kinline";

  final String id;
  final String name;
  final String email;
  final String about;
  final String imageUrl;
  final DateTime? createdAt;
  final DateTime? lastActive;
  final bool isOnline;

  /// Field names are shared with existing documents, so keep them as they are.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'about': about,
    'image': imageUrl,
    'created_at': millisFromDate(createdAt),
    'last_active': millisFromDate(lastActive),
    'is_online': isOnline,
  };

  static String nameFromEmail(String email) => email.split('@').first;

  // Early versions saved the text "null" for missing names and photos.
  static String _text(Object? value) =>
      value is String && value != 'null' ? value : '';
}

/// Dates are stored as strings of milliseconds since the epoch.
DateTime? dateFromMillis(Object? value) {
  final millis = int.tryParse('$value');
  return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
}

String millisFromDate(DateTime? date) =>
    date == null ? '' : '${date.millisecondsSinceEpoch}';
