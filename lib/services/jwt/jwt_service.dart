import 'dart:math';
import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/models/jwt/jwt_create.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

class JwtService {
  JwtService({
    required this.database,
  });

  final DatabaseService database;

  Future<JwtCreate?> addJwt(JwtCreate data) async {
    try {

      final response = await database.insertOne('jwt_tokens', data.toJson());

      if (response.isSuccess && response.id != null) {
        data.id = response.id as ObjectId;
        logger.d('DEBUG: JWT token saved for user ID: ${data.userId}');
        return data;
      }
      
      logger.e('DEBUG: Failed to insert JWT.');
      return null;
      
    } catch (e) {
      logger.e('ERROR in addJwt: $e');
      return null;
    }
  }

  // Přepne token na false ---
  Future<bool> invalidateToken(String token) async {
    try {
      final result = await database.updateOnePropertyByField(
        'jwt_tokens', 
        'jwt_token', 
        token, 
        'is_valid', 
        false,
      );
      
      if (result.isSuccess) {
        logger.d('DEBUG: Token invalidated in DB (is_valid set to false).');
        return true;
      } else {
        logger.e('DEBUG: Failed to invalidate token in DB.');
        return false;
      }
    } catch (e) {
      logger.e('ERROR in invalidateToken: $e');
      return false;
    }
  }

  // validateToken finds the token in DB and checks if it is still valid.
  Future<JwtCreate?> validateToken(String token) async {
    try {
      final query = where.eq('jwt_token', token);
      final data = await database.modernFindOne('jwt_tokens', query) as Map<String, dynamic>?;

      if (data == null) return null;

      final rawUserId = data['user_id'];

      if (rawUserId is Map && rawUserId.containsKey(r'$oid')) {
        data['user_id'] = rawUserId[r'$oid'] as String;
      }

      final jwt = JwtCreate.fromJson(data);

      if (!jwt.isValid) {
        logger.w('Token is marked as invalid (is_valid = false).');
        return null; 
      }

      if (jwt.validUntil.isBefore(DateTime.now())) {
        logger.w('Token expired by date. Updating DB to false...');
        await invalidateToken(token); 
        return null;
      }

      return jwt;
    } catch (e) {
      logger.e('ERROR in validateToken: $e');
      return null;
    }
  }

  String generateRandomString(int length) {
    const chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
    final rnd = Random();
    return String.fromCharCodes(Iterable.generate(
      length,
      (_) => chars.codeUnitAt(rnd.nextInt(chars.length)),
    ),);
  }

  Future<Map<String, dynamic>?> generateAndSaveTokens(ObjectId userId) async {
    final tokenString = generateRandomString(64);
    final refreshTokenString = generateRandomString(64);

    final newJwt = JwtCreate(
      userId: userId,
      token: tokenString,
      reauthToken: refreshTokenString,
      validUntil: DateTime.now().add(const Duration(hours: 24)),
    );

    final savedJwt = await addJwt(newJwt);

    if (savedJwt == null) {
      return null;
    }

    return {
      'message': 'Login successful',
      'token': savedJwt.token,
      'refreshToken': savedJwt.reauthToken,
      'userId': userId.oid, 
    };
  }
}
