import 'package:bson/bson.dart';
import 'package:dart_example_01/misc/misc.dart';

class CredentialsCreate {
  
  CredentialsCreate({
    required this.userId,
    required this.username,
    required this.password,
    this.id,
    this.isValid = true,
    DateTime? created,
  }) {
    if (created != null) {
      this.created = created;
    } else {
      this.created = DateTime.now();
    }
  }

  factory CredentialsCreate.fromJson(Map<String, dynamic> json) {
    return CredentialsCreate(
      id: customObjectIdFromJsonNullable(json['_id']),
      userId: customObjectIdFromJson(json['user_id']),
      username: json['username'] as String,
      password: json['password'] as String,
      isValid: json['valid'] as bool? ?? true,
      created: json['creation_date'] != null
          ? DateTime.parse(json['creation_date'] as String)
          : DateTime.now(),
    );
  }

  ObjectId? id;
  ObjectId userId;
  String username;
  String password;
  bool isValid;
  late DateTime created;

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'user_id': customObjectIdToJson(userId),
      'username': username,
      'password': password,
      'valid': isValid,
      'creation_date': created.toIso8601String(),
    };

    if (id != null) {
      data['_id'] = customObjectIdToJsonNullable(id);
    } else {
      data['_id'] = ObjectId();
    }

    return data;
  }
}
