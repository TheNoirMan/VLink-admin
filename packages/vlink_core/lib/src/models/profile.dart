import 'package:vlink_core/src/models/enums.dart';

/// User profile matching `public.profiles`.
class Profile {
  const Profile({
    required this.id,
    required this.role,
    this.fullName,
    this.phone,
    this.email,
    this.avatarUrl,
    this.isBlocked = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final UserRole role;
  final String? fullName;
  final String? phone;
  final String? email;
  final String? avatarUrl;
  final bool isBlocked;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isComplete {
    final name = fullName?.trim() ?? '';
    final digits = phone?.trim() ?? '';
    return name.isNotEmpty && digits.length >= 10;
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      role: UserRole.fromWire(json['role'] as String?),
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isBlocked: (json['is_blocked'] as bool?) ?? false,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  Profile copyWith({
    UserRole? role,
    String? fullName,
    String? phone,
    String? email,
    String? avatarUrl,
    bool? isBlocked,
  }) {
    return Profile(
      id: id,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isBlocked: isBlocked ?? this.isBlocked,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
