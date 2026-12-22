import 'package:equatable/equatable.dart';

/// Pure business object: no JSON, no Flutter. Used by blocs and screens.
class User extends Equatable {
  const User({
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

  @override
  List<Object?> get props => [id, name, mobile, email, role];
}
