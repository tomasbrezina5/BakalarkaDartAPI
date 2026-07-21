import 'package:bson/bson.dart';
import 'package:dart_example_01/misc/misc.dart';

class JwtCreate {
  JwtCreate({
    required this.userId,
    required this.token,
    required this.validUntil,
    required this.reauthToken,
    this.isValid = true,
    this.id,
    DateTime? created,
  }) {
    if (created != null) {
      this.created = created;
    } else {
      this.created = DateTime.now();
    }
  }

    factory JwtCreate.fromJson(Map<String, dynamic> json) {
    return JwtCreate(
      id: customObjectIdFromJsonNullable(json['_id']),
      userId: customObjectIdFromJson(json['user_id']),
      
      token: json['jwt_token'] as String,
      reauthToken: json['reauth_token'] as String,
      
      validUntil: DateTime.parse(json['valid_until'] as String),
      created: json['creation_date'] != null
          ? DateTime.parse(json['creation_date'] as String)
          : DateTime.now(),

      isValid: json['is_valid'] as bool? ?? true,
    );
  }

  ObjectId? id;
  ObjectId userId;      
  String token;         
  String reauthToken;   
  DateTime validUntil;  
  late DateTime created;
  bool isValid;

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'user_id': customObjectIdToJson(userId),
      'jwt_token': token,
      'reauth_token': reauthToken,
      'valid_until': validUntil.toIso8601String(),
      'creation_date': created.toIso8601String(),
      'is_valid': isValid,
    };

    if (id != null) {
      data['_id'] = customObjectIdToJsonNullable(id);
    } else {
      data['_id'] = ObjectId();
    }

    return data;
  }
}
