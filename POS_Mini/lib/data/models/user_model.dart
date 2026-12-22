import '../../core/utils/typedefs.dart';
import '../../domain/entities/user.dart';

/// API representation of a user.
///
/// fromJson: API response -> model. toJson: used to save the user in
/// AuthStorage. toEntity: hands a clean [User] to the domain layer.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.mobile,
    this.email,
    this.role,
  });

  final String id;
  final String name;
  final String mobile;
  final String? email;
  final String? role;

  factory UserModel.fromJson(JsonMap json) => UserModel(
        // `id` may come as int or String depending on the backend.
        id: '${json['id']}',
        name: json['name'] as String? ?? '',
        mobile: '${json['mobile'] ?? json['phone'] ?? ''}',
        email: json['email'] as String?,
        role: json['role'] as String?,
      );

  JsonMap toJson() => {
        'id': id,
        'name': name,
        'mobile': mobile,
        'email': email,
        'role': role,
      };

  User toEntity() => User(id: id, name: name, mobile: mobile, email: email, role: role);
}
