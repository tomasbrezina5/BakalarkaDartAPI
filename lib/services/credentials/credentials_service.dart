import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/models/credentials/credentials_create.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

class CredentialsService {
  CredentialsService({
    required this.database,
  });

  final DatabaseService database;

  Future<CredentialsCreate?> addCredentials(CredentialsCreate data) async {
    try {
      final response = await database.insertOne('credentials', data.toJson());

      if (response.isSuccess && response.id != null) {
        data.id = response.id as ObjectId;
        logger.d('DEBUG: Credentials created for user ID: ${data.userId}');
        return data;
      } else {
        logger.e('DEBUG: Failed to insert credentials.');
        return null;
      }
    } catch (e) {
      logger.e('ERROR in addCredentials: $e');
      return null;
    }
  }

/// Přijímá jednotlivé údaje a ukládá je.
  Future<bool> insertCredentials(String username, String password, ObjectId userId) async {
    try {
      final data = {
        'username': username,
        'password': password,
        'user_id': userId,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await database.insertOne('credentials', data);

      if (response.isSuccess) {
        logger.d('DEBUG: Credentials inserted for user: $username');
        return true;
      } else {
        logger.e('DEBUG: Failed to insert credentials via insertCredentials.');
        return false;
      }
    } catch (e) {
      logger.e('ERROR in insertCredentials: $e');
      return false;
    }
  }

  Future<ObjectId?> validateCredentials(String username, String password) async {
    try {
      final query = where.eq('username', username);

      final userCreds = await database.modernFindOne('credentials', query) as Map<String, dynamic>?;

      if (userCreds == null) {
        logger.w('Login failed: Username "$username" not found.');
        return null;
      }

      final storedPassword = userCreds['password'] as String;
      
      if (storedPassword == password) {
        logger.i('Login successful for user: $username');
        
        final rawUserId = userCreds['user_id'];

        if (rawUserId is ObjectId) {
          return rawUserId;
        } else if (rawUserId is Map && rawUserId.containsKey(r'$oid')) {
          return ObjectId.parse(rawUserId[r'$oid'] as String);
        } else {
          return ObjectId.parse(rawUserId.toString());
        }
      } else {
        logger.w('Login failed: Wrong password for user "$username".');
        return null;
      }

    } catch (e) {
      logger.e('ERROR in validateCredentials: $e');
      return null;
    }
  }
}
