import 'package:bson/bson.dart';
import 'package:dart_example_01/misc/misc.dart';
import 'package:dart_example_01/models/user/user_db_model.dart';

class UserCreate {
  UserCreate({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.roles,
    this.id,
    DateTime? created,
  }) {
    this.created = created ?? DateTime.now();
  }

  factory UserCreate.fromJson(Map<String, dynamic> json) {
    return UserCreate(
      id: customObjectIdFromJsonNullable(json['_id']),
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String,
      roles: (json['role'] as List<dynamic>?)
              ?.map((e) => UserRole.fromJson(e.toString()))
              .toList() ?? [],
      created: json['registration_date'] != null
          ? DateTime.parse(json['registration_date'] as String)
          : DateTime.now(),
    );
  }

  ObjectId? id;
  String firstName; // Změnil jsem z User objektu na String
  String lastName;
  String email;
  List<UserRole> roles;
  late DateTime created;

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'role': roles.map((e) => e.toJson()).toList(),
      'registration_date': created.toIso8601String(),
    };

    if (id != null) {
      data['_id'] = customObjectIdToJsonNullable(id);
    } else {
      data['_id'] = ObjectId();
    }

    return data;
  }
}
